import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../constants/app_sizes.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.light(
        primary:   AppColors.orange,
        secondary: AppColors.green,
        surface:   AppColors.backgroundCard,
        error:     AppColors.error,
      ),

      // Typography
      textTheme: GoogleFonts.plusJakartaSansTextTheme().copyWith(
        displayLarge: GoogleFonts.plusJakartaSans(
          fontSize: AppSizes.fontHero,
          fontWeight: FontWeight.w900,
          color: AppColors.textDark,
        ),
        displayMedium: GoogleFonts.plusJakartaSans(
          fontSize: AppSizes.fontXxl,
          fontWeight: FontWeight.w800,
          color: AppColors.textDark,
        ),
        displaySmall: GoogleFonts.plusJakartaSans(
          fontSize: AppSizes.fontXl,
          fontWeight: FontWeight.w800,
          color: AppColors.textDark,
        ),
        headlineMedium: GoogleFonts.plusJakartaSans(
          fontSize: AppSizes.fontLg,
          fontWeight: FontWeight.w800,
          color: AppColors.textDark,
        ),
        titleLarge: GoogleFonts.plusJakartaSans(
          fontSize: AppSizes.fontBase,
          fontWeight: FontWeight.w700,
          color: AppColors.textDark,
        ),
        bodyLarge: GoogleFonts.plusJakartaSans(
          fontSize: AppSizes.fontBase,
          fontWeight: FontWeight.w400,
          color: AppColors.textBody,
        ),
        bodyMedium: GoogleFonts.plusJakartaSans(
          fontSize: AppSizes.fontMd,
          fontWeight: FontWeight.w400,
          color: AppColors.textMuted,
        ),
        bodySmall: GoogleFonts.plusJakartaSans(
          fontSize: AppSizes.fontSm,
          fontWeight: FontWeight.w400,
          color: AppColors.textHint,
        ),
        labelLarge: GoogleFonts.plusJakartaSans(
          fontSize: AppSizes.fontBase,
          fontWeight: FontWeight.w800,
          color: Colors.white,
        ),
      ),

      // AppBar
      appBarTheme: AppBarTheme(
        backgroundColor:  AppColors.background,
        elevation:        0,
        centerTitle:      false,
        iconTheme:        const IconThemeData(color: AppColors.green),
        titleTextStyle:   GoogleFonts.plusJakartaSans(
          fontSize:   AppSizes.fontLg,
          fontWeight: FontWeight.w800,
          color:      AppColors.green,
        ),
      ),

      // Elevated Button
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor:  AppColors.orange,
          foregroundColor:  Colors.white,
          minimumSize:      const Size(double.infinity, AppSizes.buttonHeight),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusFull),
          ),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize:   AppSizes.fontBase,
            fontWeight: FontWeight.w800,
          ),
          elevation: 0,
        ),
      ),

      // Outlined Button
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.green,
          minimumSize:     const Size(double.infinity, AppSizes.buttonHeight),
          side: const BorderSide(color: AppColors.green, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusFull),
          ),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize:   AppSizes.fontBase,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),

      // Input Decoration
      inputDecorationTheme: InputDecorationTheme(
        filled:      true,
        fillColor:   AppColors.backgroundMuted,
        hintStyle:   GoogleFonts.plusJakartaSans(
          fontSize: AppSizes.fontBase,
          color:    AppColors.textHint,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSizes.lg,
          vertical:   AppSizes.md,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          borderSide:   const BorderSide(color: AppColors.border, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          borderSide:   const BorderSide(color: AppColors.border, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          borderSide:   const BorderSide(color: AppColors.orange, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          borderSide:   const BorderSide(color: AppColors.error, width: 1.5),
        ),
      ),

      // Card
      cardTheme: CardThemeData(
        color:     AppColors.backgroundCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
          side: const BorderSide(color: AppColors.border, width: .5),
        ),
        margin: EdgeInsets.zero,
      ),

      // Chip
      chipTheme: ChipThemeData(
        backgroundColor:  AppColors.backgroundCard,
        selectedColor:    AppColors.orange,
        labelStyle: GoogleFonts.plusJakartaSans(
          fontSize:   AppSizes.fontSm,
          fontWeight: FontWeight.w700,
        ),
        side: const BorderSide(color: AppColors.border, width: 1.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusFull),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.md,
          vertical:   AppSizes.xs,
        ),
      ),

      // Divider
      dividerTheme: const DividerThemeData(
        color:     AppColors.borderLight,
        thickness: 0.5,
        space:     0,
      ),
    );
  }
}