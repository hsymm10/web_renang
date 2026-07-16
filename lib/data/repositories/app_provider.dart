import 'package:flutter/foundation.dart';
import '../models/student_model.dart';
import '../models/payment_model.dart';
import '../models/attendance_model.dart';
import '../models/progress_model.dart';
import '../models/coach_model.dart';
import '../models/expense_model.dart';
import '../models/product_model.dart';
import '../database/database_helper.dart';

class AppProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper();

  // State
  List<StudentModel> _students = [];
  List<PaymentModel> _payments = [];
  List<AttendanceModel> _attendance = [];
  List<ProgressModel> _progress = [];
  List<CoachModel> _coaches = [];
  List<ExpenseModel> _expenses = [];
  List<ProductModel> _products = [];
  List<SaleModel> _sales = [];
  Map<String, dynamic> _dashboardStats = {};
  bool _isLoading = false;
  String _searchQuery = '';
  String _filterStatus = 'Semua';
  bool _isLoggedIn = false;
  bool _initialized = false;

  // Getters
  List<StudentModel> get students => _students;
  List<PaymentModel> get payments => _payments;
  List<AttendanceModel> get attendance => _attendance;
  List<ProgressModel> get progress => _progress;
  List<CoachModel> get coaches => _coaches;
  List<ExpenseModel> get expenses => _expenses;
  List<ProductModel> get products => _products;
  List<SaleModel> get sales => _sales;
  Map<String, dynamic> get dashboardStats => _dashboardStats;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  String get filterStatus => _filterStatus;
  bool get isLoggedIn => _isLoggedIn;

  List<StudentModel> get filteredStudents {
    List<StudentModel> result = _students;

    if (_searchQuery.isNotEmpty) {
      result = result.where((s) {
        return s.nama.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            s.namaOrangTua.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            s.noHp.contains(_searchQuery);
      }).toList();
    }

    if (_filterStatus != 'Semua') {
      if (_filterStatus == 'Aktif' ||
          _filterStatus == 'Non-Aktif' ||
          _filterStatus == 'Cuti') {
        result = result.where((s) => s.statusSiswa == _filterStatus).toList();
      } else {
        result =
            result.where((s) => s.statusPembayaran == _filterStatus).toList();
      }
    }

    return result;
  }

  List<StudentModel> get unpaidStudents => _students
      .where(
        (s) => s.statusPembayaran == 'Belum Lunas' && s.statusSiswa == 'Aktif',
      )
      .toList();

  void login() {
    _isLoggedIn = true;
    notifyListeners();
    loadAll();
  }

  void logout() {
    _isLoggedIn = false;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setFilterStatus(String status) {
    _filterStatus = status;
    notifyListeners();
  }

  Future<void> loadAll() async {
    _isLoading = true;
    notifyListeners();

    try {
      if (!_initialized) {
        await _db.initialize();
        _initialized = true;
      }
      await Future.wait([
        loadStudents(),
        loadPayments(),
        loadAttendance(),
        loadProgress(),
        loadCoaches(),
        loadExpenses(),
        loadProducts(),
        loadSales(),
        loadDashboardStats(),
      ]);
    } catch (e) {
      debugPrint('Error loading data: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadStudents() async {
    _students = await _db.getAllStudents();
    notifyListeners();
  }

  Future<void> loadPayments() async {
    _payments = await _db.getAllPayments();
    notifyListeners();
  }

  Future<void> loadAttendance() async {
    _attendance = await _db.getAllAttendance();
    notifyListeners();
  }

  Future<void> loadProgress() async {
    _progress = await _db.getAllProgress();
    notifyListeners();
  }

  Future<void> loadDashboardStats() async {
    _dashboardStats = await _db.getDashboardStats();
    notifyListeners();
  }

  Future<void> loadCoaches() async {
    _coaches = await _db.getAllCoaches();
    notifyListeners();
  }

  Future<void> loadExpenses() async {
    _expenses = await _db.getAllExpenses();
    notifyListeners();
  }

  Future<void> loadProducts() async {
    _products = await _db.getAllProducts();
    notifyListeners();
  }

  Future<void> loadSales() async {
    _sales = await _db.getAllSales();
    notifyListeners();
  }

  // ==================== STUDENT ====================

  Future<bool> addStudent(StudentModel student) async {
    try {
      await _db.insertStudent(student);
      await loadStudents();
      await loadDashboardStats();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateStudent(StudentModel student) async {
    try {
      await _db.updateStudent(student);
      await loadStudents();
      await loadDashboardStats();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteStudent(int id) async {
    try {
      await _db.deleteStudent(id);
      await loadStudents();
      await loadDashboardStats();
      return true;
    } catch (e) {
      return false;
    }
  }

  // ==================== PAYMENT ====================

  Future<bool> addPayment(PaymentModel payment) async {
    try {
      await _db.insertPayment(payment);
      await loadPayments();
      await loadStudents();
      await loadDashboardStats();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deletePayment(int id) async {
    try {
      await _db.deletePayment(id);
      await loadPayments();
      await loadDashboardStats();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<List<PaymentModel>> getStudentPayments(int studentId) async {
    return await _db.getPaymentsByStudent(studentId);
  }

  Future<Map<int, double>> getMonthlyIncome(int year) async {
    return await _db.getMonthlyIncome(year);
  }

  Future<List<PaymentModel>> getPaymentsByDateRange(
    DateTime start,
    DateTime end,
  ) async {
    return await _db.getPaymentsByDateRange(start, end);
  }

  // ==================== ATTENDANCE ====================

  Future<bool> addAttendance(AttendanceModel attendance) async {
    try {
      await _db.insertAttendance(attendance);
      await loadAttendance();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateAttendance(AttendanceModel attendance) async {
    try {
      await _db.updateAttendance(attendance);
      await loadAttendance();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteAttendance(String id) async {
    try {
      await _db.deleteAttendance(id);
      await loadAttendance();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<List<AttendanceModel>> getAttendanceByStudent(int studentId) async {
    return await _db.getAttendanceByStudent(studentId);
  }

  Future<List<AttendanceModel>> getAttendanceByDate(DateTime date) async {
    return await _db.getAttendanceByDate(date);
  }

  Future<List<AttendanceModel>> getAttendanceByMonth(
      int month, int year) async {
    return await _db.getAttendanceByMonth(month, year);
  }

  Future<Map<String, int>> getAttendanceSummary(
      int studentId, int month, int year) async {
    return await _db.getAttendanceSummaryByStudent(studentId, month, year);
  }

  // ==================== PROGRESS ====================

  Future<bool> addProgress(ProgressModel progress) async {
    try {
      await _db.insertProgress(progress);
      await loadProgress();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateProgress(ProgressModel progress) async {
    try {
      await _db.updateProgress(progress);
      await loadProgress();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteProgress(String id) async {
    try {
      await _db.deleteProgress(id);
      await loadProgress();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<List<ProgressModel>> getStudentProgress(int studentId) async {
    return await _db.getProgressByStudent(studentId);
  }

  Future<ProgressModel?> getLatestProgress(int studentId) async {
    return await _db.getLatestProgressByStudent(studentId);
  }

  // ==================== SETTINGS ====================

  Future<Map<String, String>> getSettings() async {
    return await _db.getAllSettings();
  }

  Future<void> saveSetting(String key, String value) async {
    await _db.setSetting(key, value);
  }

  // ==================== COACHES ====================

  Future<bool> addCoach(CoachModel coach) async {
    try {
      await _db.insertCoach(coach);
      await loadCoaches();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateCoach(CoachModel coach) async {
    try {
      await _db.updateCoach(coach);
      await loadCoaches();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteCoach(int id) async {
    try {
      await _db.deleteCoach(id);
      await loadCoaches();
      return true;
    } catch (e) {
      return false;
    }
  }

  // ==================== EXPENSES ====================

  Future<bool> addExpense(ExpenseModel expense) async {
    try {
      await _db.insertExpense(expense);
      await loadExpenses();
      await loadDashboardStats();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteExpense(int id) async {
    try {
      await _db.deleteExpense(id);
      await loadExpenses();
      await loadDashboardStats();
      return true;
    } catch (e) {
      return false;
    }
  }

  // ==================== PRODUCTS ====================

  Future<bool> addProduct(ProductModel product) async {
    try {
      await _db.insertProduct(product);
      await loadProducts();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateProduct(ProductModel product) async {
    try {
      await _db.updateProduct(product);
      await loadProducts();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteProduct(int id) async {
    try {
      await _db.deleteProduct(id);
      await loadProducts();
      return true;
    } catch (e) {
      return false;
    }
  }

  // ==================== SALES ====================

  Future<bool> addSale(SaleModel sale) async {
    try {
      await _db.insertSale(sale);
      await loadSales();
      await loadProducts();
      await loadDashboardStats();
      return true;
    } catch (e) {
      return false;
    }
  }
}
