import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Primary - Vibrant Red
  static const primary = Color(0xFFD32F2F);
  static const primaryLight = Color(0xFFEF5350);
  static const primaryDark = Color(0xFFB71C1C);

  // Secondary - Bright Yellow
  static const secondary = Color(0xFFFBC02D);
  static const secondaryLight = Color(0xFFFFF176);
  static const secondaryDark = Color(0xFFF9A825);

  // Supporting
  static const blue = Color(0xFF1976D2);
  static const brown = Color(0xFF795548);

  // Dark Background
  static const darkBg = Color(0xFFB71C1C);

  // Neutrals
  static const white = Color(0xFFFFFFFF);
  static const black = Color(0xFF000000);
  static const lightGray = Color(0xFFF5F5F5);
  static const gray = Color(0xFFE0E0E0);
  static const mediumGray = Color(0xFF9E9E9E);
  static const darkGray = Color(0xFF616161);

  // Status
  static const success = Color(0xFFD32F2F);
  static const warning = Color(0xFFFBC02D);
  static const error = Color(0xFFD32F2F);
  static const info = Color(0xFF1976D2);

  // Backgrounds
  static const background = Color(0xFFFAFAFA);
  static const cardBackground = Color(0xFFFFFFFF);
  static const headerBackground = Color(0xFFD32F2F);

  // Text
  static const textPrimary = Color(0xFF212121);
  static const textSecondary = Color(0xFF757575);
  static const textLight = Color(0xFFFFFFFF);
  static const textMuted = Color(0xFF9E9E9E);

  // Tab bar
  static const tabActive = Color(0xFFD32F2F);
  static const tabInactive = Color(0xFF9E9E9E);
}

class AppSizes {
  static const double xs = 10;
  static const double small = 12;
  static const double medium = 14;
  static const double regular = 16;
  static const double large = 18;
  static const double xlarge = 20;
  static const double xxlarge = 24;
  static const double xxxlarge = 28;
  static const double title = 32;

  static const double paddingXS = 4;
  static const double paddingS = 8;
  static const double padding = 16;
  static const double paddingL = 24;
  static const double paddingXL = 32;
  static const double radius = 12;
  static const double radiusLarge = 16;
  static const double radiusXL = 24;
}

class AppTheme {
  static ThemeData get theme => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      secondary: AppColors.secondary,
      surface: AppColors.background,
    ),
    scaffoldBackgroundColor: AppColors.background,
    textTheme: GoogleFonts.poppinsTextTheme(),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.darkBg,
      foregroundColor: AppColors.white,
      elevation: 0,
    ),
  );
}

List<BoxShadow> get smallShadow => [
  BoxShadow(
    color: Colors.black.withValues(alpha: 0.08),
    blurRadius: 2,
    offset: const Offset(0, 1),
  ),
];

List<BoxShadow> get mediumShadow => [
  BoxShadow(
    color: Colors.black.withValues(alpha: 0.12),
    blurRadius: 4,
    offset: const Offset(0, 2),
  ),
];

List<BoxShadow> get largeShadow => [
  BoxShadow(
    color: Colors.black.withValues(alpha: 0.15),
    blurRadius: 8,
    offset: const Offset(0, 4),
  ),
];
