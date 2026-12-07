import 'package:flutter/material.dart';

/// Palette for Harbor Lights. See docs/DESIGN_LANGUAGE.md §1.
class TideColors {
  TideColors._();

  // Surrounding world (cool tide-night)
  static const tideNight = Color(0xFF0E2A33);
  static const deepLagoon = Color(0xFF14414D);
  static const wetSand = Color(0xFF1C5360);
  static const seaFoam = Color(0xFFCFE9E4);

  // Furnace & hot glass (warm)
  static const whiteHot = Color(0xFFFFF4E0);
  static const furnaceAmber = Color(0xFFFF9A3C);
  static const ember = Color(0xFFE8541E);
  static const bankedCoal = Color(0xFF7A2E12);

  // Sea-glass tints (cooled glass / unlockable sand colors)
  static const seafoamGreen = Color(0xFF7FD1B9);
  static const tideAqua = Color(0xFF5FB7D4);
  static const bottleAmber = Color(0xFFC9933F);
  static const beachRose = Color(0xFFE69AA8);
  static const stormCobalt = Color(0xFF4F77C2);
  static const seaLavender = Color(0xFF9C8FD1);

  // Functional
  static const pearl = Color(0xFFF3EFE6);
  static const driftwood = Color(0xFFA7B8B5);

  /// Standard vertical background gradient for every screen.
  static const backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [tideNight, deepLagoon],
  );
}

/// A selectable sea-glass sand color.
class SandColor {
  final String id;
  final String name;
  final Color color;
  final int price; // in shells; 0 = free/default

  const SandColor({
    required this.id,
    required this.name,
    required this.color,
    required this.price,
  });
}

/// The catalogue of sand colors the player can unlock. See DESIGN_LANGUAGE §1.
const List<SandColor> kSandColors = [
  SandColor(id: 'seafoam', name: 'Seafoam Green', color: TideColors.seafoamGreen, price: 0),
  SandColor(id: 'aqua', name: 'Tide Aqua', color: TideColors.tideAqua, price: 40),
  SandColor(id: 'amber', name: 'Bottle Amber', color: TideColors.bottleAmber, price: 70),
  SandColor(id: 'rose', name: 'Beach Rose', color: TideColors.beachRose, price: 110),
  SandColor(id: 'cobalt', name: 'Storm Cobalt', color: TideColors.stormCobalt, price: 160),
  SandColor(id: 'lavender', name: 'Sea Lavender', color: TideColors.seaLavender, price: 220),
];

SandColor sandColorById(String id) =>
    kSandColors.firstWhere((c) => c.id == id, orElse: () => kSandColors.first);
