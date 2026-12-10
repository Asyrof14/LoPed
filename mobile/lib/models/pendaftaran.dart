import 'lomba.dart';

class Pendaftaran {
  Pendaftaran({
    required this.id,
    required this.status,
    required this.lomba,
    this.catatan,
    this.sertifikatUrl,
    this.pesertaId,
    this.pesertaNama,
  });

  final int id;
  final String status;
  final String? catatan;
  final String? sertifikatUrl;
  final int? pesertaId;
  final String? pesertaNama;
  final Lomba lomba;

  bool get aktif => status == 'terdaftar';
  bool get punyaSertifikat =>
      sertifikatUrl != null && sertifikatUrl!.trim().isNotEmpty;

  factory Pendaftaran.fromJson(Map<String, dynamic> j) {
    final userMap = j['user'] ?? j['peserta'];
    return Pendaftaran(
      id: j['id'] as int,
      status: j['status']?.toString() ?? '',
      catatan: j['catatan']?.toString(),
      sertifikatUrl:
          (j['sertifikat_url'] ?? j['sertifikat'])?.toString(),
      pesertaId: userMap is Map ? userMap['id'] as int? : null,
      pesertaNama: userMap is Map ? userMap['nama']?.toString() : null,
      lomba: j['lomba'] is Map
          ? Lomba.fromJson(Map<String, dynamic>.from(j['lomba'] as Map))
          : Lomba(
              id: 0,
              judul: '-',
              deskripsi: '',
              penyelenggara: '-',
              tanggalBuka: '',
              tanggalTutup: '',
              status: '',
              kategori: '-',
            ),
    );
  }
}