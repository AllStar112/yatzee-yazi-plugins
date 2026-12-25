[← Kembali ke `yatzee-yazi-plugins`](../README.md) · **Bahasa Indonesia** | [English](./README.en.md)

# Smart Paste (`smart-paste.yazi`)

Plugin paste untuk [Yazi](https://yazi-rs.github.io/) yang memeriksa konflik nama file sebelum menempelkan hasil `yank`/`cut`. Jika folder tujuan aman, `paste` berjalan langsung seperti biasa; jika ada nama file yang bentrok, muncul menu pilihan aksi lebih dulu.

## Cara Kerja

Saat `p` ditekan, plugin membandingkan seluruh file di `cx.yanked` terhadap isi direktori aktif (`cwd`):
- **Tidak ada konflik:** langsung menjalankan `paste` bawaan Yazi.
- **Ada konflik:** menampilkan menu dengan 3 pilihan (`Cancel`, `Duplicate`, atau `Inspect conflicts`).

## Prasyarat

- **Yazi** `>= 25.5.28` (diuji pada Yazi `26.9.1`).
- *(Opsional — hanya untuk opsi `i` / Inspect conflicts)* Script eksternal di `~/.config/yazi/scripts/paste-inspect.sh` (lihat bagian [Integrasi Script Inspect](#integrasi-script-inspect-opsional)). Opsi **`c` (Cancel)** dan **`d` (Duplicate)** bekerja langsung tanpa script tambahan.

## Instalasi

### 1. Salin `main.lua` ke folder plugin Yazi

```bash
git clone https://github.com/AllStar112/yatzee-yazi-plugins.git
cd yatzee-yazi-plugins
mkdir -p ~/.config/yazi/plugins/smart-paste.yazi
cp smart-paste.yazi/main.lua ~/.config/yazi/plugins/smart-paste.yazi/
```

### 2. Ganti binding `p` di `~/.config/yazi/keymap.toml`

```toml
[mgr]
prepend_keymap = [
	{ on = "p", run = "plugin smart-paste", desc = "Smart paste with conflict detection" },
]
```

### 3. Restart Yazi

## Penggunaan

1. Copy (`y`) atau Cut (`x`) satu atau beberapa file seperti biasa.
2. Masuk ke folder tujuan lalu tekan **`p`**.
3. Jika ada file dengan nama yang sama, pilih aksi:

| Tombol | Aksi |
| :--- | :--- |
| `c` | **Cancel** — membatalkan paste |
| `d` | **Duplicate** — lanjut paste dengan perilaku rename otomatis bawaan Yazi |
| `i` | **Inspect conflicts (N file(s))** — menyerahkan terminal sementara ke `~/.config/yazi/scripts/paste-inspect.sh` |

## Integrasi Script Inspect (Opsional)

File `paste-inspect.sh` **tidak disertakan** di dalam repositori ini. Jika kamu ingin memakai opsi **`i`**, buat script executable di `~/.config/yazi/scripts/paste-inspect.sh`.

Plugin akan memanggil script tersebut dengan urutan argumen berikut:

```text
paste-inspect.sh <mode> <cwd> "<src1>|<dst1>" ["<src2>|<dst2>" ...]
```

- `<mode>`: `copy` atau `cut`
- `<cwd>`: path direktori tujuan saat ini
- `"<src>|<dst>"`: pasangan path sumber dan path tujuan yang bentrok (dipisahkan karakter `|`)

> **Catatan:** Jika script tidak ada atau tidak executable, memilih `i` tidak akan melakukan apa pun (tanpa mengubah file).
