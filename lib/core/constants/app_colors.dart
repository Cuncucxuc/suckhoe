import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF059669);
  static const Color primaryLight = Color(0xFF34D399);
  static const Color primaryDark = Color(0xFF047857);
  static const Color primaryContainer = Color(0xFFECFDF5);

  static const Color secondary = Color(0xFF0D9488);
  static const Color secondaryLight = Color(0xFF2DD4BF);
  static const Color secondaryContainer = Color(0xFFF0FDFA);

  static const Color accent = Color(0xFFFF7043);
  static const Color accentLight = Color(0xFFFFEDE6);

  static const Color error = Color(0xFFE11D48);
  static const Color errorLight = Color(0xFFFFF1F2);
  static const Color warning = Color(0xFFD97706);
  static const Color warningLight = Color(0xFFFFFBEB);
  static const Color success = Color(0xFF16A34A);
  static const Color successLight = Color(0xFFF0FDF4);
  static const Color info = Color(0xFF0284C7);
  static const Color infoLight = Color(0xFFF0F9FF);

  static const Color background = Color(0xFFF4F8F6);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF1F5F3);
  static const Color onSurface = Color(0xFF0F172A);
  static const Color onSurfaceVariant = Color(0xFF64748B);
  static const Color divider = Color(0xFFE2E8F0);
  static const Color shadow = Color(0x140F172A);

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF059669), Color(0xFF0D9488)],
  );

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF047857), Color(0xFF059669), Color(0xFF14B8A6)],
  );

  static const LinearGradient softSurfaceGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFECFDF5), Color(0xFFFFFFFF)],
  );

  static const Color bmi = Color(0xFF6366F1);
  static const Color heartRate = Color(0xFFF43F5E);
  static const Color bloodPressure = Color(0xFFF97316);
  static const Color water = Color(0xFF0EA5E9);
  static const Color exercise = Color(0xFF10B981);
  static const Color sleep = Color(0xFF8B5CF6);
  static const Color nutrition = Color(0xFFF59E0B);
  static const Color mood = Color(0xFFEC4899);

  static List<BoxShadow> get softShadow => [
        BoxShadow(
          color: const Color(0xFF0F172A).withValues(alpha: 0.05),
          blurRadius: 16,
          offset: const Offset(0, 4),
        ),
      ];

  static List<BoxShadow> coloredShadow(Color color) => [
        BoxShadow(
          color: color.withValues(alpha: 0.18),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ];
}
