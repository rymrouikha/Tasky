import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tasky/app.dart';
import 'package:tasky/core/bloc/connectivity_cubit.dart';
import 'package:tasky/core/widgets/app_widgets.dart';
import 'package:tasky/features/home/presentation/screens/home_shell.dart';

import '../../data/test_support.dart';

/// The offline banner at the top of HomeShell, driven by a fake connectivity
/// stream, in French (LTR) and Arabic (RTL).
void main() {
  group('ConnectivityCubit', () {
    test('starts online, follows the stream, cancels on close', () async {
      final controller = StreamController<List<ConnectivityResult>>();
      final cubit = ConnectivityCubit(changes: controller.stream);
      expect(cubit.state, isTrue);

      controller.add([ConnectivityResult.none]);
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state, isFalse);

      controller.add([ConnectivityResult.none, ConnectivityResult.mobile]);
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state, isTrue);

      await cubit.close();
      expect(controller.hasListener, isFalse);
    });

    test('isOnline needs at least one interface that is not none', () {
      expect(ConnectivityCubit.isOnline([ConnectivityResult.wifi]), isTrue);
      expect(ConnectivityCubit.isOnline([ConnectivityResult.none]), isFalse);
      expect(ConnectivityCubit.isOnline(const []), isFalse);
    });
  });

  const cases = {
    'fr': ('Hors ligne · données enregistrées', TextDirection.ltr),
    'ar': ('غير متصل · بيانات محفوظة', TextDirection.rtl),
  };

  for (final MapEntry(key: language, value: (text, direction))
      in cases.entries) {
    testWidgets('HomeShell shows the offline banner in $language', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final controller = StreamController<List<ConnectivityResult>>();
      addTearDown(controller.close);

      await tester.pumpWidget(
        TaskyApp(
          locale: Locale(language),
          repositories: buildRepos(),
          connectivityChanges: controller.stream,
          home: const HomeShell(),
        ),
      );
      await tester.pumpAndSettle();

      // Online: nothing.
      expect(find.text(text), findsNothing);

      controller.add([ConnectivityResult.none]);
      await tester.pumpAndSettle();
      expect(find.text(text), findsOneWidget);
      expect(find.byIcon(Icons.cloud_off_rounded), findsOneWidget);
      final banner = tester.element(find.byType(AppOfflineBanner));
      expect(Directionality.of(banner), direction);
      expect(
        tester.getSize(find.byType(AppOfflineBanner)).width,
        tester.view.physicalSize.width / tester.view.devicePixelRatio,
      );
      // The icon sits at the start of the strip in both directions.
      final iconX = tester.getCenter(find.byIcon(Icons.cloud_off_rounded)).dx;
      final textX = tester.getCenter(find.text(text)).dx;
      expect(
        direction == TextDirection.ltr ? iconX < textX : iconX > textX,
        isTrue,
      );

      controller.add([ConnectivityResult.wifi]);
      await tester.pumpAndSettle();
      expect(find.text(text), findsNothing);
    });
  }

  testWidgets('AppOfflineBanner builds nothing while online', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: AppOfflineBanner(isOffline: false, message: 'Hors ligne'),
      ),
    );
    expect(find.text('Hors ligne'), findsNothing);
  });
}
