import 'package:flutter/material.dart';
import 'tide_colors.dart';

/// Typography for Harbor Lights. Uses the bundled `Spectral` font (offline).
/// See docs/DESIGN_LANGUAGE.md §2.
class TideText {
  TideText._();

  static const String family = 'Spectral';

  /// Responsive scale: clamp(width / 390, 0.85, 1.25).
  static double scale(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return (w / 390).clamp(0.85, 1.25);
  }

  static TextStyle _base(double size, FontWeight weight,
      {Color color = TideColors.pearl, double spacing = 0}) {
    return TextStyle(
      fontFamily: family,
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: spacing,
      height: 1.35,
    );
  }

  static TextStyle display(BuildContext c) =>
      _base(40 * scale(c), FontWeight.w700);
  static TextStyle h1(BuildContext c) => _base(30 * scale(c), FontWeight.w600);
  static TextStyle h2(BuildContext c) => _base(22 * scale(c), FontWeight.w600);
  static TextStyle body(BuildContext c,
          {Color color = TideColors.pearl}) =>
      _base(16 * scale(c), FontWeight.w400, color: color);
  static TextStyle button(BuildContext c,
          {Color color = TideColors.pearl}) =>
      _base(18 * scale(c), FontWeight.w600, color: color, spacing: 0.5);
  static TextStyle hud(BuildContext c, {Color color = TideColors.pearl}) =>
      _base(14 * scale(c), FontWeight.w500, color: color, spacing: 0.5);
  static TextStyle caption(BuildContext c,
          {Color color = TideColors.driftwood}) =>
      _base(12 * scale(c), FontWeight.w500, color: color, spacing: 0.5);
}

/// Consistent 4-pt spacing scale. See DESIGN_LANGUAGE §3.
class Gap {
  Gap._();
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}
