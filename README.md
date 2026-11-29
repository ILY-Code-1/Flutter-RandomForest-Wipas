# WIPAS — aplikasi Android (`wipas-app`)

**Warehouse Inbound Prediction & Allocation System.** Aplikasi pendukung keputusan untuk Hub Cakung (WH-CKG-01): menampilkan prediksi volume inbound H+1 hasil Random Forest (dihitung repo `wipas-research`), rekomendasi manpower (Rider, Driver, Op. Inbound, Op. Outbound), kesehatan model, dan mencatat actual inbound serta keputusan alokasi.

Aplikasi **membaca** hasil script dari Cloud Firestore dan hanya **menulis** actual inbound, keputusan manpower, konfigurasi kapasitas (+ riwayat), dan status baca notifikasi. Flutter 3 · Material 3 · Riverpod · go_router · Firebase (Auth, Firestore) · Android 7.0+ (API 24).

## Mulai cepat (Firebase Cloud)

Pastikan proyek Firebase sudah dikonfigurasi untuk aplikasi Android dengan package `id.wipas.wipas_app`. Aktifkan Authentication → Email/Password, siapkan Firestore, dan buat akun serta dokumen awal seperti dijelaskan di [docs/setup_firebase.md](docs/setup_firebase.md).

```bash
flutter pub get
flutter run
```

`flutter run` menggunakan Firebase Cloud secara langsung. Perangkat perlu internet dan akun harus sudah dibuat di Firebase Authentication, dengan dokumen `users/<UID>` yang cocok di Firestore.

## Pengujian
```bash
flutter analyze
flutter test                       # unit + widget + golden (360×800)
```
Test Dart menggunakan Firebase palsu di memori dan tidak menghubungi Firebase Cloud. Lihat [docs/testing.md](docs/testing.md).

## Build APK
```bash
flutter build apk --release
```
Hasil: `build/app/outputs/flutter-apk/app-release.apk`. Untuk distribusi di luar pengujian, siapkan kunci signing rilis sendiri.

## Dokumentasi
| Berkas | Isi |
|---|---|
| [docs/HANDOFF.md](docs/HANDOFF.md) | Ringkasan, cara menjalankan, masalah terbuka, langkah manual, checklist uji per peran |
| [docs/architecture.md](docs/architecture.md) | Struktur folder, aliran data, offline, batas baca |
| [docs/rbac_matrix.md](docs/rbac_matrix.md) | Akses per peran |
| [docs/firestore_schema.md](docs/firestore_schema.md) | Kontrak data dengan `wipas-research` |
| [docs/setup_firebase.md](docs/setup_firebase.md) | Konfigurasi Firebase Cloud dan data awal |
| [docs/testing.md](docs/testing.md) | Jenis test dan cara menjalankannya |
| [docs/design_deviations.md](docs/design_deviations.md) · [docs/design_parity.md](docs/design_parity.md) | Selisih & kesesuaian dengan desain |
| [ASSUMPTIONS.md](ASSUMPTIONS.md) | Asumsi dan keputusan ambigu |

## Struktur
```
lib/core/      tema & token, komponen Wipas*, format id-ID, domain (rumus, RBAC), data (Firestore)
lib/features/  auth beranda prediksi manpower evaluasi input_actual konfigurasi riwayat notifikasi profil lainnya
firebase/      firestore.rules, indeks, data uji, rules-tests
test/          unit, widget, golden
```

## Lisensi pihak ketiga
Font Inter © The Inter Project Authors, SIL Open Font License 1.1 (`assets/fonts/OFL.txt`).
