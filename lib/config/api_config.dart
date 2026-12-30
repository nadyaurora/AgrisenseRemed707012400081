class ApiConfig {
  // GANTI IP ini dengan alamat server yang diumumkan dosen.
  // Android Emulator ke server laptop sendiri: http://10.0.2.2:8000/api
  static const String baseUrl = 'http://192.168.1.15:8000/api';
  static const Duration timeout = Duration(seconds: 10);
}
