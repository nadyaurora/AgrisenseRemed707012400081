import 'sensor.dart';
import 'user.dart';

class Laporan {
  final int id, userId, sensorId;
  final String deskripsiLaporan, createdAt;
  final String? namaFile, fileUrl;
  final Sensor? sensor;
  final User? user;

  const Laporan({required this.id, required this.userId, required this.sensorId,
    required this.deskripsiLaporan, required this.createdAt, this.namaFile, this.fileUrl,
    this.sensor, this.user});

  factory Laporan.fromJson(Map<String, dynamic> j) => Laporan(
    id: int.tryParse('${j['id']}') ?? 0,
    userId: int.tryParse('${j['user_id']}') ?? 0,
    sensorId: int.tryParse('${j['sensor_id']}') ?? 0,
    deskripsiLaporan: '${j['deskripsi_laporan'] ?? ''}',
    createdAt: '${j['created_at'] ?? ''}',
    namaFile: j['nama_file']?.toString(),
    fileUrl: j['file_url']?.toString(),
    sensor: j['sensor'] is Map ? Sensor.fromJson(Map<String,dynamic>.from(j['sensor'])) : null,
    user: j['user'] is Map ? User.fromJson(Map<String,dynamic>.from(j['user'])) : null,
  );

  Map<String, dynamic> toJson() => {
    'id': id, 'user_id': userId, 'sensor_id': sensorId,
    'deskripsi_laporan': deskripsiLaporan, 'nama_file': namaFile, 'file_url': fileUrl,
    'created_at': createdAt,
  };
}
