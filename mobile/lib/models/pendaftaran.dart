import 'lomba.dart';

class Pendaftaran {
  Pendaftaran({
    required this.id,
    required this.status,
    required this.tanggalDaftar,
    required this.lomba,
    this.catatan,
  });

  final int id;
  final String status; // terdaftar | dibatalkan
  final String tanggalDaftar;
  final String? catatan;
  final Lomba lomba;

  bool get aktif => status == 'terdaftar';

  factory Pendaftaran.fromJson(Map<String, dynamic> j) => Pendaftaran(
        id: j['id'] as int,
        status: j['status']?.toString() ?? '',
        catatan: j['catatan']?.toString(),
        tanggalDaftar: j['tanggal_daftar']?.toString() ?? '',
        lomba: Lomba.fromJson(Map<String, dynamic>.from(j['lomba'] as Map)),
      );
}
