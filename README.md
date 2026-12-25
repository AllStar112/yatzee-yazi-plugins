# yatzee-yazi-plugins

Monorepo koleksi plugin modular untuk [Yazi](https://yazi-rs.github.io/) (terminal file manager). Setiap plugin berdiri sendiri di dalam foldernya masing-masing lengkap dengan dokumentasi, cara instalasi, dan konfigurasi terpisah sehingga kamu bisa memilih untuk memasang salah satu atau semuanya.

## Daftar Plugin

| Plugin | Folder | Fungsi Singkat | Dokumentasi |
| :--- | :--- | :--- | :--- |
| **Selection Slots** (`select-slots.yazi`) | [`yazi-slot.plugin/`](./yazi-slot.plugin/) | Multi-slot seleksi `<Space>` per tab, indikator `Slot X/Y` di status bar, pratinjau file terpilih di panel kiri, lintas direktori, dan tahan file hilang (*missing file handling*). | [Baca Panduan](./yazi-slot.plugin/README.md) |
| **Context Menu** (`context-menu.yazi`) | [`context-menu-slot.plugin/`](./context-menu-slot.plugin/) | Framework submenu interaktif untuk `open --interactive` bawaan Yazi dengan deteksi aplikasi XDG otomatis (`gio mime` ala Dolphin), multiselect irisan, `Custom command...`, dan config live-reload di `context-menu.lua`. | [Baca Panduan](./context-menu-slot.plugin/README.md) |

## Struktur Monorepo

```text
yatzee-yazi-plugins/
├── README.md                          # Dokumentasi utama monorepo ini
├── yazi-slot.plugin/                  # Plugin multi-slot seleksi <Space>
│   ├── main.lua
│   └── README.md
└── context-menu-slot.plugin/          # Plugin framework submenu & Open With XDG
    ├── main.lua
    ├── context-menu.lua
    └── README.md
```

## Prasyarat Umum

- **Yazi** `>= 25.5.28` (diuji penuh pada Yazi `26.9.1`).
- Untuk prasyarat spesifik per plugin (misalnya `file`, `gio`, `setsid` pada `context-menu-slot.plugin`), lihat `README.md` masing-masing plugin.

## Instalasi Cepat dari Monorepo

Clone repositori ini sekali, lalu salin (atau symlink) hanya plugin yang ingin kamu gunakan ke direktori plugin Yazi (`~/.config/yazi/plugins/`):

```bash
git clone <URL_REPO_KAMU> yatzee-yazi-plugins
cd yatzee-yazi-plugins
```

### Pasang `yazi-slot.plugin`

```bash
mkdir -p ~/.config/yazi/plugins/select-slots.yazi
cp yazi-slot.plugin/main.lua ~/.config/yazi/plugins/select-slots.yazi/
```

Lanjutkan konfigurasi `init.lua` dan `keymap.toml` di [yazi-slot.plugin/README.md](./yazi-slot.plugin/README.md).

### Pasang `context-menu-slot.plugin`

```bash
mkdir -p ~/.config/yazi/plugins/context-menu.yazi
cp context-menu-slot.plugin/main.lua context-menu-slot.plugin/context-menu.lua ~/.config/yazi/plugins/context-menu.yazi/
```

Lanjutkan konfigurasi `yazi.toml` dan `keymap.toml` di [context-menu-slot.plugin/README.md](./context-menu-slot.plugin/README.md).

## Penggunaan Bersama

Kedua plugin dirancang saling melengkapi tanpa konflik:
- Kamu bisa mengumpulkan banyak file di berbagai slot menggunakan [`yazi-slot.plugin`](./yazi-slot.plugin/README.md), lalu membuka semua file di slot aktif lewat `Shift+O` / `Shift+Enter` → **`Open With >`** menggunakan [`context-menu-slot.plugin`](./context-menu-slot.plugin/README.md).
