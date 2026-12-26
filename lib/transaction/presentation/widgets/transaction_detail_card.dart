import 'package:flutter/material.dart';
import 'package:money_tracker_app/core/theme/app_colors.dart';
import 'package:money_tracker_app/core/utils/formatters.dart';
import 'package:money_tracker_app/transaction/domain/entities/transaction.dart';
import 'package:money_tracker_app/transaction/presentation/widgets/app_category_icon.dart';

class TransactionDetailCard extends StatelessWidget {
  final Transaction transaction;

  const TransactionDetailCard({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isIncome = transaction.type.toLowerCase() == 'income';
    final statusColor = isIncome ? colors.success : colors.error;
    final statusBg = isIncome ? colors.successBg : colors.errorBg;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: isDark ? Border.all(color: colors.border, width: 1) : null,
        boxShadow: isDark
            ? null
            : const [
                BoxShadow(
                  color: Color.fromRGBO(7, 31, 79, 0.08),
                  blurRadius: 20,
                  offset: Offset(0, 8),
                ),
              ],
      ),
      child: Column(
        children: [
          AppIconBox(
            icon: AppCategoryIcon.getIcon(
              transaction.category,
              transaction.type,
            ),
            size: 52,
            iconColor: statusColor,
            backgroundColor: statusBg,
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: statusBg,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              isIncome ? 'Pemasukan' : 'Pengeluaran',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: statusColor,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '${isIncome ? '+' : '-'}${AppFormatters.formatRupiah(transaction.amount)}',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w700,
              color: statusColor,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            transaction.description,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: colors.text,
            ),
          ),
          const SizedBox(height: 20),
          Divider(color: colors.border),
          const SizedBox(height: 16),
          _DetailRow(label: 'Kategori', value: transaction.category),
          const SizedBox(height: 12),
          _DetailRow(
            label: 'Tanggal',
            value: AppFormatters.formatShortDate(transaction.transactionDate),
          ),
          const SizedBox(height: 12),
          const _DetailRow(label: 'Sumber Data', value: 'Lokal (SQLite)'),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 13, color: colors.textMuted),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: colors.text,
            ),
          ),
        ),
      ],
    );
  }
}
