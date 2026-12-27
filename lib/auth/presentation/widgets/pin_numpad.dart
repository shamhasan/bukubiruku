import 'package:flutter/material.dart';
import 'package:money_tracker_app/core/theme/app_colors.dart';

class AppPinDots extends StatelessWidget {
  final int length;
  final int filledCount;

  const AppPinDots({
    super.key,
    this.length = 6,
    required this.filledCount,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(length, (index) {
        final isFilled = index < filledCount;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          margin: const EdgeInsets.symmetric(horizontal: 8),
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isFilled
                ? colors.accent
                : Colors.white.withValues(alpha: 0.24),
            border: Border.all(
              color: isFilled
                  ? colors.accent
                  : Colors.white.withValues(alpha: 0.45),
              width: 1.5,
            ),
          ),
        );
      }),
    );
  }
}

class PinNumpad extends StatelessWidget {
  final ValueChanged<String> onDigitPressed;
  final VoidCallback onBackspace;
  final VoidCallback? onBiometricPressed;

  const PinNumpad({
    super.key,
    required this.onDigitPressed,
    required this.onBackspace,
    this.onBiometricPressed,
  });

  @override
  Widget build(BuildContext context) {
    final rows = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
    ];

    return Column(
      children: [
        ...rows.map(
          (row) => Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: row
                  .map(
                    (digit) => _NumpadKey(
                      label: digit,
                      onTap: () => onDigitPressed(digit),
                    ),
                  )
                  .toList(),
            ),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            onBiometricPressed != null
                ? _NumpadKey(
                    icon: Icons.fingerprint_rounded,
                    onTap: onBiometricPressed!,
                  )
                : const SizedBox(width: 64, height: 64),
            _NumpadKey(label: '0', onTap: () => onDigitPressed('0')),
            _NumpadKey(
              icon: Icons.backspace_outlined,
              onTap: onBackspace,
            ),
          ],
        ),
      ],
    );
  }
}

class _NumpadKey extends StatelessWidget {
  final String? label;
  final IconData? icon;
  final VoidCallback onTap;

  const _NumpadKey({this.label, this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.12),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 64,
          height: 64,
          child: Center(
            child: icon != null
                ? Icon(icon, color: Colors.white, size: 26)
                : Text(
                    label ?? '',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
