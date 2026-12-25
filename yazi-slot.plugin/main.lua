--- @since 25.5.28

local function tab_state(st)
	st.tabs = st.tabs or {}
	local id = cx.active.id.value
	local t = st.tabs[id]
	if not t then
		t = { slots = { {}, {}, {} }, active = 1, busy = false }
		st.tabs[id] = t
	end
	return t
end

local function read_selected()
	local items = {}
	local seen = {}
	for _, file in pairs(cx.active.selected) do
		local path = tostring(file.url or file)
		if not seen[path] then
			seen[path] = true
			items[#items + 1] = path
		end
	end
	return items
end

local function has_hidden_component(paths)
	for _, p in ipairs(paths) do
		if p:match("/%.[^/]+") then
			return true
		end
	end
	return false
end

local function basename(path)
	return path:match("([^/]+)$") or path
end

local function format_missing(missing)
	local shown = {}
	local limit = math.min(#missing, 3)
	for i = 1, limit do
		shown[i] = basename(missing[i])
	end
	local text = table.concat(shown, ", ")
	if #missing > limit then
		text = text .. (" (+%d more)"):format(#missing - limit)
	end
	return ("Missing (%d): %s"):format(#missing, text)
end

local function notify(msg, level)
	ya.notify({
		title = "Selection Slots",
		content = msg,
		timeout = level == "warn" and 4 or 2,
		level = level or "info",
	})
end

local get_indicator = ya.sync(function(st)
	local t = tab_state(st)
	return t.active, #t.slots
end)

local menu_title = " Selection Slots "

local SlotModal = { _id = "select-slots-menu" }
function SlotModal:new(area)
	return setmetatable({ _area = area }, { __index = self })
end
function SlotModal:reflow()
	return { self }
end
function SlotModal:redraw()
	local area = self._area
	local h = 5
	local y = math.max(0, area.h - h - 1)
	local rect = ui.Rect({ x = area.x, y = y, w = area.w, h = h })
	return {
		ui.Clear(rect),
		ui.Border(ui.Edge.ALL):area(rect):type(ui.Border.ROUNDED):title(ui.Line(menu_title)),
		ui.Text({
			ui.Line({
				ui.Span("  n     "):fg("yellow"), ui.Span("Create a new selection slot"),
				ui.Span("      ]     "):fg("yellow"), ui.Span("Switch to next selection slot"),
			}),
			ui.Line({
				ui.Span("  [     "):fg("yellow"), ui.Span("Switch to previous slot    "),
				ui.Span("      d     "):fg("yellow"), ui.Span("Close current selection slot"),
			}),
			ui.Line({
				ui.Span("  <1-9> "):fg("yellow"), ui.Span("Switch to selection slot"),
			}),
		}):area(rect:pad(ui.Pad(1, 1, 1, 1))),
	}
end

local show_menu = ya.sync(function(st)
	local t = tab_state(st)
	menu_title = (" Selection Slots (%d/%d) "):format(t.active, #t.slots)
	if st.modal_id then
		Modal:children_remove(st.modal_id)
		st.modal_id = nil
	end
	st.modal_id = Modal:children_add(SlotModal, 1000)
	ui.render()
end)

local hide_menu = ya.sync(function(st)
	if st.modal_id then
		Modal:children_remove(st.modal_id)
		st.modal_id = nil
		ui.render()
	end
end)

local MENU_ACTIONS = {
	{ on = "n", action = "new" },
	{ on = "]", action = "next" },
	{ on = "[", action = "prev" },
	{ on = "d", action = "close" },
	{ on = "1", action = "1" },
	{ on = "2", action = "2" },
	{ on = "3", action = "3" },
	{ on = "4", action = "4" },
	{ on = "5", action = "5" },
	{ on = "6", action = "6" },
	{ on = "7", action = "7" },
	{ on = "8", action = "8" },
	{ on = "9", action = "9" },
}

local prepare_action = ya.sync(function(st, action)
	local t = tab_state(st)
	if t.busy then
		return { busy = true }
	end

	-- Always snapshot current selection before mutating slots
	t.slots[t.active] = read_selected()

	local orig_cwd = tostring(cx.active.current.cwd)
	local orig_hov = cx.active.current.hovered and tostring(cx.active.current.hovered.url) or nil

	if action == "new" then
		t.slots[#t.slots + 1] = {}
		t.active = #t.slots
		ya.emit("escape", { visual = true, select = true })
		return {
			done = true,
			msg = ("Created and switched to Slot %d/%d"):format(t.active, #t.slots),
		}
	elseif action == "next" or action == "prev" then
		if #t.slots == 1 then
			return {
				done = true,
				msg = "Only 1 slot (Slot 1/1). Press '` n' to create a new slot.",
			}
		end
		local target = action == "next"
			and ((t.active % #t.slots) + 1)
			or (((t.active - 2) % #t.slots) + 1)
		t.busy = true
		return {
			done = false,
			action = action,
			target = target,
			paths = t.slots[target],
			orig_cwd = orig_cwd,
			orig_hov = orig_hov,
		}
	elseif action == "close" then
		if #t.slots == 1 then
			t.slots[1] = {}
			ya.emit("escape", { visual = true, select = true })
			return {
				done = true,
				msg = "Cleared Slot 1/1 (cannot close the last slot).",
			}
		end
		local closed = t.active
		local target = closed > (#t.slots - 1) and (#t.slots - 1) or closed
		-- Target index in pre-removal list
		local src_idx = closed == #t.slots and (closed - 1) or (closed + 1)
		t.busy = true
		return {
			done = false,
			action = "close",
			closed = closed,
			target = target,
			paths = t.slots[src_idx],
			orig_cwd = orig_cwd,
			orig_hov = orig_hov,
		}
	else
		local target = tonumber(action)
		if target and target >= 1 and target <= 9 and target == math.floor(target) then
			if target > #t.slots then
				return {
					done = true,
					level = "warn",
					msg = ("Slot %d has not been created yet (%d slot%s available)."):format(
						target, #t.slots, #t.slots == 1 and "" or "s"
					),
				}
			end
			if target == t.active then
				return {
					done = true,
					msg = ("Already on Slot %d/%d"):format(t.active, #t.slots),
				}
			end
			t.busy = true
			return {
				done = false,
				action = "goto",
				target = target,
				paths = t.slots[target],
				orig_cwd = orig_cwd,
				orig_hov = orig_hov,
			}
		end
	end

	return { done = true }
end)

local commit_switch = ya.sync(function(st, plan, valid, restore_hov, restore_cwd)
	local t = tab_state(st)
	t.busy = false

	if plan.action == "close" then
		table.remove(t.slots, plan.closed)
	end

	t.active = plan.target
	t.slots[t.active] = valid

	ya.emit("escape", { visual = true, select = true, filter = true })

	if #valid > 0 then
		local was_hidden = cx.active.pref.show_hidden
		local need_hidden = not was_hidden and has_hidden_component(valid)
		if need_hidden then
			ya.emit("hidden", { "show" })
		end

		for _, path in ipairs(valid) do
			ya.emit("reveal", { Url(path) })
			ya.emit("toggle", { state = "on" })
		end

		if restore_hov then
			ya.emit("reveal", { Url(restore_hov) })
		elseif restore_cwd then
			ya.emit("cd", { Url(restore_cwd) })
		end

		if need_hidden then
			ya.emit("hidden", { "hide" })
		end
	end

	return t.active, #t.slots
end)

local clear_busy = ya.sync(function(st)
	local t = tab_state(st)
	t.busy = false
end)

local function setup()
	Status:children_add(function()
		local active, total = get_indicator()
		return ui.Line({
			ui.Span((" Slot %d/%d "):format(active, total)):fg("black"):bg("blue"):bold(),
		})
	end, 1500, Status.RIGHT)

	local orig_parent_redraw = Parent.redraw
	function Parent:redraw()
		local elems = orig_parent_redraw(self)
		local items = read_selected()
		local area = self._area
		if #items == 0 or not area or area.h < 6 or area.w < 8 then
			return elems
		end

		table.sort(items)
		local max_box_h = math.max(4, math.floor(area.h * 0.35))
		local box_h = math.min(#items + 2, max_box_h)
		local box_y = area.y + area.h - box_h
		local rect = ui.Rect({ x = area.x, y = box_y, w = area.w, h = box_h })

		local inner_h = box_h - 2
		local lines = {}
		if #items <= inner_h then
			for i = 1, #items do
				lines[i] = ui.Line(" " .. basename(items[i]))
			end
		else
			for i = 1, inner_h - 1 do
				lines[i] = ui.Line(" " .. basename(items[i]))
			end
			local rest = #items - (inner_h - 1)
			lines[inner_h] = ui.Line((" +%d more"):format(rest)):fg("yellow")
		end

		local title = area.w >= 18
			and (" Selected (%d) "):format(#items)
			or (" Sel (%d) "):format(#items)
		elems[#elems + 1] = ui.Clear(rect)
		elems[#elems + 1] = ui.Border(ui.Edge.ALL):area(rect):type(ui.Border.ROUNDED):title(ui.Line(title))
		elems[#elems + 1] = ui.Text(lines):area(rect:pad(ui.Pad(1, 1, 1, 1)))
		return elems
	end
end

local function run_action(action)
	local plan = prepare_action(action)
	if not plan or plan.busy then
		return
	end
	if plan.done then
		if plan.msg then
			notify(plan.msg, plan.level or "info")
		end
		return
	end

	local ok, valid, missing, restore_hov, restore_cwd = pcall(function()
		local v, m = {}, {}
		for _, path in ipairs(plan.paths or {}) do
			local cha = fs.cha(Url(path), false)
			if cha then
				v[#v + 1] = path
			else
				m[#m + 1] = path
			end
		end

		local r_hov = nil
		if plan.orig_hov and fs.cha(Url(plan.orig_hov), false) then
			r_hov = plan.orig_hov
		end
		local r_cwd = nil
		if not r_hov and plan.orig_cwd and fs.cha(Url(plan.orig_cwd), false) then
			r_cwd = plan.orig_cwd
		end
		return v, m, r_hov, r_cwd
	end)

	if not ok then
		clear_busy()
		notify("Failed to verify slot files.", "warn")
		return
	end

	local active, total = commit_switch(plan, valid, restore_hov, restore_cwd)

	local base_msg
	if plan.action == "close" then
		base_msg = ("Closed Slot %d, now on Slot %d/%d (%d selected)"):format(
			plan.closed, active, total, #valid
		)
	else
		base_msg = ("Switched to Slot %d/%d (%d selected)"):format(active, total, #valid)
	end

	if #missing > 0 then
		notify(base_msg .. "\n" .. format_missing(missing), "warn")
	else
		notify(base_msg, "info")
	end
end

local function entry(_, job)
	local action = job.args[1]
	if not action then
		return
	end
	if action == "menu" then
		local cands = {}
		for i, item in ipairs(MENU_ACTIONS) do
			cands[i] = { on = item.on }
		end
		show_menu()
		local ok, idx = pcall(ya.which, { cands = cands, silent = true })
		hide_menu()
		if ok and idx and MENU_ACTIONS[idx] then
			run_action(MENU_ACTIONS[idx].action)
		end
		return
	end
	run_action(action)
end

return {
	setup = setup,
	entry = entry,
}
