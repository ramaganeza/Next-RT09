# Sistem Informasi RT 09 / RW 01

Aplikasi web statis (HTML, CSS, JavaScript) tanpa proses build. Data disimpan di Supabase (Postgres).

## Struktur
- `index.html`: HALAMAN DEPAN UMUM (tanpa login): info, kalender 12 bulan, struktur pengurus, UMKM, produk baju, fasilitas, laporan, rekening & QRIS.
- SATU TAUTAN SAJA: bagikan alamat `index.html` (alamat utama situs). Di halaman itu ada tombol **Area Warga** (login No. KK + NIK) dan **Area Pengurus** (login email). Setelah pengurus masuk, halaman otomatis berubah menjadi aplikasi pengurus.
- `pengurus.html` dan `warga.html` hanya mengarahkan ke `index.html` (supaya tautan lama tetap jalan).
- `src/app.js`: seluruh logika aplikasi (warga, surat, keuangan, pengingat, sosial & qurban, pengaturan).
- `src/shim.js`: lapisan data. Aplikasi memanggil `claude.use("db")`; berkas ini menjawabnya dengan Supabase. Untuk memakai backend lain (Firebase, API sendiri), ganti hanya berkas ini.
- `src/config.js`: alamat dan kunci publik Supabase.
- `supabase/schema.sql`: tabel dan aturan keamanan (RLS).
- `.github/workflows/pages.yml`: penayangan otomatis ke GitHub Pages.

## Langkah pemasangan
1. Buat repositori **privat** di GitHub dan unggah isi folder ini.
2. Buat proyek di supabase.com, jalankan `supabase/schema.sql`, lalu isi `src/config.js`.
3. Di Supabase Authentication, tambahkan pengurus dan beri `app_metadata` `{"rt_role":"owner"}` (Ketua RT) atau `{"rt_role":"admin"}`.
4. Aktifkan GitHub Pages (Settings > Pages > Source: GitHub Actions).
5. Pindahkan data dari versi Claude (minta Claude mengekspor koleksi ke JSON), lalu impor ke tabel `docs` (kolom `coll`, `id`, `data`).

Panduan uji coba: lihat `UJI_COBA.md`.

## Tahap 6: portal warga (`warga.html`)
Warga masuk dengan No. KK + NIK anggota keluarga, lalu melihat data keluarganya, tagihan iuran sendiri, dan mengajukan surat (masuk ke tab Surat pengurus sebagai "Menunggu"). Jalankan `supabase/tahap6_warga.sql` setelah `schema.sql`.
- Tabel `docs` tetap tertutup; warga hanya lewat fungsi `warga_masuk` dan `warga_ajukan_surat`, yang hanya mengembalikan data keluarganya sendiri.
- Salah memasukkan KK/NIK 5 kali mengunci keluarga itu 15 menit.
- Keluarga yang No. KK-nya belum tercatat (id `nokk-...`) belum bisa masuk; lengkapi dulu datanya.
- Keterbatasan: No. KK dan NIK adalah data yang relatif mudah diketahui orang dekat. Untuk keamanan lebih kuat tambahkan verifikasi OTP WhatsApp/SMS atau PIN yang dibagikan pengurus.

## Catatan keamanan
- Jangan menaruh data warga (NIK, KK, piutang) di repositori. Data hanya di Supabase.
- Halaman GitHub Pages bersifat publik walau repositori privat; keamanan data ada di RLS, bukan di halaman.
- `shim.js` belum diuji dengan proyek Supabase sungguhan; uji di proyek percobaan dulu.
- Login warga dengan KK (Tahap 6) perlu fungsi server (RPC) dengan pembatasan percobaan; lihat komentar di akhir `schema.sql`.

## Tahap 7: halaman depan umum dan akses pengurus
1. Jalankan `supabase/tahap7_publik.sql` di SQL Editor (aman diulang). Ini membuka baca-publik untuk umkm, produk, kalender, aset, dan membuat fungsi `kirim_masukan` untuk formulir (laporan, pesanan baju, usulan UMKM, pengajuan sewa). Kiriman masuk ke Kotak masuk pengurus; publik tidak bisa membacanya. Batas 60 kiriman per jam se-RT (anti spam).
2. Pengurus: buat pengguna di Supabase (Authentication > Users > Add user, isi email + kata sandi, centang Auto Confirm), lalu Edit user > app_metadata `{"rt_role":"owner"}` atau `{"rt_role":"admin"}`. Masuk lewat tombol Area Pengurus di halaman utama.
3. Untuk tautan masuk via email: Authentication > URL Configuration > Site URL dan Redirect URLs diisi alamat situs Pages Anda.
4. Rekening, QRIS, struktur, UMKM, produk, kalender, inventaris dan fasilitas diatur di aplikasi pengurus (menu Konten publik, Aset & inventaris, Konten publik > Pembayaran).
5. Foto disimpan di database (dikecilkan otomatis, di bawah 190 KB per gambar).

## Tahap 8 (CCTV Hikvision, Google Sheets, status iuran)
1. Supabase > SQL Editor: jalankan `supabase/tahap8_cctv.sql`.
2. Salin file baru ke repo (JANGAN menimpa `src/config.js` milik Anda), lalu Commit + Push di GitHub Desktop.
3. Area Pengurus > Data warga > **Google Sheets**: unduh template, isi di Google Sheets, unduh .xlsx, impor.
4. Aset & inventaris > **CCTV**; Keuangan > **Status iuran**. Baca `PANDUAN_CCTV.md`.

## Tahap 9 (album & CCTV khusus warga, halaman depan bersih)
1. Supabase > SQL Editor: jalankan `supabase/tahap9_album_cctv_warga.sql` (atau seluruh `SETUP_LENGKAP.sql`).
2. Album foto kini hanya tampil di **Area Warga setelah login**. Isi tautannya lagi di aplikasi pengurus (Pengaturan > Album foto); tautan disimpan tertutup, tidak lagi di data publik.
3. CCTV: di form kamera pilih akses **Warga (setelah login Area Warga)**.

## Tahap 10 – Area Warga ikonik, notifikasi, Tanah Wakaf
- Jalankan `supabase/tahap10_waqaf_warga.sql` di SQL Editor (atau gunakan `SETUP_LENGKAP.sql` terbaru untuk proyek baru). Ini menambahkan status Tanah Wakaf ke data keluarga yang dilihat warga setelah login.
- Area Warga: header bergaya aplikasi bank, lonceng notifikasi (tagihan, surat, pertemuan, pengumuman, wakaf), menu ikon.
- Jangan timpa `src/config.js` milik Anda saat menyalin paket baru.

## Tahap 11 – Login fleksibel, Area Warga bertab, struktur pop-up
- Jalankan `supabase/tahap11_login_fleksibel.sql` (atau `SETUP_LENGKAP.sql` terbaru untuk proyek baru): warga bisa masuk dengan No. KK ATAU NIK (kepala/anggota). Cara lama tetap berfungsi.
- Area Warga: menu ikon bertab (Beranda, Data keluarga, Iuran & tagihan, Surat RT, Info RT).
- Struktur pengurus tampil sebagai pop-up; data disinkronkan dengan Pengaturan (Ketua RT, Sekretaris, Bendahara). Ketua RW tampil di atas Ketua RT.

## Tahap 12 – Status iuran Jan–Des di Area Warga
- Jalankan `supabase/tahap12_iuran_bulan.sql` (atau `SETUP_LENGKAP.sql` terbaru). Warga melihat kolom Jan–Des (Lunas / Belum) berdasarkan "Lunas s.d" di menu Keuangan > Status iuran.
- Tombol Keluar diperbaiki; animasi grafik tetap bisa diputar dengan tombol ↻ walau HP memakai mode hemat gerak.

## Tahap 17 – Berkas Excel/PDF/Word, Pengeluaran, Qurban ringkas
- Tidak perlu SQL baru. Cukup salin file baru (jangan timpa `src/config.js`), Commit, Push.
- Keuangan: tab **Pengeluaran** (daftar) + tombol **Berkas** (unduh Excel/PDF/Word, unggah Excel/CSV bila ada perubahan).
- Asal informasi ditambah: Pemkot Tangerang, DKM / Masjid, Lainnya (bisa diketik sendiri).
- Daftar penerima qurban dibuat ringkas; beranda umum hanya 3 pengumuman + tombol "Lihat semua".
- Data warga diurutkan menurut alamat pada KK.

## Tahap 18 – Aturan & SOP RT, beranda 3/4 pengumuman
- Tidak perlu SQL baru. Salin file baru (jangan timpa `src/config.js`), Commit, Push.
- Profil RT > tab **Aturan & SOP** (draf awal, bisa diubah di Pengaturan > Profil RT).
- Beranda: 3 pengumuman di HP, 4 di layar lebar; tombol "Lihat semua".
- Data contoh + keluarga Siti Hodijah: jalankan `supabase/tahap18_data_contoh.sql` di SQL Editor Supabase (sekali saja).

## Tahap 19 – Beranda UMKM/Fasilitas/Pengumuman, kas ibu-ibu, bahasa baku
- Tidak perlu SQL baru untuk kode. Salin berkas (jangan timpa `src/config.js`), Commit, Push. Label versi di sidebar: **v19**.
- Beranda: UMKM 2 (HP) / 6 (web), Fasilitas 2 / 6, Pengumuman 2 / 4; visi RT 09 di bagian paling bawah.
- Istilah pada tampilan disesuaikan ke bahasa formal dan baku.
- Pembaruan data (KK, kas ibu-ibu) memakai berkas SQL terpisah `tahap18_update_data_RAHASIA.sql` yang TIDAK boleh dimasukkan ke GitHub.

## Tahap 20 (v20) – Perbaikan tautan
- Tautan (album, Google Maps, CCTV, UMKM) kini dinormalkan otomatis menjadi `https://`; skema berbahaya (`javascript:`) ditolak.
- Nomor WhatsApp: mendukung `08…`, `+62…`, `8…`, serta beberapa nomor (diambil yang pertama); nomor tidak valid tidak menampilkan tombol.
- Tautan masuk (email) kini kembali ke alamat situs yang sama.

## Tahap 21 (v21)
- Beranda: kelurahan/kecamatan/kota kini di bawah "RT 09 / RW 01", ukuran kecil, maksimal 2 baris (HP dan web).
- Keuangan: tombol "Status iuran" membuka pengaturan status per bulan (Lunas / Belum / Perlu dicek).
- Jendela (modal) tampil di tengah layar; ikon panah carousel dipusatkan.
- Tombol "Lihat struktur pengurus" pada beranda pengurus dihapus.
- Foto contoh produk dan logo contoh UMKM: jalankan `supabase/tahap21_foto_contoh.sql` di Supabase (aman).
- Data keluarga tanpa hitungan ganda: gunakan `tahap21_data_keluarga_RAHASIA.sql` (terpisah; JANGAN ke GitHub).

## Tahap 22 (v22)
- Perbaikan: tombol status iuran membuka formulir "Tambah barang" karena atribut `data-iedit` bentrok dengan inventaris. Kini memakai `data-uied` dan tombol berlabel "Atur status".

Catatan Tahap 21: `supabase/tahap21_foto_contoh.sql` juga menambah 3 contoh pengumuman berposter (id `pg-contoh-*`). Foto produk dan logo UMKM baru tampil di situs publik setelah file SQL ini dijalankan di Supabase.

## Tahap 23 (v23) – Iuran Bapak-Bapak dan Ibu-Ibu
- Area Pengurus: tombol "Atur status" memuat dua bagian (Kas Bapak-Bapak dan Kas Ibu-Ibu), disimpan di dokumen iuran (`bulan` dan `ibu.bulan`).
- Area Warga: Iuran & tagihan menampilkan dua kotak bulanan terpisah.
- WAJIB: jalankan `supabase/tahap22_iuran_ibu.sql` di Supabase agar Area Warga dapat membaca status bulanan (Bapak-Bapak dan Ibu-Ibu).

## Tahap 24 (v24)
- Status bulanan menjadi acuan tunggakan: saat status iuran disimpan, daftar piutang (Bapak-Bapak dan Ibu-Ibu), total, keterangan otomatis ("Iuran bulan Mei s.d Juli + September 2026 (4 x Rp 30.000)"), tampilan Area Warga, dan grafik ikut menyesuaikan. Keterangan lama disimpan di `ketLama`. Iuran Ibu-Ibu per bulan: pengaturan `iuranIbu` (bawaan Rp100.000).
- Carousel di beranda publik: nomor, titik, tombol, dan geser otomatis kini aktif.
- Area Warga di HP: menu berada di bilah bawah.
- Data keuangan (Area Pengurus): status bulan Bapak-Bapak dan Ibu-Ibu disusun rapi per baris.

## Tahap 25 (v25)
- Area Warga: sesi login disimpan di peramban (localStorage, 24 jam). Setelah refresh, warga tetap masuk; tombol keluar menghapus sesi.
- Berkas JavaScript dan CSS di `index.html` kini memakai `?v=25` agar peramban tidak memakai berkas lama (cache). Naikkan angkanya setiap rilis.

## Tahap 26 (v26)
- Perbaikan: tombol **Batal** pada form Status iuran kini menutup form.
- Baru: Keuangan > Status iuran punya tombol **+ Tambah KK ke daftar iuran** dan **Keluarkan** per KK. KK yang dikeluarkan tidak dihitung di status, tunggakan, dan piutang (data tidak dihapus, bisa diikutkan lagi).
- Data warga kini memuat pendidikan, pekerjaan, dan status kawin (dari foto KK), serta KK baru Irwan Erlangga. Untuk situs GitHub Pages, jalankan `tahap26_data_keluarga_RAHASIA.sql` di Supabase (jangan diunggah ke GitHub).

## Tahap 27 (v27)
- Hero Pengaturan punya tombol **Kembali ke Beranda**.
- Pengaturan > Pembayaran: **Iuran bulanan** dibagi dua kartu (Bapak-Bapak dan Ibu-Ibu), masing-masing berisi komponen dan total. Nominal menjadi acuan hitungan tunggakan; saat diubah, jumlah dan keterangan piutang bulan berjalan dihitung ulang dari status bulanan tiap KK. Tidak perlu SQL baru.

## Tahap 28 (v28)
- Tombol kembali di hero Pengaturan kini hanya ikon, hanya tampil di HP.
- Struktur pengurus: tiap jabatan bisa diberi foto kecil (otomatis dikecilkan); tanpa foto tampil inisial. Bagan ditata ulang (kotak lebih ringkas, 2 kolom di HP, garis penghubung antar tingkat). Tidak perlu SQL baru.

## Tahap 29 (v29): Branding, Tampilan, dan Mode Demo
- **Pengaturan > Tampilan > Branding**: logo, nama aplikasi, judul & baris hero, tagline. Dipakai di sudut atas, hero, judul tab, kop surat, PDF, dan Area Warga.
- **Pengaturan > Tampilan > Tampilan & tata letak**: sudut kotak (Tajam/Sedang/Bulat), kerapatan, gaya hero (Gradasi/Polos/Ringkas), ukuran kotak menu, dan menu admin yang ditampilkan.
- **Mode Demo** (`src/demo.js`): buka `https://<situs>/?demo=1` untuk melihat aplikasi lengkap dengan data FIKTIF (RT 05 / RW 03, 14 KK contoh). Semua fitur pengurus bisa dicoba dan dikustomisasi (logo, nama, warna, tata letak); perubahan hanya tersimpan di tab browser pengunjung dan hilang saat ditutup atau tombol "Setel ulang" ditekan.
  - **Aman**: saat mode demo aktif, koneksi Supabase dimatikan sebelum dimuat, jadi data warga asli tidak pernah dibaca atau ditulis.
  - **Link khusus (opsional)**: tambahkan `DEMO_KODE:"rahasia123"` ke `src/config.js` milikmu (jangan menimpa kunci Supabase), lalu bagikan `?demo=rahasia123`. Tanpa baris itu, `?demo=1` berlaku untuk siapa pun.
  - Area Warga (login No. KK) tidak tersedia di mode demo.
- Tidak perlu SQL baru.

## Tahap 30 (v30)
- **Nominal iuran per KK**: di form Status iuran ada "Nominal khusus Bapak-Bapak / Ibu-Ibu" (kosong = standar). Tunggakan dan piutang memakai nominal khusus itu.
- **Excel iuran**: ekspor/impor sheet Iuran kini punya kolom `Lunas s.d Ibu (YYYY-MM)`, `Nominal khusus Bapak`, `Nominal khusus Ibu`, `Ikut iuran`. Perbaikan: impor tidak lagi menghapus status bulanan yang sudah ada.
- **Foto Ketua RW** bisa diatur di Pengaturan > Identitas & pengurus. Foto pengurus dan Ketua RW tampil di Area Warga > Info RT.
- **Mode demo** kini punya tombol "Lihat sebagai warga" untuk mencoba Area Warga (login dengan No. KK contoh yang tertera di pita merah) dan "Kembali ke pengurus".

## Tahap 31 (v31): Aplikasi bisa dipasang (PWA)
Situs kini bisa dipasang di layar utama Android dan iPhone (manifest, service worker, ikon, pita "Pasang aplikasi"). Lihat `PANDUAN_PASANG_APLIKASI.md` untuk cara pasang, serta jalur Google Play dan App Store.


## Tahap 32
- Spanduk lama pada Status iuran dihapus; diganti keterangan hanya bila ada baris 'Perlu konfirmasi'.
- Cache PWA naik ke v32.


## Tahap 33
- Menu ikon beranda pengurus dinamis (maks 2 baris; bila lebih ada ikon "Lainnya").
- Jarak kosong di bawah menu dihilangkan.
- Beranda warga: Surat diajukan di bawah Iuran; kotak bulan 6 kolom di HP/tablet.


## Tahap 34
- Menu ikon berwarna (beranda pengurus dan warga), tampilan login baru.
- Beranda pengurus: Perlu tindakan, kartu kas, statistik warga (L/P, umur).
- Inventaris berupa daftar avatar + tombol tambah; linimasa kegiatan dengan galeri, filter tahun, dan pencarian.


## Tahap 35-36
- Tema putih (06.00-17.30) dan hitam (petang-malam) otomatis; tombol matahari/bulan untuk Otomatis/Terang/Gelap.
- Palet baru senada (tosca), preset warna: Tosca (bawaan), Perunggu, Biru tegas, dll.
- Login pengurus (jendela dari halaman depan) dan login warga bergaya baru.
- Info dobel dihapus: kartu statistik beranda digabung ke Statistik warga; pintasan dobel di warga dan menu ikon di komputer disembunyikan.


## Tahap 37
- Tombol tema di pojok kanan atas hero halaman depan.
- Data warga di HP berupa daftar avatar ringkas; grafik saldo, pengingat, dan kartu kegiatan dirapikan.

## Tahap 38
- Filter kegiatan ringkas (pencarian + pilihan tahun + jenis yang bisa digeser).
- Foto asli barang inventaris dan foto fasum/fasos (ketuk gambar untuk mengganti).
- Halaman Keuangan HP lebih simpel (pilihan bagian + tombol Aksi; Berkas pindah ke Aksi).
- Menu halaman depan satu baris, sisanya masuk "Lainnya".
- Tombol WhatsApp Bendahara di bawah rekening/QRIS (nomor dapat diubah di Pengaturan > Pembayaran).
- Foto profil warga dari Area Warga, tampil di data warga pengurus. **Jalankan `supabase/tahap38_foto_profil.sql` sekali di Supabase SQL Editor.**

## Tahap 39
- Pengaturan > Pembayaran: kartu "WhatsApp Bendahara" (nomor dan nama dapat diubah kapan saja).
- Foto profil warga: tanpa foto tampil siluet sesuai jenis kelamin + inisial; pesan galat lebih jelas (jalankan `supabase/tahap38_foto_profil.sql` bila belum).
- Data warga di layar lebar tidak lagi dobel; Pertemuan dan Sosial & qurban dirapikan sesuai tema.
- Baru: absensi pertemuan per KK dan rekap kehadiran.
- Perbaikan: tombol Pengaturan > Tampilan (galat warna bawaan), visi-misi di Area Warga.

## Tahap 40
- Menu bawah HP berbentuk gelembung mengambang (gaya iOS) dengan ikon berwarna.
- Pilihan tema warna baru: Digital, Pastel, Luxury. Warna terang dan gelap disesuaikan otomatis sehingga teks selalu terbaca.

## Tahap 41
- Mode demo dilengkapi: NIK/KK, foto profil, UMKM, produk, inventaris, fasum, qurban, pengumuman, absensi, kas dan iuran terisi (data fiktif, ilustrasi sebagai foto sampel).
- Foto sampel ada di `src/demo_img.js`; boleh diganti dengan foto asli lewat menu Ubah foto.
- Nama aplikasi untuk warga: SIRUTA (tautan pasang https://bit.ly/SIRUTA09, demo https://bit.ly/SIRUTA-Demo).

## Tahap 42
- Kartu "Pertemuan warga berikutnya" (beranda pengurus, halaman depan, Area Warga) mengikuti tema.
- Saldo akhir per periode: terbaru di atas, hanya tahun terakhir; tahun sebelumnya lewat tombol (pop-up).
- Kotak masuk: filter jenis satu baris + pilihan status; tiap kartu satu tombol utama, WhatsApp, dan menu "⋯".
- Surat > tab "Riwayat surat keluar": pencarian, tahun, jenis, unduh CSV. Data buku surat keluar diimpor dengan `tahap42_riwayat_surat_RAHASIA.sql` (jangan ke GitHub).
- Jenis surat baru: Keterangan Banjir (isi tanggal, ketinggian air, kondisi), Belum Memiliki Rumah, Belum Pernah Menikah, Pengantar Paspor, KIA, Sekolah/Kuliah, Ijazah.
- Album foto kegiatan: kartu bertema + tombol "Lihat galeri" (pratinjau folder Google Drive; folder harus dibagikan "Siapa saja yang memiliki link").

## Tahap 43A
- Pertemuan: daftar KK yang tidak ikut giliran kini berupa pop-up (tombol "Tidak ikut giliran (n)") dengan pencarian dan tombol Ikutkan.
- Surat & keterangan di HP: judul, nomor berikutnya, dan tombol "+ Surat baru" ditata ulang; daftar surat berupa kartu; kartu statistik riwayat tidak terpotong.
- Perbaikan alamat "Hidup BaruIA" menjadi "Hidup Baru IA" pada riwayat surat (jalankan ulang `tahap42_riwayat_surat_RAHASIA.sql` yang baru; aman diulang).
- Tautan resmi: warga https://bit.ly/SIRUTA09, demo https://bit.ly/SIRUTA-Demo.

## Tahap 44 (v44) – siap dipakai RT/RW lain
- Menu Pengaturan > Umum: kartu **Setelan awal** (checklist 8 langkah), kartu **Pejabat & tanda tangan surat**: nama Ketua RT, Ketua RW, tempat surat (mis. "Bekasi"), tombol unggah **TTD Ketua RT** dan **TTD Ketua RW**, serta pilihan mencantumkan/tidak kolom "Mengetahui Ketua RW".
- Teks "RT 09", "Tangerang", "Pinang" yang sebelumnya tertanam kini mengikuti pengaturan (surat, pesan WhatsApp, nama berkas, daftar asal pengumuman, visi/misi/SOP bawaan).
- `version.json` + pengecekan di `pwa.js`: bila ada versi lebih baru di server, aplikasi membersihkan cache dan memuat ulang otomatis. Versi tampil di bawah halaman Pengaturan > Umum.
- Pembaruan: unggah/commit berkas baru lewat GitHub Desktop, lalu **Push**. Jangan memakai "Re-run" di Actions (menyebabkan error artifact ganda); cukup commit baru.

## Tahap 45 (v45) – perbaikan pertemuan dan tombol hapus
- Perbaikan: panel "Pertemuan berikutnya" kini mengikuti pertemuan yang sudah dijadwalkan (bukan tuan rumah setelahnya). Pertemuan berstatus Batal atau Selesai tidak lagi tampil sebagai "berikutnya" di portal warga.
- Pertemuan: tombol **Hapus** pada tiap pertemuan, **Hapus yang batal (n)**, daftar dibatasi 6 terbaru dengan tombol Tampilkan semua, dan jadwal ganda pada tanggal yang sama ditolak. Tanggal bawaan form mengikuti pertemuan terakhir yang sudah dijadwalkan.
- Data warga: KK berstatus nonaktif (pindah / kontrak selesai) dapat **dihapus permanen**.

## Tahap 46 (v46) – pembatasan Mode Demo
Mode demo (`?demo=1`) kini dibatasi agar akses penuh memakai paket layanan:
- Data baru maksimal **3 per jenis** (KK, surat, pertemuan, pengumuman, dll.); data contoh tetap bisa diubah.
- **Diblokir** (muncul jendela "Fitur Premium"): unduh PDF/Excel/Word/CSV, impor Excel, unduh poster gambar, ubah identitas RT/RW, pejabat, logo dan nama aplikasi, penomoran surat, unggah tanda tangan.
- Tema warna, jadwal, nominal iuran, dan pesan pengingat tetap bisa dicoba. Pratinjau surat diberi tanda air "CONTOH · DEMO".
- Pembatasan hanya aktif di mode demo; situs RT yang sebenarnya tidak terpengaruh.
- Ubah kontak pada jendela Premium lewat `RT_PREMIUM` di `src/demo.js` (kontak dan ajakan), dan batas data lewat `LIM_MAX`.

## Tahap 47 – Jaga Supabase tetap aktif
File `.github/workflows/keepalive.yml` mengirim 1 permintaan baca kecil ke Supabase tiap ~3 hari (membaca URL & anon key dari `src/config.js`), agar proyek gratis tidak dijeda karena sepi aktivitas.
- Setelah push, buka tab **Actions** di GitHub → "Jaga Supabase tetap aktif" → **Run workflow** untuk uji; hasilnya harus hijau (Status: 200).
- Jika merah, kemungkinan proyek sudah dijeda: buka dashboard Supabase dan klik Restore.
- GitHub bisa menonaktifkan jadwal otomatis bila repo tidak ada aktivitas ±60 hari; cek tab Actions sesekali dan klik Enable bila perlu.
- Jaminan penuh: Supabase paket Pro (tidak pernah dijeda).

## Tahap 48
- Tombol **Album foto** kini selalu ada di menu pengurus. Bila tautan belum diisi, tombol membuka form pengisian tautan (sebelumnya tombol hilang sampai tautan diisi).
- Halaman daftar paket: `paket.html` (alamat: `<alamat-aplikasi>/paket.html`), link pendek https://bit.ly/Paket-SIRUTA.
- Kontak promosi: TikTok @rt_milenials.

## Tahap 49 — Sinkron status iuran dan tagihan warga
- Portal warga: tagihan kini mengikuti status iuran per bulan. Bila status sudah tercatat dan tidak ada bulan Belum, tagihan lama dari snapshot piutang tidak lagi ditampilkan.
- Pengurus: tombol "Sinkronkan tagihan" (Keuangan > Status iuran) menyesuaikan daftar piutang terbaru semua KK dengan status iuran. Otomatis juga dijalankan setelah impor Excel status iuran.
- Tidak ada SQL baru.

## Tahap 50 — Galeri album lebih rapi
- Galeri berupa kotak-kotak foto (tanpa nama file), foto bisa dibuka besar dan digeser.
- Kartu album menampilkan 4 foto pratinjau sebelum diklik.
- Syarat: kunci API Google Drive (gratis) di Pengaturan > Album foto > "Kunci API Google Drive". Tanpa kunci, tampilan lama (bawaan Drive) tetap dipakai.
- Cara membuat kunci: console.cloud.google.com > buat project > Library > aktifkan "Google Drive API" > Credentials > Create credentials > API key > batasi: "Websites" (alamat GitHub Pages RT) dan "Restrict key" hanya Google Drive API. Folder foto harus "Siapa saja yang memiliki link".
- Tidak ada SQL baru.

## Tahap 51 — Album di beranda warga + jadwal pengambilan sampah
- Kartu Album foto kini juga tampil di Beranda Area Warga (sebelumnya hanya di Info RT).
- Jadwal pengambilan sampah (hari, jam, keterangan) tampil di halaman utama, Beranda warga, dan Info RT. Diatur di Pengaturan > Umum > Jadwal pengambilan sampah. Tanpa centang hari = tidak tampil. Penanda "Hari ini/Besok/nama hari" dihitung otomatis.
- Tidak ada SQL baru.

## Tahap 52 — WA pengurus, input manual surat, perapian beranda warga
- Info RT (Area Warga): ikon WhatsApp kecil di samping tiap pengurus dan Ketua RW. Nomor diisi pengurus: Konten > Struktur > Ubah jabatan > "Nomor WhatsApp"; untuk Ketua RW di Pengaturan > Profil RT > Identitas (kolom "WhatsApp Ketua RW"). Tanpa nomor = ikon tidak tampil.
- Halaman Surat (pengurus): tombol "+ Input manual" (di atas dan di tab Riwayat) untuk mencatat surat keluar secara manual ke riwayat (disimpan di arsip/manual, tanpa SQL baru).
- Pilihan jenis surat di "Ajukan surat" warga kini sama dengan "Surat baru" pengurus (21 jenis).
- Beranda warga: poster pengumuman jadi gambar kecil (klik untuk memperbesar), maksimal 3 pengumuman, plus tombol Lihat semua pengumuman / usaha / fasilitas / produk yang membawa ke bagian terkait di halaman utama.

## Tahap 53 — Tombol beranda warga lebih jelas + pengaturan Ketua RW
- Beranda warga: empat tombol "Lihat semua..." diganti. Link kecil "Lihat semua ›" di kartu Pengumuman, dan kartu "Jelajahi RT" berisi tiga ikon: Usaha warga, Produk RT, Sewa fasilitas.
- Konten > Struktur: baris Ketua RW (nama, WhatsApp, foto) kini ada di tabel dengan tombol Ubah. Nomor WA pengurus tampil di bawah nama.

## Tahap 54 — Perbaikan ikon WhatsApp di Info RT
- Ikon WA sebelumnya hanya tampil bulat hijau polos. Diganti dengan ikon logo WhatsApp yang pasti tampil.

## Tahap 55 — Wi-Fi warga, footer hak cipta, galeri rapi
- **WAJIB jalankan `supabase/tahap55_wifi_warga.sql`** di Supabase > SQL Editor (fungsi wifi_warga). Tanpa ini kartu Wi-Fi tidak tampil di Area Warga.
- Pengaturan > Tampilan > Wi-Fi warga: isi nama jaringan + password. Tersimpan di rahasia/wifi (tidak lewat pengaturan publik), hanya terbaca warga yang login. Berlaku 7 hari sejak disimpan; lewat itu warga melihat "belum diperbarui". Ganti password di router tiap minggu lalu salin ke sini.
- Kartu Wi-Fi tampil di Beranda dan Info RT Area Warga, dengan tombol Salin.
- Footer di halaman utama dan Area Warga: nama RT dari Pengaturan, tahun otomatis, catatan privasi, "SIRUTA oleh @rt_milenials".
- Galeri "Momen kebersamaan": kotak seragam, tidak ada ruang kosong.

## Tahap 56 — Peserta tanah wakaf, form catat iuran fisik, status desil
- Sosial & qurban > Infaq & wakaf: bila kosong, tombol "Muat daftar peserta tanah wakaf" memuat 7 peserta dari berkas Januari 2024 (5 ikut, 2 sudah dipakai) dan menautkannya ke KK berdasarkan alamat. Tanpa SQL.
- Keuangan > Status iuran > "Form catat fisik": PDF landscape A4 berisi KK aktif terbaru x 12 bulan (Jan-Des) untuk ditulis tangan; pilih tahun (bawaan 2027) dan Bapak-Bapak / Ibu-Ibu / keduanya.
- Data warga: kolom Desil (D1-D10), filter Desil 1-4 / 5-10 / belum terdata, ringkasan jumlah, dan isian Desil di Tambah/Ubah KK. Hanya terlihat oleh pengurus. Ikut tampil di berkas daftar warga.

## Tahap 57
- Kartu "Pertemuan warga berikutnya" di Beranda Area Warga dipindah ke bawah status iuran.
- Perbaikan ukuran teks saat HP diputar (text-size-adjust + reset viewport); footer hanya hak cipta.
- Jadwal ronda: Pengaturan > Umum (isi per hari atau "Bagi otomatis dari KK aktif"); tampil di Beranda & Info RT warga dengan penanda giliran keluarga.
- Tab baru "LPJ & evaluasi" (pengurus): rekap kas, kegiatan, pertemuan, surat, isian evaluasi, unduh PDF. Evaluasi disimpan di arsip/eval-TAHUN.

## Tahap 58
- Jadwal ronda berbentuk kartu: hari ini disorot, nama petugas berupa chip. Beranda warga & halaman depan hanya menampilkan petugas hari ini (+ giliran keluarga sendiri); jadwal lengkap di pop-up.
- "Bagi otomatis" hanya laki-laki usia 17-59 dari KK aktif, dibagi merata ke 7 hari.
- Inventaris: centang "Dapat disewakan" + tarif/satuan/aturan; barang otomatis tampil di Fasilitas & sewa (disimpan sebagai fasilitas "inv-ID", ikut terhapus bila barang dihapus).

## Tahap 59
- Giliran tuan rumah: KK yang serumah (alamat sama) kini bisa ditambahkan sebagai giliran sendiri.
- Bagi otomatis ronda memakai kepala keluarga laki-laki dari KK aktif (peserta pertemuan bulanan).
- LPJ & evaluasi: tombol Unduh PDF / Isi evaluasi sebelumnya tersembunyi di HP; kini tampil.

## Halaman paket
Halaman penjualan baru (hero, masalah, fitur, sebelum-sesudah, 4 paket, WhatsApp 085715353415). Gambar di paket-img/.

## Tahap 60
- Riwayat surat keluar: tombol **Ubah** untuk surat arsip manual.
- Keuangan: tampilan tablet dirapikan (kartu 2 kolom, label donut dipotong).
- "Piutang warga RT" diganti **Piutang kas bapak-bapak**; nama ditampilkan sesuai kepala KK.
- Tombol **Cetak poster undangan** di Agenda Pertemuan (ikut urutan giliran, bisa per bulan, agenda tersimpan ke dokumen pertemuan).

## Tahap 61
- Tab "Piutang" menjadi **Tunggakan**: dihitung otomatis dari Status iuran (tanpa input manual). Kartu ringkasan dan grafik "Tunggakan terbesar" ikut otomatis. Data piutang lama tetap tersimpan untuk pengingat.
- Nomor surat berikutnya = nomor tertinggi di riwayat + 1 (juga setelah input manual).
- Tombol Ubah di riwayat surat dirapikan; daftar surat, pengumuman, dan sosial 2 kolom di desktop.
- Nama di Infaq & wakaf mengikuti nama pada KK bila cocok.
- Nama petugas ronda tidak terlihat di mode gelap (warna chip) diperbaiki.
- TODO: setelah semua data keuangan terinput, sembunyikan tab Tunggakan/Piutang bila tidak diperlukan.

## Tahap 62
- Pengingat pembayaran memakai data Tunggakan otomatis; label "Kas bapak-bapak".
- Perbaikan tombol Ubah pada pengumuman (fungsi ganda evForm terpisah menjadi evalForm).
- Halaman Pengaturan: tata letak kolom rapat tanpa ruang kosong.

## Tahap 63
- Pengingat pembayaran digabung per KK: satu pesan memuat tunggakan kas bapak-bapak dan kas ibu-ibu (riwayat pengingat lama tetap dikenali).
- Berkas PDF/Word dirapikan: lebar kolom dihitung dari isi, judul kolom sejajar dengan isi, angka rata kanan, baris selang-seling.
- Nama pada cetakan (setoran kas, surat, sosial) disesuaikan dengan nama pada KK bila cocok tunggal.

## Tahap 64
- LPJ PDF didesain ulang (kop, bagian berwarna, tabel rata, kotak ringkas, tanda tangan, footer halaman).
- Tabel LPJ di layar rapi (bentrok nama gaya "evt" diperbaiki jadi "lpt").
- Grafik arus kas: 2 kolom hanya di layar lebar, 1 kolom di HP/tablet; donut ukuran tetap; label bulan selang-seling.

## Tahap 65
- Beranda: Pemasukan kembali memakai total pemasukan laporan kas (sama seperti sebelumnya).
- Label periode kas hanya bulan dan tahun (saldo akhir per periode, form pengeluaran, kartu saldo).
- Unduh LPJ & evaluasi: pilih Kas Bapak-Bapak, Kas ibu-ibu, atau Gabungan (berkas terpisah).
- Tambah pengeluaran: pilih Kas (Bapak-Bapak / Ibu-ibu) dulu, lalu bulan laporan.
- Keuangan: Tambah pengeluaran menawarkan "+ Laporan baru" untuk bulan berjalan (saldo awal otomatis dari laporan sebelumnya), jadi pengeluaran tiap bulan bisa dicatat.
- Beranda: Kegiatan terbaru menampilkan 4 item di layar lebar (genap 2 kolom).
- Pertemuan: Selesai + notulen hanya menandai Selesai setelah notulen tersimpan (dibatalkan = tetap Terjadwal); pertemuan Selesai tanpa notulen mendapat tombol Isi notulensi.
- Beranda komputer: baris kedua terisi kartu Laporan & masukan warga, Jadwal ronda, Wi-Fi warga.
- LPJ & evaluasi tidak lagi melebar keluar layar di HP.
- Tablet: riwayat surat 2 kolom dan tombol Ubah rapi; daftar pengumuman/berita 2 kolom; Tunggakan tampil sebagai kartu (nominal rapi) di bawah 860 px.
- Tombol Cetak poster undangan terlihat jelas (sebelumnya putih di atas putih).
- Halaman depan: kartu Laporan & keluhan warga mengisi ruang kosong di tablet.
- Beranda pengurus: kartu Wi-Fi warga (jaringan, password, status ganti) mengisi ruang kosong.

## Tahap 66
- **Pertemuan warga dipisah Bapak-Bapak dan Ibu-Ibu.** Halaman Pertemuan punya tab "Bapak-Bapak | Ibu-Ibu". Masing-masing punya jadwal rutin sendiri (Pengaturan > Umum > Jadwal pertemuan), giliran tuan rumah sendiri (urutan, keluarkan, tambah), riwayat, absensi, rekap kehadiran, notulen dan poster undangan sendiri.
- Data pertemuan lama (tanpa tanda kelompok) otomatis dianggap Bapak-Bapak. Pertemuan baru Ibu-Ibu disimpan dengan `kel:"ibu"`. Pengaturan baru: `jadwalIbu`, `giliranUrutIbu`, dan per-KK `ikutGiliranIbu`. Tidak perlu SQL.
- Jadwal Ibu-Ibu yang belum diatur mengikuti jadwal Bapak-Bapak sampai diubah.
- Beranda pengurus, halaman depan, portal warga, notifikasi warga dan kalender menampilkan pertemuan kedua kelompok.

## Tahap 67
- **Input uang disederhanakan.** Tombol utama Keuangan: "+ Catat uang masuk / keluar". Satu form: pilih masuk atau keluar, kas (Bapak-Bapak/Ibu-Ibu), bulan, jenis (iuran, tunggakan, lain-lain / kategori pengeluaran), keterangan, jumlah. Laporan bulan dibuat otomatis, saldo terhitung sendiri. Form lama jadi "Impor laporan bulanan". Pemasukan bisa dihapus dengan tombol ×.
- **LPJ**: ada "Rincian pemasukan" (iuran warga, tunggakan, pemasukan lain per keterangan) di layar dan PDF.
- **Tata letak**: beranda dan halaman depan memakai grid 3 kolom (desktop) / 2 kolom (tablet) tanpa ruang kosong. Di HP kartu Laporan & masukan warga dipindah ke paling bawah beranda.

## Tahap 68
- Satu tombol input: "+ Catat transaksi kas" (tombol "+ Pengeluaran" dan "Impor laporan bulanan" dihapus; unggah massal tetap lewat "Berkas: unduh / unggah").
- Tab "Pengeluaran" digabung dengan "Catatan verifikasi" menjadi "Transaksi & verifikasi": riwayat pemasukan (hijau) dan pengeluaran (merah) per bulan per kas, filter kas/jenis, hapus per baris, lalu catatan verifikasi di bawahnya.
- LPJ: "Rincian pemasukan" dan "Rincian pengeluaran" disusun per kategori (dengan butir di bawahnya), pemasukan hijau dan pengeluaran merah (layar dan PDF). Data lama tanpa kategori dikelompokkan otomatis dari kata kunci keterangan.
- Kategori baru: pengeluaran "Kegiatan & peringatan"; pemasukan "Donasi & sumbangan" / "Lain-lain".
- Judul laporan di tab Kas Bapak-Bapak dan Kas ibu-ibu hanya bulan dan tahun.

## Tahap 69
- Kartu "Pertemuan berikutnya" (beranda, halaman depan, portal warga) tidak lagi hijau penuh: kartu putih bergaris aksen tipis, tombol outline.
- Aturan & SOP RT tampil di Info RT area warga (di bawah Visi & misi) bila pengurus sudah menyimpannya lewat Profil RT > Aturan & SOP.
- Tab Transaksi & verifikasi di HP: ringkasan 2 kartu + 1 baris jumlah transaksi, dua filter sejajar, tanpa ruang kosong.

## Tahap 70
- Kartu pertemuan: font dan ukuran seragam dengan kartu lain.
- Perbaikan teks denah wilayah (kode `${...}` yang tampil).
- Grafik arus kas > "Lihat sebagai tabel": terbaru di atas, dikelompokkan per tahun.
- Notifikasi Area Warga menampilkan progres surat, laporan, pesanan, pendaftaran usaha, dan sewa dari area pengurus. **Jalankan `supabase/tahap70_status_pengajuan.sql`** (sekali) agar progres laporan/pesanan/usaha/sewa muncul.
- "Daftarkan usaha" punya kolom foto; foto ikut tayang saat pengurus menekan "Tayangkan" (butuh SQL di atas).
- Berkas Excel/PDF/Word pengeluaran kas: judul memakai bulan dan tahun, kolom kategori terisi otomatis.

## Tahap 71
- Status iuran: tombol "Form catat fisik" diganti "Unduh status iuran" (Excel/PDF/Word, kondisi terkini per tanggal cetak: status 12 bulan, bulan belum bayar, tunggakan) dan "Form kosong" (PDF cetak, tahun otomatis mengikuti saat diunduh, tanpa pilihan tahun).
- Berkas Tunggakan: hanya kondisi terkini per bulan (dihitung dari Status iuran), plus sheet rincian per bulan. Riwayat piutang lama tidak ikut diunduh, dan unggah berkas piutang dihapus.
- Istilah "piutang" di tampilan dan berkas diganti "tunggakan" (kolom "Setoran tunggakan"; unggahan lama berjudul "Setoran piutang" tetap terbaca).

## Tahap 72
- Berkas Tunggakan: sheet "Rincian per bulan" dihapus, kolom periode dipersingkat (Jul 2025 s.d Des 2026).
- Berkas Status iuran: ada pilihan tahun; bulan ditulis V/X/K dengan keterangan di bawah judul; kolom lebih rapi.
- Form iuran kosong: tanpa baris kosong tambahan, tinggi baris menyesuaikan jumlah KK agar muat 2 halaman per kelompok.
- Tombol "Sinkronkan tagihan" dihapus (sinkron sudah otomatis saat status disimpan).
- Halaman Grafik arus kas: tombol Berkas dan Putar ulang animasi sejajar dengan pilihan kas.

## Tahap 73
- Semua berkas keuangan punya pilihan kelompok: Kas (gabungan / Bapak-Bapak / Ibu-Ibu) untuk arus kas dan transaksi; Kelompok untuk Status iuran dan Tunggakan.
- Tab Transaksi & verifikasi: berkas kini "Berkas transaksi kas" (Pemasukan + Pengeluaran, tanpa ringkasan saldo). Berkas arus kas tetap memuat ringkasan saldo + Pemasukan + Pengeluaran.
- PDF/Word diberi warna: pemasukan hijau, pengeluaran merah, lunas/lancar hijau, belum/nunggak merah, menunggu konfirmasi kuning. (Excel tidak berwarna.)

## Tahap 74
- PDF Berkas arus kas: setelah tabel Arus kas dan sebelum rincian Pemasukan/Pengeluaran, ditambah grafik (batang pemasukan hijau, pengeluaran merah, garis saldo akhir) dan tabel ringkasan per bulan (pemasukan, pengeluaran, selisih, saldo akhir, total) untuk tiap kas. Gabungan menampilkan satu grafik per kas. Word memuat tabelnya saja; Excel tidak memuat sheet grafik.

## Tahap 75
- Tombol × di Daftar setoran diperbaiki (bentrok nama atribut dengan Kotak masuk).
- Keterangan iuran bisa rentang bulan (mis. "Iuran bln. Juli s.d Desember 26"); nominal otomatis bila kosong.
- Tombol ✎ ubah setoran, tombol "Ubah" saldo awal, dan "Samakan dengan saldo akhir sebelumnya".
- Perubahan di satu bulan otomatis menggeser saldo bulan-bulan sesudahnya (grafik ikut nyambung).
- HP: baris tombol Status iuran dirapikan; latar blur di bawah menu melayang.

## Tahap 76
- Aturan & SOP: bab 3 ditulis ulang (biaya sosial Rp10.000/KK, sampah+sosial tiap rumah, santunan hanya KK aktif pembayar, bayar paling lambat tanggal 27). Tampilan minimalis; tombol Unduh PDF, Bagikan, Salin teks.
- LPJ: grafik arus kas (batang + garis saldo), donut sumber pemasukan, batang pengeluaran per kategori, perbandingan dengan tahun lain, data evaluasi otomatis yang bisa disunting; ikut tercetak di PDF LPJ.

## Tahap 77
- Tombol × untuk pengeluaran di kartu kas bulanan (saldo bulan sesudahnya ikut bergeser).
- PDF Aturan & SOP: teks rata kiri-kanan, simbol • untuk poin dan – untuk sub poin (tulis "-- " di awal baris untuk sub poin).

## Tahap 78
- Catat transaksi kas: kolom "Dari siapa / sumber" punya tombol "Pilih warga" (cari kepala keluarga dan anggota KK, atau tulis manual).
