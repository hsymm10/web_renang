import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/expense_model.dart';
import '../../data/repositories/app_provider.dart';

class ExpensesScreen extends StatelessWidget {
  const ExpensesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Pengeluaran & Keuangan'),
        backgroundColor: AppColors.surface,
      ),
      body: Consumer<AppProvider>(
        builder: (context, provider, _) {
          final expenses = provider.expenses;
          final stats = provider.dashboardStats;

          final monthlyIncome = (stats['monthlyIncome'] ?? 0.0) as double;
          final monthlyExpense = (stats['monthlyExpense'] ?? 0.0) as double;
          final netProfit = monthlyIncome - monthlyExpense;

          return Column(
            children: [
              _buildFinancialSummary(monthlyIncome, monthlyExpense, netProfit),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Text(
                  'Riwayat Pengeluaran',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                ),
              ),
              Expanded(
                child: expenses.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: expenses.length,
                        itemBuilder: (context, index) {
                          return _buildExpenseCard(
                              context, expenses[index], provider);
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddExpenseDialog(context),
        backgroundColor: AppColors.error,
        child: const Icon(Icons.add_rounded, color: Colors.white),
      ),
    );
  }

  Widget _buildFinancialSummary(double income, double expense, double profit) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildSummaryItem('Total Pemasukan', income, Colors.white),
              _buildSummaryItem(
                  'Total Pengeluaran', expense, Colors.white.withOpacity(0.9)),
            ],
          ),
          const Divider(color: Colors.white24, height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Laba Bersih (Net)',
                style:
                    TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
              ),
              Text(
                CurrencyFormatter.format(profit),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 20,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, double value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: color, fontSize: 12)),
        const SizedBox(height: 4),
        Text(
          CurrencyFormatter.format(value),
          style: TextStyle(
              color: color, fontWeight: FontWeight.w700, fontSize: 16),
        ),
      ],
    );
  }

  Widget _buildExpenseCard(
      BuildContext context, ExpenseModel expense, AppProvider provider) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: ListTile(
        title: Text(expense.kategori,
            style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(
            '${expense.keterangan}\n${DateFormat('dd MMM yyyy').format(expense.tanggal)}'),
        trailing: Text(
          '- ${CurrencyFormatter.format(expense.jumlah)}',
          style: const TextStyle(
              color: AppColors.error, fontWeight: FontWeight.w700),
        ),
        isThreeLine: true,
        onLongPress: () => _confirmDelete(context, expense, provider),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(child: Text('Belum ada riwayat pengeluaran'));
  }

  void _showAddExpenseDialog(BuildContext context) {
    final kategoriController = TextEditingController();
    final keteranganController = TextEditingController();
    final jumlahController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Catat Pengeluaran Baru'),
        content: SizedBox(
          width: 500,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  labelText: 'Kategori Pengeluaran',
                  prefixIcon: const Icon(Icons.category_rounded),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                items: [
                  'Sewa Kolam',
                  'Gaji Pelatih',
                  'Listrik',
                  'Perawatan',
                  'Lainnya'
                ]
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => kategoriController.text = v ?? '',
              ),
              const SizedBox(height: 16),
              TextField(
                controller: keteranganController,
                decoration: InputDecoration(
                  labelText: 'Keterangan / Detail',
                  prefixIcon: const Icon(Icons.description_rounded),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: jumlahController,
                decoration: InputDecoration(
                  labelText: 'Jumlah (Rp)',
                  prefixIcon: const Icon(Icons.payments_rounded),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              if (jumlahController.text.isNotEmpty) {
                final expense = ExpenseModel(
                  kategori: kategoriController.text,
                  keterangan: keteranganController.text,
                  jumlah: double.tryParse(jumlahController.text) ?? 0,
                  tanggal: DateTime.now(),
                );
                context.read<AppProvider>().addExpense(expense);
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Simpan Pengeluaran'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(
      BuildContext context, ExpenseModel expense, AppProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Catatan?'),
        content: const Text('Hapus catatan pengeluaran ini?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal')),
          TextButton(
            onPressed: () {
              provider.deleteExpense(expense.id!);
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
