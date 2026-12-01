# Shared UI widgets

Reusable components in `lib/core/widgets/`, built from the Tasky Figma screens.
Import them all with:

```dart
import 'package:tasky/core/widgets/app_widgets.dart';
```

The widgets do not hold any text of their own: every label is passed in, so
screens can pull strings from `AppLocalizations`. Layouts use directional
padding and flip correctly in Arabic (RTL). Colours, text styles and sizes come
from `lib/core/theme/`.

## Logo

The SVG logos live in `assets/images/branding/` and are drawn with `flutter_svg`.
Give a height; the width follows the logo. Pick the variant by background:

```dart
const AppLogo(height: 48);                                       // light backgrounds (A1, home header)
const AppLogo(variant: AppLogoVariant.white, height: 120);       // orange background (splash)
const AppLogo(variant: AppLogoVariant.wordmarkWhite, height: 32);// "tasky" only, white
const AppLogo(variant: AppLogoVariant.icon, height: 40);         // square app icon
```

## Buttons

```dart
// Primary, full width, 52px (Figma "Poster une mission", "Continuer")
AppButton(label: 'Poster une mission', icon: Icons.add_rounded, onPressed: onPost);

// Secondary / outlined accent / disabled (onPressed: null)
AppButton(label: 'Voir profil', variant: AppButtonVariant.secondary, onPressed: onView);
AppButton(label: 'Afficher plus de tâches', variant: AppButtonVariant.outlinedAccent, height: 48, onPressed: onMore);
AppButton(label: 'Envoyer mon avis', onPressed: canSubmit ? onSubmit : null);

// Inline link
AppTextButton(label: 'Voir tout', showChevron: true, color: AppColors.ink600, onPressed: onSeeAll);
AppTextButton(label: 'Créer un compte', underline: true, color: AppColors.ink, onPressed: onSignUp);

// Square icon button (chat send, pagination)
AppIconButton(icon: Icons.send_rounded, variant: AppIconButtonVariant.filled, onPressed: onSend);
```

## Inputs

```dart
AppTextField(
  label: 'Titre de la tâche',
  required: true,
  controller: titleController,
  helperText: 'Un titre court et précis.',
  maxLength: 60,
  showCounter: true,
);
AppTextField(label: 'Numéro de téléphone', prefixText: '+213', keyboardType: TextInputType.phone);
AppTextField(label: 'Votre budget', required: true, suffixText: 'DZD', keyboardType: TextInputType.number);
AppTextField(
  label: 'Date limite', required: true, readOnly: true, controller: dateController,
  leadingIcon: Icons.calendar_today_outlined, trailingIcon: Icons.keyboard_arrow_down_rounded,
  onTap: pickDate,
);
AppTextField(label: 'Votre avis (facultatif)', hint: 'Partagez votre expérience…', maxLines: 4, maxLength: 200, showCounter: true);

AppSearchBar(hint: 'Rechercher', onChanged: onQuery, filterLabel: 'Filtres', filterCount: 0, onFilterTap: openFilters);
```

## Navigation

```dart
Scaffold(
  appBar: AppAppBar(
    title: 'Détails de la mission',
    subtitle: 'Réf. #TSK-9031',
    actions: [IconButton(icon: const Icon(Icons.more_vert_rounded), onPressed: onMore)],
  ),
  bottomNavigationBar: AppBottomNavBar(
    currentIndex: index,
    onTap: onTabSelected,
    items: const [
      AppBottomNavItem(icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: 'Accueil'),
      AppBottomNavItem(icon: Icons.assignment_outlined, activeIcon: Icons.assignment_rounded, label: 'Mes Missions'),
      AppBottomNavItem(icon: Icons.chat_bubble_outline_rounded, activeIcon: Icons.chat_bubble_rounded, label: 'Messages'),
      AppBottomNavItem(icon: Icons.person_outline_rounded, activeIcon: Icons.person_rounded, label: 'Profil'),
    ],
  ),
);

// Large heading for tab root screens (T6, M1, P1)
AppPageHeader(title: 'Mes tâches', subtitle: 'Mode client · Vos tâches publiées');

// Status tabs (T6) and form steps (T3)
AppTabBar(tabs: ['Ouvertes', 'Attribuées', 'Terminées', 'Annulées'], selectedIndex: tab, onChanged: onTab);
AppStepProgress(steps: ['Description', 'Détails', 'Budget et délai'], currentStep: 0);

// Mode toggle (H1/H2) and full-width switch (P1)
AppSegmentedControl(segments: ['Client', 'Prestataire'], selectedIndex: mode, compact: true, onChanged: onMode);
AppSegmentedControl(segments: ['En tant que prestataire', 'En tant que client'], selectedIndex: i, onChanged: onSwitch);

// Sticky bottom action (T1b, T3, A1, T7)
Scaffold(
  bottomNavigationBar: AppBottomActionBar(
    secondary: AppTextButton(label: 'Plus tard', onPressed: onLater),
    child: AppButton(label: 'Envoyer mon avis', onPressed: onSubmit),
  ),
);
```

## Chips, badges and tags

```dart
AppStatusChip(status: AppTaskStatus.open, label: 'Ouverte');       // also assigned, completed, cancelled
AppVerificationBadge(type: AppVerificationType.student, label: 'Étudiant Vérifié');
AppVerificationBadge(type: AppVerificationType.id, label: 'ID Vérifié', compact: true);
const AppVerifiedTick();
AppCountBadge(count: 2);                                            // solid orange
AppCountBadge(count: 3, style: AppCountBadgeStyle.soft, size: 28);  // M1 header
AppCountBadge.overlay(count: 2, child: IconButton(icon: const Icon(Icons.notifications_none_rounded), onPressed: onBell));

AppChoiceChip(label: 'Toutes', selected: true, showCheck: true, onSelected: onSelect);
AppChoiceChip(label: 'Catégorie', selected: false, showDropdown: true, onSelected: openCategory);
AppTag(label: 'Shopify CWV');                                       // H1 small skill tag
AppTag(label: 'Shopify CWV', style: AppTagStyle.skillLarge);        // H4, P1
AppTag(label: 'Sur place', style: AppTagStyle.info, icon: Icons.location_on_outlined);
```

## People and ratings

```dart
AppAvatar(initials: 'AB', size: 56);
AppAvatar(image: NetworkImage(url), initials: 'KH', size: 40, showOnline: true, bordered: true);
AppRating(value: '4,88', countLabel: '(38 avis)');
AppStarRating(rating: 5);                                         // display
AppStarRating(rating: stars.toDouble(), size: 40, spacing: 6, onChanged: setStars); // T7 input
```

## Cards and tiles

```dart
AppCard(onTap: onTap, child: child);                               // radius 12; pass radius: AppDimensions.radiusL for 16

AppSectionHeader(title: 'Trouver un prestataire', subtitle: 'Talents certifiés et vérifiés en Algérie', actionLabel: 'Voir tout', onAction: onSeeAll);
AppSectionHeader(title: 'Missions actives', showStatusDot: true, trailingText: '2');

AppCategoryTile(icon: Icons.palette_outlined, label: 'Design & UI', onTap: onCategory);             // H1 grid
AppCategoryTile(icon: Icons.school_rounded, label: 'Tutorat', style: AppCategoryTileStyle.picker, selected: true, onTap: onPick); // T3-1

AppInfoTile(icon: Icons.calendar_today_outlined, label: 'Échéance', value: '20/11/2026', subtitle: 'dans 8 jours');
AppInfoTile(axis: Axis.horizontal, icon: Icons.assignment_outlined, label: 'Missions actives', value: '2');

AppActionTile(icon: Icons.group_outlined, title: '5 candidatures reçues', onTap: openApplications);
AppSafetyBanner(title: 'Conseil de sécurité', message: 'Rencontrez-vous dans un lieu public…');

final confirmed = await AppConfirmDialog.show(
  context,
  title: 'Accepter Amina ?',
  message: 'La tâche sera attribuée à Amina Belkacem…',
  confirmLabel: 'Confirmer',
  cancelLabel: 'Annuler',
);
```

## Task and provider cards

```dart
// H1 "Missions actives"
TaskCard.active(
  title: 'Optimisation de boutique Shopify',
  categoryIcon: Icons.code_rounded,
  postedAgo: 'Publiée il y a 2h',
  statusChip: const AppStatusChip(status: AppTaskStatus.open, label: 'Ouverte'),
  budget: '45 000 DZD',
  location: 'À distance • Alger',
  deadline: '15 Nov (4 jours)',
  footerLeading: applicationsRow,
  footerActionLabel: 'Consulter',
  onFooterAction: openTask,
);

// H3 "Parcourir les tâches"
TaskCard.browse(
  title: 'Créer une affiche pour un club',
  categoryIcon: Icons.edit_outlined,
  categoryLabel: 'Design',
  budget: '3 000 DZD',
  location: 'À distance · Dans 4 jours',
  locationIcon: Icons.desktop_windows_outlined,
  poster: 'Lina B. · Étudiant',
  postedAgo: 'Il y a 20 min',
  onTap: openTask,
);

// T6 "Mes tâches"
TaskCard.owner(
  title: 'Traduire un document en français',
  statusChip: const AppStatusChip(status: AppTaskStatus.open, label: 'Ouverte'),
  budget: '2 000 DZD',
  highlight: '2 candidatures · À distance',
  meta: 'Traduction · Échéance le 18/11/2026',
  onTap: openTask,
);

// H1 carousel
ProviderCard.compact(
  name: 'Karim Hadj',
  avatar: AppAvatar(image: NetworkImage(url), initials: 'KH', showOnline: true, bordered: true),
  subtitle: 'Shopify & Web Developer',
  ratingValue: '4.95', ratingCount: '(62)',
  badges: const [AppVerificationBadge(type: AppVerificationType.student, label: 'Étudiant Vérifié', compact: true)],
  skills: const ['Shopify CWV', 'Liquid & JS'],
  viewProfileLabel: 'Voir Profil', onViewProfile: openProfile,
);

// H4 results
ProviderCard.list(
  name: 'Sarah Hadj', avatar: AppAvatar(image: NetworkImage(url), initials: 'SH', size: 56),
  subtitle: 'Alger', ratingValue: '4,95',
  skills: const ['Shopify CWV', 'Liquid & JS'], tasksDone: '62 tâches réalisées', onTap: openProfile,
);

// T4 applications
ProviderCard.applicant(
  name: 'Amina Belkacem', avatar: const AppAvatar(initials: 'AB', size: 56),
  ratingValue: '4,9', subtitle: '38 tâches',
  badges: const [AppVerificationBadge(type: AppVerificationType.student, label: 'Étudiant')],
  receivedAgo: 'il y a 15 min',
  message: 'Je crée des affiches pour les clubs…',
  viewProfileLabel: 'Voir profil', onViewProfile: openProfile,
  acceptLabel: 'Accepter', onAccept: accept,
);
```

## Reviews and portfolio

```dart
// Figma P1/P2 review card: name + date, stars, bold task title, comment.
AppReviewCard(
  authorName: 'Elena R.',
  rating: review.rating,
  subtitle: review.taskTitle,
  dateLabel: AppFormat.of(context).longDate(review.createdAt), // "12 octobre 2024"
  comment: l10n.profileReviewQuote(review.comment),            // empty = hidden
  onAuthorTap: () => openProfile(author),
  // authorAvatar: AppAvatar(...)  optional, not drawn in Figma
);

// Portfolio, 8 dp gap, sizes itself (fine inside a scrolling Column).
// style: cards (P1, 2 columns), thumbnails (P2, 3 columns), grid (P3, default).
AppPortfolioGrid(
  style: AppPortfolioGridStyle.cards,
  items: [
    for (final item in user.portfolio)
      AppPortfolioTile(
        title: item.title,
        image: item.imageAsset == null ? null : AssetImage(item.imageAsset!),
        onRemove: editing ? () => remove(item) : null,   // P3 only
        removeLabel: l10n.profileEditPortfolioRemove,
      ),
  ],
  onAdd: editing && user.portfolio.length < 6 ? addItem : null,  // P3 only
  addLabel: l10n.profileEditPortfolioAdd,
);
```

## Loading, empty and error states

```dart
const AppSkeletonList(count: 4);                       // generic list loading
const AppSkeleton(width: 120, height: 14);             // build custom skeletons
const AppSkeleton(height: 56, circle: true);

AppEmptyState(
  icon: Icons.search_off_rounded,
  title: l10n.providersSearchEmptyTitle,
  message: l10n.providersSearchEmptyMessage,           // optional
  actionLabel: l10n.providersSearchReset, onAction: reset, // optional
);

AppErrorState(
  title: l10n.commonErrorTitle,
  message: l10n.commonErrorMessage,
  retryLabel: l10n.commonRetry,
  onRetry: cubit.load,
);
```

## Bottom sheets and snackbars

```dart
// Radius 24 on top, drag handle, optional title; scrolls and follows the keyboard.
final city = await AppBottomSheet.show<String>(
  context,
  title: l10n.authDetailsCityLabel,
  builder: (sheetContext) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final c in kLaunchCities)
        AppSheetOption(
          label: c,
          icon: Icons.location_on_outlined,
          selected: c == current,
          onTap: () => Navigator.of(sheetContext).pop(c),
        ),
    ],
  ),
);

// Single choice in one call (city, language): returns the picked option or null.
final picked = await AppBottomSheet.pickOne<String>(
  context,
  title: l10n.profileEditCityLabel,
  options: kLaunchCities,
  labelOf: (c) => c,
  selected: current,
  icon: Icons.location_on_outlined,
);

AppSnackBar.show(context, l10n.authCodeResent);
AppSnackBar.show(context, l10n.commonErrorMessage, isError: true);
```

## App settings (`SettingsCubit`)

Provided at the app root (`lib/core/bloc/settings_cubit.dart`). The app's
locale follows the saved language instantly (Arabic switches to RTL).

```dart
context.read<SettingsCubit>().setLanguage('ar');          // A1, P5
context.read<SettingsCubit>().setMode(AppMode.provider);  // A5, H1/H2 switch
context.read<SettingsCubit>().setRemindersEnabled(false); // P5
final mode = context.watch<SettingsCubit>().state.mode;
```

## Formatters and mappers (`lib/core/utils/`)

```dart
import 'package:tasky/core/utils/utils.dart';

final fmt = AppFormat.of(context);
fmt.dzd(task.budget);              // "45 000 DZD" / "45 000 دج"
fmt.rating(stats.providerRating.average); // "4,9" (check hasReviews first)
fmt.number(count);                 // "1 250"
fmt.date(task.deadline);           // "20/11/2026"
fmt.shortDate(task.deadline);      // "20 nov."
fmt.timeAgo(task.createdAt);       // "À l'instant", "il y a 5 min", "il y a 2 h", "hier", "il y a 3 jours", then the date
fmt.daysLeft(task.daysLeft(now));  // "en retard", "aujourd'hui", "demain", "dans 4 jours"
formatPhoneForDisplay(user.phone); // "+213 555 12 34 56", stays LTR in Arabic

// Data enums -> widget enums, icons and translated labels
AppStatusChip(status: task.status.toApp(), label: task.status.label(l10n));
AppCategoryTile(icon: category.icon, label: category.label(l10n), onTap: pick);
AppVerificationBadge(type: badge.toApp(), label: badge.label(l10n));
```

Arabic numbers use Western digits (`ar_DZ`), as is usual in Algeria. Shared
strings live under the `common` prefix in the `.arb` files (`commonRetry`,
`commonStatusOpen`, `commonCategoryDesign`, …): reuse them, don't duplicate.

## Design details not reproduced exactly

- **Icons** use Flutter's built-in Material (Rounded/Outlined) icons. Figma
  mixes Material Icons Round with custom SVG strokes, so a few glyphs (wallet,
  tag, monitor) are the closest Material equivalent, not identical.
- **Readex Pro Light (300)** is used for the H1 hero subtitle but no Light
  file is bundled; it falls back to Regular.
- **Card radius** differs between screens: 12 on H1/T1b/P1 and 16 on the FR
  list screens (H3, T4, T6). `AppCard` defaults to 12, and the browse/owner
  task cards and list/applicant provider cards use 16 to match their screens.
- **Status colours for "Terminée" and "Annulée"** are not drawn in Figma. They
  use success (green) and muted grey.
- **T4 badges** use regular-weight text and a cyan fill for "ID vérifiée";
  elsewhere the ID badge is green and bold. `AppVerificationBadge` follows the
  T1b/H1 version everywhere for consistency.
- **M1** highlights "Mes Missions" in the bottom bar while on Messages; this
  looks like a design slip and is not baked into any widget.
- **Info tiles on 360px screens**: T1b is drawn at 390px. At 360px, a long
  value such as "20/11/2026" can wrap in the three-column layout.
