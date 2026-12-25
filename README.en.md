[Bahasa Indonesia](./README.md) | **English**

# yatzee-yazi-plugins

A modular collection of [Yazi](https://yazi-rs.github.io/) plugins for Linux that add multi-slot selection & yank/cut, an automatic Dolphin-style `Open With` submenu, and conflict detection before pasting. Every plugin is self-contained and can be installed independently without breaking Yazi's default workflow.

## Plugins

| Plugin | Repo Folder | Install Folder Name | Summary | Docs |
| :--- | :--- | :--- | :--- | :--- |
| **Selection Slots** | [`yazi-slot.plugin/`](./yazi-slot.plugin/) | `select-slots.yazi` | Per-tab multi-slot selection & yank/cut (3 slots by default), `Slot X/Y` status bar indicator, bottom-left `Selected`/`Yanked`/`Cut` panel, and `[S1 Y2]` file markers. | [README](./yazi-slot.plugin/README.en.md) |
| **Context Menu** | [`context-menu-slot.plugin/`](./context-menu-slot.plugin/) | `context-menu.yazi` | Submenu framework for `open --interactive` with automatic XDG app detection (`gio mime`), strict intersection filtering for multiselect, `Custom command...`, and live-reload config. | [README](./context-menu-slot.plugin/README.en.md) |
| **Smart Paste** | [`smart-paste.yazi/`](./smart-paste.yazi/) | `smart-paste.yazi` | Detects filename conflicts before pasting with `Cancel`, `Duplicate`, or `Inspect conflicts` options. | [README](./smart-paste.yazi/README.en.md) |

## General Requirements

- **OS:** Linux
- **Yazi:** `>= 25.5.28` (tested daily on Yazi `26.9.1`)
- Extra dependencies (such as `file`, `gio`, `setsid`, or an inspect script for `smart-paste`) are only required by specific plugins — see the **Requirements** section in each plugin's README.

## Installation

Yazi requires plugin directories inside `~/.config/yazi/plugins/` to end with `.yazi`. Clone this repository once, then copy (or symlink `main.lua`) only the plugins you need:

```bash
git clone https://github.com/AllStar112/yatzee-yazi-plugins.git
cd yatzee-yazi-plugins
```

### 1. Selection Slots (`select-slots.yazi`)

```bash
mkdir -p ~/.config/yazi/plugins/select-slots.yazi
cp yazi-slot.plugin/main.lua ~/.config/yazi/plugins/select-slots.yazi/
```

Continue setting up `init.lua` and `keymap.toml` in [yazi-slot.plugin/README.en.md](./yazi-slot.plugin/README.en.md).

### 2. Context Menu (`context-menu.yazi`)

```bash
mkdir -p ~/.config/yazi/plugins/context-menu.yazi
cp context-menu-slot.plugin/main.lua context-menu-slot.plugin/context-menu.lua ~/.config/yazi/plugins/context-menu.yazi/
```

Continue setting up `yazi.toml` and `keymap.toml` in [context-menu-slot.plugin/README.en.md](./context-menu-slot.plugin/README.en.md).

### 3. Smart Paste (`smart-paste.yazi`)

```bash
mkdir -p ~/.config/yazi/plugins/smart-paste.yazi
cp smart-paste.yazi/main.lua ~/.config/yazi/plugins/smart-paste.yazi/
```

Continue setting up `keymap.toml` in [smart-paste.yazi/README.en.md](./smart-paste.yazi/README.en.md).

> **Tip for easy updates via symlink:** If you want to stay synced with repo updates without re-copying files, symlink `main.lua` (e.g., `ln -s "$PWD/yazi-slot.plugin/main.lua" ~/.config/yazi/plugins/select-slots.yazi/main.lua`). For `context-menu.yazi`, **copy** `context-menu.lua` as a local file so your personal config is never overwritten on `git pull`.

## Repository Structure

```text
yatzee-yazi-plugins/
├── README.md                          # Main guide (Indonesian)
├── README.en.md                       # Main guide (English)
├── LICENSE                            # Apache-2.0 License
├── AGENTS.md                          # Repo conventions & portability rules
├── yazi-slot.plugin/
│   ├── main.lua
│   ├── README.md
│   └── README.en.md
├── context-menu-slot.plugin/
│   ├── main.lua
│   ├── context-menu.lua               # Menu configuration template
│   ├── README.md
│   └── README.en.md
└── smart-paste.yazi/
    ├── main.lua
    ├── README.md
    └── README.en.md
```

## Contributing

Issues and Pull Requests are welcome. Before submitting Lua changes, follow the conventions in [AGENTS.md](./AGENTS.md) (no hardcoded personal paths or data) and verify syntax with:

```bash
luac -p <path-to-file.lua>
```

## License

This repository is licensed under the [Apache-2.0](./LICENSE) license.
