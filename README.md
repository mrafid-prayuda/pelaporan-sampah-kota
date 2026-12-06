# Pelaporan Sampah Kota — Sistem Manajemen & Pengaduan Kebersihan

Aplikasi mobile dan backend terintegrasi berbasis **Flutter**, **Node.js (Express)**, **MongoDB**, dan **Firebase Cloud Messaging (FCM)** untuk mengotomatisasi pelaporan tumpukan sampah liar berbasis GPS serta alur penugasan petugas lapangan secara hierarkis.

## Struktur Repositori

| Folder | Deskripsi | Tech Stack |
| :--- | :--- | :--- |
| `mobile-app/` | Aplikasi Android multi-role (Masyarakat, Admin Pusat, Kepala Unit & Petugas) | Flutter, Dart, Firebase (FCM) |
| `server-api/` | Layanan REST API, autentikasi multi-role, manajemen media & trigger notifikasi FCM | Node.js, Express, MongoDB |

## Fitur Utama

* **Notifikasi Penugasan Real-Time (Firebase Cloud Messaging):** Integrasi *push notification* otomatis via FCM yang langsung mengirimkan peringatan ke perangkat Petugas Lapangan begitu jadwal pemberangkatan ditetapkan oleh Kepala Unit, serta memperbarui status penanganan secara *real-time*.
* **Pelaporan Warga Berbasis Geotagging GPS:** Formulir pengaduan tumpukan sampah lengkap dengan titik koordinat peta digital, unggahan foto maupun video, serta pelacakan riwayat status (*Menunggu Validasi, Tervalidasi, Ditolak, hingga Telah Ditangani*).
* **Verifikasi Pusat & Delegasi Berjenjang:** Dashboard pemeriksaan bukti media dan tautan lokasi peta bagi Admin Pusat untuk memvalidasi laporan lalu meneruskannya ke unit wilayah terkait.
* **Manajemen Armada & Respons Dinamis 3 Opsi:** Pemantauan status ketersediaan personel (*Tersedia* vs *Bertugas*), pemilihan tim pengangkut, penjadwalan jam keberangkatan, serta logika tanggapan bersyarat petugas (*Konfirmasi*, *Pending* wajib catatan, dan *Tolak* wajib alasan).

## Cara Menjalankan Lokal

1. **Backend (`server-api`):** Masuk ke folder `server-api`, salin `.env.example` menjadi `.env`, isi konfigurasi URI MongoDB beserta kredensial *Firebase Admin SDK*, lalu jalankan `npm install` dan `npm start`.
2. **Aplikasi Android (`mobile-app`):** Masuk ke folder `mobile-app`, pasang file konfigurasi `google-services.json` milik proyek Firebase kamu di `android/app/`, sesuaikan *base URL* API, lalu jalankan `flutter pub get` dan `flutter run`.