class Laporan {
  final String id;
  final String bulan;
  final String judul;
  final String isi;
  final String createdAt;

  Laporan({
    required this.id,
    required this.bulan,
    required this.judul,
    required this.isi,
    required this.createdAt,
  });

  factory Laporan.fromJson(Map<String, dynamic> json) {
    return Laporan(
      id: json['id'].toString(),
      bulan: json['bulan'] ?? '',
      judul: json['judul'] ?? '',
      isi: json['isi'] ?? '',
      createdAt: (json['created_at'] ?? '').toString(),
    );
  }
}
