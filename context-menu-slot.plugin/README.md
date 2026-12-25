[← Kembali ke Monorepo `yatzee-yazi-plugins`](../README.md)

# context-menu-slot.plugin (`context-menu.yazi`)

Framework submenu interaktif untuk [Yazi](https://yazi-rs.github.io/) yang terintegrasi langsung ke dalam `open --interactive` bawaan Yazi — lengkap dengan deteksi **MIME type otomatis ala Dolphin** (`gio mime`), dukungan **multiselect ketat (irisan/intersection)**, bypass universal (`always = true` + `Custom command...`), serta konfigurasi terpisah di `context-menu.lua` yang langsung aktif tanpa restart Yazi.

## Fitur Utama

- **Terintegrasi dengan `open --interactive` Bawaan**: Semua opener bawaan di `yazi.toml` tetap berfungsi normal; plugin ini berperan sebagai backend submenu (seperti `Open With >`).
- **Deteksi Aplikasi XDG Otomatis (`auto_xdg = true`)**: Membaca asosiasi aplikasi `.desktop` sistem lewat `gio mime` (sama seperti menu klik kanan di Dolphin/Nautilus). File teks otomatis memunculkan Neovim, Micro, Text Editor, dsb. tanpa perlu ditulis manual, dan otomatis di-deduplikasi terhadap daftar custom.
- **Filter Multiselect Cerdas (Irisan / Intersection)**:
  - Saat memilih `.mkv` + `.mp4`, semua video player yang mendukung keduanya muncul.
  - Saat memilih `.mkv` + `.mp4` + `.mp3`, hanya aplikasi yang mendukung **semua** format tersebut (misalnya VLC) yang muncul.
- **Mekanisme Universal (`always = true` & `Custom command...`)**: Entri dengan `always = true` selalu tampil di bagian bawah meskipun kombinasi file acak. Sudah tersedia `Custom command...` untuk mengetik perintah/aplikasi bebas secara langsung.
- **Tampilan Vertikal Mengikuti Kursor**: Modal vertikal muncul tepat di dekat item yang sedang di-highlight (tidak menghalangi tengah layar), dengan `Esc` langsung kembali ke `open --interactive`.
- **Detached GUI & Interactive TUI**: Aplikasi GUI (`code`, `vlc`, `brave`, `gio launch`) diluncurkan terpisah lewat `setsid -f` agar tidak ikut tertutup saat plugin selesai; aplikasi terminal (`vim`, `nvim`, `micro`) menyerahkan terminal sementara lewat `ui.hide()`.
- **Konfigurasi Terpisah & Live-Reload**: Edit `context-menu.lua` kapan saja dan perubahan langsung terbaca saat menu dibuka berikutnya.

## Prasyarat

- **Yazi** `>= 25.5.28` (diuji penuh pada Yazi `26.9.1`).
- Utilitas standar Linux:
  - `file` (untuk deteksi MIME type)
  - `gio` (bagian dari `glib2`, untuk `auto_xdg = true`)
  - `setsid` (bagian dari `util-linux`, untuk meluncurkan aplikasi GUI secara detached)
- *(Opsional)* Plugin Noctalia `local/shelf` jika ingin menggunakan aksi `copy-to-shelf`.

## Cara Install

### 1. Salin plugin ke direktori plugin Yazi

```bash
git clone https://github.com/AllStar112/yatzee-yazi-plugins.git
cd yatzee-yazi-plugins
mkdir -p ~/.config/yazi/plugins/context-menu.yazi
cp context-menu-slot.plugin/main.lua context-menu-slot.plugin/context-menu.lua ~/.config/yazi/plugins/context-menu.yazi/
```

### 2. Daftarkan opener di `~/.config/yazi/yazi.toml`

Tambahkan opener di bawah bagian `[opener]`:

```toml
[opener]
open-with = [
	{ run = "ya emit plugin context-menu open-with; : %s", desc = "Open With >" },
]
# Opsional (khusus pengguna Noctalia Shelf):
# copy-to-shelf = [
# 	{ run = "ya emit plugin context-menu copy-to-shelf; : %s", desc = "Copy to Shelf" },
# ]
```

> **Penting**: Jangan hapus `; : %s` di akhir perintah `run`. Placeholder jamak `%s` memberi tahu Yazi agar menjalankan perintah **1 kali saja** untuk seluruh file saat multiselect (bukan sekali per file).

Lalu masukkan `"open-with"` ke daftar `use` pada `[open].rules` di `yazi.toml` (letakkan setelah opener utama agar `Enter`/`o` tetap memakai aplikasi default):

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

### 3. Pastikan keybinding di `~/.config/yazi/keymap.toml`

```toml
[mgr]
prepend_keymap = [
	{ on = "O",         run = "open --interactive", desc = "Open selected files interactively" },
	{ on = "<S-Enter>", run = "open --interactive", desc = "Open selected files interactively" },
]
```

> **Catatan `Shift+Enter` di WezTerm**: Agar terminal membedakan `Shift+Enter` dari `Enter`, aktifkan protokol keyboard Kitty di konfigurasi WezTerm (`enable_kitty_keyboard = true`).

### 4. Restart Yazi

Tutup dan buka kembali Yazi.

## Cara Penggunaan

1. Arahkan kursor ke file/folder, atau seleksi beberapa item dengan `<Space>` (kompatibel juga dengan multi-slot `yazi-slot.plugin`).
2. Tekan `Shift+O` (`O`) atau `Shift+Enter` untuk membuka `open --interactive`.
3. Pilih **`Open With >`** untuk membuka submenu aplikasi sesuai MIME type.

### Navigasi di Dalam Submenu

| Tombol | Aksi |
| :--- | :--- |
| `↑` / `↓` (atau `i` / `k`) | Pindah kursor atas / bawah |
| `Enter` / `→` / `l` | Jalankan aplikasi / masuk ke submenu |
| `Esc` / `←` / `Backspace` / `j` | Kembali ke menu induk / `open --interactive` |
| `q` | Tutup menu sepenuhnya |

> Kamu bisa menyesuaikan tombol navigasi di tabel `NAV_KEYS` pada `main.lua` jika memakai layout tombol Vim standar (`j`/`k`/`h`/`l`).

## Potensi & Penggunaan Lebih Lanjut

Karena `context-menu.lua` berbentuk registry berbasis **menu ID**, kamu bisa membuat **sebanyak mungkin submenu baru** tanpa menyentuh `main.lua`.

### 1. Menambah Submenu Baru (contoh: `media-tools` atau `dev-tools`)

Tambahkan entri baru di `~/.config/yazi/plugins/context-menu.yazi/context-menu.lua`:

```lua
	["dev-tools"] = {
		title = "Dev Tools",
		items = {
			{
				label = "Buka di Lazygit",
				mime = { "inode/directory" },
				multiselect = false,
				cmd = { "lazygit", "-p" },
				block = true,
			},
			{
				label = "Salin sebagai Path Absolut",
				always = true,
				fn = function(paths)
					ya.clipboard(table.concat(paths, "\n"))
				end,
			},
		},
	},
```

Lalu panggil dari `yazi.toml` (`[opener]`):

```toml
dev-tools = [
	{ run = "ya emit plugin context-menu dev-tools; : %s", desc = "Dev Tools >" },
]
```

Atau bind langsung ke shortcut di `keymap.toml`:

```toml
{ on = [ "g", "m" ], run = "plugin context-menu dev-tools", desc = "Buka menu Dev Tools" },
```

### 2. Submenu Bersarang (Nested Submenu)

Setiap item di dalam `items` juga bisa memiliki field `submenu = { ... }` untuk membuat menu bertingkat sedalam apa pun, dengan navigasi `Enter` masuk dan `Esc`/`Backspace` kembali ke tingkat sebelumnya.

### 3. Opsi Field pada Setiap Item `context-menu.lua`

| Field | Tipe | Keterangan |
| :--- | :--- | :--- |
| `label` | `string` | Teks yang tampil di daftar menu |
| `mime` | `string[]` | Filter MIME (mendukung wildcard seperti `"video/*"`, `"text/*"`, `"*"`) |
| `always` | `boolean` | Jika `true`, mengabaikan filter MIME dan selalu tampil di bagian bawah |
| `multiselect` | `boolean` | Default `true`; set `false` agar hanya muncul saat 1 item dipilih |
| `submenu` | `table[]` | Daftar item submenu bersarang |
| `cmd` | `string[]` | Perintah eksternal; path file terpilih otomatis ditambahkan di akhir argumen |
| `block` | `boolean` | `true` untuk aplikasi terminal (TUI); default `false` (detached via `setsid -f`) |
| `yazi` | `table` | `{ "event", { ... } }` untuk memanggil aksi bawaan Yazi via `ya.emit` |
| `action` | `string` | Aksi bawaan plugin (`"custom_cmd"`, `"copy_to_shelf"`) |
| `fn` | `function` | Fungsi Lua kustom `function(paths, mimes)` |
