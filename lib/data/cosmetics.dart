import 'package:flutter/material.dart';

import '../theme/tide_colors.dart';

/// Cosmetic slots in the Lamp Shop. Everything is bought with shells earned
/// in play — fixed prices, never random, never real money.
enum CosmeticSlot { color, style, theme, decoration }

class Cosmetic {
  const Cosmetic({
    required this.id,
    required this.slot,
    required this.name,
    required this.blurb,
    required this.price,
    this.color,
    this.litIcon,
    this.darkIcon,
    this.gradient,
  });

  final String id;
  final CosmeticSlot slot;
  final String name;
  final String blurb;
  final int price;

  /// Lamp glow colour (color slot).
  final Color? color;

  /// Lamp icons (style slot).
  final IconData? litIcon;
  final IconData? darkIcon;

  /// Board backdrop (theme slot): top, bottom.
  final List<Color>? gradient;

  bool get isFree => price == 0;
}

const List<Cosmetic> kCosmetics = [
  // Lamp glow colours
  Cosmetic(id: 'color:seafoam', slot: CosmeticSlot.color, name: 'Seafoam', blurb: 'The harbour’s own green.', price: 0, color: TideColors.seafoamGreen),
  Cosmetic(id: 'color:aqua', slot: CosmeticSlot.color, name: 'Tide Aqua', blurb: 'Clear shallow water.', price: 40, color: TideColors.tideAqua),
  Cosmetic(id: 'color:amber', slot: CosmeticSlot.color, name: 'Bottle Amber', blurb: 'Old glass floats.', price: 70, color: TideColors.bottleAmber),
  Cosmetic(id: 'color:rose', slot: CosmeticSlot.color, name: 'Beach Rose', blurb: 'Dune flowers at dusk.', price: 110, color: TideColors.beachRose),
  Cosmetic(id: 'color:cobalt', slot: CosmeticSlot.color, name: 'Storm Cobalt', blurb: 'Deep water before rain.', price: 160, color: TideColors.stormCobalt),
  Cosmetic(id: 'color:lavender', slot: CosmeticSlot.color, name: 'Sea Lavender', blurb: 'Salt-marsh blooms.', price: 220, color: TideColors.seaLavender),

  // Lamp styles
  Cosmetic(id: 'style:bulb', slot: CosmeticSlot.style, name: 'Harbour Bulb', blurb: 'The standard pier lamp.', price: 0, litIcon: Icons.lightbulb, darkIcon: Icons.lightbulb_outline),
  Cosmetic(id: 'style:flame', slot: CosmeticSlot.style, name: 'Candle Flame', blurb: 'An old wick lantern.', price: 60, litIcon: Icons.local_fire_department, darkIcon: Icons.local_fire_department_outlined),
  Cosmetic(id: 'style:star', slot: CosmeticSlot.style, name: 'Star Lamp', blurb: 'For clear nights.', price: 120, litIcon: Icons.star_rounded, darkIcon: Icons.star_outline_rounded),
  Cosmetic(id: 'style:sun', slot: CosmeticSlot.style, name: 'Beacon Sun', blurb: 'A lighthouse lens in miniature.', price: 180, litIcon: Icons.wb_sunny, darkIcon: Icons.wb_sunny_outlined),
  Cosmetic(id: 'style:heart', slot: CosmeticSlot.style, name: 'Keeper’s Heart', blurb: 'For lamps you love.', price: 240, litIcon: Icons.favorite, darkIcon: Icons.favorite_border),

  // Board themes
  Cosmetic(id: 'theme:dusk', slot: CosmeticSlot.theme, name: 'Harbour Dusk', blurb: 'Teal evening water.', price: 0, gradient: [Color(0xFF0E2A33), Color(0xFF14414D)]),
  Cosmetic(id: 'theme:fog', slot: CosmeticSlot.theme, name: 'Sea Fog', blurb: 'Soft grey morning mist.', price: 90, gradient: [Color(0xFF2B3A40), Color(0xFF4A5C62)]),
  Cosmetic(id: 'theme:moon', slot: CosmeticSlot.theme, name: 'Moonlit Bay', blurb: 'Indigo night and silver light.', price: 150, gradient: [Color(0xFF151A3B), Color(0xFF2C3466)]),
  Cosmetic(id: 'theme:aurora', slot: CosmeticSlot.theme, name: 'Northern Aurora', blurb: 'Green ribbons over the sea.', price: 260, gradient: [Color(0xFF0B2A2A), Color(0xFF1D5B4A)]),

  // Harbour decorations (shown on the map)
  Cosmetic(id: 'deco:boat', slot: CosmeticSlot.decoration, name: 'Fishing Boat', blurb: 'A little boat moored at the pier.', price: 80),
  Cosmetic(id: 'deco:bunting', slot: CosmeticSlot.decoration, name: 'Market Bunting', blurb: 'Flags strung over the stalls.', price: 100),
  Cosmetic(id: 'deco:gulls', slot: CosmeticSlot.decoration, name: 'Gull Flock', blurb: 'Gulls circling the harbour.', price: 120),
  Cosmetic(id: 'deco:moon', slot: CosmeticSlot.decoration, name: 'Harvest Moon', blurb: 'A big moon over the water.', price: 160),
  Cosmetic(id: 'deco:beam', slot: CosmeticSlot.decoration, name: 'Sweeping Beam', blurb: 'The lighthouse beam turns.', price: 300),
];

Cosmetic cosmeticById(String id) =>
    kCosmetics.firstWhere((c) => c.id == id, orElse: () => kCosmetics.first);

Iterable<Cosmetic> cosmeticsIn(CosmeticSlot slot) =>
    kCosmetics.where((c) => c.slot == slot);

const Map<CosmeticSlot, String> kDefaultEquipped = {
  CosmeticSlot.color: 'color:seafoam',
  CosmeticSlot.style: 'style:bulb',
  CosmeticSlot.theme: 'theme:dusk',
};
