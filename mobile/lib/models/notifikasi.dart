class NotifikasiItem {
  NotifikasiItem({
    required this.id,
    required this.tipe,
    required this.judul,
    required this.pesan,
    required this.lombaId,
    required this.tanggal,
    required this.sudahDibaca,
    this.pendaftaranId,
    this.pengirimNama,
  });

  final int id;
  final String tipe;
  final String judul;
  final String pesan;
  final int lombaId;
  final int? pendaftaranId;
  final String? pengirimNama;
  final String tanggal;
  final bool sudahDibaca;

  NotifikasiItem copyWith({bool? sudahDibaca}) => NotifikasiItem(
        id: id,
        tipe: tipe,
        judul: judul,
        pesan: pesan,
        lombaId: lombaId,
        pendaftaranId: pendaftaranId,
        pengirimNama: pengirimNama,
        tanggal: tanggal,
        sudahDibaca: sudahDibaca ?? this.sudahDibaca,
      );

  factory NotifikasiItem.fromJson(Map<String, dynamic> j) {
    final pengirim = j['pengirim'] is Map
        ? Map<String, dynamic>.from(j['pengirim'] as Map)
        : null;

    return NotifikasiItem(
      id: j['id'] as int,
      tipe: j['tipe']?.toString() ?? 'sertifikat',
      judul: j['judul']?.toString() ?? pengirim?['nama']?.toString() ?? 'Penyelenggara',
      pesan: j['pesan']?.toString() ?? '',
      lombaId: j['lomba_id'] as int,
      pendaftaranId: j['pendaftaran_id'] as int?,
      pengirimNama: pengirim?['nama']?.toString(),
      tanggal: j['tanggal']?.toString() ?? '',
      sudahDibaca: j['sudah_dibaca'] == true,
    );
  }
}
