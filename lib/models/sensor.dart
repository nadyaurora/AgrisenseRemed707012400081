class Sensor {
  final int id;
  final String namaSensor, jenisSensor, lokasiLahan;
  final String? deskripsi;
  final int? ambangBatas;
  final String createdAt;

  const Sensor({required this.id, required this.namaSensor, required this.jenisSensor,
    required this.lokasiLahan, this.deskripsi, this.ambangBatas, this.createdAt = ''});

  factory Sensor.fromJson(Map<String, dynamic> j) => Sensor(
    id: int.tryParse('${j['id']}') ?? 0,
    namaSensor: '${j['nama_sensor'] ?? ''}',
    jenisSensor: '${j['jenis_sensor'] ?? ''}',
    lokasiLahan: '${j['lokasi_lahan'] ?? ''}',
    deskripsi: j['deskripsi']?.toString(),
    ambangBatas: j['ambang_batas'] == null ? null : int.tryParse('${j['ambang_batas']}'),
    createdAt: '${j['created_at'] ?? ''}',
  );

  Map<String, dynamic> toJson() => {
    'id': id, 'nama_sensor': namaSensor, 'jenis_sensor': jenisSensor,
    'lokasi_lahan': lokasiLahan, 'deskripsi': deskripsi, 'ambang_batas': ambangBatas,
    'created_at': createdAt,
  };
}
