import 'package:appprofile/main.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    // Real fonts, so layout matches the browser.
    for (final f in {
      'SpaceGrotesk': 'assets/fonts/SpaceGrotesk-Variable.ttf',
      'JetBrainsMono': 'assets/fonts/JetBrainsMono-Variable.ttf',
      'InstrumentSerif': 'assets/fonts/InstrumentSerif-Italic.ttf',
    }.entries) {
      await (FontLoader(f.key)..addFont(rootBundle.load(f.value))).load();
    }
  });

  for (final size in const [Size(390, 844), Size(844, 390)]) {
    testWidgets(
      'mobile menu opens, is tappable and closes (${size.width.toInt()}x${size.height.toInt()})',
      (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(const PortfolioApp());
        await tester.pump(const Duration(seconds: 3));

        // Closed: menu entries can't be hit.
        expect(find.text('Experience').hitTestable(), findsNothing);

        await tester.tap(find.byIcon(Icons.menu_rounded));
        await tester.pump(const Duration(milliseconds: 600));
        expect(find.text('Experience').hitTestable(), findsOneWidget);

        await tester.tap(find.text('Experience'));
        await tester.pump(const Duration(milliseconds: 600));
        await tester.pump(const Duration(seconds: 2));
        expect(find.text('Experience').hitTestable(), findsNothing);
        final page = tester.widget<SingleChildScrollView>(
          find.byType(SingleChildScrollView).first,
        );
        expect(
          page.controller!.offset,
          greaterThan(500),
          reason: 'should have scrolled to the section',
        );

        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 2));
      },
    );
  }
}
