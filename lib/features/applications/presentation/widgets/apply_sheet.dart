import 'package:flutter/material.dart';
import 'package:tasky/core/config/service_locator.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/theme/app_text_styles.dart';
import 'package:tasky/core/utils/utils.dart';
import 'package:tasky/core/widgets/app_widgets.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/l10n/app_localizations.dart';

/// Opens T2, the "Postuler" sheet, and returns true when the application was
/// sent. The caller decides when to reload the task.
Future<bool> showApplySheet(BuildContext context, {required Task task}) async {
  final l10n = AppLocalizations.of(context);
  final sent = await AppBottomSheet.show<bool>(
    context,
    title: l10n.applyTitle,
    builder: (_) => _ApplyForm(task: task),
  );
  if (sent == true && context.mounted) {
    AppSnackBar.show(context, l10n.applySent);
  }
  return sent == true;
}

class _ApplyForm extends StatefulWidget {
  const _ApplyForm({required this.task});

  final Task task;

  @override
  State<_ApplyForm> createState() => _ApplyFormState();
}

class _ApplyFormState extends State<_ApplyForm> {
  final _message = TextEditingController();
  bool _sending = false;
  bool _tooShort = false;

  static const int _minLength = 10;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  bool get _valid => _message.text.trim().length >= _minLength;

  Future<void> _submit() async {
    if (!_valid) {
      setState(() => _tooShort = true);
      return;
    }
    final l10n = AppLocalizations.of(context);
    final repos = getIt<AppRepositories>();
    final me = repos.auth.currentUser;
    if (me == null) return;

    setState(() {
      _sending = true;
      _tooShort = false;
    });
    try {
      await repos.applications.apply(
        taskId: widget.task.id,
        applicantId: me.id,
        message: _message.text,
      );
      if (mounted) Navigator.of(context).pop(true);
    } on RepositoryException {
      if (!mounted) return;
      setState(() => _sending = false);
      AppSnackBar.show(context, l10n.commonErrorMessage, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fmt = AppFormat.of(context);
    final task = widget.task;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          color: AppColors.background,
          padding: const EdgeInsets.all(AppDimensions.spacingM),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(task.title, style: AppTextStyles.titleM),
              const SizedBox(height: 2),
              Text(
                '${task.category.label(l10n)} · '
                '${task.isRemote ? l10n.homeRemote : l10n.homeInPerson}',
                style: AppTextStyles.captionM,
              ),
              const SizedBox(height: AppDimensions.spacingS),
              Text(
                '${l10n.taskDetailsBudget} : ${fmt.dzd(task.budget)}',
                style: AppTextStyles.label.copyWith(
                  color: AppColors.primary700,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppDimensions.spacingL),
        AppTextField(
          label: l10n.applyMessageLabel,
          hint: l10n.applyMessageHint,
          helperText: l10n.applyMessageHelper,
          controller: _message,
          maxLines: 4,
          maxLength: 300,
          showCounter: true,
          errorText: _tooShort && !_valid ? l10n.applyMessageHelper : null,
          onChanged: (_) => setState(() => _tooShort = false),
        ),
        const SizedBox(height: AppDimensions.spacingL),
        AppButton(
          label: l10n.applySend,
          onPressed: _sending || !_valid ? null : _submit,
        ),
      ],
    );
  }
}
