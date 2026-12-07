import 'package:flutter/material.dart';

import '../theme/tide_text.dart';
import '../widgets/common.dart';
import '../widgets/tide_scaffold.dart';

/// In-game privacy policy. Keep in step with docs/PRIVACY_POLICY.md.
/// No publisher name, email, website or URL here: builds on phones can't be
/// updated if the app changes owner.
class HonestTradeScreen extends StatelessWidget {
  const HonestTradeScreen({super.key});

  static const policy = '''
Harbor Lights is played entirely on your device. It does not collect, store or share any personal information about you.

• No account or sign-in.
• No analytics or tracking of any kind.
• No device permissions, and no internet connection needed.

What stays on this phone: your stars, shells, lantern oil, daily board results, best scores, play stats, achievements, shop items and sound and vibration settings. They never leave the device.

To delete your progress, tap “Reset all progress” in Settings (your sound and vibration choices are kept). To delete everything, clear the app’s data in your phone settings or uninstall the game.

Harbor Lights is not directed at children under 13, and it collects no data from anyone, of any age.

Questions or support: please use the developer contact details on the game’s Google Play page.''';

  @override
  Widget build(BuildContext context) {
    return TideScaffold(
      body: ListView(
        children: [
          const ScreenHeader(title: 'Privacy Policy'),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Text(policy, style: TideText.body(context)),
          ),
        ],
      ),
    );
  }
}
