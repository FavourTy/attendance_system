import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Monochromatic Color Palette
  static const Color black = Color(0xFF000000);
  static const Color white = Color(0xFFFFFFFF);
  
  // Grays for depth
  static const Color darkGray = Color(0xFF121212);
  static const Color mediumGray = Color(0xFF2C2C2C);
  static const Color gray = Color(0xFF8E8E93);
  static const Color lightGray = Color(0xFFE5E5EA);
  static const Color offWhite = Color(0xFFF2F2F7);

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: black,
      primaryColor: white,
      cardColor: darkGray,
      dividerColor: mediumGray,
      textTheme: GoogleFonts.outfitTextTheme(
        const TextTheme(
          displayLarge: TextStyle(color: white, fontWeight: FontWeight.bold, fontSize: 32),
          titleLarge: TextStyle(color: white, fontWeight: FontWeight.w700, fontSize: 20),
          titleMedium: TextStyle(color: white, fontWeight: FontWeight.w600, fontSize: 16),
          bodyLarge: TextStyle(color: white, fontSize: 16),
          bodyMedium: TextStyle(color: gray, fontSize: 14),
          labelLarge: TextStyle(color: black, fontWeight: FontWeight.w700),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: black,
        elevation: 0,
        iconTheme: IconThemeData(color: white),
        titleTextStyle: TextStyle(
          color: white,
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
      ),
      buttonTheme: const ButtonThemeData(
        buttonColor: white,
        textTheme: ButtonTextTheme.primary,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: white,
          foregroundColor: black,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: const BorderSide(color: white, width: 2),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: white,
          side: const BorderSide(color: white, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: white,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkGray,
        hintStyle: const TextStyle(color: gray),
        labelStyle: const TextStyle(color: white),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: mediumGray, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: mediumGray, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: white, width: 2),
        ),
      ),
    );
  }

  // Helper Widget Styling
  static BoxDecoration premiumCardDecoration({Color bg = darkGray, Color border = mediumGray}) {
    return BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: border, width: 1.5),
    );
  }

  static BoxDecoration statusDecoration(String status) {
    switch (status) {
      case 'Present':
        return BoxDecoration(
          color: white,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: white, width: 1.5),
        );
      case 'Late':
        return BoxDecoration(
          color: darkGray,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: white, width: 1.5),
        );
      case 'Excused':
        return BoxDecoration(
          color: black,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: gray, width: 1.5),
        );
      case 'Absent':
      default:
        return BoxDecoration(
          color: black,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: mediumGray, width: 1.5),
        );
    }
  }

  static TextStyle statusTextStyle(String status) {
    switch (status) {
      case 'Present':
        return const TextStyle(color: black, fontWeight: FontWeight.bold);
      case 'Late':
        return const TextStyle(color: white, fontWeight: FontWeight.bold);
      case 'Excused':
        return const TextStyle(color: gray, fontWeight: FontWeight.bold);
      case 'Absent':
      default:
        return const TextStyle(color: gray, fontWeight: FontWeight.normal);
    }
  }
}
