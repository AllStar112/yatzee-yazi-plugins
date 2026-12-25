[← Back to `yatzee-yazi-plugins`](../README.en.md) · [Bahasa Indonesia](./README.md) | **English**

# Context Menu (`context-menu.yazi`)

Interactive submenu framework for [Yazi](https://yazi-rs.github.io/) that integrates directly into Yazi's built-in `open --interactive`. Provides an `Open With >` submenu with automatic `.desktop` app detection (`gio mime`), strict intersection filtering for multiselect, `Custom command...`, and a separate `context-menu.lua` config that live-reloads without restarting Yazi.

## Features

- **Integrates with `open --interactive`:** All default openers in `yazi.toml` continue working normally; this plugin acts as a submenu backend.
- **Automatic XDG app detection (`auto_xdg = true`):** Queries system app associations via `gio mime` (distinguishing GUI vs terminal apps via `Terminal=true` in `.desktop` files) and deduplicates against custom entries.
- **Intersection filtering for multiselect:** When multiple files are selected (e.g., `.mkv` + `.mp4` + `.mp3`), only apps that support **all** selected MIME types are shown.
- **Universal entries (`always = true`) & `Custom command...`:** Items with `always = true` always appear at the bottom regardless of file types. The default template includes `Custom command...` for running arbitrary commands.
- **Cursor-anchored vertical modal:** Opens right next to the hovered file (automatically flips upward near the bottom edge), and `Esc` returns directly to `open --interactive`.
- **Detached GUI & interactive TUI:** GUI apps launch detached via `setsid -f` so they stay open after the plugin exits; terminal apps (`block = true`) take over the terminal cleanly via `ui.hide()`.
- **Live-reload config:** Edits to `context-menu.lua` take effect the next time you open the menu.

## Requirements

- **Yazi** `>= 25.5.28` (tested on Yazi `26.9.1`).
- Standard Linux utilities:
  - `file` — MIME type detection (`file --mime-type -bL`)
  - `gio` (`glib2`) — required when `auto_xdg = true`
  - `setsid` (`util-linux`) — launches GUI apps detached
- *(Optional)* `noctalia` with the `local/shelf` plugin if using the `copy-to-shelf` action.

## Installation

### 1. Copy the plugin and config template

```bash
git clone https://github.com/AllStar112/yatzee-yazi-plugins.git
cd yatzee-yazi-plugins
mkdir -p ~/.config/yazi/plugins/context-menu.yazi
cp context-menu-slot.plugin/main.lua context-menu-slot.plugin/context-menu.lua ~/.config/yazi/plugins/context-menu.yazi/
```

### 2. Register the opener in `~/.config/yazi/yazi.toml`

Add under `[opener]`:

```toml
[opener]
open-with = [
	{ run = "ya emit plugin context-menu open-with; : %s", desc = "Open With >" },
]
# Optional (for Noctalia Shelf users):
# copy-to-shelf = [
# 	{ run = "ya emit plugin context-menu copy-to-shelf; : %s", desc = "Copy to Shelf" },
# ]
```

> **Important:** Keep `; : %s` at the end of `run`. The plural placeholder `%s` tells Yazi to invoke the plugin **once** for all selected files during multiselect rather than once per file.

Then add `"open-with"` to `[open].rules` after your primary opener so `Enter`/`o` keeps using your default app:

```toml
[open]
rules = [
	{ mime = "folder/*",        use = [ "open", "open-with", "reveal" ] },
	{ mime = "text/*",          use = [ "edit", "open-with", "reveal" ] },
	{ mime = "image/*",         use = [ "open", "open-with", "reveal" ] },
	{ mime = "{audio,video}/*", use = [ "play", "open-with", "reveal" ] },
	{ url = "*",                use = [ "open", "open-with", "reveal" ] },
]
```

### 3. Ensure keybindings in `~/.config/yazi/keymap.toml`

```toml
[mgr]
prepend_keymap = [
	{ on = "O",         run = "open --interactive", desc = "Open selected files interactively" },
	{ on = "<S-Enter>", run = "open --interactive", desc = "Open selected files interactively" },
]
```

> **WezTerm note:** For `<S-Enter>` to be distinguished from `<Enter>`, enable `enable_kitty_keyboard = true` in your WezTerm config.

### 4. Restart Yazi

## Usage

1. Hover over a file/folder, or select multiple items with `<Space>`.
2. Press `O` (`Shift+O`) or `Shift+Enter` to open `open --interactive`.
3. Select **`Open With >`**.

### Submenu Navigation

| Key | Action |
| :--- | :--- |
| `↑` / `↓` or `i` / `k` | Move cursor up / down |
| `Enter` / `→` / `l` | Run app / enter submenu |
| `Esc` / `←` / `Backspace` / `j` | Go back to parent menu / `open --interactive` |
| `q` | Close menu completely |

> **Key layout note:** The default letter keys in `NAV_KEYS` (`main.lua`) use an `i/k/j/l` layout (not standard Vim `h/j/k/l`). Edit `NAV_KEYS` in `main.lua` if you prefer standard Vim navigation.

## Customization (`context-menu.lua`)

`~/.config/yazi/plugins/context-menu.yazi/context-menu.lua` returns a Lua table keyed by **menu ID**. You can add as many custom submenus as you want without touching `main.lua`.

### Adding a New Menu

```lua
	["dev-tools"] = {
		title = "Dev Tools",
		auto_xdg = false,
		items = {
			{
				label = "Open in Lazygit",
				mime = { "inode/directory" },
				multiselect = false,
				cmd = { "lazygit", "-p" },
				block = true,
			},
			{
				label = "Copy Absolute Path",
				always = true,
				fn = function(paths)
					ya.clipboard(table.concat(paths, "\n"))
				end,
			},
		},
	},
```

Invoke it via `[opener]` in `yazi.toml`:

```toml
dev-tools = [
	{ run = "ya emit plugin context-menu dev-tools; : %s", desc = "Dev Tools >" },
]
```

Or bind it directly in `keymap.toml`:

```toml
{ on = [ "g", "m" ], run = "plugin context-menu dev-tools", desc = "Open Dev Tools menu" },
```

### Menu-Level Options

| Field | Type | Description |
| :--- | :--- | :--- |
| `title` | `string` | Modal border title (defaults to the menu ID) |
| `auto_xdg` | `boolean` | If `true`, appends matching apps from `gio mime` automatically |
| `items` | `table[]` | List of menu entries |

### Item Options

| Field | Type | Description |
| :--- | :--- | :--- |
| `label` | `string` | Display text in the menu |
| `mime` | `string[]` | MIME filters (supports wildcards such as `"video/*"`, `"text/*"`, `"*"`) |
| `always` | `boolean` | If `true`, bypasses MIME filtering and always appears at the bottom |
| `multiselect` | `boolean` | Defaults to `true`; set `false` to show only for single-item selection |
| `submenu` | `table[]` | Nested list of submenu items (supports arbitrary depth) |
| `cmd` | `string[]` | External command; selected file paths are appended as trailing arguments |
| `block` | `boolean` | `true` for TUI apps (hands over terminal); defaults to `false` (detached via `setsid -f`) |
| `yazi` | `table` | `{ "event", { ... } }` to emit a built-in Yazi command via `ya.emit` |
| `action` | `string` | Built-in plugin action: `"custom_cmd"` or `"copy_to_shelf"` |
| `fn` | `function` | Custom Lua function `function(paths, mimes)` |
