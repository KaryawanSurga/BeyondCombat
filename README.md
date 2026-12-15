# Beyond Combat

Game MMA untuk Roblox. Satu place memuat menu, pilihan petarung, entrance, arena, pertandingan, dan replay.

![Pratinjau lokal Raka Pratama](Pengembangan/Raka/Raka-home.png)

## Langsung main

1. Unduh [BeyondCombat.rbxlx](https://github.com/KaryawanSurga/BeyondCombat/raw/refs/heads/main/BeyondCombat.rbxlx) atau clone repo ini.
2. Buka **BeyondCombat.rbxlx** di Roblox Studio lalu tekan **F5**. Pilih **Raka Pratama** untuk mencoba karakter MMA. Menu dan petarung dibuat saat Play.

Baca [kontrol dan mode permainan](Pengembangan/src/README.md). [Video Raka](Pengembangan/Raka/Raka-MMA.mp4) merupakan render lokal dari pose game. Pencahayaan dan hasil akhir di Studio bisa berbeda.

## Build pertama di Windows x64

Pasang Git dan Roblox Studio. Tutup place di Studio sebelum build. Jalankan perintah ini di PowerShell.

```powershell
git clone https://github.com/KaryawanSurga/BeyondCombat.git
Set-Location BeyondCombat
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Pengembangan\Setup.ps1
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Pengembangan\Update.ps1 -IncludeDrafts
```

Setup mengambil Rojo 7.7.1 dan Luau 0.750 dari rilis resmi GitHub, memeriksa SHA-256, dan menyimpannya di `Pengembangan/check`. Koneksi internet diperlukan untuk setup. Build game menggunakan data mesh dan tekstur yang sudah tertanam. Blender, Python dan GLB sumber tidak diperlukan untuk build game.

**Perhatikan versi awal.** Place di commit awal adalah simpanan Studio. Enam skrip di source memiliki perubahan tambahan untuk menu, alur pertandingan dan mode online. Skrip itu adalah Boot, Fight, Show, Club, Tour dan Circuit. Opsi `-IncludeDrafts` memasukkan perubahan tersebut ke salinan kerja setelah tes lolos. Untuk memainkan versi Studio tanpa perubahan, buka langsung file yang diunduh. Untuk memperbarui karakter saja, gunakan `-RakaOnly` sebagai pengganti `-IncludeDrafts`.

## Mengembangkan game

- Edit kode Luau di [Pengembangan/src](Pengembangan/src). Struktur Rojo ada di [default.project.json](Pengembangan/src/default.project.json).
- Setelah build penuh pertama, jalankan perintah di bawah untuk update berikutnya.
- Build menjalankan tes Luau dan simulasi klien/server. Skrip digabung ke **BeyondCombat.rbxlx**. Workspace serta pengaturan Studio dipertahankan. Perubahan pada Arena.model.json perlu diselaraskan terpisah.
- Cadangan lokal ada di `Pengembangan/Arsip/last-build.bak`. Jika ada peringatan hash, periksa perubahan Studio dan gabungkan dengan source sebelum melanjutkan. Jangan menghapus pemeriksaan hash.
- Saat menyunting karakter, lihat [catatan rig Raka](Pengembangan/Raka/README.md).

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Pengembangan\Update.ps1
```

## Kirim perubahan

Fork repo ini jika belum memiliki akses tulis. Clone fork, buat branch fitur, kemudian kirim pull request ke `KaryawanSurga/BeyondCombat` cabang `main`. Sertakan source dan hasil tes. Untuk perubahan skrip saja, hindari menyertakan hasil build lokal supaya file place tidak bentrok. Jika perubahan memang mencakup place, cocokkan juga kedua file checksum.

Tes lokal memakai simulasi. Sebelum rilis, cek Play dan Server & Clients dengan dua pemain di Studio, termasuk tampilan, kontrol sentuh, aset, dan performa. Build ini tidak memublikasikan game ke Roblox.
