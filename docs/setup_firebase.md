# Setup Firebase Cloud

Aplikasi ini terhubung langsung ke Firebase Cloud. Jalankan `flutter run` pada HP yang tersambung melalui USB atau Wi-Fi; Firebase Emulator tidak diperlukan.

## Prasyarat Firebase

Pastikan proyek Cloud Firebase sudah memiliki:

1. Aplikasi Android terdaftar dengan package `id.wipas.wipas_app`.
2. File `android/app/google-services.json` untuk aplikasi tersebut, dan `lib/firebase_options.dart` mengarah ke project ID yang sama.
3. Authentication → Sign-in method → Email/Password dalam keadaan aktif.
4. Firestore Database telah dibuat dan rules aplikasi sudah dipasang.
5. Daftarkan SHA-1 dan SHA-256 sertifikat Android yang dipakai untuk menjalankan build (debug untuk `flutter run`, release untuk APK release) di pengaturan aplikasi Android pada Firebase Console. Setelah perubahan konfigurasi Firebase, unduh ulang `google-services.json` bila Firebase Console memintanya.

Jangan menaruh service-account key atau kredensial admin di aplikasi Flutter. `google-services.json` adalah konfigurasi aplikasi Android, bukan service-account key.

## Akun dan data awal

Untuk setiap akun penguji:

1. Buka **Authentication → Users → Add user** dan buat akun. Catat UID.
2. Di Firestore, buat `users/<UID>` dengan ID dokumen yang sama persis dengan UID:
   - `name`: string, misalnya `Nama Admin`
   - `role`: string: `admin`, `manager`, `supervisor`, atau `viewer`
3. Buat `warehouses/WH-CKG-01`:
   - `name`: string, misalnya `Hub Cakung`
4. Buat `operational_configs/WH-CKG-01`:
   - `wh_id`: `WH-CKG-01` (string)
   - `capacity_rider`: `350` (number)
   - `capacity_driver`: `800` (number)
   - `capacity_op_inbound`: `500` (number)
   - `capacity_op_outbound`: `600` (number)
   - `ratio_rider`: `0.7` (number)
   - `ratio_driver`: `0.3` (number)
   - `rounding`: `ceil` (string)
   - `updated_by`: UID akun admin (string)
   - `updated_at`: timestamp

Pastikan Firestore rules mengizinkan pengguna yang telah login membaca dokumen profilnya sendiri dan data sesuai perannya. Jika koleksi prediksi, model, atau notifikasi belum diisi, layar terkait dapat menampilkan state kosong.

## Jalankan dan buat APK

Hubungkan HP, aktifkan USB debugging bila menggunakan USB, lalu dari root repository:

```bash
flutter pub get
flutter run
```

Perintah tersebut memakai Firebase Cloud secara langsung; tidak perlu `--dart-define` untuk memilih backend. HP perlu koneksi internet.

Untuk membuat APK:

```bash
flutter build apk --release
```

APK berada di `build/app/outputs/flutter-apk/app-release.apk`. Konfigurasikan signing key rilis sendiri sebelum mendistribusikan APK secara luas.
