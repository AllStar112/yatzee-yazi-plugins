[← Kembali ke `yatzee-yazi-plugins`](../README.md) · **Bahasa Indonesia** | [English](./README.en.md)

# Context Menu (`context-menu.yazi`)

Framework submenu interaktif untuk [Yazi](https://yazi-rs.github.io/) yang terhubung langsung ke `open --interactive` bawaan. Menyediakan submenu `Open With >` dengan deteksi aplikasi `.desktop` otomatis (`gio mime`), filter multiselect berbasis irisan, `Custom command...`, serta konfigurasi terpisah (`context-menu.lua`) yang langsung terbaca ulang tanpa restart Yazi.

## Fitur

- **Menyatu dengan `open --interactive`:** Opener bawaan di `yazi.toml` tetap berjalan normal; plugin ini bertindak sebagai backend submenu.
- **Deteksi aplikasi XDG otomatis (`auto_xdg = true`):** Mengambil daftar aplikasi sistem dari `gio mime` (termasuk membedakan aplikasi GUI vs terminal lewat `Terminal=true` di file `.desktop`) dan otomatis menghindari duplikasi dengan item kustom.
- **Filter multiselect berbasis irisan (intersection):** Saat beberapa file dipilih (misal `.mkv` + `.mp4` + `.mp3`), hanya aplikasi yang mendukung **semua** MIME type terpilih yang ditampilkan.
- **Entri universal (`always = true`) & `Custom command...`:** Item dengan `always = true` selalu tampil di bagian bawah apa pun tipe filenya. Bawaan template sudah menyertakan `Custom command...` untuk menjalankan perintah bebas.
- **Posisi modal mengikuti kursor:** Muncul dekat baris file yang sedang disorot (otomatis terbalik ke atas jika dekat batas bawah layar), dengan `Esc` langsung kembali ke `open --interactive`.
- **GUI detached & TUI interaktif:** Aplikasi GUI diluncurkan lewat `setsid -f` agar tidak ikut mati saat plugin selesai; aplikasi terminal (`block = true`) mengambil alih layar sementara lewat `ui.hide()`.
- **Live-reload:** Setiap perubahan di `context-menu.lua` langsung aktif saat menu dibuka berikutnya.

## Prasyarat

- **Yazi** `>= 25.5.28` (diuji pada Yazi `26.9.1`).
- Utilitas standar Linux:
  - `file` — deteksi MIME type (`file --mime-type -bL`)
  - `gio` (`glib2`) — dibutuhkan jika `auto_xdg = true`
  - `setsid` (`util-linux`) — meluncurkan aplikasi GUI secara detached
- *(Opsional)* `noctalia` dengan plugin `local/shelf` jika menggunakan aksi `copy-to-shelf`.

## Instalasi

### 1. Salin plugin dan template konfigurasi

```bash
git clone https://github.com/AllStar112/yatzee-yazi-plugins.git
cd yatzee-yazi-plugins
mkdir -p ~/.config/yazi/plugins/context-menu.yazi
cp context-menu-slot.plugin/main.lua context-menu-slot.plugin/context-menu.lua ~/.config/yazi/plugins/context-menu.yazi/
```

### 2. Daftarkan opener di `~/.config/yazi/yazi.toml`

Tambahkan di bawah `[opener]`:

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

> **Penting:** Pertahankan `; : %s` di akhir perintah `run`. Placeholder jamak `%s` memastikan Yazi hanya memanggil plugin **satu kali** untuk seluruh file saat multiselect, bukan sekali per file.

Lalu tambahkan `"open-with"` ke `[open].rules` setelah opener utama agar `Enter`/`o` tetap memakai aplikasi default:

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

> **Catatan WezTerm:** Agar `<S-Enter>` dibedakan dari `<Enter>`, aktifkan `enable_kitty_keyboard = true` di konfigurasi WezTerm.

### 4. Restart Yazi

## Penggunaan

1. Sorot satu file/folder, atau pilih beberapa item dengan `<Space>`.
2. Tekan `O` (`Shift+O`) atau `Shift+Enter` untuk membuka `open --interactive`.
3. Pilih **`Open With >`**.

### Navigasi di Dalam Submenu

| Tombol | Aksi |
| :--- | :--- |
| `↑` / `↓` atau `i` / `k` | Pindah kursor atas / bawah |
| `Enter` / `→` / `l` | Jalankan aplikasi / masuk submenu |
| `Esc` / `←` / `Backspace` / `j` | Kembali ke menu induk / `open --interactive` |
| `q` | Tutup menu sepenuhnya |

> **Catatan layout tombol:** Default tombol huruf di `NAV_KEYS` (`main.lua`) memakai layout `i/k/j/l` (bukan Vim `h/j/k/l`). Ubah tabel `NAV_KEYS` di `main.lua` jika ingin memakai layout Vim standar.

## Kustomisasi (`context-menu.lua`)

File `~/.config/yazi/plugins/context-menu.yazi/context-menu.lua` mengembalikan tabel Lua berisi daftar **menu ID**. Kamu bisa menambah submenu baru tanpa menyentuh `main.lua`.

### Menambah Menu Baru

```lua
	["dev-tools"] = {
		title = "Dev Tools",
		auto_xdg = false,
		items = {
			{
				label = "Buka di Lazygit",
				mime = { "inode/directory" },
				multiselect = false,
				cmd = { "lazygit", "-p" },
				block = true,
			},
			{
				label = "Salin Path Absolut",
				always = true,
				fn = function(paths)
					ya.clipboard(table.concat(paths, "\n"))
				end,
			},
		},
	},
```

Panggil lewat `[opener]` di `yazi.toml`:

```toml
dev-tools = [
	{ run = "ya emit plugin context-menu dev-tools; : %s", desc = "Dev Tools >" },
]
```

Atau bind langsung di `keymap.toml`:

```toml
{ on = [ "g", "m" ], run = "plugin context-menu dev-tools", desc = "Buka menu Dev Tools" },
```

### Referensi Opsi Menu (Level Menu ID)

| Field | Tipe | Keterangan |
| :--- | :--- | :--- |
| `title` | `string` | Judul di border modal (default: nama menu ID) |
| `auto_xdg` | `boolean` | Jika `true`, menambahkan aplikasi dari `gio mime` secara otomatis |
| `items` | `table[]` | Daftar entri menu |

### Referensi Opsi Item

| Field | Tipe | Keterangan |
| :--- | :--- | :--- |
| `label` | `string` | Teks yang tampil di daftar menu |
| `mime` | `string[]` | Filter MIME (mendukung wildcard seperti `"video/*"`, `"text/*"`, `"*"`) |
| `always` | `boolean` | Jika `true`, abaikan filter MIME dan selalu tampil di bagian bawah |
| `multiselect` | `boolean` | Default `true`; set `false` agar hanya muncul saat 1 item dipilih |
| `submenu` | `table[]` | Daftar item submenu bersarang (bisa bertingkat) |
| `cmd` | `string[]` | Perintah eksternal; path file terpilih otomatis ditambahkan di akhir |
| `block` | `boolean` | `true` untuk aplikasi TUI (menyerahkan terminal); default `false` (detached via `setsid -f`) |
| `yazi` | `table` | `{ "event", { ... } }` untuk memanggil perintah bawaan Yazi via `ya.emit` |
| `action` | `string` | Aksi bawaan plugin: `"custom_cmd"` atau `"copy_to_shelf"` |
| `fn` | `function` | Fungsi Lua kustom `function(paths, mimes)` |
