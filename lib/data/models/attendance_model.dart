class AttendanceModel {
  final String id;
  final int studentId;
  final String studentName;
  final DateTime tanggal;
  final String status; // 'Hadir', 'Izin', 'Sakit', 'Alpha'
  final String? keterangan;
  final String? instruktur;

  AttendanceModel({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.tanggal,
    required this.status,
    this.keterangan,
    this.instruktur,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'studentId': studentId,
      'studentName': studentName,
      'tanggal': tanggal.toIso8601String(),
      'status': status,
      'keterangan': keterangan,
      'instruktur': instruktur,
    };
  }

  factory AttendanceModel.fromMap(Map<String, dynamic> map) {
    return AttendanceModel(
      id: map['id'] ?? '',
      studentId: map['studentId'] ?? 0,
      studentName: map['studentName'] ?? '',
      tanggal: DateTime.parse(map['tanggal']),
      status: map['status'] ?? 'Hadir',
      keterangan: map['keterangan'],
      instruktur: map['instruktur'],
    );
  }

  AttendanceModel copyWith({
    String? id,
    int? studentId,
    String? studentName,
    DateTime? tanggal,
    String? status,
    String? keterangan,
    String? instruktur,
  }) {
    return AttendanceModel(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      studentName: studentName ?? this.studentName,
      tanggal: tanggal ?? this.tanggal,
      status: status ?? this.status,
      keterangan: keterangan ?? this.keterangan,
      instruktur: instruktur ?? this.instruktur,
    );
  }
}
