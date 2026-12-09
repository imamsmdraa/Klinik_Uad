import 'package:flutter/material.dart';

/// Design tokens and semantic colors for Klinik UAD.
/// Palette: UAD Clinical Emerald Green with calming medical teal accents
/// and warm-neutral clinical surfaces.
abstract final class AppColors {
  // Brand Colors
  static const Color primary = Color(0xFF1F7A4D);
  static const Color primaryDark = Color(0xFF0A3D2C);
  static const Color primaryLight = Color(0xFF34A867);
  static const Color primaryContainer = Color(0xFFE6F5EC);
  static const Color onPrimary = Colors.white;
  static const Color onPrimaryContainer = Color(0xFF0A3D2C);

  // Secondary & Accent
  static const Color secondary = Color(0xFF4CC38A);
  static const Color secondaryContainer = Color(0xFFECF9F2);
  static const Color accent = Color(0xFF0F9D8F);
  static const Color accentContainer = Color(0xFFE0F5F3);
  static const Color onAccent = Color(0xFF085C54);

  // Background & Surfaces
  static const Color background = Color(0xFFF5F8F6);
  static const Color surface = Colors.white;
  static const Color surfaceVariant = Color(0xFFEEF4F0);
  static const Color surfaceSubtle = Color(0xFFF7FBF9);

  // Text Colors
  static const Color textPrimary = Color(0xFF13221A);
  static const Color textSecondary = Color(0xFF5A6E63);
  static const Color textTertiary = Color(0xFF8C9E94);
  static const Color textOnPrimary = Colors.white;

  // Status & Feedback
  static const Color success = Color(0xFF2E9456);
  static const Color successContainer = Color(0xFFE5F6EC);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningContainer = Color(0xFFFFF7E6);
  static const Color danger = Color(0xFFE5484D);
  static const Color dangerContainer = Color(0xFFFFECEC);
  static const Color info = Color(0xFF0284C7);
  static const Color infoContainer = Color(0xFFE0F2FE);

  // Borders & Dividers
  static const Color border = Color(0xFFE2EBE5);
  static const Color borderLight = Color(0xFFEDF3EF);
  static const Color divider = Color(0xFFE8F0EB);

  // Healthcare Gradients (Harmonious UAD Clinical Emerald & Teal)
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0A3D2C), Color(0xFF1F7A4D), Color(0xFF34A867)],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0D4A35), Color(0xFF1F7A4D)],
  );

  static const LinearGradient headerGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFE3F4EA), Color(0xFFF5F8F6)],
  );

  static const LinearGradient walletCardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF093627), Color(0xFF16653E), Color(0xFF0F8B7E)],
  );

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0F9D8F), Color(0xFF1F7A4D)],
  );
}
