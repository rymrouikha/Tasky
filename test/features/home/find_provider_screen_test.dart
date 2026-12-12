import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tasky/app.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/features/home/presentation/screens/find_provider_screen.dart';
import 'package:tasky/features/profile/presentation/screens/public_profile_screen.dart';

/// H4 on the seed data, signed in as Yacine Benali. Seven other people
/// offer skills: Amina, Yacine M., Lina, Amine, Karim, Sarah (Alger) and
/// Nadia (Oran); Yacine M. and Amine have the ID badge.
void main() {
  late AppRepositories repos;

  setUp(() {
    repos = AppRepositories.inMemory(signedIn: true, latency: Duration.zero);
  });

  Future<void> pumpH4(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      TaskyApp(
        repositories: repos,
        locale: const Locale('fr'),
        home: const FindProviderScreen(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> search(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.pump(const Duration(milliseconds: 300)); // debounce
    await tester.pumpAndSettle();
  }

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('lists every provider but me, 5 per page', (tester) async {
    await pumpH4(tester);

    expect(find.text('Résultats'), findsOneWidget);
    expect(find.text('7'), findsOneWidget);
    expect(find.text('Yacine Benali'), findsNothing);
    expect(find.text('Page 1 sur 2'), findsOneWidget);

    await tapVisible(tester, find.byIcon(Icons.chevron_right_rounded));
    expect(find.text('Page 2 sur 2'), findsOneWidget);
  });

  testWidgets('search by name', (tester) async {
    await pumpH4(tester);
    await search(tester, 'Hadj');

    expect(find.text('Karim Hadj'), findsOneWidget);
    expect(find.text('Sarah Hadj'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.textContaining('Page'), findsNothing); // one page only
  });

  testWidgets('city and badge filters', (tester) async {
    await pumpH4(tester);

    await tester.tap(find.text('Ville'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Oran'));
    await tester.pumpAndSettle();
    expect(find.text('Nadia Cherif'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);

    // Back to all cities, then only the ID badge.
    await tester.tap(find.text('Oran').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Toutes les villes'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Badge'));
    await tester.tap(find.text('ID vérifié').last); // the sheet option
    await tester.pumpAndSettle();

    expect(find.text('Yacine Merabet'), findsOneWidget);
    expect(find.text('Amine Khelifi'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
  });

  testWidgets('no result offers to reset the filters', (tester) async {
    await pumpH4(tester);
    await search(tester, 'zzzz');

    expect(find.text('Aucun prestataire trouvé'), findsOneWidget);
    await tester.tap(find.text('Réinitialiser les filtres'));
    await tester.pumpAndSettle();

    expect(find.text('7'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'zzzz'), findsNothing);
  });

  testWidgets('a card opens the public profile', (tester) async {
    await pumpH4(tester);
    await search(tester, 'Amina');

    await tester.tap(find.text('Amina Belkacem'));
    await tester.pumpAndSettle();
    expect(find.byType(PublicProfileScreen), findsOneWidget);
  });
}
