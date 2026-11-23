import 'package:appprofile/main.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _font(String family, List<String> files) async {
  final l = FontLoader(family);
  for (final f in files) {
    l.addFont(rootBundle.load(f));
  }
  await l.load();
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await _font('SpaceGrotesk', ['assets/fonts/SpaceGrotesk-Variable.ttf']);
    await _font('JetBrainsMono', ['assets/fonts/JetBrainsMono-Variable.ttf']);
    await _font('InstrumentSerif', [
      'assets/fonts/InstrumentSerif-Regular.ttf',
      'assets/fonts/InstrumentSerif-Italic.ttf',
    ]);
  });

  const sizes = <String, Size>{
    'phone': Size(390, 844),
    'small phone': Size(320, 640),
    'tablet': Size(820, 1180),
    'laptop': Size(1100, 760),
    'desktop': Size(1440, 900),
    'ultrawide': Size(2560, 1200),
  };

  for (final e in sizes.entries) {
    testWidgets('renders without layout errors on ${e.key} (${e.value.width.toInt()}px)', (tester) async {
      tester.view.physicalSize = e.value;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const PortfolioApp());
      await tester.pump(const Duration(seconds: 3));
      expect(find.textContaining('Flutter'), findsWidgets);

      // Scroll through the page so every reveal / progress builder runs.
      final scroll = find.byType(SingleChildScrollView).first;
      for (var i = 0; i < 14; i++) {
        await tester.drag(scroll, const Offset(0, -700));
        await tester.pump(const Duration(milliseconds: 400));
      }

      // Exercise the offline lab.
      final add = find.text('Add note');
      if (add.evaluate().isNotEmpty) {
        await tester.ensureVisible(add);
        await tester.pump(const Duration(milliseconds: 300));
        await tester.tap(add, warnIfMissed: false);
        await tester.pump(const Duration(seconds: 2));
        await tester.tap(find.text('Create conflict'), warnIfMissed: false);
        await tester.pump(const Duration(milliseconds: 600));
        await tester.tap(find.text('Merge').first, warnIfMissed: false);
        await tester.pump(const Duration(seconds: 2));
      }

      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  }
}
