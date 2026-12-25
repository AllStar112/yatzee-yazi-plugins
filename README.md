**Bahasa Indonesia** | [English](./README.en.md)

# yatzee-yazi-plugins

Koleksi plugin modular untuk [Yazi](https://yazi-rs.github.io/) di Linux yang menambahkan multi-slot seleksi & yank/cut, submenu `Open With` otomatis ala Dolphin, serta deteksi konflik sebelum paste. Setiap plugin berdiri sendiri dan bisa dipasang terpisah tanpa mengubah alur bawaan Yazi.

## Daftar Plugin

| Plugin | Folder Repo | Nama Folder Instalasi | Fungsi Utama | Panduan |
| :--- | :--- | :--- | :--- | :--- |
| **Selection Slots** | [`yazi-slot.plugin/`](./yazi-slot.plugin/) | `select-slots.yazi` | Multi-slot seleksi & yank/cut per tab (default 3 slot), indikator status bar `Slot X/Y`, panel kiri `Selected`/`Yanked`/`Cut`, dan penanda `[S1 Y2]` di baris file. | [README](./yazi-slot.plugin/README.md) |
| **Context Menu** | [`context-menu-slot.plugin/`](./context-menu-slot.plugin/) | `context-menu.yazi` | Framework submenu untuk `open --interactive` dengan deteksi aplikasi XDG otomatis (`gio mime`), filter irisan saat multiselect, `Custom command...`, dan config live-reload. | [README](./context-menu-slot.plugin/README.md) |
| **Smart Paste** | [`smart-paste.yazi/`](./smart-paste.yazi/) | `smart-paste.yazi` | Deteksi konflik nama file sebelum paste dengan pilihan `Cancel`, `Duplicate`, atau `Inspect conflicts`. | [README](./smart-paste.yazi/README.md) |

## Prasyarat Umum

- **OS:** Linux
- **Yazi:** `>= 25.5.28` (diuji harian pada Yazi `26.9.1`)
- Dependensi tambahan (seperti `file`, `gio`, `setsid`, atau script inspect untuk `smart-paste`) hanya dibutuhkan oleh plugin tertentu — lihat bagian **Prasyarat** di README masing-masing plugin.

## Instalasi

Yazi mensyaratkan folder plugin di `~/.config/yazi/plugins/` berakhiran `.yazi`. Clone repo ini sekali, lalu salin (atau symlink `main.lua`) hanya plugin yang kamu perlukan:

```bash
git clone https://github.com/AllStar112/yatzee-yazi-plugins.git
cd yatzee-yazi-plugins
```

### 1. Selection Slots (`select-slots.yazi`)

```bash
mkdir -p ~/.config/yazi/plugins/select-slots.yazi
cp yazi-slot.plugin/main.lua ~/.config/yazi/plugins/select-slots.yazi/
```

Lanjutkan setup `init.lua` dan `keymap.toml` di [yazi-slot.plugin/README.md](./yazi-slot.plugin/README.md).

### 2. Context Menu (`context-menu.yazi`)

```bash
mkdir -p ~/.config/yazi/plugins/context-menu.yazi
cp context-menu-slot.plugin/main.lua context-menu-slot.plugin/context-menu.lua ~/.config/yazi/plugins/context-menu.yazi/
```

Lanjutkan setup `yazi.toml` dan `keymap.toml` di [context-menu-slot.plugin/README.md](./context-menu-slot.plugin/README.md).

### 3. Smart Paste (`smart-paste.yazi`)

```bash
mkdir -p ~/.config/yazi/plugins/smart-paste.yazi
cp smart-paste.yazi/main.lua ~/.config/yazi/plugins/smart-paste.yazi/
```

Lanjutkan setup `keymap.toml` di [smart-paste.yazi/README.md](./smart-paste.yazi/README.md).

> **Tip update via symlink:** Jika ingin selalu mengikuti update repo tanpa menyalin ulang, symlink `main.lua`-nya saja (misal `ln -s "$PWD/yazi-slot.plugin/main.lua" ~/.config/yazi/plugins/select-slots.yazi/main.lua`). Untuk `context-menu.yazi`, **salin** `context-menu.lua` sebagai file lokal agar konfigurasi pribadimu tidak tertimpa saat `git pull`.

## Struktur Repositori

```text
yatzee-yazi-plugins/
├── README.md                          # Panduan utama (Bahasa Indonesia)
├── README.en.md                       # Panduan utama (English)
├── LICENSE                            # Lisensi Apache-2.0
├── AGENTS.md                          # Konvensi struktur & aturan portabilitas
├── yazi-slot.plugin/
│   ├── main.lua
│   ├── README.md
│   └── README.en.md
├── context-menu-slot.plugin/
│   ├── main.lua
│   ├── context-menu.lua               # Template konfigurasi menu
│   ├── README.md
│   └── README.en.md
└── smart-paste.yazi/
    ├── main.lua
    ├── README.md
    └── README.en.md
```

## Kontribusi

Issue dan Pull Request dipersilakan. Sebelum mengirim perubahan Lua, baca konvensi di [AGENTS.md](./AGENTS.md) (tanpa path/data pribadi yang di-hardcode) dan pastikan sintaks lolos:

```bash
luac -p <path-ke-file.lua>
```

## Lisensi

Repositori ini dirilis di bawah lisensi [Apache-2.0](./LICENSE).
