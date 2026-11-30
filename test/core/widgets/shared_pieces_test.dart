import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tasky/core/theme/app_theme.dart';
import 'package:tasky/core/widgets/app_widgets.dart';

/// Review card, portfolio grid and list states: build in LTR and RTL and
/// forward their callbacks.
Widget _host(Widget child, {TextDirection direction = TextDirection.ltr}) {
  return MaterialApp(
    theme: AppTheme.lightTheme,
    home: Directionality(
      textDirection: direction,
      child: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: child,
        ),
      ),
    ),
  );
}

void main() {
  for (final direction in TextDirection.values) {
    testWidgets('shared pieces build in $direction', (tester) async {
      await tester.pumpWidget(
        _host(
          Column(
            children: [
              const AppReviewCard(
                authorName: 'Amina B.',
                authorAvatar: AppAvatar(initials: 'AB'),
                rating: 4,
                subtitle: 'Affiche pour le club',
                dateLabel: 'il y a 3 j',
                comment: 'Très sérieuse.',
              ),
              AppPortfolioGrid(
                items: [
                  for (var i = 0; i < 4; i++)
                    AppPortfolioTile(title: 'Projet $i', onRemove: () {}),
                ],
                onAdd: () {},
                addLabel: 'Ajouter',
              ),
              AppEmptyState(
                icon: Icons.search_off_rounded,
                title: 'Aucun résultat',
                message: 'Essayez un autre filtre.',
                actionLabel: 'Réinitialiser',
                onAction: () {},
              ),
              AppErrorState(
                title: 'Erreur',
                retryLabel: 'Réessayer',
                onRetry: () {},
              ),
              const AppSkeletonList(count: 2),
            ],
          ),
          direction: direction,
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Amina B.'), findsOneWidget);
      expect(find.text('Projet 3'), findsOneWidget);
    });
  }

  testWidgets('review card hides an empty comment', (tester) async {
    await tester.pumpWidget(
      _host(
        const AppReviewCard(
          authorName: 'Karim',
          authorAvatar: AppAvatar(initials: 'K'),
          rating: 5,
          comment: '   ',
        ),
      ),
    );
    expect(find.byIcon(Icons.star_rounded), findsNWidgets(5));
    expect(find.byType(Text), findsNWidgets(2)); // initials + name only
  });

  testWidgets('portfolio grid lays out 3 columns with an 8 dp gap', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        SizedBox(
          width: 316,
          child: AppPortfolioGrid(
            items: [for (var i = 0; i < 4; i++) AppPortfolioTile(title: 'P$i')],
          ),
        ),
      ),
    );
    final first = tester.getTopLeft(find.text('P0'));
    final second = tester.getTopLeft(find.text('P1'));
    final fourth = tester.getTopLeft(find.text('P3'));
    expect(second.dx - first.dx, 108); // (316 - 16) / 3 + 8
    expect(fourth.dx, first.dx); // wraps to a second row
    expect(fourth.dy, greaterThan(first.dy));
  });

  testWidgets('portfolio grid forwards add, tap and remove', (tester) async {
    final calls = <String>[];
    await tester.pumpWidget(
      _host(
        AppPortfolioGrid(
          items: [
            AppPortfolioTile(
              title: 'Logo',
              onTap: () => calls.add('tap'),
              onRemove: () => calls.add('remove'),
            ),
          ],
          onAdd: () => calls.add('add'),
          addLabel: 'Ajouter',
        ),
      ),
    );
    await tester.tap(find.text('Logo'));
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.tap(find.text('Ajouter'));
    expect(calls, ['tap', 'remove', 'add']);
  });

  testWidgets('error state calls retry', (tester) async {
    var retried = false;
    await tester.pumpWidget(
      _host(
        AppErrorState(
          title: 'Erreur',
          retryLabel: 'Réessayer',
          onRetry: () => retried = true,
        ),
      ),
    );
    await tester.tap(find.text('Réessayer'));
    expect(retried, isTrue);
  });
}
