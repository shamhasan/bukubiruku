import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:money_tracker_app/core/theme/app_colors.dart';
import 'package:money_tracker_app/core/utils/formatters.dart';
import 'package:money_tracker_app/transaction/domain/entities/transaction.dart';
import 'package:money_tracker_app/transaction/presentation/providers/transaction_provider.dart';
import 'package:money_tracker_app/transaction/presentation/widgets/app_category_icon.dart';
import 'package:money_tracker_app/transaction/presentation/widgets/category_summary_card.dart';

class CategorySummaryScreen extends StatelessWidget {
  final VoidCallback? onBackToHome;

  const CategorySummaryScreen({super.key, this.onBackToHome});

  double _sumByCategory(
    List<Transaction> transactions,
    String category,
    String type,
  ) {
    final normalizedCat = category.trim().toLowerCase();
    return transactions
        .where(
          (t) =>
              t.type.toLowerCase() == type &&
              t.category.trim().toLowerCase() == normalizedCat,
        )
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final provider = context.watch<TransactionProvider>();
    final transactions = provider.transactions;
    final totalExpense = provider.totalExpense;
    final totalIncome = provider.totalIncome;

    return Scaffold(
      backgroundColor: colors.background,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: _CategoryHeader(
              totalExpense: totalExpense,
              onBackTap: onBackToHome,
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            sliver: SliverToBoxAdapter(
              child: Text(
                'Pengeluaran (${AppCategoryIcon.expenseCategories.length} Kategori)',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: colors.text,
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final cat = AppCategoryIcon.expenseCategories[index];
                  final amount = _sumByCategory(transactions, cat, 'expense');
                  final pct = totalExpense > 0 ? (amount / totalExpense) * 100 : 0.0;
                  return CategorySummaryCard(
                    category: cat,
                    type: 'expense',
                    percentage: pct,
                    formattedAmount: AppFormatters.formatRupiah(amount),
                  );
                },
                childCount: AppCategoryIcon.expenseCategories.length,
              ),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.18,
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
            sliver: SliverToBoxAdapter(
              child: Text(
                'Pemasukan (${AppCategoryIcon.incomeCategories.length} Kategori)',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: colors.text,
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 110),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final cat = AppCategoryIcon.incomeCategories[index];
                  final amount = _sumByCategory(transactions, cat, 'income');
                  final pct = totalIncome > 0 ? (amount / totalIncome) * 100 : 0.0;
                  return CategorySummaryCard(
                    category: cat,
                    type: 'income',
                    percentage: pct,
                    formattedAmount: AppFormatters.formatRupiah(amount),
                  );
                },
                childCount: AppCategoryIcon.incomeCategories.length,
              ),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.18,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryHeader extends StatelessWidget {
  final double totalExpense;
  final VoidCallback? onBackTap;

  const _CategoryHeader({required this.totalExpense, this.onBackTap});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 12,
        left: 20,
        right: 20,
        bottom: 24,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colors.gradStart, colors.gradEnd],
        ),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (onBackTap != null) ...[
                IconButton(
                  onPressed: onBackTap,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                  icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                ),
                const SizedBox(width: 4),
              ],
              const Expanded(
                child: Text(
                  'Ringkasan Kategori',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  AppFormatters.formatMonthYear(DateTime.now()),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Total Pengeluaran',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.78),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            AppFormatters.formatRupiah(totalExpense),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
