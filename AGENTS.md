# AGENTS.md — `yatzee-yazi-plugins`

Panduan struktur dan konvensi repositori monorepo plugin Yazi ini untuk kontributor maupun AI agent.

## Struktur Monorepo

Setiap plugin berada di dalam foldernya sendiri di root repositori:

```text
yatzee-yazi-plugins/
├── AGENTS.md
├── README.md
├── <nama-plugin>.yazi/
│   ├── main.lua
│   └── README.md
├── <nama-plugin-2>.yazi/
│   ├── main.lua
│   ├── <nama-file-config>.lua
│   └── README.md
│
└── <dan seterusnya>


```

## Konvensi File Plugin

1. **`main.lua` — Program Utama Plugin**
   - Berisi seluruh logika inti plugin.
   - Bersifat umum dan portabel (tanpa data pribadi atau path hardcoded); file ini yang disinkronkan/di-symlink ke direktori plugin Yazi lokal (`~/.config/yazi/plugins/<nama-plugin>.yazi/main.lua`).
   - Setiap perbaikan bug atau penambahan fitur pada perilaku plugin dilakukan di `main.lua`.

2. **File Konfigurasi Terpisah (contoh: `context-menu.lua` di `context-menu-slot.plugin/`)**
   - Untuk plugin yang memang membutuhkan banyak kustomisasi pengguna (seperti daftar menu, submenu, aturan MIME, perintah custom pada `context-menu-slot.plugin`), konfigurasi dipisahkan ke file tersendiri di luar `main.lua`.
   - Di dalam repositori ini, `context-menu.lua` berfungsi sebagai **contoh/template penerapan** agar pengguna lain mudah memahami cara mengaturnya.
   - Konfigurasi pribadi pengguna disimpan langsung di direktori plugin Yazi lokalnya (`~/.config/yazi/plugins/context-menu.yazi/context-menu.lua`) dan **tidak** ikut di-sync saat menyinkronkan `main.lua`.
   - Jangan menimpa konfigurasi pribadi pengguna ketika hanya diminta memperbaiki logika plugin di `main.lua`.

3. **Plugin Tanpa File Konfigurasi Terpisah**
   - Untuk plugin yang secara alami tidak memerlukan file pengaturan terpisah (misalnya `yazi-slot.plugin`, plugin paste, atau utilitas ringan lainnya), cukup memiliki `main.lua` dan `README.md`. Tidak perlu membuat file konfigurasi tambahan jika memang tidak dibutuhkan.

## Aturan Portabilitas & Kualitas

- **Tanpa data pribadi**: Dilarang memasukkan username, email, atau path absolut spesifik mesin (seperti `/home/<user>/...`). Gunakan variabel lingkungan (`YAZI_CONFIG_HOME`, `XDG_CONFIG_HOME`, `XDG_DATA_HOME`, `HOME`).
- **Validasi sebelum selesai**: Pastikan setiap perubahan Lua lolos `luac -p`.
