class PaymentModel {
  final int? id;
  final int studentId;
  final String studentName;
  final double jumlah;
  final DateTime tanggalBayar;
  final String metodePembayaran;
  final String keterangan;
  final String bulanBayar;
  final String? buktiPembayaran;
  final String status;

  PaymentModel({
    this.id,
    required this.studentId,
    required this.studentName,
    required this.jumlah,
    required this.tanggalBayar,
    required this.metodePembayaran,
    this.keterangan = '',
    required this.bulanBayar,
    this.buktiPembayaran,
    this.status = 'Lunas',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'studentId': studentId,
      'studentName': studentName,
      'jumlah': jumlah,
      'tanggalBayar': tanggalBayar.toIso8601String(),
      'metodePembayaran': metodePembayaran,
      'keterangan': keterangan,
      'bulanBayar': bulanBayar,
      'buktiPembayaran': buktiPembayaran,
      'status': status,
    };
  }

  factory PaymentModel.fromMap(Map<String, dynamic> map) {
    return PaymentModel(
      id: map['id'],
      studentId: map['studentId'] ?? 0,
      studentName: map['studentName'] ?? '',
      jumlah: (map['jumlah'] ?? 0).toDouble(),
      tanggalBayar: DateTime.parse(map['tanggalBayar']),
      metodePembayaran: map['metodePembayaran'] ?? 'Tunai',
      keterangan: map['keterangan'] ?? '',
      bulanBayar: map['bulanBayar'] ?? '',
      buktiPembayaran: map['buktiPembayaran'],
      status: map['status'] ?? 'Lunas',
    );
  }

  PaymentModel copyWith({
    int? id,
    int? studentId,
    String? studentName,
    double? jumlah,
    DateTime? tanggalBayar,
    String? metodePembayaran,
    String? keterangan,
    String? bulanBayar,
    String? buktiPembayaran,
    String? status,
  }) {
    return PaymentModel(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      studentName: studentName ?? this.studentName,
      jumlah: jumlah ?? this.jumlah,
      tanggalBayar: tanggalBayar ?? this.tanggalBayar,
      metodePembayaran: metodePembayaran ?? this.metodePembayaran,
      keterangan: keterangan ?? this.keterangan,
      bulanBayar: bulanBayar ?? this.bulanBayar,
      buktiPembayaran: buktiPembayaran ?? this.buktiPembayaran,
      status: status ?? this.status,
    );
  }
}
