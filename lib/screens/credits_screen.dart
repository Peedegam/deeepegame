import 'package:flutter/material.dart';

import '../theme/tide_colors.dart';
import '../theme/tide_text.dart';
import '../widgets/common.dart';
import '../widgets/tide_scaffold.dart';

/// Credits and third-party licences.
class CreditsScreen extends StatelessWidget {
  const CreditsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Widget block(String title, String body) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: TideCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TideText.h2(context)),
                const SizedBox(height: 4),
                Text(body, style: TideText.body(context, color: TideColors.driftwood)),
              ],
            ),
          ),
        );

    return TideScaffold(
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          const ScreenHeader(title: 'Credits & licences'),
          block('Harbor Lights', 'Every board, the harbour '
              'and the lamps are drawn in code; every sound was synthesised for this game.'),
          block('Typeface', 'Spectral by Production Type, used under the SIL Open Font '
              'License, Version 1.1.'),
          block('Built with', 'Flutter (BSD licence) and the audioplayers package (MIT licence).'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextButton(
              onPressed: () => showLicensePage(
                context: context,
                applicationName: 'Harbor Lights',
              ),
              child: const Text('View all open-source licences'),
            ),
          ),
        ],
      ),
    );
  }
}
