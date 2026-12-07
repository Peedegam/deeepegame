import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/tide_colors.dart';

/// State of one district on the map.
class DistrictLight {
  const DistrictLight({required this.solved, required this.unlocked, this.total = 15});
  final int solved;
  final int total;
  final bool unlocked;
}

/// Code-drawn harbour panorama: pier, market, old town, shipyard, lighthouse.
/// Each district has 15 lamps; one lights for every board solved there.
class HarborPainter extends CustomPainter {
  HarborPainter({
    required this.districts,
    required this.time,
    this.decorations = const {},
    this.focus,
    this.focusGlow = 1,
  }) : super(repaint: time);

  final List<DistrictLight> districts;

  /// 0..1 repeating clock for waves, flicker and gulls.
  final Animation<double> time;
  final Set<String> decorations;

  /// District index being celebrated, and how far its lights have come on.
  final int? focus;
  final double focusGlow;

  static const _wood = Color(0xFF3B2A22);
  static const _woodLit = Color(0xFF6B4A35);
  static const _stone = Color(0xFF223C45);

  @override
  void paint(Canvas canvas, Size size) {
    final t = time.value;
    final w = size.width, h = size.height;
    final seaY = h * 0.72;

    // Sky
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0A1E2A), Color(0xFF173B4A), Color(0xFF2A5560)],
        ).createShader(Offset.zero & size),
    );
    // Stars
    final rnd = math.Random(3);
    for (var i = 0; i < 70; i++) {
      final x = rnd.nextDouble() * w;
      final y = rnd.nextDouble() * seaY * 0.6;
      final tw = 0.4 + 0.6 * (0.5 + 0.5 * math.sin((t * 2 + i * 0.37) * math.pi * 2));
      canvas.drawCircle(Offset(x, y), 0.8 + rnd.nextDouble(),
          Paint()..color = TideColors.pearl.withValues(alpha: 0.25 * tw));
    }
    if (decorations.contains('deco:moon')) {
      final c = Offset(w * 0.16, h * 0.16);
      canvas.drawCircle(c, 34, Paint()..color = const Color(0x33FFF4E0)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18));
      canvas.drawCircle(c, 20, Paint()..color = const Color(0xFFF7EBD0));
    }

    // Distant hills and a far shore so the sky never feels empty.
    final hills = Path()..moveTo(0, seaY);
    for (var x = 0.0; x <= w; x += 20) {
      hills.lineTo(x, seaY - seaY * 0.28 - 26 * math.sin(x / 160) - 14 * math.sin(x / 57 + 1));
    }
    hills
      ..lineTo(w, seaY)
      ..close();
    canvas.drawPath(hills, Paint()..color = const Color(0xFF13313B));
    final farLights = math.Random(11);
    final litTotal = districts.fold<int>(0, (a, d) => a + d.solved);
    for (var i = 0; i < 40; i++) {
      final x = farLights.nextDouble() * w;
      final y = seaY - farLights.nextDouble() * seaY * 0.18 - 6;
      final on = i < litTotal * 40 ~/ 75;
      canvas.drawCircle(Offset(x, y), 1.2,
          Paint()..color = on ? TideColors.furnaceAmber.withValues(alpha: 0.7) : const Color(0xFF0E252D));
    }

    // Districts are drawn at a base height of ~220px and stretched upward to
    // fill tall screens.
    final k = (seaY / 230).clamp(1.0, 1.9);
    final seg = w / 5;
    for (var d = 0; d < districts.length && d < 5; d++) {
      final rect = Rect.fromLTWH(seg * d, 0, seg, seaY);
      final info = districts[d];
      var lit = info.solved;
      if (focus == d) lit = (info.solved * focusGlow).round();
      canvas.save();
      canvas.translate(0, seaY);
      canvas.scale(1, k);
      canvas.translate(0, -seaY);
      final lamps = _drawDistrict(canvas, d, rect, info.unlocked, t);
      canvas.restore();
      for (var i = 0; i < lamps.length; i++) {
        final p = Offset(lamps[i].dx, seaY - (seaY - lamps[i].dy) * k);
        _lamp(canvas, p, on: info.unlocked && i < lit, t: t, i: i);
      }
      if (!info.unlocked) _lock(canvas, Offset(rect.center.dx, seaY - 120 * k));
    }

    // Sea
    canvas.drawRect(
      Rect.fromLTWH(0, seaY, w, h - seaY),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF12404C), Color(0xFF0B2630)],
        ).createShader(Rect.fromLTWH(0, seaY, w, h - seaY)),
    );
    // Reflections of lit districts
    for (var d = 0; d < districts.length && d < 5; d++) {
      final info = districts[d];
      if (!info.unlocked || info.solved == 0) continue;
      final a = (info.solved / info.total).clamp(0.0, 1.0);
      final cx = seg * (d + 0.5);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx, seaY + 16), width: seg * 0.7, height: 26),
        Paint()
          ..color = TideColors.furnaceAmber.withValues(alpha: 0.18 * a)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
      );
    }
    // Waves
    final wave = Paint()
      ..color = TideColors.seaFoam.withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    for (var k = 0; k < 4; k++) {
      final y = seaY + 10 + k * (h - seaY) / 4.5;
      final path = Path()..moveTo(0, y);
      for (var x = 0.0; x <= w; x += 8) {
        path.lineTo(x, y + 2.5 * math.sin((x / 40) + t * math.pi * 2 + k));
      }
      canvas.drawPath(path, wave);
    }

    if (decorations.contains('deco:boat')) {
      final bob = 2 * math.sin(t * math.pi * 2);
      _boat(canvas, Offset(seg * 0.78, seaY + 14 + bob));
    }
    if (decorations.contains('deco:gulls')) {
      final gull = Paint()
        ..color = TideColors.pearl.withValues(alpha: 0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6;
      for (var g = 0; g < 4; g++) {
        final x = ((t + g * 0.23) % 1) * w;
        final y = h * (0.12 + 0.05 * g) + 6 * math.sin((t * 4 + g) * math.pi);
        final p = Path()
          ..moveTo(x - 7, y)
          ..quadraticBezierTo(x - 3, y - 5, x, y)
          ..quadraticBezierTo(x + 3, y - 5, x + 7, y);
        canvas.drawPath(p, gull);
      }
    }
  }

  // ---------------------------------------------------------------- pieces
  List<Offset> _drawDistrict(Canvas c, int d, Rect r, bool unlocked, double t) {
    final base = unlocked ? _woodLit : _wood;
    final fill = Paint()..color = unlocked ? base : base.withValues(alpha: 0.7);
    final stone = Paint()..color = unlocked ? const Color(0xFF2E5560) : _stone;
    final lamps = <Offset>[];
    final b = r.bottom;
    switch (d) {
      case 0: // The Pier: planks out over water with lantern posts.
        c.drawRect(Rect.fromLTWH(r.left + r.width * 0.05, b - 18, r.width * 0.9, 8), fill);
        for (var i = 0; i < 8; i++) {
          final x = r.left + r.width * (0.1 + i * 0.11);
          c.drawRect(Rect.fromLTWH(x, b - 12, 4, 14), fill);
        }
        // Tall lantern posts with a rope strung between their tops.
        final rope = Paint()
          ..color = fill.color.withValues(alpha: 0.8)
          ..strokeWidth = 1;
        for (var i = 0; i < 8; i++) {
          final x = r.left + r.width * (0.1 + i * 0.11);
          c.drawRect(Rect.fromLTWH(x, b - 70, 2, 52), fill);
          if (i < 7) {
            c.drawLine(Offset(x + 1, b - 70), Offset(x + 1 + r.width * 0.055, b - 62), rope);
            c.drawLine(Offset(x + 1 + r.width * 0.055, b - 62), Offset(x + 1 + r.width * 0.11, b - 70), rope);
          }
        }
        for (var i = 0; i < 15; i++) {
          if (i < 8) {
            lamps.add(Offset(r.left + r.width * (0.1 + i * 0.11) + 1, b - 72));
          } else {
            lamps.add(Offset(r.left + r.width * (0.1 + (i - 8) * 0.11 + 0.055) + 1, b - 60));
          }
        }
      case 1: // Fish Market: stalls with awnings.
        for (var s = 0; s < 3; s++) {
          final x = r.left + r.width * (0.06 + s * 0.31);
          final sw = r.width * 0.27;
          c.drawRect(Rect.fromLTWH(x, b - 60, sw, 60), stone);
          final awning = Path()
            ..moveTo(x - 4, b - 60)
            ..lineTo(x + sw + 4, b - 60)
            ..lineTo(x + sw - 2, b - 74)
            ..lineTo(x + 2, b - 74)
            ..close();
          c.drawPath(awning, Paint()..color = unlocked ? const Color(0xFF8C3B3B) : const Color(0xFF3A2525));
          for (var k = 0; k < 5; k++) {
            lamps.add(Offset(x + sw * (0.12 + k * 0.19), b - 40 + (k.isEven ? 0 : 12)));
          }
        }
        if (decorations.contains('deco:bunting')) {
          final line = Paint()..color = TideColors.pearl.withValues(alpha: 0.5)..strokeWidth = 1;
          final y0 = b - 92;
          c.drawLine(Offset(r.left + 6, y0), Offset(r.right - 6, y0), line);
          const flags = [Color(0xFFE69AA8), Color(0xFF7FD1B9), Color(0xFFF2D36B), Color(0xFF5FB7D4)];
          for (var k = 0; k < 9; k++) {
            final x = r.left + 10 + k * (r.width - 20) / 8;
            final p = Path()..moveTo(x - 4, y0)..lineTo(x + 4, y0)..lineTo(x, y0 + 8)..close();
            c.drawPath(p, Paint()..color = flags[k % 4]);
          }
        }
      case 2: // Old Town: gabled houses with windows.
        for (var hIdx = 0; hIdx < 3; hIdx++) {
          final x = r.left + r.width * (0.05 + hIdx * 0.31);
          final hw = r.width * 0.28;
          final hh = 70.0 + hIdx * 14 - (hIdx == 2 ? 20 : 0);
          c.drawRect(Rect.fromLTWH(x, b - hh, hw, hh), stone);
          final roof = Path()
            ..moveTo(x - 3, b - hh)
            ..lineTo(x + hw / 2, b - hh - 22)
            ..lineTo(x + hw + 3, b - hh)
            ..close();
          c.drawPath(roof, Paint()..color = unlocked ? const Color(0xFF3F2E3A) : const Color(0xFF231B22));
          for (var k = 0; k < 5; k++) {
            final col = k % 2, row = k ~/ 2;
            lamps.add(Offset(x + hw * (0.3 + col * 0.4), b - hh + 14 + row * 20));
          }
        }
      case 3: // Shipyard: a hull on the slip and a crane.
        final hull = Path()
          ..moveTo(r.left + r.width * 0.08, b - 30)
          ..lineTo(r.left + r.width * 0.62, b - 30)
          ..lineTo(r.left + r.width * 0.54, b - 6)
          ..lineTo(r.left + r.width * 0.15, b - 6)
          ..close();
        c.drawPath(hull, stone);
        final crane = Paint()
          ..color = unlocked ? const Color(0xFFB08A3A) : const Color(0xFF4A3D22)
          ..strokeWidth = 4
          ..style = PaintingStyle.stroke;
        final cx = r.left + r.width * 0.78;
        c.drawLine(Offset(cx, b), Offset(cx, b - 120), crane);
        c.drawLine(Offset(cx - r.width * 0.5, b - 112), Offset(cx + 14, b - 120), crane);
        c.drawLine(Offset(cx - r.width * 0.32, b - 114), Offset(cx - r.width * 0.32, b - 70),
            crane..strokeWidth = 1.5);
        for (var i = 0; i < 7; i++) {
          lamps.add(Offset(r.left + r.width * (0.13 + i * 0.07), b - 36));
        }
        for (var i = 0; i < 8; i++) {
          lamps.add(i < 4
              ? Offset(cx, b - 20 - i * 26)
              : Offset(cx - r.width * (0.08 + (i - 4) * 0.1), b - 118));
        }
      default: // The Lighthouse on rocks, with a sweeping beam.
        final rocks = Path()
          ..moveTo(r.left + r.width * 0.1, b)
          ..quadraticBezierTo(r.left + r.width * 0.5, b - 34, r.right - r.width * 0.05, b)
          ..close();
        c.drawPath(rocks, stone);
        final tx = r.left + r.width * 0.5;
        final tower = Path()
          ..moveTo(tx - 16, b - 22)
          ..lineTo(tx + 16, b - 22)
          ..lineTo(tx + 10, b - 150)
          ..lineTo(tx - 10, b - 150)
          ..close();
        c.drawPath(tower, Paint()..color = unlocked ? const Color(0xFFD9D1C2) : const Color(0xFF4F4C47));
        for (var k = 0; k < 3; k++) {
          c.drawRect(Rect.fromLTWH(tx - 15 + k * 1.8, b - 60 - k * 36, 30 - k * 3.6, 8),
              Paint()..color = unlocked ? const Color(0xFF9C3B33) : const Color(0xFF3A2422));
        }
        c.drawRect(Rect.fromLTWH(tx - 13, b - 166, 26, 16), Paint()..color = const Color(0xFF2A2A2A));
        final full = districts.length > 4 && districts[4].solved >= 15;
        if (unlocked && (full || decorations.contains('deco:beam'))) {
          final ang = math.sin(t * math.pi * 2) * 0.9;
          final beam = Path()
            ..moveTo(tx, b - 158)
            ..lineTo(tx + math.cos(ang) * 260, b - 158 + math.sin(ang) * 40 - 24)
            ..lineTo(tx + math.cos(ang) * 260, b - 158 + math.sin(ang) * 40 + 24)
            ..close();
          c.drawPath(beam, Paint()..color = const Color(0x33FFF4E0));
        }
        for (var i = 0; i < 15; i++) {
          if (i < 9) {
            lamps.add(Offset(tx - 6 + (i % 3) * 6, b - 40 - (i ~/ 3) * 36));
          } else {
            lamps.add(Offset(r.left + r.width * (0.14 + (i - 9) * 0.13), b - 14));
          }
        }
    }
    return lamps;
  }

  void _lamp(Canvas c, Offset p, {required bool on, required double t, required int i}) {
    if (on) {
      final flicker = 0.85 + 0.15 * math.sin((t * 6 + i * 0.7) * math.pi * 2);
      c.drawCircle(p, 9, Paint()
        ..color = TideColors.furnaceAmber.withValues(alpha: 0.35 * flicker)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
      c.drawCircle(p, 2.6, Paint()..color = TideColors.whiteHot);
    } else {
      c.drawCircle(p, 2.2, Paint()..color = const Color(0xFF0B1A20));
    }
  }

  void _lock(Canvas c, Offset center) {
    c.drawCircle(center, 20, Paint()..color = const Color(0xAA0B1A20));
    final tp = TextPainter(
      text: const TextSpan(text: '🔒', style: TextStyle(fontSize: 18)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(c, center - Offset(tp.width / 2, tp.height / 2));
  }

  void _boat(Canvas c, Offset p) {
    final hull = Path()
      ..moveTo(p.dx - 22, p.dy)
      ..lineTo(p.dx + 22, p.dy)
      ..lineTo(p.dx + 15, p.dy + 9)
      ..lineTo(p.dx - 15, p.dy + 9)
      ..close();
    c.drawPath(hull, Paint()..color = const Color(0xFF8C3B3B));
    c.drawLine(Offset(p.dx, p.dy), Offset(p.dx, p.dy - 26), Paint()..color = _woodLit..strokeWidth = 2);
    final sail = Path()
      ..moveTo(p.dx + 1, p.dy - 25)
      ..lineTo(p.dx + 16, p.dy - 4)
      ..lineTo(p.dx + 1, p.dy - 4)
      ..close();
    c.drawPath(sail, Paint()..color = TideColors.pearl.withValues(alpha: 0.85));
  }

  @override
  bool shouldRepaint(HarborPainter old) =>
      old.districts != districts || old.focus != focus || old.focusGlow != focusGlow ||
      old.decorations != decorations;
}
