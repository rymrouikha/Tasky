import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tasky/core/widgets/app_widgets.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every logo variant points to a bundled SVG', () async {
    for (final variant in AppLogoVariant.values) {
      final svg = await rootBundle.loadString(variant.assetPath);
      expect(svg, startsWith('<svg'), reason: variant.assetPath);
    }
  });

  testWidgets('AppLogo keeps the logo proportions and is labelled', (
    tester,
  ) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Center(child: AppLogo(height: 50)),
      ),
    );
    await tester.pumpAndSettle();

    final size = tester.getSize(find.byType(AppLogo));
    expect(size.height, 50);
    expect(size.width, closeTo(50 * 738 / 232, 0.01));
    expect(find.bySemanticsLabel('Tasky'), findsOneWidget);
  });
}
