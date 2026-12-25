[← Back to `yatzee-yazi-plugins`](../README.en.md) · [Bahasa Indonesia](./README.md) | **English**

# Selection Slots (`select-slots.yazi`)

Multi-slot `<Space>` selection and `yank`/`cut` plugin for [Yazi](https://yazi-rs.github.io/). Useful when you are selecting many files for one task and need to switch briefly to move or copy other files without losing your previous selection.

## Features

- **Per-tab multi-slot:** Each tab maintains its own independent slots (**3 slots** by default on startup; add or close slots anytime). `select`, `yank`, and `cut` states are isolated per slot.
- **Status bar indicator:** Shows `Slot X/Y` on the bottom-right status bar, plus a yellow `Busy ... · w:tasks` badge while background Yazi tasks are running.
- **Bottom-left preview panel:** Displays active files by state (`Selected (N)`, `Yanked (N)`, or `Cut (N)`) up to ~35% of the left pane height, and hides automatically when empty.
- **Cross-slot file markers:** Displays compact badges like `[S1 Y2]` or `[X2]` next to files held by other slots (`S` = selected, `Y` = yanked, `X` = cut), without blocking selection in the active slot.
- **Cross-directory & dotfiles:** Selections across multiple directories and hidden files are restored accurately without changing `cwd` or `show_hidden`.
- **Missing file handling:** If a file in Slot 1 is moved or deleted while you work in Slot 2, the plugin warns `Missing (N): ...` and still restores all remaining valid files.

## Requirements

- **Yazi** `>= 25.5.28` (tested on Yazi `26.9.1`).
- No external dependencies.

## Installation

### 1. Copy `main.lua` to your Yazi plugins directory

```bash
git clone https://github.com/AllStar112/yatzee-yazi-plugins.git
cd yatzee-yazi-plugins
mkdir -p ~/.config/yazi/plugins/select-slots.yazi
cp yazi-slot.plugin/main.lua ~/.config/yazi/plugins/select-slots.yazi/
```

### 2. Enable in `~/.config/yazi/init.lua`

Add the following line (create the file if it doesn't exist) to activate the status bar indicator, left panel preview, and `[S1 Y2]` file markers:

```lua
require("select-slots"):setup()
```

### 3. Add keybinding in `~/.config/yazi/keymap.toml`

```toml
[mgr]
prepend_keymap = [
	{ on = "`", run = "plugin select-slots -- menu", desc = "Selection slots menu" },
]
```

*(You can replace `` "`" `` with any key you prefer.)*

### 4. Restart Yazi

Close and reopen Yazi. The `Slot 1/3` indicator will appear on the bottom-right status bar.

## Usage

1. Select files as usual with `<Space>` (works across directories). Active items appear in the bottom-left `Selected (N)` box.
2. Press `` ` `` to open the **Selection Slots** menu:

| Key | Action |
| :--- | :--- |
| `n` | Create a new empty slot and switch to it |
| `]` | Switch to the next slot (wraps around) |
| `[` | Switch to the previous slot (wraps around) |
| `1` – `9` | Jump directly to a slot number (warns if it doesn't exist yet) |
| `d` | Close the active slot (if only 1 slot remains, clears its contents instead) |
| `Esc` | Close the menu without making changes |

3. To clear selection in the active slot, use Yazi's built-in `Esc` key.

### Example Workflow

1. In **Slot 1**, you select 10 photos across several folders.
2. You need to move 2 documents first → press `` ` `` then `2` (switch to **Slot 2**), select the 2 documents, then `x` → `p`.
3. Once done, press `` ` `` then `1` → all 10 photos in **Slot 1** are immediately re-selected.

## Customization & Direct Shortcuts

### Direct keybindings without opening the modal menu

Add to `[mgr].prepend_keymap` in `keymap.toml`:

```toml
{ on = [ "g", "1" ], run = "plugin select-slots -- 1",    desc = "Jump to Slot 1" },
{ on = [ "g", "n" ], run = "plugin select-slots -- new",  desc = "Create new slot" },
{ on = [ "g", "]" ], run = "plugin select-slots -- next", desc = "Next slot" },
{ on = [ "g", "[" ], run = "plugin select-slots -- prev", desc = "Previous slot" },
```

### Changing the default slot count

In `main.lua`, inside `tab_state(st)`, change the number of `empty_slot()` entries in `slots`:

```lua
-- Example: default to 2 slots
t = { slots = { empty_slot(), empty_slot() }, active = 1, busy = false }
```

## Notes

- The active slot uses Yazi's native `cx.active.selected`, so all built-in commands (`y`, `x`, `d`, `r`, `o`, `O`) and other plugins (`context-menu.yazi`, `smart-paste.yazi`) work out of the box.
- Slot contents are stored in memory per Yazi session (not persisted after Yazi exits).
