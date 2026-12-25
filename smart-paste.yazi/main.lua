local get_state = ya.sync(function()
  local cwd = tostring(cx.active.current.cwd)
  local is_cut = cx.yanked.is_cut
  local yanked = {}
  for _, item in pairs(cx.yanked) do
    local url = item.url or item
    table.insert(yanked, tostring(url))
  end
  return { cwd = cwd, is_cut = is_cut, yanked = yanked }
end)

local function file_exists(path)
  local cha = fs.cha(Url(path))
  return cha ~= nil
end

return {
  entry = function()
    local state = get_state()
    if #state.yanked == 0 then return end

    -- Separate conflicting files
    local conflicts = {}
    for _, src in ipairs(state.yanked) do
      local name = src:match("([^/]+)$")
      local dst = state.cwd .. "/" .. name
      if file_exists(dst) then
        table.insert(conflicts, src .. "|" .. dst)
      end
    end

    -- If there are no conflicts, paste normally
    if #conflicts == 0 then
      ya.emit("paste", {})
      return
    end

    -- If there are conflicts, show action menu
    local choice = ya.which({
      cands = {
        { on = "c", desc = "Cancel" },
        { on = "d", desc = "Duplicate (default rename)" },
        { on = "i", desc = "Inspect conflicts (" .. #conflicts .. " file" .. (#conflicts > 1 and "s" or "") .. ")" },
      },
    })

    if choice == 2 then
      -- Duplicate: use Yazi's built-in paste behavior
      ya.emit("paste", {})
    elseif choice == 3 then
      -- Inspect: hand over terminal screen to fzf
      local permit = ui.hide()
      local mode = state.is_cut and "cut" or "copy"
      local args = { mode, state.cwd }
      for _, pair in ipairs(conflicts) do
        table.insert(args, pair)
      end

      local child = Command(os.getenv("HOME") .. "/.config/yazi/scripts/paste-inspect.sh")
        :arg(args)
        :stdin(Command.INHERIT)
        :stdout(Command.INHERIT)
        :stderr(Command.INHERIT)
        :spawn()

      if child then
        child:wait()
      end
      permit:drop()
    end
  end,
}
