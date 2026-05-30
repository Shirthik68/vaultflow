import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // ── Surface tiers (obsidian dark) ──────────────────────────────────────────
  static const Color background     = Color(0xFF08080C); // #08080C — deepest black
  static const Color surface0       = Color(0xFF0C0C12); // cards baseline
  static const Color cardBg         = Color(0xFF111118); // #111118
  static const Color elevatedCardBg = Color(0xFF1A1A24); // #1A1A24
  static const Color modalBg        = Color(0xFF1E1E2E); // #1E1E2E — bottom sheets

  // ── Primary accent — Electric Indigo ──────────────────────────────────────
  static const Color accent      = Color(0xFF6366F1); // #6366F1
  static const Color accentLight = Color(0xFF818CF8); // #818CF8
  static const Color accentCyan  = Color(0xFF06B6D4); // #06B6D4 — neo teal (kept)

  // ── Semantic ──────────────────────────────────────────────────────────────
  static const Color income  = Color(0xFF10B981); // #10B981 — emerald
  static const Color expense = Color(0xFFF43F5E); // #F43F5E — coral rose
  static const Color savings = Color(0xFF3B82F6); // #3B82F6 — sky blue
  static const Color warning = Color(0xFFF59E0B); // #F59E0B — amber

  // ── Text ──────────────────────────────────────────────────────────────────
  static const Color textPrimary   = Color(0xFFF8F8FC); // #F8F8FC
  static const Color textSecondary = Color(0xFF8B8BA8); // #8B8BA8
  static const Color textTertiary  = Color(0xFF4A4A6A); // #4A4A6A

  // ── Borders ───────────────────────────────────────────────────────────────
  static const Color border      = Color(0xFF1F1F2E); // subtle separator
  static const Color borderGlow  = Color(0xFF2D2D4A); // slightly visible

  // ── Category palette ──────────────────────────────────────────────────────
  static const Color catFood      = Color(0xFFE879F9); // fuchsia
  static const Color catShopping  = Color(0xFFF472B6); // pink
  static const Color catTransport = Color(0xFF38BDF8); // sky
  static const Color catUtils     = Color(0xFFFB923C); // orange
  static const Color catSubs      = Color(0xFF34D399); // teal
  static const Color catInvest    = Color(0xFF4ADE80); // green
  static const Color catOther     = Color(0xFFA78BFA); // violet

  // ── Gradients ─────────────────────────────────────────────────────────────
  static const LinearGradient accentGradient = LinearGradient(
    colors: [accent, accentLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient electricGradient = LinearGradient(
    colors: [accentCyan, accentLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient incomeGradient = LinearGradient(
    colors: [Color(0xFF10B981), Color(0xFF059669)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient expenseGradient = LinearGradient(
    colors: [Color(0xFFF43F5E), Color(0xFFBE123C)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient heroCardGradient = LinearGradient(
    colors: [
      Color(0xFF1A1432),
      Color(0xFF0D0D1A),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient meshGradient = LinearGradient(
    colors: [
      Color(0x1A6366F1),
      Color(0x0A06B6D4),
      Color(0x00000000),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    stops: [0.0, 0.5, 1.0],
  );

  static LinearGradient shimmerGradient = LinearGradient(
    colors: [
      const Color(0xFF111118),
      const Color(0xFF1A1A24),
      const Color(0xFF111118),
    ],
    stops: const [0.1, 0.5, 0.9],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient glassGradient = LinearGradient(
    colors: [
      Color(0x10FFFFFF),
      Color(0x03FFFFFF),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ── Shadows / glows ───────────────────────────────────────────────────────
  static List<BoxShadow> premiumGlow(
    Color color, {
    double opacity = 0.25,
    double radius = 20.0,
  }) {
    return [
      BoxShadow(
        color: color.withOpacity(opacity),
        blurRadius: radius,
        spreadRadius: -2,
        offset: const Offset(0, 6),
      ),
      BoxShadow(
        color: color.withOpacity(opacity * 0.4),
        blurRadius: radius * 2.5,
        spreadRadius: -8,
        offset: const Offset(0, 14),
      ),
    ];
  }

  static List<BoxShadow> get sleekShadows => [
    BoxShadow(
      color: Colors.black.withOpacity(0.5),
      blurRadius: 20,
      spreadRadius: -6,
      offset: const Offset(0, 10),
    ),
    BoxShadow(
      color: Colors.black.withOpacity(0.25),
      blurRadius: 40,
      spreadRadius: -12,
      offset: const Offset(0, 20),
    ),
  ];

  // ── Card bottom edge (NeoPOP-style depth) ─────────────────────────────────
  static List<BoxShadow> neopopDepth(Color color) => [
    BoxShadow(
      color: color.withOpacity(0.35),
      blurRadius: 0,
      spreadRadius: 0,
      offset: const Offset(0, 3),
    ),
    BoxShadow(
      color: color.withOpacity(0.15),
      blurRadius: 8,
      spreadRadius: -2,
      offset: const Offset(0, 6),
    ),
  ];

  // ── Material Theme ────────────────────────────────────────────────────────
  static ThemeData get darkTheme {
    final base = ThemeData.dark(useMaterial3: true);
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      primaryColor: accent,
      cardColor: cardBg,
      dividerColor: border,
      textTheme: GoogleFonts.interTextTheme(
        base.textTheme.copyWith(
          // 48px hero for balance amounts
          displayLarge: const TextStyle(
            color: textPrimary,
            fontSize: 42,
            fontWeight: FontWeight.w900,
            letterSpacing: -2.0,
            height: 1.0,
          ),
          displayMedium: const TextStyle(
            color: textPrimary,
            fontSize: 28,
            fontWeight: FontWeight.w800,
            letterSpacing: -1.0,
          ),
          titleLarge: const TextStyle(
            color: textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
          ),
          titleMedium: const TextStyle(
            color: textPrimary,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
          bodyLarge: const TextStyle(
            color: textPrimary,
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
          bodyMedium: const TextStyle(
            color: textSecondary,
            fontSize: 13,
            fontWeight: FontWeight.w400,
          ),
          labelLarge: const TextStyle(
            color: textPrimary,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.8,
          ),
          labelSmall: const TextStyle(
            color: textSecondary,
            fontSize: 10,
            fontWeight: FontWeight.w500,
            letterSpacing: 1.2,
          ),
        ),
      ),
      colorScheme: const ColorScheme.dark(
        surface: cardBg,
        onSurface: textPrimary,
        primary: accent,
        secondary: accentLight,
        error: expense,
      ),
      // ── Input decoration defaults
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardBg,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: accent, width: 1.5),
        ),
        hintStyle: const TextStyle(color: textSecondary, fontSize: 13),
      ),
    );
  }
}
