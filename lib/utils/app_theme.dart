
import 'package:flutter/material.dart';

class AppTheme {
  static const Color primaryDark = Color(0xFF0D1B2A);
  static const Color primaryMid  = Color(0xFF1B2A3B);
  static const Color accent      = Color(0xFFE63946);
  static const Color accentLight = Color(0xFFFF6B6B);
  static const Color surface     = Color(0xFF1E2D3D);
  static const Color cardBg      = Color(0xFF243447);
  static const Color textPrimary = Color(0xFFECF0F1);
  static const Color textSecond  = Color(0xFF95A5A6);
  static const Color success     = Color(0xFF2ECC71);
  static const Color warning     = Color(0xFFF39C12);
  static const Color info        = Color(0xFF3498DB);

  static const Color critical = Color(0xFFE63946);
  static const Color high     = Color(0xFFFF6B35);
  static const Color medium   = Color(0xFFF4D03F);
  static const Color low      = Color(0xFF2ECC71);

  static Color priorityColor(String priority) {
    switch (priority) {
      case 'Critical':
        return critical;
      case 'High':
        return high;
      case 'Medium':
        return medium;
      case 'Low':
        return low;
      default:
        return textSecond;
    }
  }

  static Color statusColor(String status) {
    switch (status) {
      case 'Resolved':
        return success;
      case 'In Progress':
        return warning;
      case 'Reported':
        return info;
      default:
        return textSecond;
    }
  }

  static IconData categoryIcon(String category) {
    switch (category) {
      case 'Medical':
        return Icons.local_hospital_rounded;
      case 'Fire':
        return Icons.local_fire_department_rounded;
      case 'Security':
        return Icons.security_rounded;
      case 'Natural Disaster':
        return Icons.tornado_rounded;
      case 'Accident':
        return Icons.car_crash_rounded;
      case 'Infrastructure':
        return Icons.foundation_rounded;
      default:
        return Icons.report_problem_rounded;
    }
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: primaryDark,
      colorScheme: const ColorScheme.dark(
        primary: accent,
        secondary: accentLight,
        surface: surface,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: textPrimary,
      ),

      appBarTheme: const AppBarTheme(
        backgroundColor: primaryMid,
        foregroundColor: textPrimary,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),

      cardTheme: CardThemeData(
        color: cardBg,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF2C3E50), width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: accent, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: critical, width: 1),
        ),
        labelStyle: const TextStyle(color: textSecond),
        hintStyle: const TextStyle(color: textSecond),
        prefixIconColor: textSecond,
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
      ),

      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          color: textPrimary,
          fontSize: 28,
          fontWeight: FontWeight.w800,
        ),
        headlineMedium: TextStyle(
          color: textPrimary,
          fontSize: 22,
          fontWeight: FontWeight.w700,
        ),
        titleLarge: TextStyle(
          color: textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
        titleMedium: TextStyle(
          color: textPrimary,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
        bodyLarge: TextStyle(color: textPrimary, fontSize: 15),
        bodyMedium: TextStyle(color: textSecond, fontSize: 13),
        labelSmall: TextStyle(color: textSecond, fontSize: 11),
      ),

      chipTheme: ChipThemeData(
        backgroundColor: surface,
        labelStyle: const TextStyle(color: textPrimary, fontSize: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),

      dividerColor: const Color(0xFF2C3E50),
    );
  }
}
