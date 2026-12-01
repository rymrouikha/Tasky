import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/theme/app_text_styles.dart';
import 'package:tasky/core/utils/utils.dart';
import 'package:tasky/core/widgets/app_widgets.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/l10n/app_localizations.dart';

/// Opens M3, the contact links sheet of an assigned task.
Future<void> showContactLinksSheet(
  BuildContext context, {
  required String taskId,
}) {
  return AppBottomSheet.show<void>(
    context,
    title: AppLocalizations.of(context).contactSheetTitle,
    builder: (_) => _ContactLinksBody(taskId: taskId),
  );
}

class _ContactLinksBody extends StatefulWidget {
  const _ContactLinksBody({required this.taskId});

  final String taskId;

  @override
  State<_ContactLinksBody> createState() => _ContactLinksBodyState();
}

class _ContactLinksBodyState extends State<_ContactLinksBody> {
  ContactLinks? _links;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final repos = context.read<AppRepositories>();
    final viewerId = repos.auth.currentUser?.id;
    if (viewerId == null) {
      setState(() => _failed = true);
      return;
    }
    try {
      final links = await repos.users.contactLinksFor(
        taskId: widget.taskId,
        viewerId: viewerId,
      );
      if (mounted) setState(() => _links = links);
    } on RepositoryException {
      if (!mounted) return;
      setState(() => _failed = true);
      AppSnackBar.show(
        context,
        AppLocalizations.of(context).commonErrorMessage,
        isError: true,
      );
    }
  }

  Future<void> _copy(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    AppSnackBar.show(context, AppLocalizations.of(context).contactCopied);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final links = _links;

    if (_failed) {
      return Text(
        l10n.contactUnavailable,
        style: AppTextStyles.bodyM.copyWith(color: AppColors.ink600),
      );
    }
    if (links == null) {
      return const AppSkeletonList(count: 2, padding: EdgeInsets.zero);
    }

    final telegram = links.telegramUri;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSafetyBanner(message: l10n.contactPrivacy),
        const SizedBox(height: AppDimensions.spacingL),
        _ContactRow(
          icon: Icons.call_outlined,
          title: l10n.contactCall,
          subtitle: formatPhoneForDisplay(links.phone),
          copyLabel: l10n.contactCopyNumber,
          onCopy: () => _copy('+213${links.phone}'),
        ),
        const SizedBox(height: AppDimensions.spacingS),
        _ContactRow(
          icon: Icons.chat_outlined,
          title: l10n.contactWhatsapp,
          subtitle: links.whatsappUri.toString().replaceFirst('https://', ''),
          copyLabel: l10n.contactCopyLink,
          onCopy: () => _copy(links.whatsappUri.toString()),
        ),
        if (telegram != null) ...[
          const SizedBox(height: AppDimensions.spacingS),
          _ContactRow(
            icon: Icons.send_outlined,
            title: l10n.contactTelegram,
            subtitle: '@${links.telegram}',
            copyLabel: l10n.contactCopyLink,
            onCopy: () => _copy(telegram.toString()),
          ),
        ],
      ],
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.copyLabel,
    required this.onCopy,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String copyLabel;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onCopy,
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacingL,
        vertical: AppDimensions.spacingM,
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              color: AppColors.accent50,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 18, color: AppColors.accent700),
          ),
          const SizedBox(width: AppDimensions.spacingM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.label),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.captionM,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: copyLabel,
            onPressed: onCopy,
            icon: const Icon(
              Icons.copy_rounded,
              size: AppDimensions.iconM,
              color: AppColors.ink500,
            ),
          ),
        ],
      ),
    );
  }
}
