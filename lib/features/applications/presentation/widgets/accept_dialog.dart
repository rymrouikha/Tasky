import 'package:flutter/material.dart';
import 'package:tasky/core/widgets/app_widgets.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/l10n/app_localizations.dart';

/// T5: asks the client to confirm accepting [applicantName] for [task].
Future<bool> showAcceptDialog(
  BuildContext context, {
  required String applicantName,
  required Task task,
}) async {
  final l10n = AppLocalizations.of(context);
  final message = task.isRemote
      ? l10n.acceptMessage(applicantName)
      : '${l10n.acceptMessage(applicantName)}\n\n'
            '${l10n.taskDetailsSafetyMessage}';
  final confirmed = await AppConfirmDialog.show(
    context,
    title: l10n.acceptTitle(applicantName),
    message: message,
    confirmLabel: l10n.acceptConfirm,
    cancelLabel: l10n.commonCancel,
  );
  return confirmed ?? false;
}
