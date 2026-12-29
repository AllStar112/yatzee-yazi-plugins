--- @since 25.5.28

local get_state = ya.sync(function()
	local cwd = tostring(cx.active.current.cwd)
	local hovered = cx.active.current.hovered
	local hovered_url = hovered and tostring(hovered.url) or nil
	local hovered_name = hovered and hovered.name or nil

	local selected = {}
	for _, file in pairs(cx.active.selected) do
		selected[#selected + 1] = tostring(file.url or file)
	end

	local yanked = {}
	for _, item in pairs(cx.yanked) do
		yanked[#yanked + 1] = tostring(item.url or item)
	end

	return {
		cwd = cwd,
		hovered_url = hovered_url,
		hovered_name = hovered_name,
		selected = selected,
		yanked = yanked,
		is_cut = cx.yanked.is_cut,
	}
end)

local function notify(msg, level)
	ya.notify({
		title = "Smart Sudo",
		content = msg,
		timeout = level == "error" and 6 or 3,
		level = level or "info",
	})
end

local function parent_dir(path)
	local p = path:match("^(.+)/[^/]+/?$")
	return p or "/"
end

local function is_writable(dir)
	local status = Command("test"):arg({ "-w", dir }):status()
	return status and status.success or false
end

local function all_parents_writable(paths)
	local checked = {}
	for _, p in ipairs(paths) do
		local dir = parent_dir(p)
		if not checked[dir] then
			checked[dir] = true
			if not is_writable(dir) then
				return false
			end
		end
	end
	return true
end

local function run_sudo(program, args)
	-- Try cached sudo credentials first
	local cached = Command("sudo"):arg({ "--validate", "--non-interactive" }):status()
	if cached and cached.success then
		local out, err = Command("sudo"):arg({ "--non-interactive", "--", program }):arg(args):output()
		if not out then
			notify("Failed to run sudo: " .. tostring(err), "error")
			return false
		end
		if not out.status.success then
			notify(out.stderr ~= "" and out.stderr or ("sudo " .. program .. " failed"), "error")
			return false
		end
		return true
	end

	-- Prompt password inside Yazi (obscured popup, no ui.hide)
	local pw, event = ya.input({
		pos = { "top-center", y = 3, w = 42 },
		title = string.format("Password for `sudo %s`:", program),
		obscure = true,
	})
	if event ~= 1 or not pw then
		return false
	end

	local child, err = Command("sudo")
		:arg({ "-S", "-p", "", "--", program })
		:arg(args)
		:stdin(Command.PIPED)
		:stdout(Command.PIPED)
		:stderr(Command.PIPED)
		:spawn()

	if not child then
		notify("Failed to spawn sudo: " .. tostring(err), "error")
		return false
	end

	child:write_all(pw .. "\n")
	child:flush()
	local out, werr = child:wait_with_output()
	if not out then
		notify("Failed to read sudo output: " .. tostring(werr), "error")
		return false
	end
	if not out.status.success then
		local msg = out.stderr:gsub("^%s+", ""):gsub("%s+$", "")
		if msg == "" then
			msg = "Incorrect password or sudo failed"
		end
		notify(msg, "error")
		return false
	end
	return true
end

local function do_create(st)
	if is_writable(st.cwd) then
		ya.emit("create", {})
		return
	end

	local name, event = ya.input({
		pos = { "top-center", y = 3, w = 48 },
		title = "[SUDO] Create (end with / for dir):",
	})
	if event ~= 1 or not name or name == "" then
		return
	end

	local target = name:sub(1, 1) == "/" and name or (st.cwd .. "/" .. name)
	if name:sub(-1) == "/" then
		if run_sudo("mkdir", { "-p", "--", target }) then
			notify("Created directory: " .. name)
		end
	else
		local dir = parent_dir(target)
		local cmd = string.format(
			"mkdir -p -- %q && touch -- %q",
			dir,
			target
		)
		if run_sudo("sh", { "-c", cmd }) then
			notify("Created file: " .. name)
		end
	end
end

local function do_rename(st)
	if not st.hovered_url or not st.hovered_name then
		return
	end
	if is_writable(parent_dir(st.hovered_url)) then
		ya.emit("rename", { cursor = "before_ext" })
		return
	end

	local new_name, event = ya.input({
		pos = { "top-center", y = 3, w = 48 },
		title = "[SUDO] Rename:",
		value = st.hovered_name,
	})
	if event ~= 1 or not new_name or new_name == "" or new_name == st.hovered_name then
		return
	end

	local dst = parent_dir(st.hovered_url) .. "/" .. new_name
	if run_sudo("mv", { "-n", "--", st.hovered_url, dst }) then
		notify("Renamed to: " .. new_name)
	end
end

local function do_remove(st, permanent)
	local targets = #st.selected > 0 and st.selected or (st.hovered_url and { st.hovered_url } or {})
	if #targets == 0 then
		return
	end

	if all_parents_writable(targets) then
		if permanent then
			ya.emit("remove", { permanently = true })
		else
			ya.emit("remove", {})
		end
		return
	end

	local lines = { string.format("Permanently delete %d item(s) with sudo?", #targets), "" }
	for i = 1, math.min(#targets, 8) do
		lines[#lines + 1] = "  " .. targets[i]
	end
	if #targets > 8 then
		lines[#lines + 1] = string.format("  ... and %d more", #targets - 8)
	end

	local ok = ya.confirm({
		pos = { "center", w = 58, h = math.min(#lines + 4, 16) },
		title = ui.Line("[SUDO] Permanently delete?"),
		body = ui.Text(table.concat(lines, "\n")),
	})
	if not ok then
		return
	end

	local args = { "-rf", "--" }
	for _, t in ipairs(targets) do
		args[#args + 1] = t
	end
	if run_sudo("rm", args) then
		notify(string.format("Deleted %d item(s)", #targets))
	end
end

local function do_paste(st, force)
	if #st.yanked == 0 then
		return
	end

	local need_sudo = not is_writable(st.cwd)
	if not need_sudo and st.is_cut then
		need_sudo = not all_parents_writable(st.yanked)
	end

	if not need_sudo then
		if force then
			ya.emit("paste", { force = true })
		else
			ya.emit("plugin", { "smart-paste" })
		end
		return
	end

	local prog = st.is_cut and "mv" or "cp"
	local args = st.is_cut
		and { force and "-f" or "-n", "--" }
		or { "-a", force and "-f" or "-n", "--" }

	for _, src in ipairs(st.yanked) do
		args[#args + 1] = src
	end
	args[#args + 1] = st.cwd

	if run_sudo(prog, args) then
		if st.is_cut then
			ya.emit("unyank", {})
		end
		notify(string.format("%s %d item(s) with sudo", st.is_cut and "Moved" or "Copied", #st.yanked))
	end
end

local function do_link(st, relative)
	if #st.yanked == 0 then
		return
	end

	if is_writable(st.cwd) then
		if relative then
			ya.emit("link", { relative = true })
		else
			ya.emit("link", {})
		end
		return
	end

	local args = relative and { "-sr", "--" } or { "-s", "--" }
	for _, src in ipairs(st.yanked) do
		args[#args + 1] = src
	end
	args[#args + 1] = st.cwd

	if run_sudo("ln", args) then
		notify(string.format("Linked %d item(s) with sudo", #st.yanked))
	end
end

return {
	entry = function(_, job)
		local action = job.args[1]
		local st = get_state()

		if action == "create" then
			do_create(st)
		elseif action == "rename" then
			do_rename(st)
		elseif action == "remove" then
			do_remove(st, false)
		elseif action == "remove-permanently" then
			do_remove(st, true)
		elseif action == "paste" then
			do_paste(st, false)
		elseif action == "paste-force" then
			do_paste(st, true)
		elseif action == "link" then
			do_link(st, false)
		elseif action == "link-relative" then
			do_link(st, true)
		end
	end,
}
