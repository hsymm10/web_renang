import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../data/repositories/app_provider.dart';
import '../../data/models/progress_model.dart';
import '../../data/models/student_model.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});
  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  final _searchController = TextEditingController();
  final ScrollController _horizontalController = ScrollController();
  String _searchQuery = '';
  String? _selectedPackage;

  @override
  void dispose() {
    _searchController.dispose();
    _horizontalController.dispose();
    super.dispose();
  }

  Color _predikatColor(String p) {
    switch (p) {
      case 'Sangat Baik':
        return AppColors.success;
      case 'Baik':
        return AppColors.primary;
      case 'Cukup':
        return AppColors.warning;
      case 'Perlu Perhatian':
        return AppColors.secondary;
      default:
        return AppColors.error;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Perkembangan Siswa',
            style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: Consumer<AppProvider>(
        builder: (context, provider, _) {
          final activeStudents =
              provider.students.where((s) => s.statusSiswa == 'Aktif').toList();

          if (activeStudents.isEmpty) {
            return Center(
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                            color: AppColors.primarySurface,
                            borderRadius: BorderRadius.circular(20)),
                        child: const Icon(Icons.trending_up_rounded,
                            size: 40, color: AppColors.primary)),
                    const SizedBox(height: 16),
                    const Text('Belum ada siswa aktif',
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary)),
                  ]),
            );
          }

          // Group by package
          final packages =
              AppConstants.paketLes.map((p) => p['nama'] as String).toList();

          final currentPackage =
              _selectedPackage ?? (packages.isNotEmpty ? packages.first : null);

          final studentsFiltered = activeStudents
              .where((s) => s.paketLes == currentPackage)
              .where((s) =>
                  _searchQuery.isEmpty ||
                  s.nama.toLowerCase().contains(_searchQuery.toLowerCase()))
              .toList();

          return Column(
            children: [
              // Styled Search & Level Filter
              _buildTopHeader(activeStudents, packages),

              Expanded(
                child: studentsFiltered.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.person_off_rounded,
                                size: 64,
                                color: AppColors.textHint.withOpacity(0.3)),
                            const SizedBox(height: 16),
                            Text(
                              _searchQuery.isEmpty
                                  ? 'Belum ada siswa di level ini'
                                  : 'Siswa tidak ditemukan',
                              style: const TextStyle(
                                color: AppColors.textHint,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 20, 16, 120),
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 400,
                          mainAxisExtent: 220,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                        ),
                        itemCount: studentsFiltered.length,
                        itemBuilder: (context, index) {
                          final student = studentsFiltered[index];
                          final progressList = provider.progress
                              .where((p) => p.studentId == student.id)
                              .toList();
                          return _buildCompactStudentCard(
                              context, student, progressList, provider);
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTopHeader(List<StudentModel> students, List<String> packages) {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          // Styled Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Container(
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (v) => setState(() => _searchQuery = v),
                decoration: InputDecoration(
                  hintText: 'Cari nama siswa...',
                  prefixIcon: const Icon(Icons.search_rounded,
                      color: AppColors.textHint, size: 22),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded,
                              color: AppColors.textHint, size: 20),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: AppColors.background,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                ),
              ),
            ),
          ),
          // Horizontal Level Pills
          ScrollConfiguration(
            behavior: ScrollConfiguration.of(context).copyWith(
              dragDevices: {
                PointerDeviceKind.touch,
                PointerDeviceKind.mouse,
                PointerDeviceKind.trackpad,
              },
            ),
            child: SingleChildScrollView(
              controller: _horizontalController,
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: packages.asMap().entries.map((entry) {
                  final idx = entry.key;
                  final name = entry.value;
                  final count =
                      students.where((s) => s.paketLes == name).length;
                  return _buildLevelButton(name, count, idx);
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLevelButton(String name, int count, int index) {
    final isSelected = _selectedPackage == name;
    return GestureDetector(
      onTap: () {
        setState(() => _selectedPackage = name);
      },
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary
              : AppColors.primarySurface.withOpacity(0.4),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? AppColors.primary
                : AppColors.primaryLight.withOpacity(0.5),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? AppColors.primary.withOpacity(0.2)
                  : Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(Icons.waves_rounded,
                size: 18,
                color: isSelected ? Colors.white : AppColors.primaryDark),
            const SizedBox(width: 8),
            Text(
              name,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: isSelected ? Colors.white : AppColors.primaryDark,
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.white.withOpacity(0.2)
                    : AppColors.primary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompactStudentCard(BuildContext context, StudentModel student,
      List<ProgressModel> progressList, AppProvider provider) {
    final latest = progressList.isNotEmpty ? progressList.first : null;
    final color =
        latest != null ? _predikatColor(latest.predikat) : AppColors.textHint;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      student.nama.isNotEmpty
                          ? student.nama[0].toUpperCase()
                          : '?',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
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
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${progressList.length} Laporan',
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (latest != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              margin: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.05),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    latest.predikat,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded,
                          size: 12, color: Color(0xFFFFD166)),
                      const SizedBox(width: 2),
                      Text(
                        latest.nilaiTotal.toStringAsFixed(1),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AddProgressScreen(student: student),
                      ),
                    ).then((_) => provider.loadProgress()),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: AppColors.primary.withOpacity(0.2)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.add_circle_outline_rounded,
                              size: 16, color: AppColors.primary),
                          const SizedBox(width: 6),
                          Text(
                            'Tambah',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: InkWell(
                    onTap: () => _showProgressHistory(
                        context, student, progressList, provider),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.history_rounded,
                              size: 16, color: AppColors.textSecondary),
                          const SizedBox(width: 6),
                          Text(
                            'Riwayat',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showProgressHistory(BuildContext context, StudentModel student,
      List<ProgressModel> progressList, AppProvider provider) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _ProgressHistorySheet(
          student: student, progressList: progressList, provider: provider),
    ).then((_) => setState(() {}));
  }
}

// ==================== HISTORY SHEET ====================

class _ProgressHistorySheet extends StatelessWidget {
  final StudentModel student;
  final List<ProgressModel> progressList;
  final AppProvider provider;

  const _ProgressHistorySheet(
      {required this.student,
      required this.progressList,
      required this.provider});

  Color _predikatColor(String p) {
    switch (p) {
      case 'Sangat Baik':
        return AppColors.success;
      case 'Baik':
        return AppColors.primary;
      case 'Cukup':
        return AppColors.warning;
      case 'Perlu Perhatian':
        return AppColors.secondary;
      default:
        return AppColors.error;
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.88,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (context, scrollController) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(children: [
          Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2))),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
            child: Row(children: [
              Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(11)),
                  child: Center(
                      child: Text(student.nama[0].toUpperCase(),
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 16)))),
              const SizedBox(width: 10),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(student.nama,
                        style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary)),
                    Text('${progressList.length} laporan evaluasi',
                        style: const TextStyle(
                            fontSize: 11, color: AppColors.textSecondary)),
                  ])),
              IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded)),
            ]),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.builder(
              controller: scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: progressList.length,
              itemBuilder: (context, index) =>
                  _buildHistoryCard(context, progressList[index]),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _buildHistoryCard(BuildContext context, ProgressModel progress) {
    final color = _predikatColor(progress.predikat);
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(children: [
        // Card header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.06),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            border: Border(bottom: BorderSide(color: color.withOpacity(0.15))),
          ),
          child: Row(children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10)),
              child: Icon(Icons.assignment_turned_in_rounded,
                  color: color, size: 18),
            ),
            const SizedBox(width: 10),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(progress.periode,
                      style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary)),
                  Text(
                      '${progress.instruktur} • ${DateFormat('dd MMM yyyy', 'id_ID').format(progress.tanggalEvaluasi)}',
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.textSecondary)),
                ])),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20)),
              child: Text(progress.predikat,
                  style: TextStyle(
                      fontSize: 11, fontWeight: FontWeight.w700, color: color)),
            ),
          ]),
        ),

        // Scores row
        Padding(
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            _scoreItem('Teknik', progress.nilaiTeknikRata, AppColors.primary),
            _divider(),
            _scoreItem('Fisik', progress.nilaiFisikRata, AppColors.success),
            _divider(),
            _scoreItem(
                'Sikap', progress.nilaiSikapRata, const Color(0xFFF4A261)),
            _divider(),
            _scoreItem('Total', progress.nilaiTotal, color, bold: true),
          ]),
        ),

        // Stars preview
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
          child: Column(children: [
            _starRow('Gaya Kraul', progress.gayaKraul),
            _starRow('Gaya Dada', progress.gayaDada),
            _starRow('Daya Tahan', progress.dayaTahan),
            _starRow('Kedisiplinan', progress.kedisiplinan),
          ]),
        ),

        // Actions
        Container(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
          child: Column(
            children: [
              Row(children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _printPdf(context, progress),
                    icon: const Icon(Icons.picture_as_pdf_rounded,
                        size: 15, color: Colors.white),
                    label: const Text('Cetak Rapor',
                        style: TextStyle(color: Colors.white, fontSize: 13)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _printCertificate(context, progress),
                    icon: const Icon(Icons.workspace_premium_rounded,
                        size: 15, color: Colors.white),
                    label: const Text('Sertifikat',
                        style: TextStyle(color: Colors.white, fontSize: 13)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFFB703),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
              ]),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => AddProgressScreen(
                                student: student,
                                existing: progress))).then((_) {
                      provider.loadProgress();
                      Navigator.pop(context);
                    }),
                    icon: const Icon(Icons.edit_rounded, size: 15),
                    label: const Text('Edit Laporan',
                        style: TextStyle(fontSize: 13)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () async {
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                        title: const Text('Hapus Laporan'),
                        content:
                            const Text('Yakin ingin menghapus laporan ini?'),
                        actions: [
                          TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: const Text('Batal')),
                          ElevatedButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.error),
                            child: const Text('Hapus',
                                style: TextStyle(color: Colors.white)),
                          ),
                        ],
                      ),
                    );
                    if (confirmed == true) {
                      await provider.deleteProgress(progress.id);
                      if (context.mounted) Navigator.pop(context);
                    }
                  },
                  icon: const Icon(Icons.delete_outline_rounded,
                      color: AppColors.error),
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.error.withOpacity(0.08),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ]),
            ],
          ),
        ),
      ]),
    );
  }

  Future<void> _printCertificate(
      BuildContext context, ProgressModel progress) async {
    final pdf = pw.Document();

    // Premium Color Palette
    final gold = PdfColor.fromHex('#C5A059');
    final darkBlue = PdfColor.fromHex('#1B263B');
    final cream = PdfColor.fromHex('#FDFBF7');

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4.landscape,
        build: (pw.Context ctx) => pw.FullPage(
          ignoreMargins: true,
          child: pw.Container(
            color: cream,
            child: pw.Stack(
              children: [
                // 1. Elegant Border Frame
                pw.Container(
                  margin: const pw.EdgeInsets.all(20),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: gold, width: 4),
                  ),
                ),
                pw.Container(
                  margin: const pw.EdgeInsets.all(28),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: darkBlue, width: 1.5),
                  ),
                ),

                // 2. Corner Ornaments (Using shapes instead of missing font icons)
                _buildCornerOrnament(top: 35, left: 35, color: gold),
                _buildCornerOrnament(top: 35, right: 35, color: gold),
                _buildCornerOrnament(bottom: 35, left: 35, color: gold),
                _buildCornerOrnament(bottom: 35, right: 35, color: gold),

                // 3. Watermark (Subtle Background)
                pw.Center(
                  child: pw.Opacity(
                    opacity: 0.03,
                    child: pw.Text(
                      'AQUA',
                      style: pw.TextStyle(
                        fontSize: 150,
                        fontWeight: pw.FontWeight.bold,
                        color: darkBlue,
                      ),
                    ),
                  ),
                ),

                // 4. Main Content
                pw.Center(
                  child: pw.Column(
                    mainAxisAlignment: pw.MainAxisAlignment.center,
                    children: [
                      // Header
                      pw.Text(
                        'SERTIFIKAT KELULUSAN',
                        style: pw.TextStyle(
                          fontSize: 36,
                          letterSpacing: 2,
                          fontWeight: pw.FontWeight.bold,
                          color: darkBlue,
                        ),
                      ),
                      pw.SizedBox(height: 10),
                      pw.Text(
                        'AQUASWIM ACADEMY',
                        style: pw.TextStyle(
                          fontSize: 14,
                          letterSpacing: 4,
                          color: gold,
                        ),
                      ),
                      pw.SizedBox(height: 40),

                      // Recipient
                      pw.Text(
                        'Diberikan kepada:',
                        style: pw.TextStyle(
                          fontSize: 14,
                          fontStyle: pw.FontStyle.italic,
                          color: PdfColors.grey700,
                        ),
                      ),
                      pw.SizedBox(height: 15),
                      pw.Text(
                        student.nama.toUpperCase(),
                        style: pw.TextStyle(
                          fontSize: 32,
                          fontWeight: pw.FontWeight.bold,
                          color: darkBlue,
                        ),
                      ),
                      pw.SizedBox(height: 5),
                      pw.Container(
                        height: 1,
                        width: 300,
                        color: gold,
                      ),
                      pw.SizedBox(height: 25),

                      // Achievement Text
                      pw.Padding(
                        padding: const pw.EdgeInsets.symmetric(horizontal: 100),
                        child: pw.Text(
                          'Telah berhasil menyelesaikan program pelatihan renang dan dinyatakan LULUS dengan predikat "${progress.predikat.toUpperCase()}" pada tingkat:',
                          textAlign: pw.TextAlign.center,
                          style: const pw.TextStyle(
                            fontSize: 14,
                            lineSpacing: 1.5,
                            color: PdfColors.grey800,
                          ),
                        ),
                      ),
                      pw.SizedBox(height: 20),

                      // Level Badge
                      pw.Container(
                        padding: const pw.EdgeInsets.symmetric(
                            horizontal: 30, vertical: 10),
                        decoration: pw.BoxDecoration(
                          color: darkBlue,
                          borderRadius: pw.BorderRadius.circular(20),
                        ),
                        child: pw.Text(
                          student.paketLes.toUpperCase(),
                          style: pw.TextStyle(
                            fontSize: 18,
                            fontWeight: pw.FontWeight.bold,
                            color: gold,
                          ),
                        ),
                      ),
                      pw.SizedBox(height: 50),

                      // Footer Signatures
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceEvenly,
                        children: [
                          pw.Column(
                            children: [
                              pw.Text(
                                  DateFormat('dd MMMM yyyy', 'id_ID')
                                      .format(DateTime.now()),
                                  style: const pw.TextStyle(fontSize: 12)),
                              pw.SizedBox(height: 5),
                              pw.Container(
                                  width: 120, height: 1, color: darkBlue),
                              pw.SizedBox(height: 5),
                              pw.Text('Tanggal',
                                  style: const pw.TextStyle(
                                      fontSize: 10, color: PdfColors.grey600)),
                            ],
                          ),
                          pw.Column(
                            children: [
                              pw.Container(
                                width: 60,
                                height: 60,
                                decoration: pw.BoxDecoration(
                                  shape: pw.BoxShape.circle,
                                  border: pw.Border.all(color: gold, width: 2),
                                ),
                                child: pw.Center(
                                  child: pw.Text('LULUS',
                                      style: pw.TextStyle(
                                          color: gold,
                                          fontWeight: pw.FontWeight.bold,
                                          fontSize: 10)),
                                ),
                              ),
                            ],
                          ),
                          pw.Column(
                            children: [
                              pw.SizedBox(height: 20), // Space for signature
                              pw.Text('Coach ${progress.instruktur}',
                                  style: pw.TextStyle(
                                      fontSize: 12,
                                      fontWeight: pw.FontWeight.bold)),
                              pw.SizedBox(height: 5),
                              pw.Container(
                                  width: 120, height: 1, color: darkBlue),
                              pw.SizedBox(height: 5),
                              pw.Text('Instruktur Pelatih',
                                  style: const pw.TextStyle(
                                      fontSize: 10, color: PdfColors.grey600)),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
      name: 'Sertifikat_${student.nama}_${student.paketLes}.pdf',
    );
  }

  // Draw a simple ornamental shape for corners using Containers
  pw.Widget _buildCornerOrnament(
      {double? top,
      double? bottom,
      double? left,
      double? right,
      required PdfColor color}) {
    return pw.Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: pw.Stack(
        children: [
          // Horizontal line
          pw.Container(
            width: 30,
            height: 2,
            color: color,
          ),
          // Vertical line
          pw.Container(
            width: 2,
            height: 30,
            color: color,
          ),
          // Inner detail horizontal
          pw.Positioned(
            top: 5,
            left: 5,
            child: pw.Container(
              width: 25,
              height: 1,
              color: color,
            ),
          ),
          // Inner detail vertical
          pw.Positioned(
            top: 5,
            left: 5,
            child: pw.Container(
              width: 1,
              height: 25,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _scoreItem(String label, double value, Color color,
      {bool bold = false}) {
    return Expanded(
        child: Column(children: [
      Text(value.toStringAsFixed(1),
          style: TextStyle(
              fontSize: bold ? 20 : 17,
              fontWeight: FontWeight.w800,
              color: color)),
      Text(label,
          style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
    ]));
  }

  Widget _divider() => Container(width: 1, height: 30, color: AppColors.border);

  Widget _starRow(String label, int score) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(children: [
        SizedBox(
            width: 110,
            child: Text(label,
                style: const TextStyle(
                    fontSize: 11, color: AppColors.textSecondary))),
        Row(
            children: List.generate(
                5,
                (i) => Icon(
                      i < score
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      size: 14,
                      color: i < score
                          ? const Color(0xFFFFD166)
                          : AppColors.border,
                    ))),
        const SizedBox(width: 6),
        Text('$score/5',
            style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary)),
      ]),
    );
  }

  Future<void> _printPdf(BuildContext context, ProgressModel progress) async {
    final pdf = pw.Document();
    pdf.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      build: (pw.Context ctx) => [
        pw.Container(
          padding: const pw.EdgeInsets.all(20),
          decoration: pw.BoxDecoration(
              color: PdfColors.blue800,
              borderRadius: pw.BorderRadius.circular(8)),
          child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('LAPORAN PERKEMBANGAN SISWA',
                    style: pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 18,
                        fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 4),
                pw.Text('AquaSwim Academy - Les Renang Profesional',
                    style: const pw.TextStyle(
                        color: PdfColors.white, fontSize: 12)),
              ]),
        ),
        pw.SizedBox(height: 20),
        pw.Container(
          padding: const pw.EdgeInsets.all(16),
          decoration: pw.BoxDecoration(
              color: PdfColors.grey100,
              borderRadius: pw.BorderRadius.circular(8)),
          child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('INFORMASI SISWA',
                    style: pw.TextStyle(
                        fontSize: 12,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.blue800)),
                pw.SizedBox(height: 8),
                _pdfRow('Nama Siswa', student.nama),
                _pdfRow('Umur', '${student.umur} tahun'),
                _pdfRow('Orang Tua', student.namaOrangTua),
                _pdfRow('Paket Les', student.paketLes),
                _pdfRow('Periode', progress.periode),
                _pdfRow('Instruktur', progress.instruktur),
                _pdfRow(
                    'Tanggal',
                    DateFormat('dd MMMM yyyy', 'id_ID')
                        .format(progress.tanggalEvaluasi)),
              ]),
        ),
        pw.SizedBox(height: 16),
        pw.Container(
          padding: const pw.EdgeInsets.all(16),
          decoration: pw.BoxDecoration(
              color: PdfColors.blue50,
              borderRadius: pw.BorderRadius.circular(8),
              border: pw.Border.all(color: PdfColors.blue200)),
          child: pw.Column(children: [
            pw.Text('RINGKASAN NILAI',
                style: pw.TextStyle(
                    fontSize: 12,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.blue800)),
            pw.SizedBox(height: 12),
            pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
                children: [
                  _pdfScoreBox(
                      'Teknik', progress.nilaiTeknikRata, PdfColors.blue700),
                  _pdfScoreBox(
                      'Fisik', progress.nilaiFisikRata, PdfColors.green700),
                  _pdfScoreBox(
                      'Sikap', progress.nilaiSikapRata, PdfColors.orange700),
                  _pdfScoreBox(
                      'Total', progress.nilaiTotal, PdfColors.purple700),
                ]),
            pw.SizedBox(height: 12),
            pw.Text('PREDIKAT: ${progress.predikat.toUpperCase()}',
                style: pw.TextStyle(
                    color: PdfColors.blue800,
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold)),
          ]),
        ),
        pw.SizedBox(height: 16),
        _pdfSection('KEMAMPUAN TEKNIK RENANG', [
          _pdfScoreRow('Gaya Kraul', progress.gayaKraul),
          _pdfScoreRow('Gaya Dada', progress.gayaDada),
          _pdfScoreRow('Gaya Punggung', progress.gayaPunggung),
          _pdfScoreRow('Gaya Kupu-Kupu', progress.gayaKupu),
          _pdfScoreRow('Teknik Pernapasan', progress.teknikPernafasan),
          _pdfScoreRow('Teknik Start', progress.teknikStart),
          _pdfScoreRow('Teknik Balikan', progress.teknikBalikan),
        ]),
        pw.SizedBox(height: 12),
        _pdfSection('KEMAMPUAN FISIK', [
          _pdfScoreRow('Kecepatan Renang', progress.kecepatanRenang),
          _pdfScoreRow('Daya Tahan', progress.dayaTahan),
          _pdfScoreRow('Koordinasi Gerak', progress.koordinasiGerak),
          _pdfScoreRow('Kelenturan Tubuh', progress.kelenturanTubuh),
        ]),
        pw.SizedBox(height: 12),
        _pdfSection('SIKAP & PERILAKU', [
          _pdfScoreRow('Kedisiplinan', progress.kedisiplinan),
          _pdfScoreRow('Semangat Belajar', progress.semangatBelajar),
          _pdfScoreRow('Kerjasama Tim', progress.kerjasamaTim),
        ]),
        if (progress.catatanInstruktur.isNotEmpty) ...[
          pw.SizedBox(height: 12),
          _pdfNoteSection('CATATAN INSTRUKTUR', progress.catatanInstruktur),
        ],
        if (progress.rekomendasiLatihan.isNotEmpty) ...[
          pw.SizedBox(height: 8),
          _pdfNoteSection('REKOMENDASI LATIHAN', progress.rekomendasiLatihan),
        ],
        if (progress.targetBerikutnya.isNotEmpty) ...[
          pw.SizedBox(height: 8),
          _pdfNoteSection('TARGET BERIKUTNYA', progress.targetBerikutnya),
        ],
        pw.SizedBox(height: 24),
        pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
          pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                pw.Text('Orang Tua / Wali',
                    style: const pw.TextStyle(fontSize: 11)),
                pw.SizedBox(height: 50),
                pw.Container(width: 120, height: 1, color: PdfColors.black),
                pw.Text(student.namaOrangTua,
                    style: const pw.TextStyle(fontSize: 11)),
              ]),
          pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                pw.Text('Instruktur', style: const pw.TextStyle(fontSize: 11)),
                pw.SizedBox(height: 50),
                pw.Container(width: 120, height: 1, color: PdfColors.black),
                pw.Text(progress.instruktur,
                    style: const pw.TextStyle(fontSize: 11)),
              ]),
        ]),
      ],
    ));
    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
      name: 'Laporan_${student.nama}_${progress.periode}.pdf',
    );
  }

  pw.Widget _pdfRow(String label, String value) => pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 2),
        child:
            pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          pw.SizedBox(
              width: 130,
              child: pw.Text(label,
                  style: const pw.TextStyle(
                      fontSize: 10, color: PdfColors.grey700))),
          pw.Text(': ',
              style:
                  const pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
          pw.Expanded(
              child: pw.Text(value,
                  style: pw.TextStyle(
                      fontSize: 10, fontWeight: pw.FontWeight.bold))),
        ]),
      );

  pw.Widget _pdfScoreBox(String label, double value, PdfColor color) =>
      pw.Container(
        width: 80,
        padding: const pw.EdgeInsets.all(8),
        decoration: pw.BoxDecoration(
            color: PdfColors.white,
            borderRadius: pw.BorderRadius.circular(8),
            border: pw.Border.all(color: color)),
        child: pw.Column(children: [
          pw.Text(value.toStringAsFixed(1),
              style: pw.TextStyle(
                  fontSize: 20, fontWeight: pw.FontWeight.bold, color: color)),
          pw.Text(label, style: pw.TextStyle(fontSize: 9, color: color)),
        ]),
      );

  pw.Widget _pdfScoreRow(String label, int score) => pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 3),
        child: pw.Row(children: [
          pw.Expanded(
              child: pw.Text(label, style: const pw.TextStyle(fontSize: 10))),
          pw.Text('★' * score + '☆' * (5 - score),
              style: pw.TextStyle(
                  fontSize: 12,
                  color: score >= 4
                      ? PdfColors.green700
                      : score >= 3
                          ? PdfColors.orange700
                          : PdfColors.red700)),
          pw.SizedBox(width: 8),
          pw.Text('$score/5',
              style:
                  pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
        ]),
      );

  pw.Widget _pdfSection(String title, List<pw.Widget> children) => pw.Container(
        padding: const pw.EdgeInsets.all(12),
        decoration: pw.BoxDecoration(
            color: PdfColors.white,
            borderRadius: pw.BorderRadius.circular(8),
            border: pw.Border.all(color: PdfColors.grey300)),
        child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(title,
                  style: pw.TextStyle(
                      fontSize: 11,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.blue800)),
              pw.Divider(color: PdfColors.grey300),
              ...children,
            ]),
      );

  pw.Widget _pdfNoteSection(String title, String content) => pw.Container(
        padding: const pw.EdgeInsets.all(12),
        decoration: pw.BoxDecoration(
            color: PdfColors.yellow50,
            borderRadius: pw.BorderRadius.circular(8),
            border: pw.Border.all(color: PdfColors.yellow200)),
        child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(title,
                  style: pw.TextStyle(
                      fontSize: 11,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.orange800)),
              pw.SizedBox(height: 6),
              pw.Text(content, style: const pw.TextStyle(fontSize: 10)),
            ]),
      );
}

// ==================== ADD PROGRESS SCREEN ====================

class AddProgressScreen extends StatefulWidget {
  final StudentModel student;
  final ProgressModel? existing;
  const AddProgressScreen({super.key, required this.student, this.existing});
  @override
  State<AddProgressScreen> createState() => _AddProgressScreenState();
}

class _AddProgressScreenState extends State<AddProgressScreen> {
  final _instrukturController = TextEditingController();
  final _catatanController = TextEditingController();
  final _rekomendasiController = TextEditingController();
  final _targetController = TextEditingController();

  String _periode = '';
  DateTime _tanggal = DateTime.now();
  bool _isLoading = false;

  int _gayaKraul = 3, _gayaDada = 3, _gayaPunggung = 3, _gayaKupu = 3;
  int _teknikPernafasan = 3, _teknikStart = 3, _teknikBalikan = 3;
  int _kecepatanRenang = 3,
      _dayaTahan = 3,
      _koordinasiGerak = 3,
      _kelenturanTubuh = 3;
  int _kedisiplinan = 3, _semangatBelajar = 3, _kerjasamaTim = 3;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final q = ((now.month - 1) ~/ 3) + 1;
    _periode = 'Q$q ${now.year}';
    if (widget.existing != null) {
      final e = widget.existing!;
      _instrukturController.text = e.instruktur;
      _catatanController.text = e.catatanInstruktur;
      _rekomendasiController.text = e.rekomendasiLatihan;
      _targetController.text = e.targetBerikutnya;
      _periode = e.periode;
      _tanggal = e.tanggalEvaluasi;
      _gayaKraul = e.gayaKraul;
      _gayaDada = e.gayaDada;
      _gayaPunggung = e.gayaPunggung;
      _gayaKupu = e.gayaKupu;
      _teknikPernafasan = e.teknikPernafasan;
      _teknikStart = e.teknikStart;
      _teknikBalikan = e.teknikBalikan;
      _kecepatanRenang = e.kecepatanRenang;
      _dayaTahan = e.dayaTahan;
      _koordinasiGerak = e.koordinasiGerak;
      _kelenturanTubuh = e.kelenturanTubuh;
      _kedisiplinan = e.kedisiplinan;
      _semangatBelajar = e.semangatBelajar;
      _kerjasamaTim = e.kerjasamaTim;
    }
  }

  @override
  void dispose() {
    _instrukturController.dispose();
    _catatanController.dispose();
    _rekomendasiController.dispose();
    _targetController.dispose();
    super.dispose();
  }

  List<String> _generatePeriodes() {
    final now = DateTime.now();
    final List<String> p = [];
    for (int y = now.year; y >= now.year - 1; y--) {
      for (int q = 4; q >= 1; q--) p.add('Q$q $y');
    }
    return p;
  }

  Future<void> _save() async {
    if (_instrukturController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Nama instruktur wajib diisi')));
      return;
    }
    setState(() => _isLoading = true);
    final progress = ProgressModel(
      id: widget.existing?.id ?? const Uuid().v4(),
      studentId: widget.student.id!,
      studentName: widget.student.nama,
      tanggalEvaluasi: _tanggal,
      periode: _periode,
      instruktur: _instrukturController.text.trim(),
      gayaKraul: _gayaKraul,
      gayaDada: _gayaDada,
      gayaPunggung: _gayaPunggung,
      gayaKupu: _gayaKupu,
      teknikPernafasan: _teknikPernafasan,
      teknikStart: _teknikStart,
      teknikBalikan: _teknikBalikan,
      kecepatanRenang: _kecepatanRenang,
      dayaTahan: _dayaTahan,
      koordinasiGerak: _koordinasiGerak,
      kelenturanTubuh: _kelenturanTubuh,
      kedisiplinan: _kedisiplinan,
      semangatBelajar: _semangatBelajar,
      kerjasamaTim: _kerjasamaTim,
      catatanInstruktur: _catatanController.text.trim(),
      rekomendasiLatihan: _rekomendasiController.text.trim(),
      targetBerikutnya: _targetController.text.trim(),
    );
    final success = widget.existing != null
        ? await context.read<AppProvider>().updateProgress(progress)
        : await context.read<AppProvider>().addProgress(progress);
    setState(() => _isLoading = false);
    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: const Text('Laporan berhasil disimpan'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ));
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Gagal menyimpan'),
            backgroundColor: AppColors.error));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text(
            widget.existing != null ? 'Edit Evaluasi' : 'Tambah Evaluasi',
            style: const TextStyle(fontWeight: FontWeight.w700)),
        leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_rounded),
            onPressed: () => Navigator.pop(context)),
        actions: [
          if (!_isLoading)
            TextButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save_rounded, size: 18),
              label: const Text('Simpan',
                  style: TextStyle(fontWeight: FontWeight.w700)),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Student banner
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(16)),
            child: Row(children: [
              Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12)),
                  child: Center(
                      child: Text(widget.student.nama[0].toUpperCase(),
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 18)))),
              const SizedBox(width: 12),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(widget.student.nama,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w700)),
                Text(widget.student.paketLes,
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.85), fontSize: 12)),
              ]),
            ]),
          ),
          const SizedBox(height: 16),

          // Info evaluasi
          _section('Informasi Evaluasi', Icons.info_outline_rounded, [
            _textField(_instrukturController, 'Nama Instruktur *',
                Icons.person_rounded),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                  child: _dropdown('Periode', _periode, _generatePeriodes(),
                      (v) => setState(() => _periode = v!))),
              const SizedBox(width: 12),
              Expanded(child: _datePicker()),
            ]),
          ]),
          const SizedBox(height: 14),

          _section('Kemampuan Teknik Renang', Icons.pool_rounded, [
            _scoreRow('Gaya Kraul (Freestyle)', _gayaKraul,
                (v) => setState(() => _gayaKraul = v)),
            _scoreRow('Gaya Dada (Breaststroke)', _gayaDada,
                (v) => setState(() => _gayaDada = v)),
            _scoreRow('Gaya Punggung (Backstroke)', _gayaPunggung,
                (v) => setState(() => _gayaPunggung = v)),
            _scoreRow('Gaya Kupu-Kupu (Butterfly)', _gayaKupu,
                (v) => setState(() => _gayaKupu = v)),
            _scoreRow('Teknik Pernapasan', _teknikPernafasan,
                (v) => setState(() => _teknikPernafasan = v)),
            _scoreRow('Teknik Start', _teknikStart,
                (v) => setState(() => _teknikStart = v)),
            _scoreRow('Teknik Balikan (Turn)', _teknikBalikan,
                (v) => setState(() => _teknikBalikan = v)),
          ]),
          const SizedBox(height: 14),

          _section('Kemampuan Fisik', Icons.fitness_center_rounded, [
            _scoreRow('Kecepatan Renang', _kecepatanRenang,
                (v) => setState(() => _kecepatanRenang = v)),
            _scoreRow('Daya Tahan', _dayaTahan,
                (v) => setState(() => _dayaTahan = v)),
            _scoreRow('Koordinasi Gerak', _koordinasiGerak,
                (v) => setState(() => _koordinasiGerak = v)),
            _scoreRow('Kelenturan Tubuh', _kelenturanTubuh,
                (v) => setState(() => _kelenturanTubuh = v)),
          ]),
          const SizedBox(height: 14),

          _section('Sikap & Perilaku', Icons.star_rounded, [
            _scoreRow('Kedisiplinan', _kedisiplinan,
                (v) => setState(() => _kedisiplinan = v)),
            _scoreRow('Semangat Belajar', _semangatBelajar,
                (v) => setState(() => _semangatBelajar = v)),
            _scoreRow('Kerjasama Tim', _kerjasamaTim,
                (v) => setState(() => _kerjasamaTim = v)),
          ]),
          const SizedBox(height: 14),

          _section('Catatan & Rekomendasi', Icons.note_alt_rounded, [
            _textField(_catatanController, 'Catatan Instruktur',
                Icons.edit_note_rounded,
                maxLines: 3),
            const SizedBox(height: 12),
            _textField(_rekomendasiController, 'Rekomendasi Latihan',
                Icons.recommend_rounded,
                maxLines: 2),
            const SizedBox(height: 12),
            _textField(_targetController, 'Target Periode Berikutnya',
                Icons.flag_rounded,
                maxLines: 2),
          ]),
          const SizedBox(height: 24),

          ElevatedButton(
            onPressed: _isLoading ? null : _save,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
            child: _isLoading
                ? const CircularProgressIndicator(color: Colors.white)
                : const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                        Icon(Icons.save_rounded, color: Colors.white),
                        SizedBox(width: 8),
                        Text('Simpan Laporan',
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Colors.white)),
                      ]),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _section(String title, IconData icon, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                  color: AppColors.primarySurface,
                  borderRadius: BorderRadius.circular(8)),
              child: Icon(icon, color: AppColors.primary, size: 16)),
          const SizedBox(width: 10),
          Text(title,
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary)),
        ]),
        const SizedBox(height: 14),
        ...children,
      ]),
    );
  }

  Widget _scoreRow(String label, int value, void Function(int) onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(children: [
        Expanded(
            child: Text(label,
                style: const TextStyle(
                    fontSize: 12, color: AppColors.textPrimary))),
        Row(
            children: List.generate(5, (i) {
          final score = i + 1;
          return GestureDetector(
            onTap: () => onChanged(score),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Icon(
                score <= value
                    ? Icons.star_rounded
                    : Icons.star_outline_rounded,
                color:
                    score <= value ? const Color(0xFFFFD166) : AppColors.border,
                size: 26,
              ),
            ),
          );
        })),
        const SizedBox(width: 8),
        SizedBox(
            width: 20,
            child: Text('$value',
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary),
                textAlign: TextAlign.center)),
      ]),
    );
  }

  Widget _textField(TextEditingController ctrl, String label, IconData icon,
      {int maxLines = 1}) {
    return TextFormField(
      controller: ctrl,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.textHint, size: 18),
        filled: true,
        fillColor: AppColors.surfaceVariant,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.border)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.border)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.primary, width: 2)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
    );
  }

  Widget _dropdown(String label, String value, List<String> items,
      void Function(String?) onChanged) {
    return DropdownButtonFormField<String>(
      value: items.contains(value) ? value : items.first,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: AppColors.surfaceVariant,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.border)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.border)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
      items: items
          .map((p) => DropdownMenuItem(
              value: p, child: Text(p, style: const TextStyle(fontSize: 13))))
          .toList(),
    );
  }

  Widget _datePicker() {
    return GestureDetector(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: _tanggal,
          firstDate: DateTime(2024),
          lastDate: DateTime.now(),
          builder: (context, child) => Theme(
            data: Theme.of(context).copyWith(
                colorScheme:
                    const ColorScheme.light(primary: AppColors.primary)),
            child: child!,
          ),
        );
        if (picked != null) setState(() => _tanggal = picked);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(children: [
          const Icon(Icons.calendar_today_rounded,
              size: 16, color: AppColors.textHint),
          const SizedBox(width: 8),
          Expanded(
              child: Text(DateFormatter.formatShortDate(_tanggal),
                  style: const TextStyle(
                      fontSize: 13, color: AppColors.textPrimary))),
        ]),
      ),
    );
  }
}
