# AgriSense Mobile — Flutter

Project starter yang sudah berisi alur autentikasi, sesi persisten, daftar/detail/CRUD sensor,
laporan dengan file picker, cache SQLite, status koneksi, dan tema tersimpan.

## 1. Persiapan

Pastikan Flutter dan Android Studio sudah terpasang. Buka folder project ini di VS Code.
Di PowerShell:

```powershell
cd "D:\lokasi\agrisense_mobile_707012400081"
flutter doctor
flutter pub get
```

## 2. Atur alamat API

Edit `lib/config/api_config.dart`:

```dart
static const String baseUrl = 'http://192.168.1.15:8000/api';
```

Ganti IP tersebut dengan IP laptop dosen saat ujian. Jangan pakai localhost di HP.
Android Emulator dapat menggunakan `http://10.0.2.2:8000/api` jika API berjalan di laptop
yang sama. Pastikan HP dan laptop server berada pada Wi-Fi yang sama.

## 3. Jalankan

Untuk melihat daftar device:

```powershell
flutter devices
```

Android (build/run pertama saat internet masih aktif):

```powershell
flutter run -d android
```

Kalau device ID yang tampil bukan `android`, gunakan ID dari `flutter devices`, misalnya:

```powershell
flutter run -d emulator-5554
```

Chrome:

```powershell
flutter run -d chrome --no-web-resources-cdn
```

## 4. Mode offline ujian

Setelah semua package terunduh dan aplikasi pernah berhasil dibuild saat online, matikan
internet sesuai instruksi dosen. Sambungkan hanya ke Wi-Fi lokal ujian.

```powershell
flutter run -d android --no-pub
```

Chrome:

```powershell
flutter run -d chrome --no-web-resources-cdn --no-pub
```

Jika `pubspec.yaml` berubah saat offline:

```powershell
flutter pub get --offline
```

## 5. Build APK

```powershell
flutter build apk --release
```

APK ada di `build\app\outputs\flutter-apk\app-release.apk`.

## Catatan penting

- API Laravel disediakan dosen. Project ini tidak membuat backend/API sendiri.
- Registrasi petani memakai `/register`, login `/login`, sensor `/sensor`, laporan `/laporan`.
- Akun admin diberikan dosen; role yang diterima dari API dipakai untuk membatasi UI CRUD sensor.
- Backend response diasumsikan memiliki `data` untuk collection/resource atau objek langsung.
  Jika struktur JSON server dosen berbeda, sesuaikan parser di `lib/services/api_service.dart`.
- Upload file menggunakan multipart field `file_bukti` dengan batas 2 MB.
- Operasi tambah/ubah/hapus laporan diblokir saat offline.
- Uji semua skenario asesmen dan ambil screenshot sendiri. Project tidak mengarang bukti pengujian.
