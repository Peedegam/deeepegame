import 'package:flutter/material.dart';

import '../app/app_scope.dart';
import '../theme/tide_colors.dart';
import '../theme/tide_text.dart';
import '../widgets/common.dart';
import '../widgets/tide_scaffold.dart';
import 'credits_screen.dart';
import 'honest_trade_screen.dart';
import 'how_to_play_screen.dart';

/// Settings: sound, haptics, guide, privacy, credits, reset.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    void open(Widget page) => Navigator.of(context).push(fadeRoute<void>(page));

    return TideScaffold(
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          const ScreenHeader(title: 'Settings'),
          _Toggle(
            label: 'Sound',
            detail: 'Lamp chimes and the sea',
            value: app.soundOn,
            onChanged: app.setSound,
          ),
          _Toggle(
            label: 'Vibration',
            detail: 'A gentle buzz on each tap',
            value: app.hapticsOn,
            onChanged: app.setHaptics,
          ),
          const SizedBox(height: 12),
          _Link(icon: Icons.help_outline_rounded, label: 'Lamplighter’s Guide', onTap: () => open(const HowToPlayScreen())),
          _Link(icon: Icons.privacy_tip_outlined, label: 'Privacy Policy', onTap: () => open(const HonestTradeScreen())),
          _Link(icon: Icons.favorite_border_rounded, label: 'Credits & licences', onTap: () => open(const CreditsScreen())),
          const SizedBox(height: 24),
          _Link(
            icon: Icons.delete_outline_rounded,
            label: 'Reset all progress',
            danger: true,
            onTap: () => _confirmWipe(context),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmWipe(BuildContext context) async {
    final app = AppScope.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: TideColors.wetSand,
        title: Text('Reset all progress?', style: TideText.h2(ctx)),
        content: Text(
          'This clears your stars, shells, lantern oil, shop items, achievements and '
          'daily streak on this device. It cannot be undone.',
          style: TideText.body(ctx),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Keep my harbour')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Reset')),
        ],
      ),
    );
    if (ok == true) {
      await app.wipe();
      if (context.mounted) showTideSnack(context, 'Progress reset. The harbour is dark again.');
    }
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({required this.label, required this.detail, required this.value, required this.onChanged});
  final String label;
  final String detail;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      title: Text(label, style: TideText.body(context)),
      subtitle: Text(detail, style: TideText.caption(context)),
      value: value,
      activeThumbColor: TideColors.furnaceAmber,
      onChanged: onChanged,
    );
  }
}

class _Link extends StatelessWidget {
  const _Link({required this.icon, required this.label, required this.onTap, this.danger = false});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final color = danger ? TideColors.ember : TideColors.pearl;
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(label, style: TideText.body(context, color: color)),
      trailing: const Icon(Icons.chevron_right_rounded, color: TideColors.driftwood),
      onTap: onTap,
    );
  }
}
