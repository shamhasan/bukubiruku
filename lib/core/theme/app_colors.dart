import 'package:flutter/material.dart';

@immutable
class AppColors extends ThemeExtension<AppColors> {
  final Color primary;
  final Color onPrimary;
  final Color gradStart;
  final Color gradEnd;
  final Color accent;
  final Color onAccent;
  final Color background;
  final Color surface;
  final Color surfaceAlt;
  final Color text;
  final Color textMuted;
  final Color border;
  final Color success;
  final Color successBg;
  final Color error;
  final Color errorBg;

  const AppColors({
    required this.primary,
    required this.onPrimary,
    required this.gradStart,
    required this.gradEnd,
    required this.accent,
    required this.onAccent,
    required this.background,
    required this.surface,
    required this.surfaceAlt,
    required this.text,
    required this.textMuted,
    required this.border,
    required this.success,
    required this.successBg,
    required this.error,
    required this.errorBg,
  });

  static const AppColors light = AppColors(
    primary: Color(0xFF0B3B8C),
    onPrimary: Color(0xFFFFFFFF),
    gradStart: Color(0xFF061A44),
    gradEnd: Color(0xFF0E4AC4),
    accent: Color(0xFFDDF45B),
    onAccent: Color(0xFF0F172A),
    background: Color(0xFFF4F6FB),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFE9EEF8),
    text: Color(0xFF0F172A),
    textMuted: Color(0xFF475569),
    border: Color(0xFFCBD5E1),
    success: Color(0xFF0F766E),
    successBg: Color(0xFFCCFBF1),
    error: Color(0xFFBE123C),
    errorBg: Color(0xFFFFE4E6),
  );

  static const AppColors dark = AppColors(
    primary: Color(0xFF7AA7FF),
    onPrimary: Color(0xFF071530),
    gradStart: Color(0xFF07112B),
    gradEnd: Color(0xFF14316B),
    accent: Color(0xFFE8F568),
    onAccent: Color(0xFF0F172A),
    background: Color(0xFF070E1F),
    surface: Color(0xFF0F1930),
    surfaceAlt: Color(0xFF172544),
    text: Color(0xFFF1F5F9),
    textMuted: Color(0xFF94A3B8),
    border: Color(0xFF25375C),
    success: Color(0xFF34D399),
    successBg: Color.fromRGBO(52, 211, 153, 0.14),
    error: Color(0xFFFB7185),
    errorBg: Color.fromRGBO(251, 113, 133, 0.14),
  );

  static AppColors of(BuildContext context) {
    return Theme.of(context).extension<AppColors>() ??
        (Theme.of(context).brightness == Brightness.dark ? dark : light);
  }

  @override
  AppColors copyWith({
    Color? primary,
    Color? onPrimary,
    Color? gradStart,
    Color? gradEnd,
    Color? accent,
    Color? onAccent,
    Color? background,
    Color? surface,
    Color? surfaceAlt,
    Color? text,
    Color? textMuted,
    Color? border,
    Color? success,
    Color? successBg,
    Color? error,
    Color? errorBg,
  }) {
    return AppColors(
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      gradStart: gradStart ?? this.gradStart,
      gradEnd: gradEnd ?? this.gradEnd,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceAlt: surfaceAlt ?? this.surfaceAlt,
      text: text ?? this.text,
      textMuted: textMuted ?? this.textMuted,
      border: border ?? this.border,
      success: success ?? this.success,
      successBg: successBg ?? this.successBg,
      error: error ?? this.error,
      errorBg: errorBg ?? this.errorBg,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      gradStart: Color.lerp(gradStart, other.gradStart, t)!,
      gradEnd: Color.lerp(gradEnd, other.gradEnd, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceAlt: Color.lerp(surfaceAlt, other.surfaceAlt, t)!,
      text: Color.lerp(text, other.text, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      border: Color.lerp(border, other.border, t)!,
      success: Color.lerp(success, other.success, t)!,
      successBg: Color.lerp(successBg, other.successBg, t)!,
      error: Color.lerp(error, other.error, t)!,
      errorBg: Color.lerp(errorBg, other.errorBg, t)!,
    );
  }
}
