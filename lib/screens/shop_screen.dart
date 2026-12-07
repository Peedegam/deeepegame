import 'package:flutter/material.dart';

import '../app/app_scope.dart';
import '../data/cosmetics.dart';
import '../game/feedback.dart';
import '../theme/tide_colors.dart';
import '../theme/tide_text.dart';
import '../widgets/common.dart';
import '../widgets/glass_button.dart';
import '../widgets/tide_scaffold.dart';

/// The Lamp Shop: cosmetic lamps, board themes and harbour decorations,
/// bought only with shells earned in play. Fixed prices, nothing random.
class ShopScreen extends StatelessWidget {
  const ShopScreen({super.key});

  static const _tabs = [
    (CosmeticSlot.color, 'Glow'),
    (CosmeticSlot.style, 'Lamps'),
    (CosmeticSlot.theme, 'Boards'),
    (CosmeticSlot.decoration, 'Harbour'),
  ];

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: _tabs.length,
      child: TideScaffold(
        body: Column(
          children: [
            const ScreenHeader(
              title: 'Lamp Shop',
              subtitle: 'Earn shells by solving — no real money, ever',
              trailing: CurrencyBar(showOil: false),
            ),
            TabBar(
              labelStyle: TideText.hud(context),
              labelColor: TideColors.furnaceAmber,
              unselectedLabelColor: TideColors.driftwood,
              indicatorColor: TideColors.furnaceAmber,
              dividerColor: Colors.transparent,
              tabs: [for (final t in _tabs) Tab(text: t.$2)],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  for (final t in _tabs) _SlotList(slot: t.$1),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SlotList extends StatelessWidget {
  const _SlotList({required this.slot});
  final CosmeticSlot slot;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final items = cosmeticsIn(slot).toList();
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final c = items[i];
        final owned = app.owns(c.id);
        final equipped = slot != CosmeticSlot.decoration && app.equippedId(slot) == c.id;
        final status = equipped
            ? 'In use'
            : owned
                ? (slot == CosmeticSlot.decoration ? 'On the harbour map' : 'Tap to use')
                : '🐚 ${c.price}';
        return Semantics(
          button: true,
          label: '${c.name}. ${c.blurb} $status',
          excludeSemantics: true,
          child: TideCard(
            highlight: equipped,
            onTap: () => _onTap(context, c, owned),
            child: Row(
              children: [
                SizedBox(width: 52, height: 52, child: _Preview(item: c)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(c.name, style: TideText.hud(context)),
                      Text(c.blurb, style: TideText.caption(context)),
                    ],
                  ),
                ),
                Text(status,
                    style: TideText.caption(context,
                        color: equipped
                            ? TideColors.furnaceAmber
                            : owned
                                ? TideColors.seafoamGreen
                                : TideColors.pearl)),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _onTap(BuildContext context, Cosmetic c, bool owned) async {
    final app = AppScope.of(context);
    if (owned) {
      await app.equip(c);
      return;
    }
    if (app.shells < c.price) {
      TideFeedback.locked();
      showTideSnack(context, 'You need ${c.price - app.shells} more shells. Solve boards to earn them.');
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: TideColors.wetSand,
        title: Text(c.name, style: TideText.h2(ctx)),
        content: Text('Trade 🐚 ${c.price} shells for ${c.name}?', style: TideText.body(ctx)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Not now')),
          GlassButton(label: 'Trade', onPressed: () => Navigator.pop(ctx, true)),
        ],
      ),
    );
    if (ok == true && await app.buy(c)) TideFeedback.unlock();
  }
}

class _Preview extends StatelessWidget {
  const _Preview({required this.item});
  final Cosmetic item;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    switch (item.slot) {
      case CosmeticSlot.color:
        return DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(colors: [TideColors.whiteHot, item.color!]),
            boxShadow: [BoxShadow(color: item.color!.withValues(alpha: 0.6), blurRadius: 12)],
          ),
        );
      case CosmeticSlot.style:
        final glow = app.equipped(CosmeticSlot.color).color ?? TideColors.seafoamGreen;
        return DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: RadialGradient(colors: [TideColors.whiteHot, glow]),
          ),
          child: Icon(item.litIcon, color: TideColors.tideNight.withValues(alpha: 0.7)),
        );
      case CosmeticSlot.theme:
        return DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: item.gradient!,
            ),
            border: Border.all(color: TideColors.driftwood.withValues(alpha: 0.5)),
          ),
        );
      case CosmeticSlot.decoration:
        const icons = {
          'deco:boat': '⛵',
          'deco:bunting': '🎏',
          'deco:gulls': '🕊️',
          'deco:moon': '🌕',
          'deco:beam': '🔦',
        };
        return Center(child: Text(icons[item.id] ?? '✨', style: const TextStyle(fontSize: 30)));
    }
  }
}
