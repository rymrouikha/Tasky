import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/config/service_locator.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/widgets/app_widgets.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/features/safety/presentation/widgets/safety_labels.dart';
import 'package:tasky/l10n/app_localizations.dart';

/// Opens S1, the report sheet, and returns true when a report was filed.
///
/// The target is either a task ([ReportTarget.task]) or a person
/// ([ReportTarget.user]). [targetName] is only used for the sheet title.
Future<bool> showReportSheet(
  BuildContext context, {
  required ReportTarget targetType,
  required String targetId,
  String? targetName,
}) async {
  final l10n = AppLocalizations.of(context);
  final reported = await AppBottomSheet.show<bool>(
    context,
    title: targetType == ReportTarget.user && targetName != null
        ? l10n.reportTitleUser(targetName)
        : l10n.reportTitle,
    builder: (_) => _ReportForm(
      targetType: targetType,
      targetId: targetId,
      targetName: targetName,
    ),
  );
  if (reported == true && context.mounted) {
    AppSnackBar.show(context, l10n.reportSent);
  }
  return reported == true;
}

class _ReportForm extends StatefulWidget {
  const _ReportForm({
    required this.targetType,
    required this.targetId,
    this.targetName,
  });

  final ReportTarget targetType;
  final String targetId;
  final String? targetName;

  @override
  State<_ReportForm> createState() => _ReportFormState();
}

class _ReportFormState extends State<_ReportForm> {
  final _note = TextEditingController();
  ReportReason? _reason;
  bool _alsoBlock = false;
  bool _sending = false;
  bool _showReasonError = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  bool get _isUser => widget.targetType == ReportTarget.user;

  Future<void> _submit() async {
    if (_reason == null) {
      setState(() => _showReasonError = true);
      return;
    }
    final l10n = AppLocalizations.of(context);
    final repos = getIt<AppRepositories>();
    final me = repos.auth.currentUser;
    if (me == null) return;

    setState(() => _sending = true);
    try {
      await repos.safety.report(
        reporterId: me.id,
        targetType: widget.targetType,
        targetId: widget.targetId,
        reason: _reason!,
        note: _note.text.trim(),
        alsoBlock: _isUser && _alsoBlock,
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

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_showReasonError && _reason == null) ...[
          Text(
            l10n.reportChooseReason,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: Theme.of(context).colorScheme.error),
          ),
          const SizedBox(height: AppDimensions.spacingS),
        ],
        RadioGroup<ReportReason>(
          groupValue: _reason,
          onChanged: (value) => setState(() {
            _reason = value;
            _showReasonError = false;
          }),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final reason in ReportReason.values)
                RadioListTile<ReportReason>(
                  value: reason,
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: Text(reason.label(l10n)),
                  secondary: Icon(
                    reason.icon,
                    size: AppDimensions.iconM,
                    color: const Color(0xFF64748B),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppDimensions.spacingM),
        AppTextField(
          label: l10n.reportNoteLabel,
          hint: l10n.reportNoteHint,
          controller: _note,
          maxLines: 3,
          maxLength: 200,
          showCounter: true,
        ),
        if (_isUser) ...[
          const SizedBox(height: AppDimensions.spacingS),
          CheckboxListTile(
            value: _alsoBlock,
            onChanged: (value) => setState(() => _alsoBlock = value ?? false),
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(l10n.reportAlsoBlock),
          ),
        ],
        const SizedBox(height: AppDimensions.spacingL),
        AppButton(label: l10n.reportSend, onPressed: _sending ? null : _submit),
      ],
    );
  }
}
