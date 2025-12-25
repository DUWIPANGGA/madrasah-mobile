class Santri {
  final String id;     // id_santri
  final String nama;   // nama_santri
  final String nis;
  final String kelas;
  final String alamat;

  Santri({
    required this.id,
    required this.nama,
    required this.nis,
    required this.kelas,
    required this.alamat,
  });

  factory Santri.fromJson(Map<String, dynamic> json) {
    return Santri(
      id: (json['id_santri'] ?? json['id'] ?? '').toString(),
      nama: (json['nama_santri'] ?? json['nama'] ?? '').toString(),
      nis: (json['nis'] ?? '').toString(),
      kelas: (json['kelas'] ?? '').toString(),
      alamat: (json['alamat'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_santri': id,
      'nama_santri': nama,
      'nis': nis,
      'kelas': kelas,
      'alamat': alamat,
    };
  }
}
