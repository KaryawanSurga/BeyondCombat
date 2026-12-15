# Beyond Combat

Buka **BeyondCombat.rbxlx** di folder utama, tekan **F5 / Play**. Karakter, ring, lampu, dan UI muncul saat Play. Gunakan layar lanskap. File yang sama memuat semua mode.

## Menu

- **Tanding sekarang** memilih lawan komputer secara acak. Tekan Enter untuk melewati pengantar atau tayangan ulang.
- **Pilih petarung** menampilkan enam petarung fiktif yang bisa dicari berdasarkan nama, kota, atau gaya. Pilih baris lalu Konfirmasi.
- **Petarung saya** mengubah sarung, celana, rambut, warna kulit, potongan rambut, janggut, alis, mata, rahang, dan postur. Seret untuk memutar. Tab Atribut meningkatkan kemampuan untuk laga solo.
- **Ganti arena** menampilkan lima latar yang memakai ring bersama. Indonesia Arena merupakan interpretasi visual.
- **Karier** membuka tawaran duel. Menang di liga tertinggi yang terbuka memberi dua poin, liga di bawahnya satu poin. Setiap tiga poin membuka liga berikutnya hingga liga Juara.
- **Online** mempertemukan dua pemain dalam satu server. Gunakan Cari di Server, atau masukkan empat angka yang sama dan pilih Duel dengan Kode. Jika sendirian, batalkan antrean dan pilih Tanding Sekarang. Atribut setara. Saat menu jeda dibuka pertandingan online tetap berjalan.
- **Jurus** memperagakan serangan ke samsak dan menyediakan upgrade solo. **Demo Gerak** memuat empat adegan. Pilih dengan 1–4, C untuk kontak, S untuk kecepatan, spasi untuk jeda, panah untuk bergeser, A untuk kembali. Angka di demo adalah contoh.
- **Peringkat** menampilkan simulasi liga lokal. **Misi** dan **Toko** memakai koin virtual. Progres dan perlengkapan hanya selama sesi. Tidak ada pembelian Robux.

## Kontrol duel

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
| Takedown | L |
| Posisi atas / lolos | J berulang / L tiga kali |
| Jeda dan menu | P |

## Verifikasi dan pengembangan

Jalankan Pengembangan\Update.ps1. Build ini menggabungkan skrip Rojo ke XML Studio yang ada dan mengecek semua sumber sebelum mengganti file utama. Jika isi place berubah di luar build, periksa dan gabungkan perubahan Studio dulu. Aset level statis di Workspace dipertahankan oleh penggabungan ini. Perubahan peta di Arena.model.json perlu diselaraskan terpisah.

Tes lokal memakai Luau CLI dan objek tiruan. Mode sentuh menguji kegagalan alokasi mesh dengan sengaja. Tes server menggerakkan dua pemain simulasi. Uji Play, Server & Clients dua pemain, perangkat sentuh, suara dari konfigurasi proyek lokal dan performa belum diverifikasi langsung. Pose jatuh KO dibuat secara prosedural. Gambar pratinjau lokal memakai proyeksi data model dan GUI dengan cahaya dan huruf perkiraan.
