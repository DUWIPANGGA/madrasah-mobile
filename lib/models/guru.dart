class Guru {
  final String id;
  final String nama;
  final String nip;
  final String mapel;
  final String noHp;
  final String? foto;

  Guru({
    required this.id,
    required this.nama,
    required this.nip,
    required this.mapel,
    required this.noHp,
    this.foto,
  });

  factory Guru.fromJson(Map<String, dynamic> json) {
    return Guru(
      id: (json['id_guru'] ?? '').toString(),
      nama: (json['nama_guru'] ?? '').toString(),
      nip: (json['nip'] ?? '').toString(),
      mapel: (json['mapel'] ?? '').toString(),
      noHp: (json['no_hp'] ?? '').toString(),
      foto: (json['foto'] == null || json['foto'] == '')
          ? null
          : json['foto'].toString(),
    );
  }
}
