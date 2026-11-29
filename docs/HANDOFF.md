# HANDOFF — wipas-app

_Status per 28 Okt 2026. Hasil verifikasi di bawah berasal dari perintah yang benar-benar dijalankan pada audit akhir (Fase 9); rinciannya juga di `PROGRESS.md`._

## Ringkasan
Aplikasi Android Flutter WIPAS memiliki 17 layar pada `docs/design/png/` untuk empat peran, dengan state loading/kosong/galat/offline/data. Aplikasi kini memakai Firebase Cloud langsung; data awal dan akun uji disiapkan di Firebase Console. Unit/widget/golden tests Dart tetap memakai Firebase palsu di memori dan tidak menghubungi Cloud.

### Hasil verifikasi (audit akhir, dari keadaan bersih)
| Perintah | Hasil nyata |
|---|---|
| `flutter clean` → `flutter pub get` | berhasil |
| `flutter analyze` | **No issues found!** |
| `flutter test` (unit 89 + widget 76 + golden 22) | **+187: All tests passed!** |
| `flutter test --reporter json` setelah Tahap 2 (ditambah 41 test whitebox + 2 test login) | **230 lulus, 0 gagal** (`docs/test_results.txt`); `flutter analyze` tetap bersih |
| `flutter build apk --release` | **√ Built `build/app/outputs/flutter-apk/app-release.apk` (56.1MB)** |
| Rules test (`firebase/rules-tests`, 111 kasus) | **Belum dijalankan** — butuh emulator Firestore (lihat Masalah terbuka #2) |
| Uji langsung pada HP | Perlu dijalankan pemilik proyek menggunakan akun Firebase Cloud yang sudah disiapkan |
| Pemindaian rahasia (kunci API, private key, service account, google-services.json, keystore) | tidak ditemukan |

Catatan audit: run pertama dari keadaan bersih menghasilkan 6 golden Beranda gagal (selisih 0,05–0,56%) karena header Beranda diubah setelah golden dibuat. Penyebab dipastikan (perbaikan chip peran), tata letak diperbaiki lagi (chip "Manajer Warehouse" sempat terpotong), golden dibuat ulang setelah diperiksa visual, lalu seluruh suite dijalankan ulang hingga hijau.

### KRITERIA SELESAI (prompt pengembangan)
| Kriteria | Status | Bukti |
|---|---|---|
| `flutter analyze` bersih | ✅ | tabel di atas |
| Semua test Dart hijau | ✅ | +187 passed |
| Rules test hijau | ⏳ belum dijalankan | ditulis lengkap; langkah manual #2 |
| `flutter build apk --release` berhasil | ✅ | APK 56,1 MB |
| Semua layar desain dapat dicapai & sesuai per peran/state (data seed) | ◐ | `docs/design_parity.md`; verifikasi via golden + widget test, belum di perangkat |
| Akses per peran sesuai tabel | ✅ | `domain_test.dart` (setiap sel), `roles_test.dart` |
| Rules menolak operasi tak diizinkan | ⏳ | `rules.test.mjs` belum dijalankan di emulator |
| Login dan data di Firebase Cloud | Perlu verifikasi pada HP | Gunakan akun Auth dan dokumen Firestore yang disiapkan di Firebase Console |
| Offline: data tersimpan tampil, aksi tulis nonaktif | ✅ (simulasi) | `core_states_test` (offline), `flows_test` (offline Manpower/Input Actual) |


### Fase
| Fase | Status |
|---|---|
| 0 Scaffold & tema | Selesai (token, tema M3, 30 komponen `Wipas*`, galeri `/dev/gallery` debug) |
| 1 Auth, peran, navigasi | Selesai |
| 2 Data layer & seed | Selesai (seed 4 skenario) |
| 3 Beranda & Prediksi | Selesai |
| 4 Manpower & keputusan | Selesai |
| 5 Evaluasi & Notifikasi | Selesai |
| 6 Input Actual & Konfigurasi | Selesai |
| 7 Riwayat & Export | Selesai |
| 8 Penyelesaian | Selesai, kecuali verifikasi langsung pada perangkat Android |
| 9 Audit & handoff | Selesai (lihat hasil di atas) |

## Cara menjalankan
Lihat `README.md` dan `docs/setup_firebase.md`. Hubungkan HP fisik dan pastikan konfigurasi Cloud serta akun sudah siap:
```bash
flutter pub get
flutter run
```

Tidak ada akun demo di aplikasi. Gunakan email/password yang dibuat di Firebase Authentication dan pastikan `users/<UID>` berisi role yang sesuai.

## Asumsi
Lihat `ASSUMPTIONS.md` (27 butir + catatan ketidakkonsistenan BRD). Yang paling berdampak ke repo riset:
- `docs/firestore_schema.md` kini **berasal dari repo riset** (kontrak v1.0) dan aplikasi telah diselaraskan; lihat `docs/SYNC_REPORT.md`. Catatan lama: berkas sebelumnya dibuat di repo ini; field bertanda [USULAN] (`model_health_history`, `batch_logs`, `dataset_status`, `warehouses`, `users.job_title`, format tanggal `YYYY-MM-DD` WIB, `day_of_week` 1 = Senin) harus diterapkan juga di `wipas-research`.
- Selisih desain: `docs/design_deviations.md`; kesesuaian per layar: `docs/design_parity.md`.

## Masalah terbuka
1. **Uji Cloud pada HP** perlu dilakukan: login, pemuatan `users/<UID>`, dan baca/tulis sesuai role.
2. **Rules test otomatis** belum dijalankan. Suite yang ada memerlukan Firebase Emulator Suite; tidak diperlukan untuk menjalankan atau menguji aplikasi secara manual di HP.
3. Data test di unit/widget/golden berasal dari Firestore palsu dalam memori. Seed lokal bukan bagian dari alur aplikasi Cloud.
4. **APK rilis ditandatangani kunci debug** (bawaan `flutter create`). Untuk distribusi, buat keystore sendiri (langkah manual).
5. **Golden dirender di Windows**; di OS lain bisa berbeda beberapa piksel. Perbarui dengan `flutter test --update-goldens test/golden` di mesin acuan.
6. Persistence offline Firestore, date picker, dan share sheet Android belum dicoba di perangkat (perilaku offline diuji dengan connectivity palsu).

## Langkah manual untuk saya
1. Pastikan Authentication Email/Password aktif, akun penguji ada, dan setiap akun memiliki `users/<UID>` dengan role.
2. Pastikan dokumen `warehouses/WH-CKG-01` dan `operational_configs/WH-CKG-01` tersedia serta Firestore rules telah dipasang.
3. Hubungkan HP ke komputer, jalankan `flutter run`, lalu uji alur sesuai role. Lihat [docs/setup_firebase.md](docs/setup_firebase.md) untuk field yang diperlukan.
4. Setelah uji, buat APK dengan `flutter build apk --release`. Untuk distribusi, siapkan signing key rilis sendiri; build tanpa konfigurasi itu memakai kunci debug.
5. Commit/push perubahan secara manual setelah memeriksa `git status`.

## Checklist pengujian untuk saya
Login dengan akun Firebase Cloud untuk setiap role. Isi prediksi/notifikasi bergantung pada koleksi Cloud yang sudah disiapkan.

### Admin
- Terlihat: 5 tab (Beranda, Prediksi, Manpower, Evaluasi, Lainnya); chip "Admin"; lonceng dengan badge; banner deviasi "…diteruskan ke Manajer Warehouse"; tombol **Input Actual Inbound** dan **Konfigurasi Kapasitas**; 4 KPI; grafik tren 14 hari; kartu Rekomendasi Manpower + "Lihat detail"; kartu Model Health + "Lihat Evaluasi".
- Prediksi: chip "Hanya baca", H+1/H+2, Tabel/Grafik (7/14/30 hari), Input model, **Faktor pendorong**.
- Manpower: **Setujui rekomendasi** dan **Sesuaikan manual**; Cara hitung Rider = (18.420 × 0,70) ÷ 350 = 36,84 → 37.
- Input Actual: kosong → "Actual inbound wajib diisi."; `-5` → "Nilai tidak boleh negatif."; angka valid → perbandingan + dampak Rolling MAE + SnackBar.
- Konfigurasi: Ratio_Rider 0,60 → galat rasio, Simpan nonaktif; ubah Capacity_Rider 400 → pratinjau 33, dialog konfirmasi, riwayat baru.
- Lainnya → Riwayat & export: **Export CSV** (menyiapkan → berhasil + bagikan); berkas dibuka di spreadsheet dengan huruf benar (BOM UTF-8).
- Tersembunyi: kartu "Tinjau & Setujui Alokasi".

### Manajer
- Terlihat: 5 tab; banner deviasi dengan Predicted/Projection/Selisih; kartu **Alokasi … Menunggu persetujuan** + "Tinjau & Setujui Alokasi"; Konfigurasi di Lainnya; Evaluasi penuh.
- Alur: Tinjau → Manpower → Setujui (dialog) → status "Disetujui" + log; atau Sesuaikan (alasan wajib) → "Disesuaikan manual".
- Tersembunyi: tombol Input Actual, Export CSV.

### Supervisor
- Terlihat: 4 tab (tanpa **Evaluasi**); tombol Input Actual; pengingat "Actual hari ini belum diinput" bila actual hari ini belum ada di Cloud; Manpower dengan chip **Hanya baca** dan Cara hitung; Riwayat dengan status keputusan.
- Tersembunyi: Setujui/Sesuaikan, Konfigurasi (Beranda & Lainnya), Faktor pendorong di Prediksi, tautan "Lihat Evaluasi", Export CSV, notifikasi batch/degraded. Membuka `/evaluasi` atau `/konfigurasi` → kembali ke Beranda.

### Viewer
- Terlihat: 4 tab (tanpa **Manpower**); chip "Viewer · Tim DI"; "Hanya baca · Dashboard tanpa akses ubah"; kartu Model Health & Evaluasi Projection; Evaluasi hanya baca; Prediksi dengan Faktor pendorong; fallback H-2 jika data prediksi terbaru tidak tersedia.
- Tersembunyi: kartu/tautan Manpower, Input Actual, Konfigurasi, Export CSV, kolom keputusan di Riwayat.

### Semua peran
- Mode pesawat: banner "Mode offline · menampilkan data tersimpan" + "Terakhir disinkronkan: …"; aksi tulis nonaktif dengan "Tidak tersedia saat offline".
- Notifikasi: filter chip (Semua, Belum dibaca, Deviasi, …) memudar di tepi kanan; "Tandai semua dibaca"; seed `empty` → "Belum ada notifikasi".
- Profil → Keluar (dialog) → Login. Ubah jam perangkat +25 jam lalu buka aplikasi → Login dengan banner "Sesi berakhir".
- Pengaturan → ukuran font terbesar (≈130%): teks tidak terpotong.
- Jika data Cloud menandai model degraded: banner/badge **Model Degraded** dan tombol "Lihat feature importance" di Evaluasi.
- Jika koleksi Cloud terkait kosong: layar menampilkan state kosong, misalnya Beranda "Belum ada data batch" atau Prediksi "Belum ada prediksi".
