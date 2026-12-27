import 'package:flutter/material.dart';
import 'package:money_tracker_app/core/theme/app_colors.dart';
import 'package:money_tracker_app/transaction/presentation/widgets/app_category_icon.dart';

class CategorySummaryCard extends StatelessWidget {
  final String category;
  final String type;
  final double percentage;
  final String formattedAmount;
  final VoidCallback? onTap;

  const CategorySummaryCard({
    super.key,
    required this.category,
    required this.type,
    required this.percentage,
    required this.formattedAmount,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isIncome = type.toLowerCase() == 'income';
    final accentColor = isIncome ? colors.success : colors.error;
    final badgeBg = isIncome ? colors.successBg : colors.errorBg;
    final clampedPct = percentage.clamp(0.0, 100.0);

    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: isDark
                ? Border.all(color: colors.border, width: 1)
                : null,
            boxShadow: isDark
                ? null
                : const [
                    BoxShadow(
                      color: Color.fromRGBO(7, 31, 79, 0.08),
                      blurRadius: 16,
                      offset: Offset(0, 6),
                    ),
                  ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  AppIconBox(
                    icon: AppCategoryIcon.getIcon(category, type),
                    size: 36,
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: badgeBg,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${clampedPct.toStringAsFixed(0)}%',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: accentColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                category,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: colors.textMuted,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                formattedAmount,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: colors.text,
                ),
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: clampedPct / 100.0,
                  minHeight: 5,
                  backgroundColor: colors.surfaceAlt,
                  valueColor: AlwaysStoppedAnimation<Color>(accentColor),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
