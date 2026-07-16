class ExpenseModel {
  final int? id;
  final String
      kategori; // Sewa Kolam, Gaji Pelatih, Listrik, Perawatan Alat, dll
  final String keterangan;
  final double jumlah;
  final DateTime tanggal;

  ExpenseModel({
    this.id,
    required this.kategori,
    required this.keterangan,
    required this.jumlah,
    required this.tanggal,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'kategori': kategori,
      'keterangan': keterangan,
      'jumlah': jumlah,
      'tanggal': tanggal.toIso8601String(),
    };
  }

  factory ExpenseModel.fromMap(Map<String, dynamic> map) {
    return ExpenseModel(
      id: map['id'],
      kategori: map['kategori'] ?? '',
      keterangan: map['keterangan'] ?? '',
      jumlah: (map['jumlah'] ?? 0).toDouble(),
      tanggal: map['tanggal'] != null
          ? DateTime.parse(map['tanggal'])
          : DateTime.now(),
    );
  }
}
