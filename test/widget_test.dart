import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harbor_lights/data/app_state.dart';
import 'package:harbor_lights/data/save_store.dart';
import 'package:harbor_lights/game/feedback.dart';
import 'package:harbor_lights/main.dart';
import 'package:harbor_lights/screens/harbor_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppState> _app() async {
  SharedPreferences.setMockInitialValues({});
  final store = await SaveStore.open();
  final app = AppState(store);
  TideFeedback.disableAudio();
  TideFeedback.bind(app);
  return app;
}

/// Pump frames for [ms] milliseconds (the harbour animates forever, so
/// pumpAndSettle would never return).
Future<void> pumpFor(WidgetTester tester, int ms) async {
  for (var t = 0; t < ms; t += 100) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('splash shows the title and moves to the harbour', (tester) async {
    await tester.binding.setSurfaceSize(const Size(412, 915));
    final app = await _app();
    await tester.pumpWidget(HarborLightsApp(appState: app));
    expect(find.text('Harbor Lights'), findsOneWidget);
    await pumpFor(tester, 1600);
    await pumpFor(tester, 400);
    expect(find.byType(HarborScreen), findsOneWidget);
    expect(find.text('Light the first lamp'), findsOneWidget);
  });

  testWidgets('play the first board end to end', (tester) async {
    await tester.binding.setSurfaceSize(const Size(412, 915));
    final app = await _app();
    await tester.pumpWidget(HarborLightsApp(appState: app));
    await pumpFor(tester, 1600);
    await pumpFor(tester, 400);

    await tester.tap(find.text('Light the first lamp'));
    await pumpFor(tester, 400);
    expect(find.text('1. First Lamp'), findsOneWidget);

    // The guided board's centre lamp is the suggested tap.
    await tester.tap(find.bySemanticsLabel(RegExp('suggested tap')));
    await pumpFor(tester, 300);
    expect(find.text('The harbour is calm.'), findsOneWidget);

    await pumpFor(tester, 1000);
    await pumpFor(tester, 400);
    await pumpFor(tester, 2000);
    expect(find.text('The harbour is calm'), findsOneWidget);
    expect(find.text('Next board'), findsOneWidget);
    expect(app.starsForLevel('pier-1'), 3);
    expect(app.shells, greaterThan(0));

    await tester.tap(find.text('Next board'));
    await pumpFor(tester, 400);
    expect(find.text('2. Corner Post'), findsOneWidget);
  });

  testWidgets('locked modes explain how to open them', (tester) async {
    await tester.binding.setSurfaceSize(const Size(412, 915));
    final app = await _app();
    await tester.pumpWidget(HarborLightsApp(appState: app));
    await pumpFor(tester, 1600);
    await pumpFor(tester, 400);
    await tester.tap(find.text('Night Watch'));
    await pumpFor(tester, 300);
    expect(find.textContaining('Complete the Fish Market'), findsOneWidget);
  });

  testWidgets('every secondary screen opens without errors', (tester) async {
    await tester.binding.setSurfaceSize(const Size(412, 915));
    final app = await _app();
    await tester.pumpWidget(HarborLightsApp(appState: app));
    await pumpFor(tester, 1600);
    await pumpFor(tester, 400);
    for (final label in ['Lamp Shop', 'Keeper’s Log', 'How to Play']) {
      await tester.tap(find.text(label));
      await pumpFor(tester, 400);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byTooltip('Back'));
      await pumpFor(tester, 400);
    }
    await tester.tap(find.byTooltip('Settings'));
    await pumpFor(tester, 400);
    expect(find.text('Reset all progress'), findsOneWidget);
  });
}
