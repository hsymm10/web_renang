import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../data/repositories/app_provider.dart';
import '../../data/models/attendance_model.dart';
import '../../data/models/student_model.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: const Text(
          'Absensi Siswa',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primary,
          indicatorWeight: 3,
          tabs: const [
            Tab(text: 'Input Absensi'),
            Tab(text: 'Rekap Bulanan'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildInputTab(),
          _buildRekapTab(),
        ],
      ),
    );
  }

  Widget _buildInputTab() {
    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        final filteredStudents = provider.students
            .where((s) => s.statusSiswa == 'Aktif')
            .where((s) =>
                _searchQuery.isNotEmpty &&
                s.nama.toLowerCase().contains(_searchQuery.toLowerCase()))
            .toList();

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 80),
          children: [
            // Prominent Input Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                    color: AppColors.primary.withOpacity(0.3), width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.08),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primarySurface,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.person_search_rounded,
                            color: AppColors.primary, size: 24),
                      ),
                      const SizedBox(width: 12),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Input Absensi Siswa',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            'Ketik nama siswa untuk mencatat kehadiran',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _searchController,
                    onChanged: (v) => setState(() => _searchQuery = v),
                    decoration: InputDecoration(
                      labelText: 'Nama Siswa',
                      hintText: 'Cari sesuai nama...',
                      prefixIcon: const Icon(Icons.badge_rounded,
                          color: AppColors.primary),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon:
                                  const Icon(Icons.backspace_rounded, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: AppColors.background,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(
                            color: AppColors.primary, width: 2),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            if (_searchQuery.isEmpty)
              Column(
                children: [
                  const SizedBox(height: 40),
                  Icon(Icons.keyboard_alt_outlined,
                      size: 64, color: AppColors.textHint.withOpacity(0.3)),
                  const SizedBox(height: 16),
                  const Text(
                    'Mulai mengetik nama siswa...',
                    style: TextStyle(
                      color: AppColors.textHint,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              )
            else if (filteredStudents.isEmpty)
              _buildEmptyState(
                icon: Icons.person_off_rounded,
                title: 'Siswa tidak ditemukan',
                subtitle: 'Pastikan nama yang diketik benar',
              )
            else
              ...filteredStudents.map(
                  (student) => _buildStudentAttendanceCard(student, provider)),
          ],
        );
      },
    );
  }

  Widget _buildStudentAttendanceCard(
      StudentModel student, AppProvider provider) {
    return FutureBuilder<List<AttendanceModel>>(
      future: provider.getAttendanceByStudent(student.id!),
      builder: (context, snapshot) {
        final allAttendance = snapshot.data ?? [];
        final now = DateTime.now();
        final thisMonth = allAttendance
            .where((a) =>
                a.tanggal.month == now.month && a.tanggal.year == now.year)
            .toList();

        final hadirCount = thisMonth.where((a) => a.status == 'Hadir').length;
        final totalCount = thisMonth.length;
        final pct =
            totalCount > 0 ? (hadirCount / totalCount * 100).round() : 0;

        return GestureDetector(
          onTap: () => _showStudentAttendanceDetail(context, student, provider),
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      // Avatar
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Center(
                          child: Text(
                            student.nama[0].toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Info
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              student.nama,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              student.paketLes,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.primary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.confirmation_num_rounded,
                                    size: 12, color: AppColors.primary),
                                const SizedBox(width: 4),
                                Text(
                                  'Sesi: ${student.sesiDigunakan}/${student.totalSesi}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                const Icon(Icons.calendar_month_rounded,
                                    size: 12, color: AppColors.textHint),
                                const SizedBox(width: 4),
                                Text(
                                  '$totalCount kali',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value:
                                    student.sesiDigunakan / student.totalSesi,
                                backgroundColor: AppColors.primarySurface,
                                valueColor: const AlwaysStoppedAnimation(
                                    AppColors.primary),
                                minHeight: 4,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Kehadiran badge
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: _pctColor(pct).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '$pct%',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: _pctColor(pct),
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Kehadiran',
                            style: TextStyle(
                              fontSize: 10,
                              color: AppColors.textHint,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.chevron_right_rounded,
                          color: AppColors.textHint),
                    ],
                  ),
                ),
                // Quick action buttons
                Container(
                  decoration: const BoxDecoration(
                    color: AppColors.background,
                    borderRadius:
                        BorderRadius.vertical(bottom: Radius.circular(16)),
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  child: Row(
                    children: [
                      const Icon(Icons.add_circle_outline_rounded,
                          size: 14, color: AppColors.primary),
                      const SizedBox(width: 6),
                      const Text(
                        'Tap untuk input absensi',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Spacer(),
                      // Mini summary
                      _miniStatusDot('H', hadirCount, AppColors.success),
                      const SizedBox(width: 6),
                      _miniStatusDot(
                          'I',
                          thisMonth.where((a) => a.status == 'Izin').length,
                          AppColors.info),
                      const SizedBox(width: 6),
                      _miniStatusDot(
                          'S',
                          thisMonth.where((a) => a.status == 'Sakit').length,
                          AppColors.warning),
                      const SizedBox(width: 6),
                      _miniStatusDot(
                          'A',
                          thisMonth.where((a) => a.status == 'Alpha').length,
                          AppColors.error),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _miniStatusDot(String label, int count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        '$label:$count',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }

  Color _pctColor(int pct) {
    if (pct >= 80) return AppColors.success;
    if (pct >= 60) return AppColors.warning;
    return AppColors.error;
  }

  void _showStudentAttendanceDetail(
      BuildContext context, StudentModel student, AppProvider provider) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _StudentAttendanceSheet(
        student: student,
        provider: provider,
      ),
    ).then((_) => setState(() {}));
  }

  Widget _buildRekapTab() {
    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        final students = provider.students
            .where((s) => s.statusSiswa == 'Aktif')
            .where((s) =>
                _searchQuery.isEmpty ||
                s.nama.toLowerCase().contains(_searchQuery.toLowerCase()))
            .toList();
        final now = DateTime.now();

        if (students.isEmpty) {
          return _buildEmptyState(
            icon: Icons.bar_chart_rounded,
            title: 'Tidak ada data',
            subtitle: 'Belum ada siswa aktif',
          );
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
          children: [
            // Search Bar for Rekap
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: TextField(
                controller: _searchController,
                onChanged: (v) => setState(() => _searchQuery = v),
                decoration: InputDecoration(
                  hintText: 'Cari nama siswa...',
                  prefixIcon: const Icon(Icons.search_rounded,
                      color: AppColors.textHint),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded,
                              color: AppColors.textHint),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: AppColors.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
              ),
            ),
            // Month header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_month_rounded,
                      color: Colors.white, size: 28),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DateFormat('MMMM yyyy', 'id_ID').format(now),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Rekap Kehadiran Bulan Ini',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.85),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ...students
                .map((student) => _buildRekapCard(student, provider, now)),
          ],
        );
      },
    );
  }

  Widget _buildRekapCard(
      StudentModel student, AppProvider provider, DateTime now) {
    return FutureBuilder<Map<String, int>>(
      future: provider.getAttendanceSummary(student.id!, now.month, now.year),
      builder: (context, snapshot) {
        final summary =
            snapshot.data ?? {'Hadir': 0, 'Izin': 0, 'Sakit': 0, 'Alpha': 0};
        final total = summary.values.fold(0, (a, b) => a + b);
        final hadir = summary['Hadir'] ?? 0;
        final pct = total > 0 ? (hadir / total * 100).round() : 0;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        student.nama[0].toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          student.nama,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          '$total pertemuan tercatat',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Percentage circle
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: _pctColor(pct), width: 3),
                    ),
                    child: Center(
                      child: Text(
                        '$pct%',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: _pctColor(pct),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Status bars
              Row(
                children: [
                  _buildStatusBar(
                      'Hadir', summary['Hadir'] ?? 0, total, AppColors.success),
                  const SizedBox(width: 8),
                  _buildStatusBar(
                      'Izin', summary['Izin'] ?? 0, total, AppColors.info),
                  const SizedBox(width: 8),
                  _buildStatusBar(
                      'Sakit', summary['Sakit'] ?? 0, total, AppColors.warning),
                  const SizedBox(width: 8),
                  _buildStatusBar(
                      'Alpha', summary['Alpha'] ?? 0, total, AppColors.error),
                ],
              ),
              if (total > 0) ...[
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: hadir / total,
                    backgroundColor: AppColors.error.withOpacity(0.15),
                    valueColor: AlwaysStoppedAnimation(_pctColor(pct)),
                    minHeight: 8,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatusBar(String label, int count, int total, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Text(
              '$count',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.primarySurface,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(icon, size: 40, color: AppColors.primary),
          ),
          const SizedBox(height: 16),
          Text(title,
              style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary)),
          const SizedBox(height: 6),
          Text(subtitle,
              style: const TextStyle(
                  fontSize: 13, color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

// ==================== STUDENT ATTENDANCE SHEET ====================

class _StudentAttendanceSheet extends StatefulWidget {
  final StudentModel student;
  final AppProvider provider;

  const _StudentAttendanceSheet({
    required this.student,
    required this.provider,
  });

  @override
  State<_StudentAttendanceSheet> createState() =>
      _StudentAttendanceSheetState();
}

class _StudentAttendanceSheetState extends State<_StudentAttendanceSheet> {
  DateTime _selectedDate = DateTime.now();
  String _selectedStatus = 'Hadir';
  String _instruktur = '';
  String _keterangan = '';
  List<AttendanceModel> _history = [];
  bool _isLoading = false;

  final _instrukturController = TextEditingController();
  final _keteranganController = TextEditingController();

  final List<Map<String, dynamic>> _statuses = [
    {
      'label': 'Hadir',
      'icon': Icons.check_circle_rounded,
      'color': AppColors.success
    },
    {'label': 'Izin', 'icon': Icons.info_rounded, 'color': AppColors.info},
    {
      'label': 'Sakit',
      'icon': Icons.local_hospital_rounded,
      'color': AppColors.warning
    },
    {'label': 'Alpha', 'icon': Icons.cancel_rounded, 'color': AppColors.error},
  ];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  @override
  void dispose() {
    _instrukturController.dispose();
    _keteranganController.dispose();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    setState(() => _isLoading = true);
    _history = await widget.provider.getAttendanceByStudent(widget.student.id!);
    setState(() => _isLoading = false);
  }

  Future<void> _saveAttendance() async {
    // Check if already exists for this date
    final existing = _history
        .where((a) =>
            a.tanggal.year == _selectedDate.year &&
            a.tanggal.month == _selectedDate.month &&
            a.tanggal.day == _selectedDate.day)
        .toList();

    bool success;
    if (existing.isNotEmpty) {
      success = await widget.provider.updateAttendance(
        existing.first.copyWith(
          status: _selectedStatus,
          instruktur: _instrukturController.text.trim().isNotEmpty
              ? _instrukturController.text.trim()
              : null,
          keterangan: _keteranganController.text.trim().isNotEmpty
              ? _keteranganController.text.trim()
              : null,
        ),
      );
    } else {
      success = await widget.provider.addAttendance(
        AttendanceModel(
          id: const Uuid().v4(),
          studentId: widget.student.id!,
          studentName: widget.student.nama,
          tanggal: _selectedDate,
          status: _selectedStatus,
          instruktur: _instrukturController.text.trim().isNotEmpty
              ? _instrukturController.text.trim()
              : null,
          keterangan: _keteranganController.text.trim().isNotEmpty
              ? _keteranganController.text.trim()
              : null,
        ),
      );
    }

    if (success) {
      await _loadHistory();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Absensi ${widget.student.nama} berhasil disimpan'),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Check if today already has attendance
    final todayRecord = _history
        .where((a) =>
            a.tanggal.year == _selectedDate.year &&
            a.tanggal.month == _selectedDate.month &&
            a.tanggal.day == _selectedDate.day)
        .toList();

    if (todayRecord.isNotEmpty && _selectedStatus != todayRecord.first.status) {
      // Pre-fill existing status
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _selectedStatus = todayRecord.first.status);
      });
    }

    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (context, scrollController) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            // Handle
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // Header
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        widget.student.nama[0].toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.student.nama,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          widget.student.paketLes,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Sisa Kuota: ${widget.student.totalSesi - widget.student.sesiDigunakan} Sesi',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.all(16),
                children: [
                  // Input Form Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.primarySurface,
                      borderRadius: BorderRadius.circular(16),
                      border:
                          Border.all(color: AppColors.primary.withOpacity(0.2)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.edit_calendar_rounded,
                                color: AppColors.primary, size: 18),
                            SizedBox(width: 8),
                            Text(
                              'Input Absensi',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // Date picker
                        GestureDetector(
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: _selectedDate,
                              firstDate: DateTime(2024),
                              lastDate: DateTime.now(),
                              builder: (context, child) => Theme(
                                data: Theme.of(context).copyWith(
                                  colorScheme: const ColorScheme.light(
                                      primary: AppColors.primary),
                                ),
                                child: child!,
                              ),
                            );
                            if (picked != null) {
                              setState(() => _selectedDate = picked);
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 12),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.calendar_today_rounded,
                                    color: AppColors.primary, size: 18),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    DateFormat('EEEE, dd MMMM yyyy', 'id_ID')
                                        .format(_selectedDate),
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                                const Icon(Icons.arrow_drop_down_rounded,
                                    color: AppColors.textHint),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Status selector
                        const Text(
                          'Status Kehadiran',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: _statuses.map((s) {
                            final isSelected = _selectedStatus == s['label'];
                            final color = s['color'] as Color;
                            return Expanded(
                              child: GestureDetector(
                                onTap: () => setState(
                                    () => _selectedStatus = s['label']),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 150),
                                  margin:
                                      const EdgeInsets.symmetric(horizontal: 3),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 10),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? color
                                        : color.withOpacity(0.08),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: isSelected
                                          ? color
                                          : color.withOpacity(0.3),
                                      width: isSelected ? 2 : 1,
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      Icon(
                                        s['icon'] as IconData,
                                        color:
                                            isSelected ? Colors.white : color,
                                        size: 20,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        s['label'] as String,
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          color:
                                              isSelected ? Colors.white : color,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 12),

                        // Instruktur
                        TextField(
                          controller: _instrukturController,
                          decoration: InputDecoration(
                            labelText: 'Instruktur (opsional)',
                            prefixIcon: const Icon(Icons.person_rounded,
                                color: AppColors.textHint, size: 18),
                            filled: true,
                            fillColor: AppColors.surface,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide:
                                  const BorderSide(color: AppColors.border),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide:
                                  const BorderSide(color: AppColors.border),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 10),
                          ),
                        ),
                        const SizedBox(height: 10),

                        // Keterangan
                        TextField(
                          controller: _keteranganController,
                          maxLines: 2,
                          decoration: InputDecoration(
                            labelText: 'Keterangan (opsional)',
                            prefixIcon: const Icon(Icons.note_rounded,
                                color: AppColors.textHint, size: 18),
                            filled: true,
                            fillColor: AppColors.surface,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide:
                                  const BorderSide(color: AppColors.border),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide:
                                  const BorderSide(color: AppColors.border),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 10),
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Save button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _saveAttendance,
                            icon: const Icon(Icons.save_rounded,
                                color: Colors.white, size: 18),
                            label: Text(
                              todayRecord.isNotEmpty
                                  ? 'Update Absensi'
                                  : 'Simpan Absensi',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // History
                  Row(
                    children: [
                      const Text(
                        'Riwayat Absensi',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primarySurface,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${_history.length} data',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  if (_isLoading)
                    const Center(child: CircularProgressIndicator())
                  else if (_history.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Center(
                        child: Text(
                          'Belum ada riwayat absensi',
                          style: TextStyle(color: AppColors.textHint),
                        ),
                      ),
                    )
                  else
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        children: _history.asMap().entries.map((entry) {
                          final idx = entry.key;
                          final a = entry.value;
                          final statusColors = {
                            'Hadir': AppColors.success,
                            'Izin': AppColors.info,
                            'Sakit': AppColors.warning,
                            'Alpha': AppColors.error,
                          };
                          final statusIcons = {
                            'Hadir': Icons.check_circle_rounded,
                            'Izin': Icons.info_rounded,
                            'Sakit': Icons.local_hospital_rounded,
                            'Alpha': Icons.cancel_rounded,
                          };
                          final color =
                              statusColors[a.status] ?? AppColors.primary;

                          return Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 10),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        color: color.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Icon(
                                        statusIcons[a.status] ?? Icons.circle,
                                        color: color,
                                        size: 18,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            DateFormat('EEEE, dd MMM yyyy',
                                                    'id_ID')
                                                .format(a.tanggal),
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                          if (a.instruktur != null ||
                                              a.keterangan != null)
                                            Text(
                                              [
                                                if (a.instruktur != null)
                                                  a.instruktur!,
                                                if (a.keterangan != null)
                                                  a.keterangan!,
                                              ].join(' • '),
                                              style: const TextStyle(
                                                fontSize: 11,
                                                color: AppColors.textSecondary,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: color.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        a.status,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: color,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    GestureDetector(
                                      onTap: () async {
                                        final confirm = await showDialog<bool>(
                                          context: context,
                                          builder: (ctx) => AlertDialog(
                                            title: const Text('Hapus Absensi'),
                                            content: const Text(
                                                'Yakin hapus data ini?'),
                                            actions: [
                                              TextButton(
                                                onPressed: () =>
                                                    Navigator.pop(ctx, false),
                                                child: const Text('Batal'),
                                              ),
                                              ElevatedButton(
                                                onPressed: () =>
                                                    Navigator.pop(ctx, true),
                                                style: ElevatedButton.styleFrom(
                                                    backgroundColor:
                                                        AppColors.error),
                                                child: const Text('Hapus',
                                                    style: TextStyle(
                                                        color: Colors.white)),
                                              ),
                                            ],
                                          ),
                                        );
                                        if (confirm == true) {
                                          await widget.provider
                                              .deleteAttendance(a.id);
                                          await _loadHistory();
                                        }
                                      },
                                      child: const Icon(
                                        Icons.delete_outline_rounded,
                                        color: AppColors.error,
                                        size: 18,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (idx < _history.length - 1)
                                const Divider(height: 1, indent: 60),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
