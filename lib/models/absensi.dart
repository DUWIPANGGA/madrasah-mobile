class Absensi {
  final String id;
  final String guruId;
  final String namaGuru;
  final String tanggal;
  final String waktu;
  final String status;
  final String note;

  Absensi({
    required this.id,
    required this.guruId,
    required this.namaGuru,
    required this.tanggal,
    required this.waktu,
    required this.status,
    required this.note,
  });

  factory Absensi.fromJson(Map<String, dynamic> json) => Absensi(
        id: json['id'].toString(),
        guruId: json['guru_id'].toString(),
        namaGuru: json['nama_guru'] ?? '',
        tanggal: json['tanggal'] ?? '',
        waktu: json['waktu'] ?? '',
        status: json['status'] ?? '',
        note: json['note'] ?? '',
      );
}
