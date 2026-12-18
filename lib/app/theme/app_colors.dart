import 'package:material_ui/material_ui.dart';

/// Pure DentalKart (https://www.dentalkart.com/) color system — zero green.
/// Primary trust blue (#1D70CA), deep clinical navy (#205375), cerulean (#2483B9),
/// soft ice-blue surfaces (#E1F2FC / #D3EEFF), and signature orange CTAs (#F58220 / #FF6D00).
class AppColors {
  AppColors._();

  // Brand Palette (DentalKart)
  static const Color primary = Color(0xFF1D70CA);
  static const Color primaryLight = Color(0xFFE1F2FC);
  static const Color primaryDark = Color(0xFF155499);

  static const Color secondary = Color(0xFF205375);
  static const Color secondaryLight = Color(0xFFD3EEFF);
  static const Color cerulean = Color(0xFF2483B9);
  static const Color skyBorder = Color(0xFFBDD9F0);

  static const Color accent = Color(0xFFF58220);
  static const Color accentLight = Color(0xFFFFF2E6);
  static const Color accentBright = Color(0xFFFF6D00);

  // Light Mode Surfaces & Text
  static const Color background = Color(0xFFF4F7FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceSubtle = Color(0xFFEAF3FA);
  static const Color textPrimary = Color(0xFF1D2B36);
  static const Color textSecondary = Color(0xFF556575);
  static const Color textMuted = Color(0xFF8A96A3);
  static const Color border = Color(0xFFDDE0E3);

  // Semantic Colors (Zero green — DentalKart Blue, Cerulean, Orange, and Red)
  static const Color success = Color(0xFF1D70CA);
  static const Color successBg = Color(0xFFE1F2FC);
  static const Color warning = Color(0xFFF58220);
  static const Color warningBg = Color(0xFFFFF2E6);
  static const Color error = Color(0xFFD94848);
  static const Color errorBg = Color(0xFFFDECEC);
  static const Color info = Color(0xFF2483B9);
  static const Color infoBg = Color(0xFFD3EEFF);

  // Dark Mode Surfaces & Text (Deep DentalKart Navy)
  static const Color darkBackground = Color(0xFF0D1824);
  static const Color darkSurface = Color(0xFF152434);
  static const Color darkSurfaceSubtle = Color(0xFF1E3247);
  static const Color darkTextPrimary = Color(0xFFF1F5F9);
  static const Color darkTextSecondary = Color(0xFF9FB0C2);
  static const Color darkBorder = Color(0xFF2A3F55);

  // Chart Series Palette (100% DentalKart Blue, Orange, Navy, Cerulean)
  static const List<Color> chartPalette = [
    Color(0xFF1D70CA),
    Color(0xFFF58220),
    Color(0xFF205375),
    Color(0xFF2483B9),
    Color(0xFFFF6D00),
    Color(0xFF556575),
  ];
}
