# yatzee-yazi-plugins

Koleksi plugin modular untuk [Yazi](https://yazi-rs.github.io/) yang menambah multi-slot seleksi & yank/cut, submenu `Open With` otomatis ala Dolphin, serta deteksi konflik saat paste — tanpa merusak alur bawaan Yazi.

> **Status**: Aktif dikembangkan dan digunakan harian. Diuji pada **Yazi `26.9.1`** (Linux).

## Kenapa Monorepo Ini?

Bawaan Yazi sangat cepat, tetapi memiliki tiga batasan harian yang langsung diselesaikan oleh plugin di repo ini:
1. **Hanya ada 1 daftar seleksi & yank/cut** → [`yazi-slot.plugin`](./yazi-slot.plugin/README.md) memisahkannya menjadi banyak slot per tab, lengkap dengan penanda `[S1 Y2]` di daftar file.
2. **`open --interactive` bersifat flat & statis** → [`context-menu-slot.plugin`](./context-menu-slot.plugin/README.md) menambahkan submenu `Open With >` dengan deteksi aplikasi XDG otomatis (`gio mime`) dan filter irisan untuk multiselect.
3. **`paste` tidak memeriksa konflik lebih dulu** → [`smart-paste.yazi`](./smart-paste.yazi/README.md) memberi pilihan `Cancel`, `Duplicate`, atau `Inspect` sebelum menempelkan file yang bentrok.

## Daftar Plugin

| Plugin | Folder | Fungsi Singkat | Dokumentasi |
| :--- | :--- | :--- | :--- |
| **Selection Slots** (`select-slots.yazi`) | [`yazi-slot.plugin/`](./yazi-slot.plugin/) | Multi-slot seleksi & yank/cut per tab (default 3 slot), indikator `Slot X/Y` & `Busy · w:tasks`, panel kiri multifungsi (`Selected`/`Yanked`/`Cut`), serta badge `[S1 Y2]` di baris file. | [Panduan](./yazi-slot.plugin/README.md) |
| **Context Menu** (`context-menu.yazi`) | [`context-menu-slot.plugin/`](./context-menu-slot.plugin/) | Framework submenu untuk `open --interactive` dengan deteksi XDG otomatis (`gio mime`), multiselect irisan, `Custom command...`, dan config live-reload di `context-menu.lua`. | [Panduan](./context-menu-slot.plugin/README.md) |
| **Smart Paste** (`smart-paste.yazi`) | [`smart-paste.yazi/`](./smart-paste.yazi/) | Deteksi konflik nama file sebelum paste dengan opsi `Cancel`, `Duplicate`, atau `Inspect conflicts` via `fzf`. | [Panduan](./smart-paste.yazi/README.md) |

## Struktur Repositori

```text
yatzee-yazi-plugins/
├── README.md                          # Halaman utama monorepo ini
├── AGENTS.md                          # Konvensi struktur untuk kontributor & AI agent
├── yazi-slot.plugin/                  # Multi-slot seleksi & yank/cut
│   ├── main.lua
│   └── README.md
├── context-menu-slot.plugin/          # Framework submenu & Open With XDG
│   ├── main.lua
│   ├── context-menu.lua               # Contoh/template konfigurasi
│   └── README.md
└── smart-paste.yazi/                  # Paste dengan deteksi konflik
    ├── main.lua
    └── README.md
```

## Instalasi Cepat

Clone repositori ini sekali, lalu salin (atau symlink `main.lua`) hanya plugin yang kamu butuhkan:

```bash
git clone https://github.com/AllStar112/yatzee-yazi-plugins.git
cd yatzee-yazi-plugins
```

### 1. Pasang `yazi-slot.plugin`

```bash
mkdir -p ~/.config/yazi/plugins/select-slots.yazi
cp yazi-slot.plugin/main.lua ~/.config/yazi/plugins/select-slots.yazi/
```

Lanjutkan konfigurasi `init.lua` dan `keymap.toml` di [yazi-slot.plugin/README.md](./yazi-slot.plugin/README.md).

### 2. Pasang `context-menu-slot.plugin`

```bash
mkdir -p ~/.config/yazi/plugins/context-menu.yazi
cp context-menu-slot.plugin/main.lua context-menu-slot.plugin/context-menu.lua ~/.config/yazi/plugins/context-menu.yazi/
```

Lanjutkan konfigurasi `yazi.toml` dan `keymap.toml` di [context-menu-slot.plugin/README.md](./context-menu-slot.plugin/README.md).

### 3. Pasang `smart-paste.yazi`

```bash
mkdir -p ~/.config/yazi/plugins/smart-paste.yazi
cp smart-paste.yazi/main.lua ~/.config/yazi/plugins/smart-paste.yazi/
```

Lanjutkan konfigurasi `keymap.toml` di [smart-paste.yazi/README.md](./smart-paste.yazi/README.md).

## Apa yang Tidak Dilakukan Repo Ini

- Tidak memaksa memasang semua plugin sekaligus — setiap folder berdiri sendiri dan bebas dipasang terpisah.
- Tidak menyimpan data atau konfigurasi pribadi di `main.lua`; untuk plugin yang punya konfigurasi terpisah (`context-menu.lua`), file di repo hanya berfungsi sebagai contoh/template.
