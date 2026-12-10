import 'lomba.dart';

class Pendaftaran {
  Pendaftaran({
    required this.id,
    required this.status,
    required this.tanggalDaftar,
    required this.lomba,
    this.catatan,
    this.pesertaId,
    this.pesertaNama = 'Peserta',
    this.pesertaEmail,
    this.sertifikatUrl,
  });

  final int id;
  final String status; // terdaftar | dibatalkan
  final String tanggalDaftar;
  final String? catatan;
  final int? pesertaId;
  final String pesertaNama;
  final String? pesertaEmail;
  final String? sertifikatUrl;
  final Lomba lomba;

  bool get aktif => status == 'terdaftar';

  factory Pendaftaran.fromJson(Map<String, dynamic> j) {
    final pesertaMap = j['peserta'] is Map
        ? Map<String, dynamic>.from(j['peserta'] as Map)
        : null;

    return Pendaftaran(
      id: j['id'] as int,
      status: j['status']?.toString() ?? '',
      catatan: j['catatan']?.toString(),
      tanggalDaftar: j['tanggal_daftar']?.toString() ?? '',
      pesertaId: pesertaMap?['id'] as int?,
      pesertaNama: pesertaMap?['nama']?.toString() ?? 'Peserta',
      pesertaEmail: pesertaMap?['email']?.toString(),
      sertifikatUrl: j['sertifikat']?.toString(),
      lomba: Lomba.fromJson(Map<String, dynamic>.from(j['lomba'] as Map)),
    );
  }
}
