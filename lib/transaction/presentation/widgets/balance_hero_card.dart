import 'package:flutter/material.dart';
import 'package:money_tracker_app/core/theme/app_colors.dart';
import 'package:money_tracker_app/transaction/presentation/widgets/stat_mini_card.dart';

class BalanceHeroCard extends StatelessWidget {
  final String userName;
  final String formattedBalance;
  final String formattedIncome;
  final String formattedExpense;
  final VoidCallback onProfileTap;
  final VoidCallback onLockTap;

  const BalanceHeroCard({
    super.key,
    required this.userName,
    required this.formattedBalance,
    required this.formattedIncome,
    required this.formattedExpense,
    required this.onProfileTap,
    required this.onLockTap,
  });

  String _getInitials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return 'BB';
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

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
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(28),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              InkWell(
                onTap: onProfileTap,
                borderRadius: BorderRadius.circular(999),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: Colors.white.withValues(alpha: 0.18),
                      child: Text(
                        _getInitials(userName),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Halo, $userName',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: onLockTap,
                tooltip: 'Kunci Aplikasi',
                icon: const Icon(
                  Icons.lock_outline_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            'Total Saldo',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.78),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            formattedBalance,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: StatMiniCard(
                  icon: Icons.arrow_downward_rounded,
                  label: 'Pemasukan',
                  amount: formattedIncome,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatMiniCard(
                  icon: Icons.arrow_upward_rounded,
                  label: 'Pengeluaran',
                  amount: formattedExpense,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
