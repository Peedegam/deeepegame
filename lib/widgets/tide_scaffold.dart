import 'package:flutter/material.dart';
import '../theme/tide_colors.dart';
import '../theme/tide_text.dart';

/// Screen with the standard tide-night gradient background.
class TideScaffold extends StatelessWidget {
  const TideScaffold({
    super.key,
    required this.body,
    this.title,
    this.leading,
    this.actions,
    this.dimmed = false,
  });

  final Widget body;
  final String? title;
  final Widget? leading;
  final List<Widget>? actions;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TideColors.tideNight,
      appBar: title == null
          ? null
          : AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              leading: leading,
              actions: actions,
              title: Text(title!, style: TideText.h2(context)),
            ),
      extendBodyBehindAppBar: title != null,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(decoration: BoxDecoration(gradient: TideColors.backgroundGradient)),
          if (dimmed)
            Container(color: TideColors.bankedCoal.withValues(alpha: 0.55)),
          SafeArea(child: body),
        ],
      ),
    );
  }
}
