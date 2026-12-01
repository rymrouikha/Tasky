import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/widgets/app_widgets.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/features/auth/bloc/phone_cubit.dart';
import 'package:tasky/features/auth/screens/code_screen.dart';
import 'package:tasky/features/auth/widgets/auth_widgets.dart';
import 'package:tasky/l10n/app_localizations.dart';

/// A2 "Phone number": the national part after a fixed +213, then a code is
/// sent and A3 opens.
class PhoneScreen extends StatelessWidget {
  const PhoneScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => PhoneCubit(context.read<AppRepositories>().auth),
      child: const _PhoneView(),
    );
  }
}

class _PhoneView extends StatefulWidget {
  const _PhoneView();

  @override
  State<_PhoneView> createState() => _PhoneViewState();
}

class _PhoneViewState extends State<_PhoneView> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// 9 digits, or 10 when typed with the leading 0.
  bool get _looksComplete {
    final digits = _controller.text.replaceAll(RegExp(r'\D'), '');
    return digits.length == 9 || (digits.length == 10 && digits[0] == '0');
  }

  void _submit() => context.read<PhoneCubit>().submit(_controller.text);

  Future<void> _onState(BuildContext context, PhoneState state) async {
    final l10n = AppLocalizations.of(context);
    switch (state.status) {
      case PhoneStatus.codeSent:
        final cubit = context.read<PhoneCubit>();
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => CodeScreen(phone: state.phone!),
          ),
        );
        cubit.reset();
      case PhoneStatus.failed:
        AppSnackBar.show(context, l10n.commonErrorMessage, isError: true);
      case PhoneStatus.editing:
      case PhoneStatus.sending:
      case PhoneStatus.invalidNumber:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocConsumer<PhoneCubit, PhoneState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: _onState,
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(backgroundColor: AppColors.background),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(AppDimensions.screenPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AuthHeader(
                  title: l10n.authPhoneTitle,
                  subtitle: l10n.authPhoneSubtitle,
                ),
                const SizedBox(height: AppDimensions.spacingXL),
                AppTextField(
                  label: l10n.authPhoneLabel,
                  hint: l10n.authPhoneHint,
                  controller: _controller,
                  prefixText: '+213',
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.done,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[\d ]')),
                    LengthLimitingTextInputFormatter(13),
                  ],
                  errorText: state.status == PhoneStatus.invalidNumber
                      ? l10n.authPhoneInvalid
                      : null,
                  onChanged: (_) {
                    context.read<PhoneCubit>().edited();
                    setState(() {});
                  },
                  onSubmitted: (_) => _submit(),
                ),
                const SizedBox(height: AppDimensions.spacingL),
                AppSafetyBanner(
                  icon: Icons.lock_outline_rounded,
                  title: l10n.authPhonePrivacyTitle,
                  message: l10n.authPhonePrivacyMessage,
                ),
              ],
            ),
          ),
          bottomNavigationBar: AppBottomActionBar(
            child: AppButton(
              label: l10n.authPhoneSendCode,
              onPressed: _looksComplete && !state.isSending ? _submit : null,
            ),
          ),
        );
      },
    );
  }
}
