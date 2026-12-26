import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:money_tracker_app/core/theme/app_colors.dart';
import 'package:money_tracker_app/transaction/domain/entities/transaction.dart';
import 'package:money_tracker_app/transaction/presentation/providers/transaction_provider.dart';
import 'package:money_tracker_app/transaction/presentation/screen/edit_transaction_screen.dart';
import 'package:money_tracker_app/transaction/presentation/widgets/transaction_detail_card.dart';

class DetailScreen extends StatelessWidget {
  final Transaction transaction;

  const DetailScreen({super.key, required this.transaction});

  void _openEdit(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditTransactionScreen(transaction: transaction),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final colors = AppColors.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Transaksi?'),
        content: const Text(
          'Transaksi ini akan dihapus permanen dari penyimpanan lokal.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await context.read<TransactionProvider>().deleteTransaction(transaction.id);
      if (context.mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: const Text('Detail Transaksi'),
        actions: [
          IconButton(
            onPressed: () => _openEdit(context),
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit Transaksi',
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TransactionDetailCard(transaction: transaction),
              const Spacer(),
              ElevatedButton.icon(
                onPressed: () => _openEdit(context),
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: const Text('Edit Transaksi'),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: () => _confirmDelete(context),
                icon: const Icon(Icons.delete_outline_rounded, size: 18),
                label: const Text('Hapus Transaksi'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.errorBg,
                  foregroundColor: colors.error,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
