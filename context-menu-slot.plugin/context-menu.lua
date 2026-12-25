-- Context Menu backend configuration for Yazi.
-- Invoked from yazi.toml [opener] via: ya emit plugin context-menu <menu-id>; : %s
--
-- Each menu entry supports:
--   label       : display text (string)
--   mime        : optional list of MIME patterns (e.g. "video/*", "text/*", "inode/directory")
--   always      : optional boolean; if true, bypasses MIME match and appears at the bottom
--   multiselect : optional boolean (default true); set false for single-item only
--   submenu     : nested list of entries (opens a deeper submenu)
--   cmd         : command array; selected paths are appended as arguments
--                 - orphan = true  -> launch detached (GUI apps via setsid -f)
--                 - block  = true  -> hand over terminal UI (TUI apps like vim/nvim)
--   yazi        : { "event", { ... } } to emit a built-in Yazi command
--   action      : built-in action name (e.g. "custom_cmd", "copy_to_shelf")
--   fn          : custom Lua function(paths, mimes)

local TEXT_MIMES = {
	"inode/directory",
	"inode/x-empty",
	"text/*",
	"application/json",
	"application/xml",
	"application/javascript",
	"application/toml",
	"application/yaml",
	"application/x-yaml",
	"application/x-shellscript",
}

return {
	["open-with"] = {
		title = "Open With",
		auto_xdg = true,
		items = {
			{
				label = "Open with VLC",
				mime = { "inode/directory", "video/*", "audio/*" },
				multiselect = true,
				cmd = { "vlc" },
				orphan = true,
			},
			{
				label = "Open with Vim",
				mime = TEXT_MIMES,
				multiselect = true,
				cmd = { "vim" },
				block = true,
			},
			{
				label = "Open with VS Code",
				mime = TEXT_MIMES,
				multiselect = true,
				cmd = { "code" },
				orphan = true,
			},
			{
				label = "Custom command...",
				always = true,
				multiselect = true,
				action = "custom_cmd",
			},
		},
	},
}
