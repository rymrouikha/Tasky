import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tasky/core/theme/app_theme.dart';
import 'package:tasky/core/widgets/app_widgets.dart';

/// Smoke tests for the shared widgets: each one builds in LTR and RTL and
/// forwards its callbacks.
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

Widget _gallery(VoidCallback onTap) {
  return Column(
    children: [
      AppButton(label: 'Continuer', onPressed: onTap),
      const AppButton(label: 'Envoyer', onPressed: null),
      AppTextButton(label: 'Voir tout', onPressed: onTap, showChevron: true),
      AppIconButton(icon: Icons.send_rounded, onPressed: onTap),
      const AppTextField(
        label: 'Titre',
        required: true,
        maxLength: 60,
        showCounter: true,
      ),
      const AppTextField(prefixText: '+213', keyboardType: TextInputType.phone),
      AppSearchBar(
        hint: 'Rechercher',
        filterLabel: 'Filtres',
        onFilterTap: onTap,
      ),
      AppSectionHeader(
        title: 'Catégories',
        actionLabel: 'Voir tout',
        onAction: onTap,
      ),
      const AppAvatar(initials: 'AB', size: 56, showOnline: true),
      const AppVerificationBadge(type: AppVerificationType.id, label: 'ID'),
      const AppStatusChip(status: AppTaskStatus.open, label: 'Ouverte'),
      const AppCountBadge(count: 120),
      AppChoiceChip(label: 'Toutes', selected: true, onSelected: (_) {}),
      const AppTag(label: 'Figma'),
      AppCategoryTile(icon: Icons.brush_rounded, label: 'Design', onTap: onTap),
      const AppRating(value: '4,9', countLabel: '(38)'),
      AppStarRating(rating: 3, onChanged: (_) {}),
      const AppInfoTile(label: 'Budget', value: '12 000 DZD'),
      AppActionTile(title: '5 candidatures', onTap: onTap),
      const AppSafetyBanner(message: 'Rencontrez-vous dans un lieu public.'),
      AppSegmentedControl(
        segments: const ['Client', 'Prestataire'],
        selectedIndex: 0,
        onChanged: (_) {},
      ),
      AppTabBar(tabs: const ['A', 'B'], selectedIndex: 0, onChanged: (_) {}),
      const AppStepProgress(steps: ['1', '2', '3'], currentStep: 1),
      TaskCard.owner(
        title: 'Créer une affiche',
        statusChip: const AppStatusChip(
          status: AppTaskStatus.open,
          label: 'Ouverte',
        ),
        budget: '3 000 DZD',
        onTap: onTap,
      ),
      ProviderCard.applicant(
        name: 'Amina',
        avatar: const AppAvatar(initials: 'AB', size: 56),
        ratingValue: '4,9',
        subtitle: '38 tâches',
        viewProfileLabel: 'Voir profil',
        onViewProfile: onTap,
        acceptLabel: 'Accepter',
        onAccept: onTap,
      ),
    ],
  );
}

void main() {
  for (final direction in TextDirection.values) {
    testWidgets('shared widgets build ($direction)', (tester) async {
      await tester.pumpWidget(_host(_gallery(() {}), direction: direction));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('AppButton forwards taps and ignores them when disabled', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      _host(
        Column(
          children: [
            AppButton(label: 'On', onPressed: () => taps++),
            const AppButton(label: 'Off', onPressed: null),
          ],
        ),
      ),
    );
    await tester.tap(find.text('On'));
    await tester.tap(find.text('Off'));
    expect(taps, 1);
  });

  testWidgets('AppConfirmDialog.show resolves to true on confirm', (
    tester,
  ) async {
    bool? result;
    await tester.pumpWidget(
      _host(
        Builder(
          builder: (context) => AppButton(
            label: 'Open',
            onPressed: () async {
              result = await AppConfirmDialog.show(
                context,
                title: 'Accepter ?',
                message: 'Message',
                confirmLabel: 'Confirmer',
                cancelLabel: 'Annuler',
              );
            },
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirmer'));
    await tester.pumpAndSettle();
    expect(result, isTrue);
  });

  testWidgets('AppStarRating reports the tapped star', (tester) async {
    int? value;
    await tester.pumpWidget(
      _host(AppStarRating(rating: 0, onChanged: (v) => value = v)),
    );
    await tester.tap(find.byIcon(Icons.star_outline_rounded).at(3));
    expect(value, 4);
  });
}
