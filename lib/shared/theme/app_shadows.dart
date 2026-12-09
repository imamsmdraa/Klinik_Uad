import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Soft healthcare shadows with smooth ambient dispersion.
abstract final class AppShadows {
  static const List<BoxShadow> subtle = [
    BoxShadow(
      color: Color(0x0A0A3D2C),
      offset: Offset(0, 2),
      blurRadius: 10,
      spreadRadius: 0,
    ),
  ];

  static const List<BoxShadow> card = [
    BoxShadow(
      color: Color(0x100A3D2C),
      offset: Offset(0, 6),
      blurRadius: 20,
      spreadRadius: -2,
    ),
    BoxShadow(
      color: Color(0x060A3D2C),
      offset: Offset(0, 1),
      blurRadius: 4,
      spreadRadius: 0,
    ),
  ];

  static const List<BoxShadow> elevated = [
    BoxShadow(
      color: Color(0x1A0A3D2C),
      offset: Offset(0, 10),
      blurRadius: 28,
      spreadRadius: -4,
    ),
  ];

  static List<BoxShadow> primaryGlow = [
    BoxShadow(
      color: AppColors.primary.withAlpha(55),
      offset: const Offset(0, 10),
      blurRadius: 24,
      spreadRadius: -2,
    ),
  ];

  static List<BoxShadow> accentGlow = [
    BoxShadow(
      color: AppColors.accent.withAlpha(50),
      offset: const Offset(0, 8),
      blurRadius: 20,
      spreadRadius: -2,
    ),
  ];

  static const List<BoxShadow> bottomNav = [
    BoxShadow(
      color: Color(0x120A3D2C),
      offset: Offset(0, -4),
      blurRadius: 22,
      spreadRadius: 0,
    ),
  ];
}
