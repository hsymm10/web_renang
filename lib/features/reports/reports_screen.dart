import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../data/repositories/app_provider.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _selectedYear = DateTime.now().year;
  int _selectedMonth = 0; // 0 means 'Semua' (All)
  Map<int, double> _monthlyData = {};
  bool _isLoading = false;

  final ScrollController _monthScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    _monthlyData = await context.read<AppProvider>().getMonthlyIncome(
          _selectedYear,
        );
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.surface,
        title: const Text(
          'Laporan Keuangan',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              onPressed: _printReport,
              icon: const Icon(
                Icons.picture_as_pdf_rounded,
                color: AppColors.primary,
              ),
              tooltip: 'Cetak Laporan',
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primary,
          indicatorWeight: 3,
          labelStyle: const TextStyle(fontWeight: FontWeight.w700),
          tabs: const [
            Tab(text: 'Tahunan'),
            Tab(text: 'Bulanan'),
            Tab(text: 'Statistik'),
          ],
        ),
      ),
      body: Column(
        children: [
          if (_tabController.index != 2) _buildTopHeader(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildYearlyReport(),
                _buildMonthlyReport(),
                _buildStatisticsReport(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopHeader() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          // Styled Year Selector
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildYearButton(Icons.chevron_left_rounded, () {
                  setState(() => _selectedYear--);
                  _loadData();
                }),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      const Text(
                        'Pilih Tahun',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textHint,
                          letterSpacing: 1,
                        ),
                      ),
                      Text(
                        '$_selectedYear',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                _buildYearButton(Icons.chevron_right_rounded, () {
                  setState(() => _selectedYear++);
                  _loadData();
                }),
              ],
            ),
          ),

          // Horizontal Month Pills
          ScrollConfiguration(
            behavior: ScrollConfiguration.of(context).copyWith(
              dragDevices: {
                PointerDeviceKind.touch,
                PointerDeviceKind.mouse,
                PointerDeviceKind.trackpad,
              },
            ),
            child: SingleChildScrollView(
              controller: _monthScrollController,
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _buildMonthPill(0, 'Semua'),
                  ...List.generate(12, (i) {
                    final month = i + 1;
                    final monthName = DateFormat('MMM', 'id_ID').format(
                      DateTime(_selectedYear, month),
                    );
                    return _buildMonthPill(month, monthName);
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthPill(int month, String label) {
    final isSelected = _selectedMonth == month;
    return GestureDetector(
      onTap: () {
        setState(() => _selectedMonth = month);
      },
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary
              : AppColors.primarySurface.withOpacity(0.4),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? AppColors.primary
                : AppColors.primaryLight.withOpacity(0.3),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: isSelected ? Colors.white : AppColors.primary,
          ),
        ),
      ),
    );
  }

  Widget _buildYearButton(IconData icon, VoidCallback onTap) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppColors.primary, size: 24),
        ),
      ),
    );
  }

  Widget _buildYearlyReport() {
    final totalYear = _monthlyData.values.fold(0.0, (sum, v) => sum + v);
    final maxMonth = _monthlyData.entries.isEmpty
        ? null
        : _monthlyData.entries.reduce((a, b) => a.value > b.value ? a : b);

    return _isLoading
        ? const Center(child: CircularProgressIndicator())
        : ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Total card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    const Text(
                      'Total Pemasukan',
                      style: TextStyle(color: Colors.white, fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      CurrencyFormatter.format(totalYear),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tahun $_selectedYear',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Chart
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Grafik Pemasukan Bulanan',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 200,
                      child: BarChart(
                        BarChartData(
                          alignment: BarChartAlignment.spaceAround,
                          maxY: _monthlyData.values.isEmpty
                              ? 1000000
                              : (_monthlyData.values.reduce(
                                    (a, b) => a > b ? a : b,
                                  ) *
                                  1.3),
                          barTouchData: BarTouchData(
                            touchTooltipData: BarTouchTooltipData(
                              getTooltipColor: (_) => AppColors.primaryDark,
                              getTooltipItem: (group, _, rod, __) =>
                                  BarTooltipItem(
                                CurrencyFormatter.format(rod.toY),
                                const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ),
                          titlesData: FlTitlesData(
                            rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            leftTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, _) {
                                  const months = [
                                    'J',
                                    'F',
                                    'M',
                                    'A',
                                    'M',
                                    'J',
                                    'J',
                                    'A',
                                    'S',
                                    'O',
                                    'N',
                                    'D',
                                  ];
                                  final i = value.toInt() - 1;
                                  if (i < 0 || i >= months.length)
                                    return const SizedBox();
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: Text(
                                      months[i],
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          borderData: FlBorderData(show: false),
                          gridData: FlGridData(
                            drawVerticalLine: false,
                            getDrawingHorizontalLine: (_) => const FlLine(
                              color: AppColors.divider,
                              strokeWidth: 1,
                            ),
                          ),
                          barGroups: List.generate(12, (i) {
                            final month = i + 1;
                            final value = _monthlyData[month] ?? 0;
                            final isCurrent = month == DateTime.now().month &&
                                _selectedYear == DateTime.now().year;
                            return BarChartGroupData(
                              x: month,
                              barRods: [
                                BarChartRodData(
                                  toY: value,
                                  gradient: isCurrent
                                      ? AppColors.primaryGradient
                                      : LinearGradient(
                                          colors: [
                                            AppColors.primaryLight.withOpacity(
                                              0.5,
                                            ),
                                            AppColors.primary.withOpacity(0.5),
                                          ],
                                          begin: Alignment.bottomCenter,
                                          end: Alignment.topCenter,
                                        ),
                                  width: 20,
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(6),
                                  ),
                                ),
                              ],
                            );
                          }),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Monthly breakdown
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: List.generate(12, (i) {
                    final month = i + 1;
                    if (_selectedMonth != 0 && _selectedMonth != month) {
                      return const SizedBox.shrink();
                    }
                    final value = _monthlyData[month] ?? 0;
                    final monthName = DateFormat(
                      'MMMM',
                      'id_ID',
                    ).format(DateTime(_selectedYear, month));
                    final isCurrent = month == DateTime.now().month &&
                        _selectedYear == DateTime.now().year;

                    return Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: isCurrent
                                      ? AppColors.primarySurface
                                      : AppColors.background,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Center(
                                  child: Text(
                                    '$month',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: isCurrent
                                          ? AppColors.primary
                                          : AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  monthName,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: isCurrent
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: isCurrent
                                        ? AppColors.textPrimary
                                        : AppColors.textSecondary,
                                  ),
                                ),
                              ),
                              Text(
                                value > 0
                                    ? CurrencyFormatter.format(value)
                                    : '-',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: value > 0
                                      ? AppColors.success
                                      : AppColors.textHint,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (i < 11) const Divider(height: 1, indent: 64),
                      ],
                    );
                  }),
                ),
              ),
            ],
          );
  }

  Widget _buildMonthlyReport() {
    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        final monthPayments = provider.payments.where((p) {
          final matchYear = p.tanggalBayar.year == _selectedYear;
          final matchMonth =
              _selectedMonth == 0 || p.tanggalBayar.month == _selectedMonth;
          return matchYear && matchMonth;
        }).toList();

        final total = monthPayments.fold(0.0, (sum, p) => sum + p.jumlah);
        final title = _selectedMonth == 0
            ? 'Seluruh Transaksi $_selectedYear'
            : '${DateFormat('MMMM', 'id_ID').format(DateTime(_selectedYear, _selectedMonth))} $_selectedYear';

        if (monthPayments.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.payments_outlined,
                    size: 64, color: AppColors.textHint.withOpacity(0.3)),
                const SizedBox(height: 16),
                Text(
                  'Belum ada data di periode ini',
                  style: const TextStyle(color: AppColors.textHint),
                ),
              ],
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: const BoxDecoration(
                      color: AppColors.primarySurface,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(16),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryDark,
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              CurrencyFormatter.format(total),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primaryDark,
                              ),
                            ),
                            Text(
                              '${monthPayments.length} transaksi',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  ...monthPayments.asMap().entries.map((entry) {
                    final i = entry.key;
                    final p = entry.value;
                    return Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      p.studentName,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      '${p.metodePembayaran} • ${DateFormatter.formatDate(p.tanggalBayar)}',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                CurrencyFormatter.format(p.jumlah),
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.success,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (i < monthPayments.length - 1)
                          const Divider(height: 1, indent: 16),
                      ],
                    );
                  }),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatisticsReport() {
    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        final students = provider.students;
        final payments = provider.payments;

        final totalStudents = students.length;
        final activeStudents =
            students.where((s) => s.statusSiswa == 'Aktif').length;
        final paidStudents =
            students.where((s) => s.statusPembayaran == 'Lunas').length;
        final unpaidStudents = students
            .where(
              (s) =>
                  s.statusPembayaran == 'Belum Lunas' &&
                  s.statusSiswa == 'Aktif',
            )
            .length;

        // Package distribution
        final Map<String, int> packageDist = {};
        for (final s in students) {
          packageDist[s.paketLes] = (packageDist[s.paketLes] ?? 0) + 1;
        }

        // Payment method distribution
        final Map<String, int> methodDist = {};
        for (final p in payments) {
          methodDist[p.metodePembayaran] =
              (methodDist[p.metodePembayaran] ?? 0) + 1;
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Student stats
            _buildStatSection(
              title: 'Statistik Siswa',
              children: [
                _buildStatRow(
                  'Total Siswa',
                  '$totalStudents',
                  Icons.people_rounded,
                  AppColors.primary,
                ),
                _buildStatRow(
                  'Siswa Aktif',
                  '$activeStudents',
                  Icons.check_circle_rounded,
                  AppColors.success,
                ),
                _buildStatRow(
                  'Sudah Bayar',
                  '$paidStudents',
                  Icons.payments_rounded,
                  AppColors.info,
                ),
                _buildStatRow(
                  'Belum Bayar',
                  '$unpaidStudents',
                  Icons.warning_rounded,
                  AppColors.warning,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Package distribution
            _buildStatSection(
              title: 'Distribusi Paket Les',
              children: packageDist.entries.map((e) {
                final percentage = totalStudents > 0
                    ? (e.value / totalStudents * 100).toStringAsFixed(0)
                    : '0';
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  e.key,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    value: totalStudents > 0
                                        ? e.value / totalStudents
                                        : 0,
                                    backgroundColor: AppColors.border,
                                    valueColor: const AlwaysStoppedAnimation(
                                      AppColors.primary,
                                    ),
                                    minHeight: 6,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            '${e.value} ($percentage%)',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            // Payment method distribution
            if (methodDist.isNotEmpty)
              _buildStatSection(
                title: 'Metode Pembayaran',
                children: methodDist.entries.map((e) {
                  final total = methodDist.values.fold(0, (sum, v) => sum + v);
                  final percentage = total > 0
                      ? (e.value / total * 100).toStringAsFixed(0)
                      : '0';
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: AppColors.primarySurface,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.credit_card_rounded,
                            color: AppColors.primary,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            e.key,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        Text(
                          '${e.value}x ($percentage%)',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
          ],
        );
      },
    );
  }

  Widget _buildStatSection({
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Future<void> _printReport() async {
    final provider = context.read<AppProvider>();
    final pdf = pw.Document();

    final periodStr = _selectedMonth == 0
        ? 'Tahun $_selectedYear'
        : '${DateFormat('MMMM', 'id_ID').format(DateTime(_selectedYear, _selectedMonth))} $_selectedYear';

    final payments = provider.payments.where((p) {
      final matchYear = p.tanggalBayar.year == _selectedYear;
      final matchMonth =
          _selectedMonth == 0 || p.tanggalBayar.month == _selectedMonth;
      return matchYear && matchMonth;
    }).toList();

    final total = payments.fold(0.0, (sum, p) => sum + p.jumlah);

    // Modern branding colors
    const primaryColor = PdfColor.fromInt(0xFF0077B6);
    const accentColor = PdfColor.fromInt(0xFF00B4D8);
    const darkTextColor = PdfColor.fromInt(0xFF1A2B3C);

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        footer: (pw.Context context) => pw.Container(
          alignment: pw.Alignment.centerRight,
          padding: const pw.EdgeInsets.only(top: 20),
          decoration: const pw.BoxDecoration(
            border: pw.Border(top: pw.BorderSide(color: PdfColors.grey200)),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'AquaManage - Sistem Manajemen Les Renang',
                style:
                    const pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
              ),
              pw.Text(
                'Halaman ${context.pageNumber} dari ${context.pagesCount}',
                style:
                    const pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
              ),
            ],
          ),
        ),
        build: (pw.Context context) {
          return [
            // Branded Header Area
            pw.Container(
              padding:
                  const pw.EdgeInsets.symmetric(vertical: 15, horizontal: 20),
              decoration: pw.BoxDecoration(
                gradient: const pw.LinearGradient(
                  colors: [primaryColor, accentColor],
                  begin: pw.Alignment.topLeft,
                  end: pw.Alignment.bottomRight,
                ),
                borderRadius: pw.BorderRadius.circular(12),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'LAPORAN KEUANGAN',
                        style: pw.TextStyle(
                          color: PdfColors.white,
                          fontSize: 22,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.Text(
                        'AQUAMANAGE SWIMMING ACADEMY',
                        style: const pw.TextStyle(
                          color: PdfColor(1, 1, 1, 0.8),
                          fontSize: 10,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(
                        periodStr.toUpperCase(),
                        style: pw.TextStyle(
                          color: PdfColors.white,
                          fontSize: 14,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.Text(
                        DateFormat('dd MMMM yyyy').format(DateTime.now()),
                        style: const pw.TextStyle(
                          color: PdfColor(1, 1, 1, 0.9),
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 25),

            // Summary Info Cards Row
            pw.Row(
              children: [
                _buildPdfSummaryCard(
                  'Total Pendapatan',
                  CurrencyFormatter.format(total),
                  accentColor,
                ),
                pw.SizedBox(width: 20),
                _buildPdfSummaryCard(
                  'Jumlah Transaksi',
                  '${payments.length} Transaksi',
                  PdfColors.teal600,
                ),
                pw.SizedBox(width: 20),
                _buildPdfSummaryCard(
                  'Status Periode',
                  'Final / Selesai',
                  PdfColors.blue700,
                ),
              ],
            ),
            pw.SizedBox(height: 30),

            // Section Label
            pw.Padding(
              padding: const pw.EdgeInsets.only(left: 2, bottom: 8),
              child: pw.Text(
                'Rincian Transaksi Pembayaran',
                style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                  color: darkTextColor,
                ),
              ),
            ),

            // Styled Data Table
            pw.Table(
              border: pw.TableBorder.all(
                color: PdfColors.grey300,
                width: 0.5,
                style: pw.BorderStyle.solid,
              ),
              columnWidths: {
                0: const pw.FixedColumnWidth(30),
                1: const pw.FlexColumnWidth(3),
                2: const pw.FixedColumnWidth(80),
                3: const pw.FixedColumnWidth(80),
                4: const pw.FlexColumnWidth(2),
              },
              children: [
                // Table Header
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: accentColor),
                  children: [
                    _pdfCell('No', isHeader: true, textColor: PdfColors.white),
                    _pdfCell('Nama Siswa',
                        isHeader: true, textColor: PdfColors.white),
                    _pdfCell('Tanggal',
                        isHeader: true, textColor: PdfColors.white),
                    _pdfCell('Metode',
                        isHeader: true, textColor: PdfColors.white),
                    _pdfCell('Jumlah (IDR)',
                        isHeader: true, textColor: PdfColors.white),
                  ],
                ),
                // Table Rows
                ...payments.asMap().entries.map((entry) {
                  final i = entry.key;
                  final p = entry.value;
                  final isEven = i % 2 == 0;
                  return pw.TableRow(
                    decoration: pw.BoxDecoration(
                      color: isEven
                          ? PdfColors.white
                          : const PdfColor(0.94, 0.97, 1.0, 0.4),
                    ),
                    children: [
                      _pdfCell('${i + 1}', align: pw.Alignment.center),
                      _pdfCell(p.studentName),
                      _pdfCell(DateFormat('dd/MM/yyyy').format(p.tanggalBayar),
                          align: pw.Alignment.center),
                      _pdfCell(p.metodePembayaran, align: pw.Alignment.center),
                      _pdfCell(CurrencyFormatter.format(p.jumlah),
                          align: pw.Alignment.centerRight),
                    ],
                  );
                }),
              ],
            ),

            // Signature / Closing Space
            pw.SizedBox(height: 50),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('Catatan:',
                        style: pw.TextStyle(
                            fontSize: 10, fontWeight: pw.FontWeight.bold)),
                    pw.Text(
                      'Laporan ini dihasilkan secara otomatis oleh sistem.\nSegala bentuk koreksi dapat diajukan ke bagian administrasi.',
                      style: const pw.TextStyle(
                          fontSize: 8, color: PdfColors.grey700),
                    ),
                  ],
                ),
                pw.Column(
                  children: [
                    pw.Text('Admin AquaManage',
                        style: const pw.TextStyle(fontSize: 10)),
                    pw.SizedBox(height: 40),
                    pw.Container(
                      width: 100,
                      decoration: const pw.BoxDecoration(
                        border: pw.Border(
                            bottom: pw.BorderSide(
                                color: PdfColors.black, width: 0.5)),
                      ),
                    ),
                    pw.Text('( ________________ )',
                        style: const pw.TextStyle(fontSize: 10)),
                  ],
                ),
              ],
            ),
          ];
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Laporan_Keuangan_${periodStr.replaceAll(' ', '_')}.pdf',
    );
  }

  pw.Widget _buildPdfSummaryCard(String title, String value, PdfColor color) {
    return pw.Expanded(
      child: pw.Container(
        padding: const pw.EdgeInsets.all(12),
        decoration: pw.BoxDecoration(
          color: PdfColors.white,
          borderRadius: pw.BorderRadius.circular(8),
          border: pw.Border.all(
              color: PdfColor(color.red, color.green, color.blue, 0.3),
              width: 1),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              title,
              style: pw.TextStyle(
                fontSize: 8,
                color: PdfColors.grey700,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.SizedBox(height: 4),
            pw.Text(
              value,
              style: pw.TextStyle(
                fontSize: 12,
                color: color,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  pw.Widget _pdfCell(String text,
      {bool isHeader = false,
      PdfColor textColor = PdfColors.black,
      pw.Alignment align = pw.Alignment.centerLeft}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Align(
        alignment: align,
        child: pw.Text(
          text,
          style: pw.TextStyle(
            fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
            fontSize: isHeader ? 10 : 9,
            color: textColor,
          ),
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, String value, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
