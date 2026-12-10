class NotifikasiItem {
  NotifikasiItem({
    required this.id,
    required this.judul,
    required this.pesan,
    required this.dibaca,
    this.lombaId,
    this.createdAt,
  });

  final int id;
  final int? lombaId;
  final String judul;
  final String pesan;
  final bool dibaca;
  final DateTime? createdAt;

  String get tanggalSingkat {
    final dt = createdAt;
    if (dt == null) return '';
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    return '$d/$m/${dt.year}';
  }

  factory NotifikasiItem.fromJson(Map<String, dynamic> j) {
    final readFlag = j['dibaca'] == true ||
        j['is_read'] == true ||
        j['dibaca_pada'] != null ||
        j['read_at'] != null;

    final rawDate = (j['created_at'] ?? j['tanggal'])?.toString();
    final parsedDate =
        rawDate != null ? DateTime.tryParse(rawDate)?.toLocal() : null;

    final rawLombaId = j['lomba_id'];
    final lombaId = rawLombaId is int
        ? rawLombaId
        : int.tryParse(rawLombaId?.toString() ?? '');

    return NotifikasiItem(
      id: j['id'] as int,
      lombaId: lombaId,
      judul: j['judul']?.toString() ?? 'Notifikasi',
      pesan: j['pesan']?.toString() ?? '',
      dibaca: readFlag,
      createdAt: parsedDate,
    );
  }
}