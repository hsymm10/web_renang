import 'package:intl/intl.dart';

class AppConstants {
  static const String appName = 'AquaManage';
  static const String appTagline = 'Manajemen Les Renang Profesional';
  static const String adminPassword = 'admin123';
  static const String adminPin = '1234';

  // Paket Les
  static const List<Map<String, dynamic>> paketLes = [
    {'nama': 'Level 1 - Water Intro', 'harga': 350000, 'durasi': '1 Bulan'},
    {'nama': 'Level 2 - Basic Swimming', 'harga': 400000, 'durasi': '1 Bulan'},
    {'nama': 'Level 3 - Improvement', 'harga': 450000, 'durasi': '1 Bulan'},
    {'nama': 'Level 4 - Advanced', 'harga': 500000, 'durasi': '1 Bulan'},
    {
      'nama': 'Program Anak (Fun Swimming)',
      'harga': 300000,
      'durasi': '1 Bulan',
    },
    {'nama': 'Program Dewasa Pemula', 'harga': 380000, 'durasi': '1 Bulan'},
    {'nama': 'Program Private Intensive', 'harga': 800000, 'durasi': '1 Bulan'},
    {'nama': 'Program Stamina & Fitness', 'harga': 450000, 'durasi': '1 Bulan'},
  ];

  // Metode Pembayaran
  static const List<String> metodePembayaran = [
    'Tunai',
    'Transfer Bank',
    'QRIS',
    'OVO',
    'GoPay',
    'Dana',
  ];

  // Status Pembayaran
  static const String statusLunas = 'Lunas';
  static const String statusBelumLunas = 'Belum Lunas';
  static const String statusTunggakan = 'Tunggakan';

  // Status Siswa
  static const String statusAktif = 'Aktif';
  static const String statusNonAktif = 'Non-Aktif';
  static const String statusCuti = 'Cuti';

  // Frekuensi Latihan
  static const List<String> frekuensiLatihan = [
    '1x / minggu',
    '2x / minggu',
    '3x / minggu',
    '4x / minggu',
    '5x / minggu',
  ];

  // Hari Latihan
  static const List<String> hariLatihan = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  // Jam Latihan
  static const List<String> jamLatihan = [
    '06:00 - 07:00',
    '07:00 - 08:00',
    '08:00 - 09:00',
    '09:00 - 10:00',
    '10:00 - 11:00',
    '15:00 - 16:00',
    '16:00 - 17:00',
    '17:00 - 18:00',
  ];
}

class CurrencyFormatter {
  static final NumberFormat _formatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  static String format(double amount) => _formatter.format(amount);
  static String formatInt(int amount) => _formatter.format(amount);
}

class DateFormatter {
  static String formatDate(DateTime date) {
    return DateFormat('dd MMM yyyy', 'id_ID').format(date);
  }

  static String formatDateTime(DateTime date) {
    return DateFormat('dd MMM yyyy, HH:mm', 'id_ID').format(date);
  }

  static String formatMonth(DateTime date) {
    return DateFormat('MMMM yyyy', 'id_ID').format(date);
  }

  static String formatShortDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  static String formatTime(DateTime date) {
    return DateFormat('HH:mm').format(date);
  }
}
