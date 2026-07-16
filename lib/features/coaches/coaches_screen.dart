import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/coach_model.dart';
import '../../data/repositories/app_provider.dart';

class CoachesScreen extends StatelessWidget {
  const CoachesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Manajemen Pelatih'),
        backgroundColor: AppColors.surface,
      ),
      body: Consumer<AppProvider>(
        builder: (context, provider, _) {
          final coaches = provider.coaches;

          if (coaches.isEmpty) {
            return _buildEmptyState();
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: coaches.length,
            itemBuilder: (context, index) {
              return _buildCoachCard(context, coaches[index], provider);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddCoachDialog(context),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add_rounded, color: Colors.white),
      ),
    );
  }

  Widget _buildCoachCard(
      BuildContext context, CoachModel coach, AppProvider provider) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.person_outline_rounded,
              color: AppColors.primary),
        ),
        title: Text(
          coach.nama,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(coach.keahlian,
                style: const TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 4),
            Text(
              'Gaji/Sesi: ${CurrencyFormatter.format(coach.gajiPerSesi)}',
              style: const TextStyle(
                  color: AppColors.success, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        trailing: IconButton(
          icon:
              const Icon(Icons.delete_outline_rounded, color: AppColors.error),
          onPressed: () => _confirmDelete(context, coach, provider),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people_outline_rounded,
              size: 80, color: AppColors.textHint.withOpacity(0.5)),
          const SizedBox(height: 16),
          const Text('Belum ada data pelatih',
              style: TextStyle(color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  void _showAddCoachDialog(BuildContext context) {
    final namaController = TextEditingController();
    final noHpController = TextEditingController();
    final keahlianController = TextEditingController();
    final gajiController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Tambah Pelatih Baru'),
        content: SizedBox(
          width: 500,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: namaController,
                  decoration: InputDecoration(
                    labelText: 'Nama Lengkap Pelatih',
                    prefixIcon: const Icon(Icons.person_rounded),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: noHpController,
                  decoration: InputDecoration(
                    labelText: 'Nomor WhatsApp / HP',
                    prefixIcon: const Icon(Icons.phone_rounded),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: keahlianController,
                  decoration: InputDecoration(
                    labelText: 'Keahlian (Spesialisasi)',
                    hintText: 'Contoh: Gaya Bebas, Anak-anak',
                    prefixIcon: const Icon(Icons.star_rounded),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: gajiController,
                  decoration: InputDecoration(
                    labelText: 'Gaji per Sesi (Rp)',
                    prefixIcon: const Icon(Icons.payments_rounded),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  keyboardType: TextInputType.number,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              if (namaController.text.isNotEmpty) {
                final coach = CoachModel(
                  nama: namaController.text,
                  noHp: noHpController.text,
                  keahlian: keahlianController.text,
                  gajiPerSesi: double.tryParse(gajiController.text) ?? 0,
                );
                context.read<AppProvider>().addCoach(coach);
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: const Text('Simpan Pelatih'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(
      BuildContext context, CoachModel coach, AppProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Pelatih?'),
        content: Text('Apakah Anda yakin ingin menghapus ${coach.nama}?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal')),
          TextButton(
            onPressed: () {
              provider.deleteCoach(coach.id!);
              Navigator.pop(context);
            },
            child:
                const Text('Hapus', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}
