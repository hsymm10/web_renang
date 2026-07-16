class StudentModel {
  final int? id;
  final String nama;
  final int umur;
  final String namaOrangTua;
  final String noHp;
  final String alamat;
  final String paketLes;
  final double biayaLes;
  final DateTime tanggalDaftar;
  final String statusPembayaran;
  final String statusSiswa;
  final String? frekuensiLatihan;
  final String? hariLatihan;
  final String? jamLatihan;
  final String? catatan;
  final String? foto;
  final int totalSesi;
  final int sesiDigunakan;

  StudentModel({
    this.id,
    required this.nama,
    required this.umur,
    required this.namaOrangTua,
    required this.noHp,
    required this.alamat,
    required this.paketLes,
    required this.biayaLes,
    required this.tanggalDaftar,
    this.statusPembayaran = 'Belum Lunas',
    this.statusSiswa = 'Aktif',
    this.frekuensiLatihan,
    this.hariLatihan,
    this.jamLatihan,
    this.catatan,
    this.foto,
    this.totalSesi = 4,
    this.sesiDigunakan = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama': nama,
      'umur': umur,
      'namaOrangTua': namaOrangTua,
      'noHp': noHp,
      'alamat': alamat,
      'paketLes': paketLes,
      'biayaLes': biayaLes,
      'tanggalDaftar': tanggalDaftar.toIso8601String(),
      'statusPembayaran': statusPembayaran,
      'statusSiswa': statusSiswa,
      'frekuensiLatihan': frekuensiLatihan,
      'hariLatihan': hariLatihan,
      'jamLatihan': jamLatihan,
      'catatan': catatan,
      'foto': foto,
      'totalSesi': totalSesi,
      'sesiDigunakan': sesiDigunakan,
    };
  }

  factory StudentModel.fromMap(Map<String, dynamic> map) {
    return StudentModel(
      id: map['id'],
      nama: map['nama'] ?? '',
      umur: map['umur'] ?? 0,
      namaOrangTua: map['namaOrangTua'] ?? '',
      noHp: map['noHp'] ?? '',
      alamat: map['alamat'] ?? '',
      paketLes: map['paketLes'] ?? '',
      biayaLes: (map['biayaLes'] ?? 0).toDouble(),
      tanggalDaftar: DateTime.parse(map['tanggalDaftar']),
      statusPembayaran: map['statusPembayaran'] ?? 'Belum Lunas',
      statusSiswa: map['statusSiswa'] ?? 'Aktif',
      frekuensiLatihan: map['frekuensiLatihan'],
      hariLatihan: map['hariLatihan'],
      jamLatihan: map['jamLatihan'],
      catatan: map['catatan'],
      foto: map['foto'],
      totalSesi: map['totalSesi'] ?? 4,
      sesiDigunakan: map['sesiDigunakan'] ?? 0,
    );
  }

  StudentModel copyWith({
    int? id,
    String? nama,
    int? umur,
    String? namaOrangTua,
    String? noHp,
    String? alamat,
    String? paketLes,
    double? biayaLes,
    DateTime? tanggalDaftar,
    String? statusPembayaran,
    String? statusSiswa,
    String? frekuensiLatihan,
    String? hariLatihan,
    String? jamLatihan,
    String? catatan,
    String? foto,
    int? totalSesi,
    int? sesiDigunakan,
  }) {
    return StudentModel(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      umur: umur ?? this.umur,
      namaOrangTua: namaOrangTua ?? this.namaOrangTua,
      noHp: noHp ?? this.noHp,
      alamat: alamat ?? this.alamat,
      paketLes: paketLes ?? this.paketLes,
      biayaLes: biayaLes ?? this.biayaLes,
      tanggalDaftar: tanggalDaftar ?? this.tanggalDaftar,
      statusPembayaran: statusPembayaran ?? this.statusPembayaran,
      statusSiswa: statusSiswa ?? this.statusSiswa,
      frekuensiLatihan: frekuensiLatihan ?? this.frekuensiLatihan,
      hariLatihan: hariLatihan ?? this.hariLatihan,
      jamLatihan: jamLatihan ?? this.jamLatihan,
      catatan: catatan ?? this.catatan,
      foto: foto ?? this.foto,
      totalSesi: totalSesi ?? this.totalSesi,
      sesiDigunakan: sesiDigunakan ?? this.sesiDigunakan,
    );
  }
}
