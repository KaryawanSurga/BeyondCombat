# Beyond Combat

Buka **BeyondCombat.rbxlx** di folder utama, tekan **F5 / Play**. Karakter, ring, lampu, dan UI muncul saat Play. Gunakan layar lanskap. File yang sama memuat semua mode.

## Menu

- **Tanding sekarang** membuka Lobby Pertarungan. Pilih format laga, lalu game mencari lawan komputer secara acak. Tekan Enter untuk melewati pengantar atau tayangan ulang.
- **Pilih petarung** menampilkan sepuluh petarung fiktif yang bisa dicari berdasarkan nama, kota, atau gaya. Pilih kartu lalu Konfirmasi.
- **Petarung saya** mengubah sarung, celana, rambut, warna kulit, potongan rambut, janggut, alis, mata, rahang, dan postur. Seret untuk memutar. Tab Atribut meningkatkan kemampuan untuk laga solo.
- **Ganti arena** menampilkan lima latar yang memakai ring bersama. Indonesia Arena merupakan interpretasi visual.
- **Karier** membuka tawaran duel. Pilih lawan, lalu pilih format di lobby. Menang di liga tertinggi yang terbuka memberi dua poin, liga di bawahnya satu poin. Setiap tiga poin membuka liga berikutnya hingga liga Juara.
- **Online** mempertemukan dua pemain dalam satu server yang memilih format sama. Gunakan Cari di Server, atau masukkan empat angka yang sama dan pilih Duel dengan Kode. Jika sendirian, batalkan antrean dan pilih Tanding Sekarang. Saat menu jeda dibuka pertandingan online tetap berjalan.
- **Jurus** memperagakan serangan ke samsak dan menyediakan upgrade solo. **Demo Gerak** memuat empat adegan. Pilih dengan 1–4, C untuk kontak, S untuk kecepatan, spasi untuk jeda, panah untuk bergeser, A untuk kembali. Angka di demo adalah contoh.
- **Peringkat** menampilkan simulasi liga lokal. Hadiah **Misi**, koin, dan pembelian lewat koin di **Toko** berlaku selama sesi.
- **Toko → Game Pass → Corner VIP** menampilkan pratinjau Onyx Gold dan Crimson Chrome. Saat pass aktif, satu pembelian membuka kedua set kosmetik untuk semua petarung. Set yang sedang dipakai berlaku selama sesi.
- **Gym** membuka sesi 10 menit. Selesaikan set latihan 20 detik untuk menambah satu level Power, Stamina, atau Agility, maksimal 10 level per atribut. Power menambah damage 1% per level, Stamina mempercepat pemulihan 2% per level, dan Agility menambah kecepatan langkah 1% per level. Bonus berlaku di Solo dan Online.
- Waktu Gym tetap berjalan setelah keluar. Saat habis, selesaikan **3 laga PvP atau 6 laga Ragdoll** untuk membuka sesi berikutnya. Pilih salah satu jalur di Gym. Laga yang berakhir dengan KO, keputusan, atau seri dihitung. Keluar dari laga dan putus koneksi tidak dihitung. Progres Gym disimpan di experience yang dipublikasikan. Di Studio, progres berlaku selama server Play hidup.
- Setiap kemenangan atas Ragdoll menaikkan level Ragdoll berikutnya. Lawan bergerak dan bereaksi makin cepat serta lebih sering mundur untuk memulihkan stamina. Kekuatan pukulan dan HP dasarnya tetap.
- Setelah kalah di PvP atau menyelesaikan satu laga Ragdoll, evaluasi menampilkan damage per hit, serangan yang batal karena stamina, dan serangan di luar jangkauan. Buka Gym langsung dari evaluasi untuk melatih atribut yang disarankan.

## Mengaktifkan Corner VIP

1. Publikasikan experience dan buat pass **Corner VIP** di Creator Hub pada experience yang sama. Masukkan harga, dengan 99 Robux sebagai usulan awal, lalu aktifkan penjualan.
2. Isi `C.cornerVIP.passId` di `Pengembangan/src/Club.luau` dengan ID pass, lalu masukkan perubahan itu ke ModuleScript `Club` dan publikasikan pembaruan place. Nilai `0` menyediakan pratinjau lokal tanpa pembelian.
3. Cek pratinjau, harga dari Roblox, pembatalan, pemakaian kedua set setelah membeli, dan kepemilikan saat masuk kembali. Uji juga kedua sisi duel online dengan satu pemilik pass dan satu pemain tanpa pass.

## Kontrol duel

| Format | Serangan yang tersedia |
|---|---|
| Muay Thai | Pukulan, tendangan, dan lutut |
| Boxing | Pukulan ke kepala dan badan |
| Kickboxing | Pukulan dan tendangan |
| Strike Kick | Tendangan atas, badan, dan bawah |
| MMA | Pukulan, tendangan, dan takedown |

| Aksi | Tombol |
|---|---|
| Maju otomatis atau manual | D / W |
| Mundur | A / S |
| Blok atas | F / Shift |
| Blok bawah | G / Ctrl |
| Jab | J / klik kiri |
| Cross | U / klik kanan |
| Tendangan atas | I / Spasi |
| Tendangan badan | K / E |
| Tendangan bawah | O |
| Lutut (Muay Thai) | N |
| Takedown (MMA) | L |
| Posisi atas / lolos | J berulang / L tiga kali |
| Jeda dan menu | P |

## Verifikasi dan pengembangan

Jalankan Pengembangan\Update.ps1. Build ini menggabungkan skrip Rojo ke XML Studio yang ada dan mengecek semua sumber sebelum mengganti file utama. Jika isi place berubah di luar build, periksa dan gabungkan perubahan Studio dulu. Aset level statis di Workspace dipertahankan oleh penggabungan ini. Perubahan peta di Arena.model.json perlu diselaraskan terpisah.

Tes lokal memakai Luau CLI dan objek tiruan. Mode sentuh menguji kegagalan alokasi mesh dengan sengaja. Tes server menggerakkan dua pemain simulasi. Uji Play, Server & Clients dua pemain, perangkat sentuh, suara dari konfigurasi proyek lokal dan performa belum diverifikasi langsung. Pose jatuh KO dibuat secara prosedural. Gambar pratinjau lokal memakai proyeksi data model dan GUI dengan cahaya dan huruf perkiraan.
