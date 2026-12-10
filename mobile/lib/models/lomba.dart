class Lomba {
  Lomba({
    required this.id,
    required this.judul,
    required this.deskripsi,
    required this.penyelenggara,
    required this.tanggalBuka,
    required this.tanggalTutup,
    required this.status,
    required this.kategori,
    this.gambar = const [],
    this.kuota,
    this.sisaKuota,
    this.pemostingId,
    this.pemostingNama,
  });

  final int id;
  final String judul, deskripsi, penyelenggara, tanggalBuka, tanggalTutup, status;
  final String kategori;
  final List<String> gambar;
  final int? kuota, sisaKuota;
  final int? pemostingId; // pemilik lomba
  final String? pemostingNama;

  factory Lomba.fromJson(Map<String, dynamic> j) => Lomba(
        id: j['id'] as int,
        judul: j['judul']?.toString() ?? '',
        deskripsi: j['deskripsi']?.toString() ?? '',
        penyelenggara: j['penyelenggara']?.toString() ?? '',
        tanggalBuka: j['tanggal_buka']?.toString() ?? '',
        tanggalTutup: j['tanggal_tutup']?.toString() ?? '',
        status: j['status']?.toString() ?? '',
        gambar: (j['gambar'] is List)
            ? (j['gambar'] as List).map((e) => e.toString()).toList()
            : [],
        kuota: j['kuota'] as int?,
        sisaKuota: j['sisa_kuota'] as int?,
        pemostingId: j['pemosting'] is Map ? j['pemosting']['id'] as int? : null,
        pemostingNama:
            j['pemosting'] is Map ? j['pemosting']['nama']?.toString() : null,
        kategori: (j['kategori'] is Map)
            ? (j['kategori']['nama']?.toString() ?? '-')
            : '-',
      );
}

class Kategori {
  Kategori(this.id, this.nama);
  final int id;
  final String nama;
  factory Kategori.fromJson(Map<String, dynamic> j) =>
      Kategori(j['id'] as int, j['nama']?.toString() ?? '');
}