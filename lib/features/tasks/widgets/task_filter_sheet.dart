import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tasky/core/config/service_locator.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/theme/app_text_styles.dart';
import 'package:tasky/core/utils/utils.dart';
import 'package:tasky/core/widgets/app_widgets.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/l10n/app_localizations.dart';

/// Opens the H3 filter sheet and returns the chosen filter, or null when the
/// sheet is dismissed.
Future<TaskFilter?> showTaskFilterSheet(
  BuildContext context, {
  required TaskFilter initial,
}) {
  return AppBottomSheet.show<TaskFilter>(
    context,
    title: AppLocalizations.of(context).tasksBrowseFilterTitle,
    builder: (_) => _TaskFilterForm(initial: initial),
  );
}

class _TaskFilterForm extends StatefulWidget {
  const _TaskFilterForm({required this.initial});

  final TaskFilter initial;

  @override
  State<_TaskFilterForm> createState() => _TaskFilterFormState();
}

class _TaskFilterFormState extends State<_TaskFilterForm> {
  late Set<TaskCategory> _categories = {...widget.initial.categories};
  late final TextEditingController _min = TextEditingController(
    text: widget.initial.minBudget?.toString() ?? '',
  );
  late final TextEditingController _max = TextEditingController(
    text: widget.initial.maxBudget?.toString() ?? '',
  );
  late WorkMode? _mode = widget.initial.mode;
  late String? _city = widget.initial.city;
  late DeadlineFilter _deadline = widget.initial.deadline;

  /// Live number of matches for the draft filter (the "Show N tasks" button).
  int? _count;
  int _countRequest = 0;

  @override
  void initState() {
    super.initState();
    _updateCount();
  }

  @override
  void dispose() {
    _min.dispose();
    _max.dispose();
    super.dispose();
  }

  TaskFilter _draft() => TaskFilter(
    query: widget.initial.query,
    categories: _categories,
    minBudget: _budget(_min),
    maxBudget: _budget(_max),
    city: _city,
    mode: _mode,
    deadline: _deadline,
  );

  Future<void> _updateCount() async {
    final repos = getIt<AppRepositories>();
    final me = repos.auth.currentUser;
    if (me == null) return;
    final request = ++_countRequest;
    try {
      final matches = await repos.tasks.browse(
        viewerId: me.id,
        filter: _draft(),
        limit: 1000,
      );
      if (!mounted || request != _countRequest) return;
      setState(() => _count = matches.length);
    } on RepositoryException {
      if (!mounted || request != _countRequest) return;
      setState(() => _count = null);
    }
  }

  void _change(VoidCallback change) {
    setState(change);
    _updateCount();
  }

  int? _budget(TextEditingController controller) {
    final text = controller.text.trim();
    return text.isEmpty ? null : int.tryParse(text);
  }

  void _reset() {
    _change(() {
      _categories = {};
      _min.clear();
      _max.clear();
      _mode = null;
      _city = null;
      _deadline = DeadlineFilter.any;
    });
  }

  void _apply() {
    Navigator.of(context).pop(_draft());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.tasksBrowseCategories, style: AppTextStyles.titleM),
        const SizedBox(height: AppDimensions.spacingS),
        Wrap(
          spacing: AppDimensions.spacingS,
          runSpacing: AppDimensions.spacingS,
          children: [
            AppChoiceChip(
              label: l10n.tasksBrowseAllCategories,
              selected: _categories.isEmpty,
              onSelected: (_) => _change(() => _categories = {}),
            ),
            for (final category in TaskCategory.values)
              AppChoiceChip(
                label: category.label(l10n),
                selected: _categories.contains(category),
                onSelected: (selected) => _change(() {
                  if (selected) {
                    _categories.add(category);
                  } else {
                    _categories.remove(category);
                  }
                }),
              ),
          ],
        ),
        const SizedBox(height: AppDimensions.spacingL),
        Text(l10n.tasksBrowseBudget, style: AppTextStyles.titleM),
        const SizedBox(height: AppDimensions.spacingS),
        Row(
          children: [
            Expanded(
              child: AppTextField(
                label: l10n.tasksBrowseBudgetMin,
                controller: _min,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                suffixText: 'DZD',
                onChanged: (_) => _updateCount(),
              ),
            ),
            const SizedBox(width: AppDimensions.spacingM),
            Expanded(
              child: AppTextField(
                label: l10n.tasksBrowseBudgetMax,
                controller: _max,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                suffixText: 'DZD',
                onChanged: (_) => _updateCount(),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.spacingL),
        Text(l10n.tasksBrowseMode, style: AppTextStyles.titleM),
        const SizedBox(height: AppDimensions.spacingS),
        AppSegmentedControl(
          segments: [
            l10n.tasksBrowseAllModes,
            l10n.homeRemote,
            l10n.homeInPerson,
          ],
          selectedIndex: switch (_mode) {
            null => 0,
            WorkMode.remote => 1,
            WorkMode.inPerson => 2,
          },
          onChanged: (index) => _change(() {
            _mode = switch (index) {
              1 => WorkMode.remote,
              2 => WorkMode.inPerson,
              _ => null,
            };
          }),
        ),
        const SizedBox(height: AppDimensions.spacingL),
        Text(l10n.tasksBrowseCity, style: AppTextStyles.titleM),
        const SizedBox(height: AppDimensions.spacingS),
        Wrap(
          spacing: AppDimensions.spacingS,
          runSpacing: AppDimensions.spacingS,
          children: [
            AppChoiceChip(
              label: l10n.tasksBrowseAllCategories,
              selected: _city == null,
              onSelected: (_) => _change(() => _city = null),
            ),
            for (final city in kLaunchCities)
              AppChoiceChip(
                label: city,
                selected: _city == city,
                onSelected: (_) => _change(() => _city = city),
              ),
          ],
        ),
        const SizedBox(height: AppDimensions.spacingL),
        Text(l10n.tasksBrowseDeadline, style: AppTextStyles.titleM),
        const SizedBox(height: AppDimensions.spacingS),
        Wrap(
          spacing: AppDimensions.spacingS,
          runSpacing: AppDimensions.spacingS,
          children: [
            for (final (filter, label) in [
              (DeadlineFilter.any, l10n.tasksBrowseDeadlineAny),
              (DeadlineFilter.thisWeek, l10n.tasksBrowseDeadlineWeek),
              (DeadlineFilter.thisMonth, l10n.tasksBrowseDeadlineMonth),
            ])
              AppChoiceChip(
                label: label,
                selected: _deadline == filter,
                onSelected: (_) => _change(() => _deadline = filter),
              ),
          ],
        ),
        const SizedBox(height: AppDimensions.spacingL),
        Row(
          children: [
            AppTextButton(label: l10n.tasksBrowseReset, onPressed: _reset),
            const Spacer(),
            Expanded(
              flex: 2,
              child: AppButton(
                label: _count == null
                    ? l10n.tasksBrowseShowResults
                    : l10n.tasksBrowseShowCount(_count!),
                onPressed: _apply,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
