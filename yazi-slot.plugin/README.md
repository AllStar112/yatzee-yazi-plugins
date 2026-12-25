[← Kembali ke Monorepo `yatzee-yazi-plugins`](../README.md)

# yazi-slot.plugin (`select-slots.yazi`)

Plugin multi-slot seleksi `<Space>` untuk [Yazi](https://yazi-rs.github.io/). Memungkinkan kamu mengesampingkan daftar file yang sedang diseleksi ke slot lain, mengerjakan tugas lain tanpa kehilangan seleksi sebelumnya, lalu kembali lagi kapan saja — lengkap dengan indikator slot di status bar dan pratinjau file terpilih di panel kiri.

## Fitur Utama

- **Multi-Slot Seleksi & Yank/Cut per Tab**: Setiap tab punya slot independen (default langsung tersedia **3 slot** saat Yazi dibuka/di-restart, dan bisa ditambah atau dihapus sesuka hati). Status `select`, `yank` (copy), dan `cut` terisolasi di tiap slot.
- **Indikator Status Bar**: Menampilkan badge `Slot X/Y` di sisi kanan status bar dan badge kuning `Busy ... · w:tasks` saat ada tugas background Yazi yang sedang berjalan.
- **Panel Pojok Kiri Bawah Multifungsi**: Menampilkan daftar file aktif sesuai statusnya — `Selected (N)` (kuning), `Yanked (N)` (hijau), atau `Cut (N)` (merah) — hingga ~35% tinggi panel kiri, dan otomatis menghilang saat kosong.
- **Penanda Slot Lain di Baris File**: Menampilkan badge warna kecil (mis. `[S1 Y2]`, `[X2]`) di sebelah nama file yang sedang dipegang oleh slot lain, tanpa menghalangi kamu memilih file yang sama di slot aktif.
- **Popup Menu Ringkas**: Menekan tombol pemicu (default `` ` ``) membuka modal bersih di bagian bawah berisi 5 aksi (`n`, `]`, `[`, `d`, `<1-9>`).
- **Lintas Direktori & File Tersembunyi**: Seleksi file dari banyak folder berbeda maupun file tersembunyi (`.dotfile`) tetap dipulihkan dengan akurat tanpa mengubah posisi direktori kerja (`cwd`) maupun status `show_hidden`.
- **Tahan Error (Missing File Handling)**: Jika file yang terpilih di Slot 1 dipindahkan, diubah namanya, atau dihapus saat kamu berada di Slot 2, plugin akan memberi notifikasi peringatan (`Missing (N): ...`) di baris kedua **tanpa membatalkan** sisa file lain yang masih valid.

## Prasyarat

- **Yazi** `>= 25.5.28` (diuji penuh pada Yazi `26.9.1`).
- Tidak memerlukan dependensi eksternal tambahan.

## Cara Install

### 1. Salin plugin ke direktori plugin Yazi

```bash
git clone https://github.com/AllStar112/yatzee-yazi-plugins.git
cd yatzee-yazi-plugins
mkdir -p ~/.config/yazi/plugins/select-slots.yazi
cp yazi-slot.plugin/main.lua ~/.config/yazi/plugins/select-slots.yazi/main.lua
```

### 2. Aktifkan di `~/.config/yazi/init.lua`

Tambahkan baris berikut ke `~/.config/yazi/init.lua` (buat file-nya jika belum ada):

```lua
require("select-slots"):setup()
```

### 3. Tambahkan keybinding di `~/.config/yazi/keymap.toml`

Di dalam bagian `[mgr]` (`keymap` atau `prepend_keymap`), tambahkan:

```toml
[mgr]
prepend_keymap = [
	{ on = "`", run = "plugin select-slots -- menu", desc = "Selection slots menu" },
]
```

> Kamu bebas mengganti `` "`" `` dengan tombol lain sesuai selera.

### 4. Restart Yazi

Tutup dan buka kembali Yazi. Badge `Slot 1/3` akan langsung muncul di kanan bawah status bar.

## Cara Penggunaan

1. Seleksi file seperti biasa dengan `<Space>` (bisa lintas direktori). Daftar file terpilih akan muncul di kotak `Selected (N)` di bawah panel kiri.
2. Tekan `` ` `` untuk membuka menu **Selection Slots**:

| Tombol | Aksi |
| :--- | :--- |
| `n` | Membuat slot kosong baru dan langsung berpindah ke sana |
| `]` | Berpindah ke slot berikutnya (berputar dari akhir ke awal) |
| `[` | Berpindah ke slot sebelumnya (berputar dari awal ke akhir) |
| `1` – `9` | Lompat langsung ke nomor slot tertentu (menampilkan warning jika slot belum dibuat) |
| `d` | Menutup slot aktif (jika tinggal 1 slot, hanya membersihkan isinya) |
| `Esc` | Menutup menu tanpa mengubah apa pun |

3. Untuk mengosongkan seleksi pada slot yang sedang aktif, cukup gunakan tombol `Esc` bawaan Yazi.

### Contoh Alur Kerja

- Kamu sedang memilih 10 file foto di berbagai folder di **Slot 1**.
- Tiba-tiba perlu memindahkan 2 file dokumen dulu → tekan `` ` `` lalu `2` (pindah ke **Slot 2**), seleksi 2 dokumen tersebut, lalu `x` → `p`.
- Setelah selesai, tekan `` ` `` lalu `1` → ke-10 file foto di **Slot 1** langsung terseleksi kembali utuh.

## Potensi & Pengembangan Lebih Lanjut

Plugin ini juga bisa dipanggil langsung lewat aksi spesifik di `keymap.toml` tanpa membuka menu modal:

```toml
{ on = [ "g", "1" ], run = "plugin select-slots -- 1",    desc = "Langsung ke Slot 1" },
{ on = [ "g", "n" ], run = "plugin select-slots -- new",  desc = "Buat slot baru" },
{ on = [ "g", "]" ], run = "plugin select-slots -- next", desc = "Slot berikutnya" },
{ on = [ "g", "[" ], run = "plugin select-slots -- prev", desc = "Slot sebelumnya" },
```

Beberapa ide pengembangan lanjutan yang mudah ditambahkan:
- **Jumlah slot default**: Ubah `{ {}, {}, {} }` di fungsi `tab_state()` pada `main.lua` jika ingin default 1, 2, atau 5 slot.
- **Persistensi antar sesi**: Menyimpan `t.slots` ke file JSON di `~/.local/state/yazi/` agar isi slot tetap bertahan meskipun Yazi ditutup.
- **Integrasi dengan plugin lain**: Karena seleksi slot aktif tetap menggunakan `cx.active.selected` bawaan Yazi, seluruh operasi bawaan (`y`, `x`, `d`, `r`, `o`, `O`) dan plugin lain (seperti `context-menu.yazi` atau `smart-paste`) langsung bekerja otomatis tanpa penyesuaian.
