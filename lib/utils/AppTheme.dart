import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'AppColors.dart';

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      primaryColor: AppColors.darkBlueDiamond,
      scaffoldBackgroundColor: const Color(0xFFF8FAFC),
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.darkBlueDiamond,
        primary: AppColors.darkBlueDiamond,
        secondary: AppColors.mintDiamond,
        surface: Colors.white,
        background: const Color(0xFFF8FAFC),
      ),
      textTheme: GoogleFonts.outfitTextTheme().copyWith(
        displayLarge: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: AppColors.darkBlueDiamond),
        displayMedium: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: AppColors.darkBlueDiamond),
        displaySmall: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: AppColors.darkBlueDiamond),
        headlineMedium: GoogleFonts.outfit(fontWeight: FontWeight.w600, color: AppColors.blackColor),
        titleLarge: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: AppColors.blackColor),
        bodyLarge: GoogleFonts.inter(color: AppColors.blackColor),
        bodyMedium: GoogleFonts.inter(color: Colors.grey[800]),
        labelLarge: GoogleFonts.inter(fontWeight: FontWeight.w600, color: Colors.white),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: AppColors.darkBlueDiamond),
        titleTextStyle: GoogleFonts.outfit(
          color: AppColors.darkBlueDiamond,
          fontWeight: FontWeight.w700,
          fontSize: 20,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.darkBlueDiamond,
          foregroundColor: Colors.white,
          elevation: 2,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.inter(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 4,
        shadowColor: Colors.black.withOpacity(0.05),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.grey[50],
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[200]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[200]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.darkBlueDiamond, width: 2),
        ),
        labelStyle: GoogleFonts.inter(color: Colors.grey[600]),
        hintStyle: GoogleFonts.inter(color: Colors.grey[400]),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Colors.white,
        selectedItemColor: AppColors.darkBlueDiamond,
        unselectedItemColor: Colors.grey,
        elevation: 10,
        type: BottomNavigationBarType.fixed,
      ),
    );
  }
}
