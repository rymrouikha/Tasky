import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tasky/core/config/service_locator.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/theme/app_text_styles.dart';
import 'package:tasky/core/utils/utils.dart';
import 'package:tasky/core/widgets/app_widgets.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens M3, the contact links sheet of an assigned task.
Future<void> showContactLinksSheet(
  BuildContext context, {
  required String taskId,
  String? name,
}) {
  final l10n = AppLocalizations.of(context);
  return AppBottomSheet.show<void>(
    context,
    title: name == null ? l10n.contactSheetTitle : l10n.contactTitleName(name),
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
    final repos = getIt<AppRepositories>();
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

  /// Opens the external app; if the device has none, copying still works.
  Future<void> _open(Uri uri) async {
    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened) await _copy(uri.toString());
    } catch (_) {
      await _copy(uri.toString());
    }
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
          onOpen: () => _open(links.callUri),
          onCopy: () => _copy('+213${links.phone}'),
        ),
        const SizedBox(height: AppDimensions.spacingS),
        _ContactRow(
          icon: Icons.chat_outlined,
          title: l10n.contactWhatsapp,
          subtitle: links.whatsappUri.toString().replaceFirst('https://', ''),
          copyLabel: l10n.contactCopyLink,
          onOpen: () => _open(links.whatsappUri),
          onCopy: () => _copy(links.whatsappUri.toString()),
        ),
        if (telegram != null) ...[
          const SizedBox(height: AppDimensions.spacingS),
          _ContactRow(
            icon: Icons.send_outlined,
            title: l10n.contactTelegram,
            subtitle: '@${links.telegram}',
            copyLabel: l10n.contactCopyLink,
            onOpen: () => _open(telegram),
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
    required this.onOpen,
    required this.onCopy,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String copyLabel;
  final VoidCallback onOpen;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onOpen,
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
