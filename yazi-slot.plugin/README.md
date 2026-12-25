[← Kembali ke `yatzee-yazi-plugins`](../README.md) · **Bahasa Indonesia** | [English](./README.en.md)

# Selection Slots (`select-slots.yazi`)

Plugin multi-slot seleksi `<Space>` dan `yank`/`cut` untuk [Yazi](https://yazi-rs.github.io/). Berguna saat kamu sedang menyeleksi banyak file di satu pekerjaan, lalu perlu pindah sebentar untuk memindahkan/menyalin file lain tanpa kehilangan seleksi sebelumnya.

## Fitur

- **Multi-slot per tab:** Setiap tab punya daftar slot sendiri (default **3 slot** saat Yazi dibuka, bisa ditambah atau dihapus kapan saja). Status `select`, `yank`, dan `cut` terpisah di tiap slot.
- **Indikator status bar:** Menampilkan `Slot X/Y` di kanan bawah status bar, serta badge `Busy ... · w:tasks` saat ada background task Yazi yang sedang berjalan.
- **Panel pratinjau kiri bawah:** Menampilkan daftar file aktif sesuai status (`Selected (N)`, `Yanked (N)`, atau `Cut (N)`) hingga ~35% tinggi panel kiri, dan otomatis hilang saat kosong.
- **Penanda slot lain di baris file:** Menampilkan badge singkat seperti `[S1 Y2]` atau `[X2]` di sebelah nama file yang sedang dipegang slot lain (`S` = selected, `Y` = yanked, `X` = cut), tanpa menghalangi pemilihan di slot aktif.
- **Lintas direktori & dotfile:** Seleksi lintas folder dan file tersembunyi dipulihkan utuh tanpa mengubah `cwd` maupun status `show_hidden`.
- **Tahan terhadap file hilang:** Jika file di Slot 1 dipindahkan/dihapus saat kamu bekerja di Slot 2, plugin menampilkan peringatan `Missing (N): ...` dan tetap memulihkan sisa file yang masih ada.

## Prasyarat

- **Yazi** `>= 25.5.28` (diuji pada Yazi `26.9.1`).
- Tanpa dependensi eksternal.

## Instalasi

### 1. Salin `main.lua` ke folder plugin Yazi

```bash
git clone https://github.com/AllStar112/yatzee-yazi-plugins.git
cd yatzee-yazi-plugins
mkdir -p ~/.config/yazi/plugins/select-slots.yazi
cp yazi-slot.plugin/main.lua ~/.config/yazi/plugins/select-slots.yazi/
```

### 2. Aktifkan di `~/.config/yazi/init.lua`

Tambahkan baris berikut (buat file jika belum ada) agar indikator status bar, panel kiri, dan penanda `[S1 Y2]` aktif:

```lua
require("select-slots"):setup()
```

### 3. Tambahkan keybinding di `~/.config/yazi/keymap.toml`

```toml
[mgr]
prepend_keymap = [
	{ on = "`", run = "plugin select-slots -- menu", desc = "Selection slots menu" },
]
```

*(Tombol `` "`" `` bebas diganti sesuai preferensi.)*

### 4. Restart Yazi

Tutup lalu buka kembali Yazi. Indikator `Slot 1/3` akan muncul di kanan bawah status bar.

## Penggunaan

1. Seleksi file seperti biasa dengan `<Space>` (bisa lintas folder). Daftar file aktif muncul di kotak `Selected (N)` di kiri bawah.
2. Tekan `` ` `` untuk membuka menu **Selection Slots**:

| Tombol | Aksi |
| :--- | :--- |
| `n` | Buat slot kosong baru dan langsung pindah ke sana |
| `]` | Pindah ke slot berikutnya (berputar ke awal) |
| `[` | Pindah ke slot sebelumnya (berputar ke akhir) |
| `1` – `9` | Lompat ke nomor slot tertentu (muncul peringatan jika slot belum ada) |
| `d` | Tutup slot aktif (jika tinggal 1 slot, hanya mengosongkan isinya) |
| `Esc` | Tutup menu tanpa mengubah apa pun |

3. Untuk mengosongkan seleksi pada slot aktif, gunakan `Esc` bawaan Yazi.

### Contoh Alur Kerja

1. Di **Slot 1**, kamu menyeleksi 10 file foto dari beberapa folder.
2. Tiba-tiba perlu memindahkan 2 file dokumen lebih dulu → tekan `` ` `` lalu `2` (pindah ke **Slot 2**), pilih 2 dokumen, lalu `x` → `p`.
3. Setelah selesai, tekan `` ` `` lalu `1` → ke-10 file foto di **Slot 1** kembali terseleksi utuh.

## Kustomisasi & Pintasan Langsung

### Binding langsung tanpa membuka modal menu

Tambahkan di `[mgr].prepend_keymap` pada `keymap.toml`:

```toml
{ on = [ "g", "1" ], run = "plugin select-slots -- 1",    desc = "Langsung ke Slot 1" },
{ on = [ "g", "n" ], run = "plugin select-slots -- new",  desc = "Buat slot baru" },
{ on = [ "g", "]" ], run = "plugin select-slots -- next", desc = "Slot berikutnya" },
{ on = [ "g", "[" ], run = "plugin select-slots -- prev", desc = "Slot sebelumnya" },
```

### Mengubah jumlah slot default

Di `main.lua` pada fungsi `tab_state(st)`, ubah jumlah `empty_slot()` pada tabel `slots`:

```lua
-- Contoh: default 2 slot
t = { slots = { empty_slot(), empty_slot() }, active = 1, busy = false }
```

## Catatan

- Seleksi pada slot aktif tetap memakai `cx.active.selected` bawaan Yazi, jadi seluruh perintah standar (`y`, `x`, `d`, `r`, `o`, `O`) dan plugin lain (`context-menu.yazi`, `smart-paste.yazi`) langsung kompatibel.
- Isi slot disimpan di memori per sesi Yazi (belum persisten setelah Yazi ditutup).
