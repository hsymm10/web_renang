import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../data/repositories/app_provider.dart';
import '../../data/models/student_model.dart';

class AddStudentScreen extends StatefulWidget {
  final StudentModel? student;
  const AddStudentScreen({super.key, this.student});

  @override
  State<AddStudentScreen> createState() => _AddStudentScreenState();
}

class _AddStudentScreenState extends State<AddStudentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _umurController = TextEditingController();
  final _orangTuaController = TextEditingController();
  final _hpController = TextEditingController();
  final _alamatController = TextEditingController();
  final _catatanController = TextEditingController();

  String _selectedPaket = AppConstants.paketLes[0]['nama'];
  double _selectedBiaya = (AppConstants.paketLes[0]['harga'] as int).toDouble();
  String _selectedFrekuensi = AppConstants.frekuensiLatihan[1];
  String _selectedHari = AppConstants.hariLatihan[0];
  String _selectedJam = AppConstants.jamLatihan[0];
  String _statusSiswa = 'Aktif';
  bool _isLoading = false;

  bool get isEditing => widget.student != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      final s = widget.student!;
      _namaController.text = s.nama;
      _umurController.text = s.umur.toString();
      _orangTuaController.text = s.namaOrangTua;
      _hpController.text = s.noHp;
      _alamatController.text = s.alamat;
      _catatanController.text = s.catatan ?? '';
      _selectedPaket = s.paketLes;
      _selectedBiaya = s.biayaLes;
      _selectedFrekuensi =
          s.frekuensiLatihan ?? AppConstants.frekuensiLatihan[1];
      _selectedHari = s.hariLatihan ?? AppConstants.hariLatihan[0];
      _selectedJam = s.jamLatihan ?? AppConstants.jamLatihan[0];
      _statusSiswa = s.statusSiswa;
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _umurController.dispose();
    _orangTuaController.dispose();
    _hpController.dispose();
    _alamatController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final student = StudentModel(
      id: widget.student?.id,
      nama: _namaController.text.trim(),
      umur: int.parse(_umurController.text),
      namaOrangTua: _orangTuaController.text.trim(),
      noHp: _hpController.text.trim(),
      alamat: _alamatController.text.trim(),
      paketLes: _selectedPaket,
      biayaLes: _selectedBiaya,
      tanggalDaftar: widget.student?.tanggalDaftar ?? DateTime.now(),
      statusPembayaran: widget.student?.statusPembayaran ?? 'Belum Lunas',
      statusSiswa: _statusSiswa,
      frekuensiLatihan: _selectedFrekuensi,
      hariLatihan: _selectedHari,
      jamLatihan: _selectedJam,
      catatan: _catatanController.text.trim().isEmpty
          ? null
          : _catatanController.text.trim(),
    );

    final provider = context.read<AppProvider>();
    bool success;

    if (isEditing) {
      success = await provider.updateStudent(student);
    } else {
      success = await provider.addStudent(student);
    }

    setState(() => _isLoading = false);

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isEditing
                  ? 'Data siswa berhasil diperbarui'
                  : 'Siswa berhasil didaftarkan',
            ),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal menyimpan data'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Data Siswa' : 'Daftar Siswa Baru'),
        backgroundColor: AppColors.surface,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: TextButton(
              onPressed: _isLoading ? null : _save,
              child: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text(
                      'Simpan',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildSection(
              title: 'Data Pribadi',
              icon: Icons.person_rounded,
              children: [
                _buildTextField(
                  controller: _namaController,
                  label: 'Nama Lengkap Siswa',
                  hint: 'Masukkan nama lengkap',
                  icon: Icons.badge_rounded,
                  validator: (v) => v!.isEmpty ? 'Nama wajib diisi' : null,
                ),
                const SizedBox(height: 12),
                _buildTextField(
                  controller: _umurController,
                  label: 'Umur',
                  hint: 'Contoh: 8',
                  icon: Icons.cake_rounded,
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    if (v!.isEmpty) return 'Umur wajib diisi';
                    if (int.tryParse(v) == null) return 'Umur harus angka';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                _buildTextField(
                  controller: _orangTuaController,
                  label: 'Nama Orang Tua / Wali',
                  hint: 'Masukkan nama orang tua',
                  icon: Icons.family_restroom_rounded,
                  validator: (v) =>
                      v!.isEmpty ? 'Nama orang tua wajib diisi' : null,
                ),
                const SizedBox(height: 12),
                _buildTextField(
                  controller: _hpController,
                  label: 'Nomor HP',
                  hint: 'Contoh: 08123456789',
                  icon: Icons.phone_rounded,
                  keyboardType: TextInputType.phone,
                  validator: (v) => v!.isEmpty ? 'Nomor HP wajib diisi' : null,
                ),
                const SizedBox(height: 12),
                _buildTextField(
                  controller: _alamatController,
                  label: 'Alamat',
                  hint: 'Masukkan alamat lengkap',
                  icon: Icons.location_on_rounded,
                  maxLines: 2,
                  validator: (v) => v!.isEmpty ? 'Alamat wajib diisi' : null,
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildSection(
              title: 'Paket Les',
              icon: Icons.pool_rounded,
              children: [
                _buildDropdownField(
                  label: 'Pilih Paket Les',
                  value: _selectedPaket,
                  items: AppConstants.paketLes
                      .map((p) => p['nama'] as String)
                      .toList(),
                  onChanged: (v) {
                    setState(() {
                      _selectedPaket = v!;
                      final paket = AppConstants.paketLes.firstWhere(
                        (p) => p['nama'] == v,
                      );
                      _selectedBiaya = (paket['harga'] as int).toDouble();
                    });
                  },
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.primarySurface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.primaryLight),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.payments_rounded,
                        color: AppColors.primary,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'Biaya Les:',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        CurrencyFormatter.format(_selectedBiaya),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildSection(
              title: 'Jadwal Latihan',
              icon: Icons.schedule_rounded,
              children: [
                _buildDropdownField(
                  label: 'Frekuensi Latihan',
                  value: _selectedFrekuensi,
                  items: AppConstants.frekuensiLatihan,
                  onChanged: (v) => setState(() => _selectedFrekuensi = v!),
                ),
                const SizedBox(height: 12),
                _buildDropdownField(
                  label: 'Hari Latihan',
                  value: _selectedHari,
                  items: AppConstants.hariLatihan,
                  onChanged: (v) => setState(() => _selectedHari = v!),
                ),
                const SizedBox(height: 12),
                _buildDropdownField(
                  label: 'Jam Latihan',
                  value: _selectedJam,
                  items: AppConstants.jamLatihan,
                  onChanged: (v) => setState(() => _selectedJam = v!),
                ),
              ],
            ),
            if (isEditing) ...[
              const SizedBox(height: 16),
              _buildSection(
                title: 'Status',
                icon: Icons.info_rounded,
                children: [
                  _buildDropdownField(
                    label: 'Status Siswa',
                    value: _statusSiswa,
                    items: ['Aktif', 'Non-Aktif', 'Cuti'],
                    onChanged: (v) => setState(() => _statusSiswa = v!),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            _buildSection(
              title: 'Catatan (Opsional)',
              icon: Icons.note_rounded,
              children: [
                _buildTextField(
                  controller: _catatanController,
                  label: 'Catatan',
                  hint: 'Tambahkan catatan khusus...',
                  icon: Icons.edit_note_rounded,
                  maxLines: 3,
                ),
              ],
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isLoading ? null : _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Text(
                      isEditing ? 'Simpan Perubahan' : 'Daftarkan Siswa',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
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
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.primarySurface,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: AppColors.primary, size: 18),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: AppColors.textHint, size: 20),
        filled: true,
        fillColor: AppColors.surfaceVariant,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String value,
    required List<String> items,
    required void Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: AppColors.surfaceVariant,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
      items: items
          .map((item) => DropdownMenuItem(value: item, child: Text(item)))
          .toList(),
      isExpanded: true,
      icon: const Icon(
        Icons.keyboard_arrow_down_rounded,
        color: AppColors.textHint,
      ),
    );
  }
}
