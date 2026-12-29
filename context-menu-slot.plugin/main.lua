--- @since 25.5.28

local function get_config_path()
	local base = os.getenv("YAZI_CONFIG_HOME")
		or ((os.getenv("XDG_CONFIG_HOME") or ((os.getenv("HOME") or "") .. "/.config")) .. "/yazi")
	return base .. "/plugins/context-menu.yazi/context-menu.lua"
end

local get_targets = ya.sync(function()
	local paths = {}
	for _, file in pairs(cx.active.selected) do
		paths[#paths + 1] = tostring(file.url or file)
	end
	if #paths == 0 then
		local h = cx.active.current.hovered
		if h then
			paths[1] = tostring(h.url)
		end
	end
	return paths
end)

local function notify(msg, level)
	ya.notify({
		title = "Context Menu",
		content = msg,
		timeout = level == "warn" and 4 or 2,
		level = level or "info",
	})
end

local function detect_mimes(paths)
	local mimes = {}
	local out, err = Command("file")
		:arg({ "--mime-type", "-bL", "--" })
		:arg(paths)
		:output()

	if not out or not out.status.success then
		for i = 1, #paths do
			mimes[i] = "application/octet-stream"
		end
		return mimes, err
	end

	local idx = 1
	for line in out.stdout:gmatch("[^\r\n]+") do
		mimes[idx] = line:match("^%s*(.-)%s*$")
		idx = idx + 1
	end
	while idx <= #paths do
		mimes[idx] = "application/octet-stream"
		idx = idx + 1
	end
	return mimes
end

local function mime_matches_pattern(mime, pattern)
	if pattern == "*" or pattern == "*/*" then
		return true
	end
	if pattern:sub(-2) == "/*" then
		local prefix = pattern:sub(1, -2)
		return mime:sub(1, #prefix) == prefix
	end
	return mime == pattern
end

local function mimes_match(mimes, patterns)
	if not patterns or #patterns == 0 then
		return true
	end
	for _, mime in ipairs(mimes) do
		local ok = false
		for _, pat in ipairs(patterns) do
			if mime_matches_pattern(mime, pat) then
				ok = true
				break
			end
		end
		if not ok then
			return false
		end
	end
	return true
end

local function find_desktop_file(desktop_id)
	local home = os.getenv("HOME") or ""
	local xdg_data = os.getenv("XDG_DATA_HOME") or (home .. "/.local/share")
	local dirs = {
		xdg_data .. "/applications",
		"/usr/local/share/applications",
		"/usr/share/applications",
	}
	for _, dir in ipairs(dirs) do
		local full = dir .. "/" .. desktop_id
		local f = io.open(full, "r")
		if f then
			local content = f:read("*a")
			f:close()
			return full, content
		end
	end
	return nil, nil
end

local function parse_desktop_entry(content)
	local in_main = false
	local name, exec_line, is_term = nil, nil, false
	for line in content:gmatch("[^\r\n]+") do
		if line:match("^%[.+%]$") then
			in_main = (line == "[Desktop Entry]")
		elseif in_main then
			if not name then
				local v = line:match("^Name=(.+)$")
				if v then name = v end
			end
			if not exec_line then
				local v = line:match("^Exec=(.+)$")
				if v then exec_line = v end
			end
			if line:match("^Terminal=true") then
				is_term = true
			end
		end
	end
	return name, exec_line, is_term
end

local function parse_exec_cmd(exec_line)
	local cmd = {}
	for tok in exec_line:gmatch("%S+") do
		local clean = tok:gsub('^"(.*)"$', "%1")
		if not clean:match("^%%[fFuUdDnNickvm]$") then
			cmd[#cmd + 1] = clean
		end
	end
	return cmd
end

local function query_xdg_apps(mimes, existing_items)
	local unique_mimes = {}
	local seen_m = {}
	for _, m in ipairs(mimes) do
		local q = (m == "inode/x-empty" or m == "inode/empty") and "text/plain" or m
		if not seen_m[q] then
			seen_m[q] = true
			unique_mimes[#unique_mimes + 1] = q
		end
	end

	-- Intersect registered .desktop apps across all selected MIME types
	local common = nil
	local order = {}
	for _, m in ipairs(unique_mimes) do
		local out = Command("gio"):arg({ "mime", m }):output()
		local found = {}
		if out and out.status.success then
			for line in out.stdout:gmatch("[^\r\n]+") do
				local id = line:match("^%s+([%w%._%-]+%.desktop)%s*$")
				if id and id ~= "yazi.desktop" then
					if not found[id] then
						found[id] = true
						if common == nil then
							order[#order + 1] = id
						end
					end
				end
			end
		end
		if common == nil then
			common = found
		else
			for id in pairs(common) do
				if not found[id] then
					common[id] = nil
				end
			end
		end
	end

	if not common then
		return {}
	end

	-- Collect executables already present in custom items to avoid duplicates
	local existing_bins = {}
	for _, item in ipairs(existing_items) do
		if item.cmd and item.cmd[1] then
			existing_bins[item.cmd[1]:match("([^/]+)$") or item.cmd[1]] = true
		end
	end

	local auto_items = {}
	for _, id in ipairs(order) do
		if common[id] then
			local desktop_path, content = find_desktop_file(id)
			if desktop_path and content then
				local name, exec_line, is_term = parse_desktop_entry(content)
				if name and exec_line then
					local cmd = parse_exec_cmd(exec_line)
					local bin = cmd[1] and (cmd[1]:match("([^/]+)$") or cmd[1]) or ""
					if bin ~= "" and not existing_bins[bin] then
						existing_bins[bin] = true
						if is_term then
							auto_items[#auto_items + 1] = {
								label = name,
								cmd = cmd,
								block = true,
							}
						else
							auto_items[#auto_items + 1] = {
								label = name,
								cmd = { "gio", "launch", desktop_path },
								orphan = true,
							}
						end
					end
				end
			end
		end
	end
	return auto_items
end

local function filter_items(items, paths, mimes)
	local multi = #paths > 1
	local matched, always = {}, {}
	for _, item in ipairs(items) do
		if not multi or item.multiselect ~= false then
			local ok = item.always or mimes_match(mimes, item.mime)
			if ok then
				local target_list = item.always and always or matched
				if item.submenu then
					local sub = filter_items(item.submenu, paths, mimes)
					if #sub > 0 then
						local copy = {}
						for k, v in pairs(item) do
							copy[k] = v
						end
						copy._visible_submenu = sub
						target_list[#target_list + 1] = copy
					end
				else
					target_list[#target_list + 1] = item
				end
			end
		end
	end
	return matched, always
end

-- Vertical Pick-style Modal anchored near the currently hovered file
local pick_state = {
	title = " Open With ",
	labels = {},
	cursor = 1,
}

local ContextModal = { _id = "context-menu-modal" }
function ContextModal:new(area)
	return setmetatable({ _area = area }, { __index = self })
end
function ContextModal:reflow()
	return { self }
end
function ContextModal:redraw()
	local area = self._area
	local labels = pick_state.labels
	local count = #labels

	local max_label = #pick_state.title + 2
	for _, lbl in ipairs(labels) do
		if #lbl + 4 > max_label then
			max_label = #lbl + 4
		end
	end

	local w = math.min(math.max(max_label + 2, 46), math.max(10, area.w - 4))
	local max_visible = math.max(1, math.min(count, area.h - 4))
	local h = max_visible + 2

	-- Match native `open --interactive` (Pick) hovered-anchored placement
	local r = rt.mgr.ratio
	local r1, r2, r3 = r[1] or 1, r[2] or 4, r[3] or 3
	local total_ratio = math.max(1, r1 + r2 + r3)
	local parent_w = math.floor(area.w * r1 / total_ratio)

	local cur = cx.active.current
	local hover_row = math.max(0, (cur.cursor or 0) - (cur.offset or 0))

	local x = area.x + parent_w + 1
	if x + w > area.x + area.w - 1 then
		x = math.max(area.x + 1, area.x + area.w - w - 1)
	end

	-- Place right below hovered row; flip above if near bottom
	local y = area.y + 2 + hover_row
	if y + h > area.y + area.h - 1 then
		y = math.max(area.y + 1, area.y + 1 + hover_row - h)
	end

	local rect = ui.Rect({ x = x, y = y, w = w, h = h })

	local start_idx = 1
	if pick_state.cursor > max_visible then
		start_idx = pick_state.cursor - max_visible + 1
	end

	local lines = {}
	for i = start_idx, math.min(count, start_idx + max_visible - 1) do
		local text = (" %s "):format(labels[i])
		if i == pick_state.cursor then
			lines[#lines + 1] = ui.Line(ui.Span(text):reverse():bold())
		else
			lines[#lines + 1] = ui.Line(text)
		end
	end

	local border = ui.Border(ui.Edge.ALL)
		:area(rect)
		:type(ui.Border.ROUNDED)
		:title(ui.Line(pick_state.title))

	return {
		ui.Clear(rect),
		border,
		ui.Text(lines):area(rect:pad(ui.Pad(1, 1, 1, 1))),
	}
end

local render_modal = ya.sync(function(st, title, labels, cursor)
	pick_state.title = title
	pick_state.labels = labels
	pick_state.cursor = cursor
	if not st.modal_id then
		st.modal_id = Modal:children_add(ContextModal, 1000)
	end
	ui.render()
end)

local acquire_lock = ya.sync(function(st)
	if st.busy then
		return false
	end
	st.busy = true
	return true
end)

local release_lock = ya.sync(function(st)
	st.busy = false
end)

local close_modal = ya.sync(function(st)
	if st.modal_id then
		Modal:children_remove(st.modal_id)
		st.modal_id = nil
		ui.render()
	end
end)

local NAV_KEYS = {
	{ on = "<Down>",      act = "next" },
	{ on = "k",           act = "next" },
	{ on = "<Up>",        act = "prev" },
	{ on = "i",           act = "prev" },
	{ on = "<Enter>",     act = "select" },
	{ on = "o",           act = "select" },
	{ on = "l",           act = "select" },
	{ on = "<Right>",     act = "select" },
	{ on = "<Backspace>", act = "back" },
	{ on = "j",           act = "back" },
	{ on = "<Left>",      act = "back" },
	{ on = "q",           act = "cancel" },
}

local function run_copy_to_shelf(paths)
	local payload = table.concat(paths, "\n")
	local out, err = Command("noctalia")
		:arg({ "msg", "plugin", "local/shelf:service", "all", "add", payload })
		:output()

	if not out or not out.status.success then
		local detail = (out and out.stderr and out.stderr ~= "" and out.stderr) or tostring(err or "unknown error")
		notify("Failed to copy to Shelf: " .. detail, "warn")
		return
	end
	notify(("Copied %d item%s to Shelf"):format(#paths, #paths == 1 and "" or "s"), "info")
end

local function run_custom_cmd(paths)
	local value, event = ya.input({
		title = "Open with command:",
		pos = { "top-center", y = 3, w = 45 },
	})
	if event ~= 1 or not value then
		return
	end
	local cmd = {}
	for tok in value:gmatch("%S+") do
		cmd[#cmd + 1] = tok
	end
	if #cmd == 0 then
		return
	end
	local args = {}
	for i = 2, #cmd do
		args[#args + 1] = cmd[i]
	end
	for _, p in ipairs(paths) do
		args[#args + 1] = p
	end
	local status, err = Command("setsid")
		:arg({ "-f", cmd[1] })
		:arg(args)
		:stdin(Command.NULL)
		:stdout(Command.NULL)
		:stderr(Command.NULL)
		:status()
	if not status or not status.success then
		notify(("Failed to launch %s: %s"):format(cmd[1], tostring(err or "exit error")), "warn")
	end
end

local function execute_item(item, paths, mimes)
	if item.action == "copy_to_shelf" then
		run_copy_to_shelf(paths)
		return
	elseif item.action == "custom_cmd" then
		run_custom_cmd(paths)
		return
	end

	if type(item.fn) == "function" then
		local ok, err = pcall(item.fn, paths, mimes)
		if not ok then
			notify("Menu action error: " .. tostring(err), "warn")
		end
		return
	end

	if item.yazi then
		ya.emit(item.yazi[1], item.yazi[2] or {})
		return
	end

	if item.cmd and #item.cmd > 0 then
		local cmd_name = item.cmd[1]
		local args = {}
		for i = 2, #item.cmd do
			args[#args + 1] = item.cmd[i]
		end
		for _, p in ipairs(paths) do
			args[#args + 1] = p
		end

		if item.block then
			local permit = ui.hide()
			local child, err = Command(cmd_name)
				:arg(args)
				:stdin(Command.INHERIT)
				:stdout(Command.INHERIT)
				:stderr(Command.INHERIT)
				:spawn()
			if child then
				child:wait()
			else
				permit:drop()
				notify(("Failed to run %s: %s"):format(cmd_name, tostring(err)), "warn")
				return
			end
			permit:drop()
		else
			local status, err = Command("setsid")
				:arg({ "-f", cmd_name })
				:arg(args)
				:stdin(Command.NULL)
				:stdout(Command.NULL)
				:stderr(Command.NULL)
				:status()
			if not status or not status.success then
				notify(("Failed to launch %s: %s"):format(cmd_name, tostring(err or "exit error")), "warn")
			end
		end
	end
end

local function load_menu_config()
	local config_path = get_config_path()
	local chunk, err = loadfile(config_path)
	if not chunk then
		notify("Failed to load context-menu.lua:\n" .. tostring(err), "warn")
		return nil
	end
	local ok, data = pcall(chunk)
	if not ok or type(data) ~= "table" then
		notify("Invalid context-menu.lua:\n" .. tostring(data), "warn")
		return nil
	end
	return data
end

local function pick_from_menu(title, items)
	local labels = {}
	for i, item in ipairs(items) do
		labels[i] = item.label
	end

	local cands = {}
	for i, nav in ipairs(NAV_KEYS) do
		cands[i] = { on = nav.on }
	end

	local cursor = 1
	while true do
		render_modal(title, labels, cursor)
		local ok, idx = pcall(ya.which, { cands = cands, silent = true })
		if not ok or not idx then
			return "back", nil
		end
		local act = NAV_KEYS[idx].act
		if act == "next" then
			cursor = (cursor % #items) + 1
		elseif act == "prev" then
			cursor = ((cursor - 2) % #items) + 1
		elseif act == "select" then
			return "select", items[cursor]
		elseif act == "back" then
			return "back", nil
		elseif act == "cancel" then
			return "cancel", nil
		end
	end
end

local function show_menu(title, items, paths, mimes, depth)
	if #items == 0 then
		close_modal()
		notify("No matching apps for selected item(s).", "info")
		return "done"
	end

	local status, picked = pick_from_menu(title, items)
	if status == "cancel" then
		close_modal()
		return "cancel"
	elseif status == "back" then
		if depth == 1 then
			close_modal()
			ya.emit("open", { interactive = true })
			return "back"
		end
		return "back"
	end

	if picked._visible_submenu then
		local sub_title = " " .. picked.label:gsub("%s*>%s*$", "") .. " "
		local res = show_menu(sub_title, picked._visible_submenu, paths, mimes, depth + 1)
		if res == "back" then
			return show_menu(title, items, paths, mimes, depth)
		end
		return res
	end

	close_modal()
	execute_item(picked, paths, mimes)
	return "done"
end

return {
	entry = function(_, job)
		local menu_id = job.args[1] or "open-with"
		local paths = get_targets()
		if #paths == 0 then
			return
		end

		if menu_id == "copy-to-shelf" then
			run_copy_to_shelf(paths)
			return
		end

		if not acquire_lock() then
			return
		end

		local ok, err = pcall(function()
			local config = load_menu_config()
			if not config then
				return
			end

			local menu = config[menu_id]
			if type(menu) ~= "table" or type(menu.items) ~= "table" then
				notify("Unknown context menu: " .. tostring(menu_id), "warn")
				return
			end

			local mimes = detect_mimes(paths)
			local visible, always_items = filter_items(menu.items, paths, mimes)
			if menu.auto_xdg then
				local xdg_items = query_xdg_apps(mimes, visible)
				for _, item in ipairs(xdg_items) do
					visible[#visible + 1] = item
				end
			end
			for _, item in ipairs(always_items) do
				visible[#visible + 1] = item
			end
			local title = " " .. (menu.title or menu_id) .. " "
			show_menu(title, visible, paths, mimes, 1)
		end)
		close_modal()
		release_lock()
		if not ok then
			notify("Context menu error: " .. tostring(err), "warn")
		end
	end,
}
