import 'package:material_ui/material_ui.dart';

class AppColors {
  AppColors._();

  // Brand Palette
  static const Color primary = Color(0xFF269B78);
  static const Color primaryLight = Color(0xFFE6F5F0);
  static const Color primaryDark = Color(0xFF1D7A5E);

  static const Color secondary = Color(0xFF2E7D91);
  static const Color secondaryLight = Color(0xFFE6F2F5);

  static const Color accent = Color(0xFFF2B86B);
  static const Color accentLight = Color(0xFFFEF6EB);

  // Light Mode Surfaces & Text
  static const Color background = Color(0xFFF7F9FC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceSubtle = Color(0xFFF1F5F9);
  static const Color textPrimary = Color(0xFF202B36);
  static const Color textSecondary = Color(0xFF718096);
  static const Color border = Color(0xFFE7ECF1);

  // Semantic Colors
  static const Color success = Color(0xFF269B78);
  static const Color successBg = Color(0xFFE6F5F0);
  static const Color warning = Color(0xFFE8A23B);
  static const Color warningBg = Color(0xFFFEF5E7);
  static const Color error = Color(0xFFD9534F);
  static const Color errorBg = Color(0xFFFDECEC);
  static const Color info = Color(0xFF2E7D91);
  static const Color infoBg = Color(0xFFE6F2F5);

  // Dark Mode Surfaces & Text
  static const Color darkBackground = Color(0xFF0F172A);
  static const Color darkSurface = Color(0xFF1E293B);
  static const Color darkSurfaceSubtle = Color(0xFF283548);
  static const Color darkTextPrimary = Color(0xFFF1F5F9);
  static const Color darkTextSecondary = Color(0xFF94A3B8);
  static const Color darkBorder = Color(0xFF334155);

  // Chart Series Palette (soft, clinical SaaS)
  static const List<Color> chartPalette = [
    Color(0xFF269B78),
    Color(0xFF2E7D91),
    Color(0xFFF2B86B),
    Color(0xFF5B8DEF),
    Color(0xFF8B6FD9),
    Color(0xFFE88D67),
  ];
}
