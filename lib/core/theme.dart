import 'package:flutter/material.dart';

/// One file for every colour and text style used in Atlas.
/// Keep all design values here so the app stays consistent.
class AppColors {
  static const Color sand = Color(0xFFF0E5DB);
  static const Color mocha = Color(0xFF474329);
  static const Color watermelon = Color(0xFFFC75BA);
  static const Color card = Color(0xFFFBF7F3);
  static const Color border = Color(0xFFDCCBBA);
  static const Color ink = Color(0xFF2B2815);
  static const Color late = Color(0xFFB3261E);
  static const Color cream = Color(0xFFFBF7F3);
  static const Color muted = Color(0xFF6E6855);
  static const Color softPink = Color(0xFFFCE4F1);
  static const Color softGreen = Color(0xFFE6E3D3);
}

/// Reusable text styles. Fraunces for headings and numbers, Inter for body.
class AppText {
  static const String headingFont = 'Fraunces';
  static const String bodyFont = 'Inter';

  static const TextStyle display = TextStyle(
    fontFamily: headingFont,
    fontSize: 30,
    fontWeight: FontWeight.w700,
    color: AppColors.ink,
    height: 1.1,
  );

  static const TextStyle title = TextStyle(
    fontFamily: headingFont,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: AppColors.ink,
  );

  static const TextStyle subtitle = TextStyle(
    fontFamily: headingFont,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );

  static const TextStyle bigNumber = TextStyle(
    fontFamily: headingFont,
    fontSize: 40,
    fontWeight: FontWeight.w700,
    color: AppColors.watermelon,
    height: 1,
  );

  static const TextStyle body = TextStyle(
    fontFamily: bodyFont,
    fontSize: 14,
    color: AppColors.ink,
  );

  static const TextStyle bodyBold = TextStyle(
    fontFamily: bodyFont,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: bodyFont,
    fontSize: 12,
    color: AppColors.muted,
  );

  static const TextStyle captionBold = TextStyle(
    fontFamily: bodyFont,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );

  static const TextStyle onMocha = TextStyle(
    fontFamily: bodyFont,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: AppColors.cream,
  );

  static const TextStyle onMochaBold = TextStyle(
    fontFamily: bodyFont,
    fontSize: 13,
    fontWeight: FontWeight.w700,
    color: AppColors.cream,
  );
}

class AppTheme {
  static ThemeData get theme {
    final ColorScheme scheme = ColorScheme.light(
      primary: AppColors.mocha,
      onPrimary: AppColors.cream,
      secondary: AppColors.watermelon,
      onSecondary: AppColors.ink,
      surface: AppColors.card,
      onSurface: AppColors.ink,
      error: AppColors.late,
      outline: AppColors.border,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.sand,
      fontFamily: AppText.bodyFont,
      textTheme: TextTheme(
        displayLarge: AppText.display,
        headlineSmall: AppText.title,
        titleMedium: AppText.subtitle,
        bodyMedium: AppText.body,
        bodySmall: AppText.caption,
        labelLarge: AppText.bodyBold,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.sand,
        foregroundColor: AppColors.ink,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        iconTheme: IconThemeData(color: AppColors.ink),
        titleTextStyle: AppText.title,
      ),
      cardTheme: CardThemeData(
        color: AppColors.card,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.card,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: AppText.caption,
        labelStyle: AppText.captionBold,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.watermelon, width: 2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.mocha,
          foregroundColor: AppColors.cream,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: AppText.onMochaBold,
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.watermelon,
        foregroundColor: AppColors.ink,
        elevation: 3,
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.selected)) return AppColors.mocha;
          return Colors.transparent;
        }),
        side: const BorderSide(color: AppColors.border, width: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
