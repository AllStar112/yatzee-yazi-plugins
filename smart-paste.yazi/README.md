[← Kembali ke Monorepo `yatzee-yazi-plugins`](../README.md)

# smart-paste.yazi

Plugin paste untuk [Yazi](https://yazi-rs.github.io/) yang mendeteksi konflik nama file sebelum menempelkan file hasil `yank`/`cut`. Jika tidak ada konflik, paste berjalan normal; jika ada file dengan nama sama di folder tujuan, muncul menu aksi (`Cancel`, `Duplicate`, atau `Inspect conflicts` via `fzf`).

## Kenapa Pakai Ini?

Bawaan Yazi langsung menempelkan file (membuat duplikat otomatis atau menimpa saat `paste --force`) tanpa memberi kesempatan memeriksa file mana saja yang bentrok terlebih dahulu. `smart-paste.yazi` mencegah overwrite/duplikasi tidak sengaja sambil tetap menjaga alur cepat saat tidak ada konflik.

## Prasyarat

- **Yazi** `>= 25.5.28` (diuji pada Yazi `26.9.1`).
- **`fzf`** dan script pendamping `~/.config/yazi/scripts/paste-inspect.sh` (hanya dibutuhkan jika memilih opsi **`i` — Inspect conflicts**).

## Cara Install

### 1. Salin plugin dari monorepo

```bash
git clone https://github.com/AllStar112/yatzee-yazi-plugins.git
cd yatzee-yazi-plugins
mkdir -p ~/.config/yazi/plugins/smart-paste.yazi
cp smart-paste.yazi/main.lua ~/.config/yazi/plugins/smart-paste.yazi/
```

### 2. Ganti binding `p` di `~/.config/yazi/keymap.toml`

Di dalam bagian `[mgr]`, arahkan `p` ke `plugin smart-paste`:

```toml
[mgr]
prepend_keymap = [
	{ on = "p", run = "plugin smart-paste", desc = "Smart paste with conflict detection" },
]
```

### 3. Restart Yazi

## Cara Penggunaan

1. Copy (`y`) atau Cut (`x`) satu atau beberapa file seperti biasa.
2. Masuk ke folder tujuan lalu tekan **`p`**:
   - **Tidak ada konflik**: langsung menjalankan `paste` bawaan Yazi.
   - **Ada konflik**: muncul menu pilihan:
     - **`c`** — `Cancel`: membatalkan paste.
     - **`d`** — `Duplicate (default rename)`: lanjut paste dengan perilaku rename bawaan Yazi.
     - **`i`** — `Inspect conflicts (N file(s))`: menyerahkan layar terminal sementara ke `paste-inspect.sh` (`fzf`) untuk memeriksa dan memilih penanganan tiap file bentrok.
