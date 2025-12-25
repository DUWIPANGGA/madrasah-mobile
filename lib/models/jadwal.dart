class Jadwal {
  final String id;
  final String hari;
  final String jamMulai;
  final String jamSelesai;
  final String mapel;
  final String kelas;
  final String guruId;
  final String namaGuru;

  Jadwal({
    required this.id,
    required this.hari,
    required this.jamMulai,
    required this.jamSelesai,
    required this.mapel,
    required this.kelas,
    required this.guruId,
    required this.namaGuru,
  });

  factory Jadwal.fromJson(Map<String, dynamic> json) => Jadwal(
        id: json['id'].toString(),
        hari: json['hari'] ?? '',
        jamMulai: json['jam_mulai'] ?? '',
        jamSelesai: json['jam_selesai'] ?? '',
        mapel: json['mapel'] ?? '',
        kelas: json['kelas'] ?? '',
        guruId: json['guru_id'].toString(),
        namaGuru: json['nama_guru'] ?? '',
      );
      Map<String, String> toJson() {
    return {
      "id": id,
      "hari": hari,
      "jam_mulai": jamMulai,
      "jam_selesai": jamSelesai,
      "mapel": mapel,
      "kelas": kelas,
      "guru_id": guruId,
    };
  }
}
