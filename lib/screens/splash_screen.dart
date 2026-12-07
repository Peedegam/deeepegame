import 'package:flutter/material.dart';
import '../theme/tide_colors.dart';
import '../theme/tide_text.dart';
import '../widgets/furnace_glow.dart';
import '../widgets/common.dart';
import '../widgets/tide_scaffold.dart';
import 'harbor_screen.dart';

/// Lamp-glow intro — auto-advances to the harbour map. Tap to skip.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 1500), _go);
  }

  bool _gone = false;

  void _go() {
    if (!mounted || _gone) return;
    _gone = true;
    Navigator.of(context).pushReplacement(fadeRoute<void>(const HarborScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _go,
      child: TideScaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(flex: 2),
              FurnaceGlow(
                size: 100,
                child: Icon(Icons.lightbulb,
                    size: 48, color: TideColors.furnaceAmber.withValues(alpha: 0.9)),
              ),
              const SizedBox(height: 32),
              Text(
                'Harbor Lights',
                style: TideText.display(context).copyWith(
                  color: TideColors.furnaceAmber,
                  shadows: [
                    Shadow(
                      color: TideColors.whiteHot.withValues(alpha: 0.6),
                      blurRadius: 12,
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text('Calm the harbour, one lamp at a time', style: TideText.caption(context)),
              const Spacer(flex: 3),
            ],
          ),
        ),
      ),
    );
  }
}
