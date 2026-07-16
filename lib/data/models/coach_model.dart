class CoachModel {
  final int? id;
  final String nama;
  final String noHp;
  final String keahlian;
  final String status; // Aktif, Non-Aktif
  final double gajiPerSesi;

  CoachModel({
    this.id,
    required this.nama,
    required this.noHp,
    required this.keahlian,
    this.status = 'Aktif',
    required this.gajiPerSesi,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama': nama,
      'noHp': noHp,
      'keahlian': keahlian,
      'status': status,
      'gajiPerSesi': gajiPerSesi,
    };
  }

  factory CoachModel.fromMap(Map<String, dynamic> map) {
    return CoachModel(
      id: map['id'],
      nama: map['nama'] ?? '',
      noHp: map['noHp'] ?? '',
      keahlian: map['keahlian'] ?? '',
      status: map['status'] ?? 'Aktif',
      gajiPerSesi: (map['gajiPerSesi'] ?? 0).toDouble(),
    );
  }
}
