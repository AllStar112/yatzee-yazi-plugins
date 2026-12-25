[← Back to `yatzee-yazi-plugins`](../README.en.md) · [Bahasa Indonesia](./README.md) | **English**

# Smart Paste (`smart-paste.yazi`)

Paste plugin for [Yazi](https://yazi-rs.github.io/) that checks for filename conflicts before pasting `yanked`/`cut` files. If there are no conflicts, pasting runs normally; if any target filename already exists, an action menu appears first.

## How It Works

When `p` is pressed, the plugin compares every item in `cx.yanked` against the current directory (`cwd`):
- **No conflicts:** runs Yazi's built-in `paste` immediately.
- **Conflicts found:** shows a menu with 3 options (`Cancel`, `Duplicate`, or `Inspect conflicts`).

## Requirements

- **Yazi** `>= 25.5.28` (tested on Yazi `26.9.1`).
- *(Optional — only for `i` / Inspect conflicts)* An external script at `~/.config/yazi/scripts/paste-inspect.sh` (see [Inspect Script Integration](#inspect-script-integration-optional)). **`c` (Cancel)** and **`d` (Duplicate)** work out of the box without any extra script.

## Installation

### 1. Copy `main.lua` to your Yazi plugins directory

```bash
git clone https://github.com/AllStar112/yatzee-yazi-plugins.git
cd yatzee-yazi-plugins
mkdir -p ~/.config/yazi/plugins/smart-paste.yazi
cp smart-paste.yazi/main.lua ~/.config/yazi/plugins/smart-paste.yazi/
```

### 2. Rebind `p` in `~/.config/yazi/keymap.toml`

```toml
[mgr]
prepend_keymap = [
	{ on = "p", run = "plugin smart-paste", desc = "Smart paste with conflict detection" },
]
```

### 3. Restart Yazi

## Usage

1. Copy (`y`) or Cut (`x`) one or more files as usual.
2. Navigate to the target folder and press **`p`**.
3. If any filenames collide, choose an action:

| Key | Action |
| :--- | :--- |
| `c` | **Cancel** — abort pasting |
| `d` | **Duplicate** — continue pasting with Yazi's default auto-rename behavior |
| `i` | **Inspect conflicts (N file(s))** — hand over the terminal temporarily to `~/.config/yazi/scripts/paste-inspect.sh` |

## Inspect Script Integration (Optional)

`paste-inspect.sh` is **not included** in this repository. If you want to use the **`i`** option, create an executable script at `~/.config/yazi/scripts/paste-inspect.sh`.

The plugin invokes it with the following argument layout:

```text
paste-inspect.sh <mode> <cwd> "<src1>|<dst1>" ["<src2>|<dst2>" ...]
```

- `<mode>`: `copy` or `cut`
- `<cwd>`: current destination directory path
- `"<src>|<dst>"`: conflicting source and destination path pair separated by `|`

> **Note:** If the script is missing or not executable, selecting `i` does nothing (no files are modified).
