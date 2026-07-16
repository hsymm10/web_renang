class ProgressModel {
  final String id;
  final int studentId;
  final String studentName;
  final DateTime tanggalEvaluasi;
  final String periode; // e.g. "Q1 2026", "Q2 2026"
  final String instruktur;

  // Kemampuan Teknik (nilai 1-5)
  final int gayaKraul;
  final int gayaDada;
  final int gayaPunggung;
  final int gayaKupu;
  final int teknikPernafasan;
  final int teknikStart;
  final int teknikBalikan;

  // Kemampuan Fisik (nilai 1-5)
  final int kecepatanRenang;
  final int dayaTahan;
  final int koordinasiGerak;
  final int kelenturanTubuh;

  // Sikap & Perilaku (nilai 1-5)
  final int kedisiplinan;
  final int semangatBelajar;
  final int kerjasamaTim;

  // Catatan
  final String catatanInstruktur;
  final String rekomendasiLatihan;
  final String targetBerikutnya;

  ProgressModel({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.tanggalEvaluasi,
    required this.periode,
    required this.instruktur,
    required this.gayaKraul,
    required this.gayaDada,
    required this.gayaPunggung,
    required this.gayaKupu,
    required this.teknikPernafasan,
    required this.teknikStart,
    required this.teknikBalikan,
    required this.kecepatanRenang,
    required this.dayaTahan,
    required this.koordinasiGerak,
    required this.kelenturanTubuh,
    required this.kedisiplinan,
    required this.semangatBelajar,
    required this.kerjasamaTim,
    required this.catatanInstruktur,
    required this.rekomendasiLatihan,
    required this.targetBerikutnya,
  });

  double get nilaiTeknikRata =>
      (gayaKraul +
          gayaDada +
          gayaPunggung +
          gayaKupu +
          teknikPernafasan +
          teknikStart +
          teknikBalikan) /
      7;

  double get nilaiFisikRata =>
      (kecepatanRenang + dayaTahan + koordinasiGerak + kelenturanTubuh) / 4;

  double get nilaiSikapRata =>
      (kedisiplinan + semangatBelajar + kerjasamaTim) / 3;

  double get nilaiTotal =>
      (nilaiTeknikRata + nilaiFisikRata + nilaiSikapRata) / 3;

  String get predikat {
    final n = nilaiTotal;
    if (n >= 4.5) return 'Sangat Baik';
    if (n >= 3.5) return 'Baik';
    if (n >= 2.5) return 'Cukup';
    if (n >= 1.5) return 'Perlu Perhatian';
    return 'Kurang';
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'studentId': studentId,
      'studentName': studentName,
      'tanggalEvaluasi': tanggalEvaluasi.toIso8601String(),
      'periode': periode,
      'instruktur': instruktur,
      'gayaKraul': gayaKraul,
      'gayaDada': gayaDada,
      'gayaPunggung': gayaPunggung,
      'gayaKupu': gayaKupu,
      'teknikPernafasan': teknikPernafasan,
      'teknikStart': teknikStart,
      'teknikBalikan': teknikBalikan,
      'kecepatanRenang': kecepatanRenang,
      'dayaTahan': dayaTahan,
      'koordinasiGerak': koordinasiGerak,
      'kelenturanTubuh': kelenturanTubuh,
      'kedisiplinan': kedisiplinan,
      'semangatBelajar': semangatBelajar,
      'kerjasamaTim': kerjasamaTim,
      'catatanInstruktur': catatanInstruktur,
      'rekomendasiLatihan': rekomendasiLatihan,
      'targetBerikutnya': targetBerikutnya,
    };
  }

  factory ProgressModel.fromMap(Map<String, dynamic> map) {
    return ProgressModel(
      id: map['id'] ?? '',
      studentId: map['studentId'] ?? 0,
      studentName: map['studentName'] ?? '',
      tanggalEvaluasi: DateTime.parse(map['tanggalEvaluasi']),
      periode: map['periode'] ?? '',
      instruktur: map['instruktur'] ?? '',
      gayaKraul: map['gayaKraul'] ?? 1,
      gayaDada: map['gayaDada'] ?? 1,
      gayaPunggung: map['gayaPunggung'] ?? 1,
      gayaKupu: map['gayaKupu'] ?? 1,
      teknikPernafasan: map['teknikPernafasan'] ?? 1,
      teknikStart: map['teknikStart'] ?? 1,
      teknikBalikan: map['teknikBalikan'] ?? 1,
      kecepatanRenang: map['kecepatanRenang'] ?? 1,
      dayaTahan: map['dayaTahan'] ?? 1,
      koordinasiGerak: map['koordinasiGerak'] ?? 1,
      kelenturanTubuh: map['kelenturanTubuh'] ?? 1,
      kedisiplinan: map['kedisiplinan'] ?? 1,
      semangatBelajar: map['semangatBelajar'] ?? 1,
      kerjasamaTim: map['kerjasamaTim'] ?? 1,
      catatanInstruktur: map['catatanInstruktur'] ?? '',
      rekomendasiLatihan: map['rekomendasiLatihan'] ?? '',
      targetBerikutnya: map['targetBerikutnya'] ?? '',
    );
  }
}
