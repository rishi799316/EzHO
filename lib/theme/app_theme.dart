import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static ThemeData get gameTheme {
    const seed = Color(0xFF7C3AED);
    final colorScheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: Brightness.dark,
      primary: const Color(0xFF8B5CF6),
      secondary: const Color(0xFF22D3EE),
      tertiary: const Color(0xFFFB7185),
      surface: const Color(0xFF10172A),
      background: const Color(0xFF070B18),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF070B18),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      textTheme: GoogleFonts.spaceGroteskTextTheme().copyWith(
        displayLarge: const TextStyle(fontWeight: FontWeight.w800, color: Colors.white),
        displayMedium: const TextStyle(fontWeight: FontWeight.w800, color: Colors.white),
        titleLarge: const TextStyle(fontWeight: FontWeight.w700, color: Colors.white),
        titleMedium: const TextStyle(fontWeight: FontWeight.w700, color: Colors.white),
        bodyLarge: const TextStyle(fontWeight: FontWeight.w500, color: Color(0xFFD6DAF7)),
        bodyMedium: const TextStyle(fontWeight: FontWeight.w500, color: Color(0xFFB9C2EE)),
        bodySmall: const TextStyle(fontWeight: FontWeight.w500, color: Color(0xFF94A3B8)),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: const Color(0xFF121A33),
        selectedColor: const Color(0xFF8B5CF6).withOpacity(0.18),
        side: BorderSide.none,
        labelStyle: const TextStyle(fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF8B5CF6),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
          elevation: 0,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF10172A),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xFF23304D)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xFF23304D)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xFF22D3EE), width: 1.4),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: const Color(0xFF09101F).withOpacity(0.92),
        indicatorColor: const Color(0xFF8B5CF6).withOpacity(0.22),
        labelTextStyle: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.selected)) {
            return const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF22D3EE));
          }
          return const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF94A3B8));
        }),
      ),
      cardTheme: CardThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        elevation: 0,
        shadowColor: const Color(0x663B82F6),
        color: const Color(0xFF10172A).withOpacity(0.76),
      ),
      dividerTheme: const DividerThemeData(color: Color(0xFF23304D), thickness: 1),
    );
  }

  static const Color nodeLockedColor = Color(0xFF475569);
  static const Color nodeUnlockedColor = Color(0xFF22D3EE);
  static const Color nodeCurrentColor = Color(0xFFFB7185);
}
