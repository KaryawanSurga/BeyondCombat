# Raka Pratama — Beyond Combat

## Hasil

Place utama tetap di `../../BeyondCombat.rbxlx`. Pilih Raka Pratama (petarung 1). Game membaca geometri, bobot dan tekstur dari ModuleScript lokal saat dijalankan. GLB dan video di folder ini tidak diperlukan saat main.

- `Raka-MMA.glb` berisi 17 sendi, 8.360 segitiga, tiga gambar PBR asli dan enam klip FK untuk ditinjau di editor 3D.
- `Raka-MMA.mp4` adalah render lokal 8 detik dari posisi vertex yang dikeluarkan Fighter di place tersimpan. Kamera, material dan cahaya memakai renderer C#. Pukulan dan tendangan di video diperlambat untuk inspeksi. Tidak ada rekaman Studio.
- `../src/Fighter.luau` menyambungkan pose ke `RakaSkin.luau`. Driver menghitung deformasi berbobot di sisi klien dari 17 sendi dengan 4.369 posisi unik. Posisi dan waktu kontak mengikuti Bout dan Motion. Klip FK di GLB berdiri sendiri.
- `RakaGeo*` dan `RakaTex*` memuat data biner base64, termasuk atlas warna 512 x 520. Kalau alokasi tekstur gagal, warna per vertex dipakai. Kalau mesh gagal, rig lama tetap bergerak dengan sarung tangan MMA sederhana.
- Model memakai wajah dan potongan rambut dari GLB. Opsi wajah lama seperti janggut, alis dan iris tidak mengubah wajah mesh ini. Warna kain asli ikut memengaruhi hasil tint.

## Pengujian lokal

Setelah Setup, jalankan `.\saved-check.ps1 -Full` dan `.\saved-check.ps1 -Shots` dari folder ini. Kedua tes ini menguji alur permainan dan pose dengan mock Luau. Tes alur membaca Fighter, Club, Tour, Show dan Fight langsung dari place. Tes pose mencakup dua petarung, ganti karakter, kondisi tanpa tekstur dan anggaran mesh habis.

Untuk pengujian di Studio, lihat Raka di Home, pilih petarung lain, kembali ke Raka, jalankan laga tanpa melewati entrance, lalu periksa pukulan, tendangan, reaksi hit, KO dan replay. Cek Output, kinerja dan penggunaan memori pada dua klien. Tes ini belum dijalankan di Studio.

## Build

Sebelum patch, enam modul dalam place tersimpan berbeda dari source lokal (Boot, Fight, Show, Club, Tour dan Circuit). Arsip awal hanya tersedia di mesin pembuat. Verifikasi historis dengan `python verify.py` memerlukan arsip itu. Untuk memperbarui karakter saja, jalankan `.\Pengembangan\Update.ps1 -RakaOnly` dari folder BeyondCombat. Mode ini memeriksa hash terpisah dan menggabungkan hanya Fighter serta modul Raka. Untuk build penuh pertama, ikuti [panduan repo](../../README.md).

Pembuatan ulang aset di bawah bersifat opsional dan membutuhkan GLB mentah di folder Downloads milik pembuat, NumPy dan FFmpeg. GLB mentah tidak disertakan. Regenerasi dari GLB asli menggunakan `python export_glb.py`, `python pack.py` lalu build karakter. Bila topologi berubah, sesuaikan hitungan di RakaSkin, verify.py dan mesh.mock. Untuk membuat ulang video, gunakan `.\make-video.ps1`. Renderer membaca tekstur dari GLB sumber yang sama.
