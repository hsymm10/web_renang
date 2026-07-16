import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/student_model.dart';
import '../models/payment_model.dart';
import '../models/attendance_model.dart';
import '../models/progress_model.dart';
import '../models/coach_model.dart';
import '../models/expense_model.dart';
import '../models/product_model.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static const String _studentsKey = 'students';
  static const String _paymentsKey = 'payments';
  static const String _attendanceKey = 'attendance';
  static const String _progressKey = 'progress';
  static const String _coachesKey = 'coaches';
  static const String _expensesKey = 'expenses';
  static const String _productsKey = 'products';
  static const String _salesKey = 'sales';
  static const String _settingsKey = 'settings';
  static const String _initializedKey = 'db_initialized_v3';

  SharedPreferences? _prefs;

  Future<SharedPreferences> get prefs async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  Future<void> initialize() async {
    final p = await prefs;
    final initialized = p.getBool(_initializedKey) ?? false;
    if (!initialized) {
      await _insertSampleData();
      await p.setBool(_initializedKey, true);
    }
  }

  // ==================== HELPERS ====================

  Future<List<Map<String, dynamic>>> _getList(String key) async {
    final p = await prefs;
    final raw = p.getString(key);
    if (raw == null) return [];
    final List decoded = jsonDecode(raw);
    return decoded.cast<Map<String, dynamic>>();
  }

  Future<void> _saveList(String key, List<Map<String, dynamic>> list) async {
    final p = await prefs;
    await p.setString(key, jsonEncode(list));
  }

  int _nextId(List<Map<String, dynamic>> list) {
    if (list.isEmpty) return 1;
    final ids = list.map((e) => (e['id'] as int?) ?? 0).toList();
    return ids.reduce((a, b) => a > b ? a : b) + 1;
  }

  // ==================== STUDENT CRUD ====================

  Future<int> insertStudent(StudentModel student) async {
    final list = await _getList(_studentsKey);
    final id = _nextId(list);
    final map = student.toMap();
    map['id'] = id;
    list.add(map);
    await _saveList(_studentsKey, list);
    return id;
  }

  Future<List<StudentModel>> getAllStudents() async {
    final list = await _getList(_studentsKey);
    final students = list.map((m) => StudentModel.fromMap(m)).toList();
    students.sort((a, b) => a.nama.compareTo(b.nama));
    return students;
  }

  Future<List<StudentModel>> getActiveStudents() async {
    final all = await getAllStudents();
    return all.where((s) => s.statusSiswa == 'Aktif').toList();
  }

  Future<StudentModel?> getStudentById(int id) async {
    final all = await getAllStudents();
    try {
      return all.firstWhere((s) => s.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<int> updateStudent(StudentModel student) async {
    final list = await _getList(_studentsKey);
    final idx = list.indexWhere((m) => m['id'] == student.id);
    if (idx == -1) return 0;
    list[idx] = student.toMap();
    await _saveList(_studentsKey, list);
    return 1;
  }

  Future<int> deleteStudent(int id) async {
    final list = await _getList(_studentsKey);
    final before = list.length;
    list.removeWhere((m) => m['id'] == id);
    await _saveList(_studentsKey, list);
    return before - list.length;
  }

  // ==================== PAYMENT CRUD ====================

  Future<int> insertPayment(PaymentModel payment) async {
    final list = await _getList(_paymentsKey);
    final id = _nextId(list);
    final map = payment.toMap();
    map['id'] = id;
    list.add(map);
    await _saveList(_paymentsKey, list);

    // Update student payment status
    final students = await _getList(_studentsKey);
    final idx = students.indexWhere((m) => m['id'] == payment.studentId);
    if (idx != -1) {
      students[idx]['statusPembayaran'] = 'Lunas';
      await _saveList(_studentsKey, students);
    }

    return id;
  }

  Future<List<PaymentModel>> getAllPayments() async {
    final list = await _getList(_paymentsKey);
    final payments = list.map((m) => PaymentModel.fromMap(m)).toList();
    payments.sort((a, b) => b.tanggalBayar.compareTo(a.tanggalBayar));
    return payments;
  }

  Future<List<PaymentModel>> getPaymentsByStudent(int studentId) async {
    final all = await getAllPayments();
    return all.where((p) => p.studentId == studentId).toList();
  }

  Future<List<PaymentModel>> getPaymentsByDateRange(
    DateTime start,
    DateTime end,
  ) async {
    final all = await getAllPayments();
    return all
        .where((p) =>
            p.tanggalBayar
                .isAfter(start.subtract(const Duration(seconds: 1))) &&
            p.tanggalBayar.isBefore(end.add(const Duration(seconds: 1))))
        .toList();
  }

  Future<List<PaymentModel>> getPaymentsByMonth(int month, int year) async {
    final start = DateTime(year, month, 1);
    final end = DateTime(year, month + 1, 0, 23, 59, 59);
    return getPaymentsByDateRange(start, end);
  }

  Future<double> getTotalIncomeByMonth(int month, int year) async {
    final payments = await getPaymentsByMonth(month, year);
    return payments.fold<double>(0.0, (sum, p) => sum + p.jumlah);
  }

  Future<double> getTotalIncomeByYear(int year) async {
    final start = DateTime(year, 1, 1);
    final end = DateTime(year, 12, 31, 23, 59, 59);
    final payments = await getPaymentsByDateRange(start, end);
    return payments.fold<double>(0.0, (sum, p) => sum + p.jumlah);
  }

  Future<Map<int, double>> getMonthlyIncome(int year) async {
    final Map<int, double> data = {};
    for (int m = 1; m <= 12; m++) {
      data[m] = await getTotalIncomeByMonth(m, year);
    }
    return data;
  }

  Future<int> deletePayment(int id) async {
    final list = await _getList(_paymentsKey);
    final before = list.length;
    list.removeWhere((m) => m['id'] == id);
    await _saveList(_paymentsKey, list);
    return before - list.length;
  }

  // ==================== ATTENDANCE CRUD ====================

  Future<String> insertAttendance(AttendanceModel attendance) async {
    final list = await _getList(_attendanceKey);
    final map = attendance.toMap();
    list.add(map);
    await _saveList(_attendanceKey, list);

    // Update student session quota if 'Hadir'
    if (attendance.status == 'Hadir') {
      final students = await _getList(_studentsKey);
      final idx = students.indexWhere((m) => m['id'] == attendance.studentId);
      if (idx != -1) {
        final currentSesi = (students[idx]['sesiDigunakan'] ?? 0) as int;
        students[idx]['sesiDigunakan'] = currentSesi + 1;
        await _saveList(_studentsKey, students);
      }
    }

    return attendance.id;
  }

  Future<List<AttendanceModel>> getAllAttendance() async {
    final list = await _getList(_attendanceKey);
    final result = list.map((m) => AttendanceModel.fromMap(m)).toList();
    result.sort((a, b) => b.tanggal.compareTo(a.tanggal));
    return result;
  }

  Future<List<AttendanceModel>> getAttendanceByStudent(int studentId) async {
    final all = await getAllAttendance();
    return all.where((a) => a.studentId == studentId).toList();
  }

  Future<List<AttendanceModel>> getAttendanceByDate(DateTime date) async {
    final all = await getAllAttendance();
    return all
        .where((a) =>
            a.tanggal.year == date.year &&
            a.tanggal.month == date.month &&
            a.tanggal.day == date.day)
        .toList();
  }

  Future<List<AttendanceModel>> getAttendanceByMonth(
      int month, int year) async {
    final all = await getAllAttendance();
    return all
        .where((a) => a.tanggal.month == month && a.tanggal.year == year)
        .toList();
  }

  Future<Map<String, int>> getAttendanceSummaryByStudent(
      int studentId, int month, int year) async {
    final list = await getAttendanceByStudent(studentId);
    final filtered =
        list.where((a) => a.tanggal.month == month && a.tanggal.year == year);
    final Map<String, int> summary = {
      'Hadir': 0,
      'Izin': 0,
      'Sakit': 0,
      'Alpha': 0,
    };
    for (final a in filtered) {
      summary[a.status] = (summary[a.status] ?? 0) + 1;
    }
    return summary;
  }

  Future<int> deleteAttendance(String id) async {
    final list = await _getList(_attendanceKey);
    final before = list.length;
    list.removeWhere((m) => m['id'] == id);
    await _saveList(_attendanceKey, list);
    return before - list.length;
  }

  Future<void> updateAttendance(AttendanceModel attendance) async {
    final list = await _getList(_attendanceKey);
    final idx = list.indexWhere((m) => m['id'] == attendance.id);
    if (idx != -1) {
      list[idx] = attendance.toMap();
      await _saveList(_attendanceKey, list);
    }
  }

  // ==================== PROGRESS CRUD ====================

  Future<String> insertProgress(ProgressModel progress) async {
    final list = await _getList(_progressKey);
    list.add(progress.toMap());
    await _saveList(_progressKey, list);
    return progress.id;
  }

  Future<List<ProgressModel>> getAllProgress() async {
    final list = await _getList(_progressKey);
    final result = list.map((m) => ProgressModel.fromMap(m)).toList();
    result.sort((a, b) => b.tanggalEvaluasi.compareTo(a.tanggalEvaluasi));
    return result;
  }

  Future<List<ProgressModel>> getProgressByStudent(int studentId) async {
    final all = await getAllProgress();
    return all.where((p) => p.studentId == studentId).toList();
  }

  Future<ProgressModel?> getLatestProgressByStudent(int studentId) async {
    final list = await getProgressByStudent(studentId);
    if (list.isEmpty) return null;
    return list.first;
  }

  Future<void> updateProgress(ProgressModel progress) async {
    final list = await _getList(_progressKey);
    final idx = list.indexWhere((m) => m['id'] == progress.id);
    if (idx != -1) {
      list[idx] = progress.toMap();
      await _saveList(_progressKey, list);
    }
  }

  Future<int> deleteProgress(String id) async {
    final list = await _getList(_progressKey);
    final before = list.length;
    list.removeWhere((m) => m['id'] == id);
    await _saveList(_progressKey, list);
    return before - list.length;
  }

  // ==================== COACH CRUD ====================

  Future<int> insertCoach(CoachModel coach) async {
    final list = await _getList(_coachesKey);
    final id = _nextId(list);
    final map = coach.toMap();
    map['id'] = id;
    list.add(map);
    await _saveList(_coachesKey, list);
    return id;
  }

  Future<List<CoachModel>> getAllCoaches() async {
    final list = await _getList(_coachesKey);
    return list.map((m) => CoachModel.fromMap(m)).toList();
  }

  Future<int> updateCoach(CoachModel coach) async {
    final list = await _getList(_coachesKey);
    final idx = list.indexWhere((m) => m['id'] == coach.id);
    if (idx == -1) return 0;
    list[idx] = coach.toMap();
    await _saveList(_coachesKey, list);
    return 1;
  }

  Future<int> deleteCoach(int id) async {
    final list = await _getList(_coachesKey);
    final before = list.length;
    list.removeWhere((m) => m['id'] == id);
    await _saveList(_coachesKey, list);
    return before - list.length;
  }

  // ==================== EXPENSE CRUD ====================

  Future<int> insertExpense(ExpenseModel expense) async {
    final list = await _getList(_expensesKey);
    final id = _nextId(list);
    final map = expense.toMap();
    map['id'] = id;
    list.add(map);
    await _saveList(_expensesKey, list);
    return id;
  }

  Future<List<ExpenseModel>> getAllExpenses() async {
    final list = await _getList(_expensesKey);
    final expenses = list.map((m) => ExpenseModel.fromMap(m)).toList();
    expenses.sort((a, b) => b.tanggal.compareTo(a.tanggal));
    return expenses;
  }

  Future<List<ExpenseModel>> getExpensesByMonth(int month, int year) async {
    final all = await getAllExpenses();
    return all
        .where((e) => e.tanggal.month == month && e.tanggal.year == year)
        .toList();
  }

  Future<double> getTotalExpenseByMonth(int month, int year) async {
    final expenses = await getExpensesByMonth(month, year);
    return expenses.fold<double>(0.0, (double sum, e) => sum + e.jumlah);
  }

  Future<int> deleteExpense(int id) async {
    final list = await _getList(_expensesKey);
    final before = list.length;
    list.removeWhere((m) => m['id'] == id);
    await _saveList(_expensesKey, list);
    return before - list.length;
  }

  // ==================== PRODUCT CRUD ====================

  Future<int> insertProduct(ProductModel product) async {
    final list = await _getList(_productsKey);
    final id = _nextId(list);
    final map = product.toMap();
    map['id'] = id;
    list.add(map);
    await _saveList(_productsKey, list);
    return id;
  }

  Future<List<ProductModel>> getAllProducts() async {
    final list = await _getList(_productsKey);
    return list.map((m) => ProductModel.fromMap(m)).toList();
  }

  Future<void> updateProduct(ProductModel product) async {
    final list = await _getList(_productsKey);
    final idx = list.indexWhere((m) => m['id'] == product.id);
    if (idx != -1) {
      list[idx] = product.toMap();
      await _saveList(_productsKey, list);
    }
  }

  Future<void> deleteProduct(int id) async {
    final list = await _getList(_productsKey);
    list.removeWhere((m) => m['id'] == id);
    await _saveList(_productsKey, list);
  }

  // ==================== SALES CRUD ====================

  Future<int> insertSale(SaleModel sale) async {
    final list = await _getList(_salesKey);
    final id = _nextId(list);
    final map = sale.toMap();
    map['id'] = id;
    list.add(map);
    await _saveList(_salesKey, list);

    // Update Product Stock
    final products = await _getList(_productsKey);
    final pIdx = products.indexWhere((m) => m['id'] == sale.productId);
    if (pIdx != -1) {
      final currentStock = (products[pIdx]['stok'] ?? 0) as int;
      products[pIdx]['stok'] = currentStock - sale.jumlah;
      await _saveList(_productsKey, products);
    }

    return id;
  }

  Future<List<SaleModel>> getAllSales() async {
    final list = await _getList(_salesKey);
    final sales = list.map((m) => SaleModel.fromMap(m)).toList();
    sales.sort((a, b) => b.tanggal.compareTo(a.tanggal));
    return sales;
  }

  // ==================== SETTINGS ====================

  Future<String?> getSetting(String key) async {
    final p = await prefs;
    final raw = p.getString(_settingsKey);
    if (raw == null) return null;
    final Map<String, dynamic> map = jsonDecode(raw);
    return map[key] as String?;
  }

  Future<void> setSetting(String key, String value) async {
    final p = await prefs;
    final raw = p.getString(_settingsKey);
    final Map<String, dynamic> map = raw != null ? jsonDecode(raw) : {};
    map[key] = value;
    await p.setString(_settingsKey, jsonEncode(map));
  }

  Future<Map<String, String>> getAllSettings() async {
    final p = await prefs;
    final raw = p.getString(_settingsKey);
    if (raw == null) return _defaultSettings();
    final Map<String, dynamic> map = jsonDecode(raw);
    return map.map((k, v) => MapEntry(k, v.toString()));
  }

  Map<String, String> _defaultSettings() {
    return {
      'namaUsaha': 'AquaSwim Academy',
      'alamatUsaha': 'Jl. Kolam Renang No. 1',
      'noHpUsaha': '08123456789',
      'adminPin': '1234',
    };
  }

  // ==================== DASHBOARD STATS ====================

  Future<Map<String, dynamic>> getDashboardStats() async {
    final now = DateTime.now();
    final students = await getAllStudents();

    final activeStudents =
        students.where((s) => s.statusSiswa == 'Aktif').toList();
    final totalStudents = activeStudents.length;
    final unpaidStudents =
        activeStudents.where((s) => s.statusPembayaran == 'Belum Lunas').length;

    final monthlyIncome = await getTotalIncomeByMonth(now.month, now.year);
    final monthlyExpense = await getTotalExpenseByMonth(now.month, now.year);
    final netProfit = monthlyIncome - monthlyExpense;

    final yearlyIncome = await getTotalIncomeByYear(now.year);
    final monthlyData = await getMonthlyIncome(now.year);

    // BI Logic: Popular Packages
    final packageCount = <String, int>{};
    for (var s in activeStudents) {
      packageCount[s.paketLes] = (packageCount[s.paketLes] ?? 0) + 1;
    }
    final popularPackages = packageCount.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    // BI Logic: Retention (New students this month vs total)
    final newStudentsThisMonth = activeStudents
        .where((s) =>
            s.tanggalDaftar.month == now.month &&
            s.tanggalDaftar.year == now.year)
        .length;

    return {
      'totalStudents': totalStudents,
      'unpaidStudents': unpaidStudents,
      'monthlyIncome': monthlyIncome,
      'monthlyExpense': monthlyExpense,
      'netProfit': netProfit,
      'yearlyIncome': yearlyIncome,
      'monthlyData': monthlyData,
      'popularPackages': popularPackages
          .take(5)
          .map((e) => {'name': e.key, 'count': e.value})
          .toList(),
      'newStudentsCount': newStudentsThisMonth,
    };
  }

  // ==================== SAMPLE DATA ====================

  Future<void> _insertSampleData() async {
    final now = DateTime.now();

    final students = [
      StudentModel(
        id: 1,
        nama: 'Budi Santoso',
        umur: 8,
        namaOrangTua: 'Ahmad Santoso',
        noHp: '081234567890',
        alamat: 'Jl. Mawar No. 5, Jakarta',
        paketLes: 'Level 1 - Water Intro',
        biayaLes: 350000,
        tanggalDaftar: DateTime(now.year, now.month, 1),
        statusPembayaran: 'Lunas',
        statusSiswa: 'Aktif',
        frekuensiLatihan: '2x / minggu',
        hariLatihan: 'Senin, Rabu',
        jamLatihan: '08:00 - 09:00',
      ),
      StudentModel(
        id: 2,
        nama: 'Siti Rahayu',
        umur: 10,
        namaOrangTua: 'Budi Rahayu',
        noHp: '082345678901',
        alamat: 'Jl. Melati No. 12, Jakarta',
        paketLes: 'Level 2 - Basic Swimming',
        biayaLes: 400000,
        tanggalDaftar: DateTime(now.year, now.month - 1, 15),
        statusPembayaran: 'Belum Lunas',
        statusSiswa: 'Aktif',
        frekuensiLatihan: '3x / minggu',
        hariLatihan: 'Senin, Rabu, Jumat',
        jamLatihan: '09:00 - 10:00',
      ),
      StudentModel(
        id: 3,
        nama: 'Rizky Pratama',
        umur: 12,
        namaOrangTua: 'Hendra Pratama',
        noHp: '083456789012',
        alamat: 'Jl. Anggrek No. 8, Bekasi',
        paketLes: 'Level 3 - Improvement',
        biayaLes: 450000,
        tanggalDaftar: DateTime(now.year, now.month - 2, 10),
        statusPembayaran: 'Lunas',
        statusSiswa: 'Aktif',
        frekuensiLatihan: '3x / minggu',
        hariLatihan: 'Selasa, Kamis, Sabtu',
        jamLatihan: '07:00 - 08:00',
      ),
      StudentModel(
        id: 4,
        nama: 'Dewi Kusuma',
        umur: 25,
        namaOrangTua: 'Dewi Kusuma',
        noHp: '084567890123',
        alamat: 'Jl. Dahlia No. 3, Depok',
        paketLes: 'Program Dewasa Pemula',
        biayaLes: 380000,
        tanggalDaftar: DateTime(now.year, now.month, 5),
        statusPembayaran: 'Lunas',
        statusSiswa: 'Aktif',
        frekuensiLatihan: '2x / minggu',
        hariLatihan: 'Sabtu, Minggu',
        jamLatihan: '07:00 - 08:00',
      ),
      StudentModel(
        id: 5,
        nama: 'Farhan Hidayat',
        umur: 7,
        namaOrangTua: 'Eko Hidayat',
        noHp: '085678901234',
        alamat: 'Jl. Kenanga No. 20, Tangerang',
        paketLes: 'Program Anak (Fun Swimming)',
        biayaLes: 300000,
        tanggalDaftar: DateTime(now.year, now.month - 1, 20),
        statusPembayaran: 'Belum Lunas',
        statusSiswa: 'Aktif',
        frekuensiLatihan: '2x / minggu',
        hariLatihan: 'Sabtu, Minggu',
        jamLatihan: '09:00 - 10:00',
      ),
      StudentModel(
        id: 6,
        nama: 'Maya Indah',
        umur: 30,
        namaOrangTua: 'Maya Indah',
        noHp: '086789012345',
        alamat: 'Jl. Tulip No. 7, Jakarta Selatan',
        paketLes: 'Program Private Intensive',
        biayaLes: 800000,
        tanggalDaftar: DateTime(now.year, now.month - 3, 1),
        statusPembayaran: 'Lunas',
        statusSiswa: 'Aktif',
        frekuensiLatihan: '3x / minggu',
        hariLatihan: 'Senin, Rabu, Jumat',
        jamLatihan: '06:00 - 07:00',
      ),
    ];

    final studentList = students.map((s) => s.toMap()).toList();
    await _saveList(_studentsKey, studentList);

    final payments = [
      PaymentModel(
        id: 1,
        studentId: 1,
        studentName: 'Budi Santoso',
        jumlah: 350000,
        tanggalBayar: DateTime(now.year, now.month, 2),
        metodePembayaran: 'Transfer Bank',
        keterangan: 'Pembayaran bulan ${now.month}/${now.year}',
        bulanBayar: '${now.month}/${now.year}',
      ),
      PaymentModel(
        id: 2,
        studentId: 3,
        studentName: 'Rizky Pratama',
        jumlah: 450000,
        tanggalBayar: DateTime(now.year, now.month, 3),
        metodePembayaran: 'Tunai',
        keterangan: 'Pembayaran bulan ${now.month}/${now.year}',
        bulanBayar: '${now.month}/${now.year}',
      ),
      PaymentModel(
        id: 3,
        studentId: 4,
        studentName: 'Dewi Kusuma',
        jumlah: 380000,
        tanggalBayar: DateTime(now.year, now.month, 6),
        metodePembayaran: 'QRIS',
        keterangan: 'Pembayaran bulan ${now.month}/${now.year}',
        bulanBayar: '${now.month}/${now.year}',
      ),
      PaymentModel(
        id: 4,
        studentId: 6,
        studentName: 'Maya Indah',
        jumlah: 800000,
        tanggalBayar: DateTime(now.year, now.month, 1),
        metodePembayaran: 'Transfer Bank',
        keterangan: 'Pembayaran bulan ${now.month}/${now.year}',
        bulanBayar: '${now.month}/${now.year}',
      ),
      PaymentModel(
        id: 5,
        studentId: 1,
        studentName: 'Budi Santoso',
        jumlah: 350000,
        tanggalBayar: DateTime(now.year, now.month - 1, 5),
        metodePembayaran: 'Transfer Bank',
        keterangan: 'Pembayaran bulan ${now.month - 1}/${now.year}',
        bulanBayar: '${now.month - 1}/${now.year}',
      ),
      PaymentModel(
        id: 6,
        studentId: 2,
        studentName: 'Siti Rahayu',
        jumlah: 400000,
        tanggalBayar: DateTime(now.year, now.month - 1, 18),
        metodePembayaran: 'Tunai',
        keterangan: 'Pembayaran bulan ${now.month - 1}/${now.year}',
        bulanBayar: '${now.month - 1}/${now.year}',
      ),
    ];

    final paymentList = payments.map((p) => p.toMap()).toList();
    await _saveList(_paymentsKey, paymentList);

    // Sample Coaches
    final coaches = [
      CoachModel(
          id: 1,
          nama: 'Coach Adrian',
          noHp: '0811223344',
          keahlian: 'Butterfly & Freestyle',
          gajiPerSesi: 50000),
      CoachModel(
          id: 2,
          nama: 'Coach Sarah',
          noHp: '0855667788',
          keahlian: 'Kids & Beginners',
          gajiPerSesi: 45000),
    ];
    await _saveList(_coachesKey, coaches.map((c) => c.toMap()).toList());

    // Sample Expenses
    final sampleExpenses = [
      ExpenseModel(
          kategori: 'Sewa Kolam',
          keterangan: 'Januari 2026',
          jumlah: 1500000,
          tanggal: DateTime(now.year, now.month, 1)),
      ExpenseModel(
          kategori: 'Perawatan Alat',
          keterangan: 'Kaporit & Net',
          jumlah: 200000,
          tanggal: DateTime(now.year, now.month, 5)),
    ];
    await _saveList(
        _expensesKey, sampleExpenses.map((e) => e.toMap()).toList());

    // Sample Products
    final sampleProducts = [
      ProductModel(
          nama: 'Kacamata Renang Speedo',
          kategori: 'Aksesori',
          hargaBeli: 85000,
          hargaJual: 125000,
          stok: 10),
      ProductModel(
          nama: 'Topi Renang Silicone',
          kategori: 'Aksesori',
          hargaBeli: 35000,
          hargaJual: 55000,
          stok: 20),
      ProductModel(
          nama: 'Baju Renang Anak Laki',
          kategori: 'Pakaian',
          hargaBeli: 120000,
          hargaJual: 185000,
          stok: 5),
    ];
    await _saveList(
        _productsKey, sampleProducts.map((p) => p.toMap()).toList());

    // Default settings
    final settings = _defaultSettings();
    final p = await prefs;
    await p.setString(_settingsKey, jsonEncode(settings));
  }
}
