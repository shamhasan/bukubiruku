import 'package:flutter/material.dart';
import 'package:money_tracker_app/core/theme/app_colors.dart';

class AppCategoryIcon {
  const AppCategoryIcon._();

  static const List<String> expenseCategories = [
    'Makan & Minum',
    'Transportasi',
    'Pendidikan',
    'Belanja',
    'Tagihan & data',
    'Kos',
    'Hiburan',
    'Kesehatan',
    'Lainnya',
  ];

  static const List<String> incomeCategories = [
    'Gaji',
    'Bonus',
    'Hadiah',
    'Penjualan',
    'Investasi',
    'Lainnya',
  ];

  static IconData getIcon(String category, String type) {
    final normalized = category.trim().toLowerCase();
    if (type.toLowerCase() == 'income') {
      switch (normalized) {
        case 'gaji':
          return Icons.account_balance_wallet_outlined;
        case 'bonus':
          return Icons.card_giftcard_rounded;
        case 'hadiah':
          return Icons.redeem_rounded;
        case 'penjualan':
          return Icons.storefront_rounded;
        case 'investasi':
          return Icons.trending_up_rounded;
        default:
          return Icons.attach_money_rounded;
      }
    }

    switch (normalized) {
      case 'makan & minum':
        return Icons.restaurant_rounded;
      case 'transportasi':
        return Icons.directions_car_rounded;
      case 'pendidikan':
        return Icons.school_rounded;
      case 'belanja':
        return Icons.shopping_bag_outlined;
      case 'tagihan & data':
        return Icons.receipt_long_rounded;
      case 'kos':
        return Icons.home_work_outlined;
      case 'hiburan':
        return Icons.movie_outlined;
      case 'kesehatan':
        return Icons.medical_services_outlined;
      default:
        return Icons.category_outlined;
    }
  }
}

class AppIconBox extends StatelessWidget {
  final IconData icon;
  final double size;
  final Color? backgroundColor;
  final Color? iconColor;

  const AppIconBox({
    super.key,
    required this.icon,
    this.size = 38,
    this.backgroundColor,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor ?? colors.surfaceAlt,
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.center,
      child: Icon(
        icon,
        size: size * 0.52,
        color: iconColor ?? colors.primary,
      ),
    );
  }
}
