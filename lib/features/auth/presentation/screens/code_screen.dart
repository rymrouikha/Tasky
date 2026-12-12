import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/config/service_locator.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/theme/app_text_styles.dart';
import 'package:tasky/core/utils/utils.dart';
import 'package:tasky/core/widgets/app_widgets.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/features/auth/logic/code_cubit.dart';
import 'package:tasky/features/auth/presentation/screens/details_screen.dart';
import 'package:tasky/features/auth/presentation/widgets/auth_widgets.dart';
import 'package:tasky/features/auth/presentation/widgets/otp_input.dart';
import 'package:tasky/l10n/app_localizations.dart';

/// A3 "Vérifiez votre numéro". An existing account goes straight home; a
/// new number continues to A4.
class CodeScreen extends StatelessWidget {
  const CodeScreen({super.key, required this.phone});

  /// Normalised number (9 digits).
  final String phone;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          CodeCubit(getIt<AppRepositories>().auth, phone: phone),
      child: const _CodeView(),
    );
  }
}

class _CodeView extends StatefulWidget {
  const _CodeView();

  @override
  State<_CodeView> createState() => _CodeViewState();
}

class _CodeViewState extends State<_CodeView> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _verify() => context.read<CodeCubit>().verify(_controller.text);

  /// 30 -> "00:30".
  static String _mmss(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _onState(BuildContext context, CodeState state) {
    final l10n = AppLocalizations.of(context);
    switch (state.status) {
      case CodeStatus.signedIn:
        finishOnboarding(context);
      case CodeStatus.newUser:
        final phone = context.read<CodeCubit>().phone;
        Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => DetailsScreen(phone: phone)),
        );
      case CodeStatus.wrongCode:
        _controller.clear();
      case CodeStatus.failed:
        AppSnackBar.show(context, l10n.commonErrorMessage, isError: true);
      case CodeStatus.editing:
      case CodeStatus.verifying:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final phone = context.read<CodeCubit>().phone;

    return MultiBlocListener(
      listeners: [
        BlocListener<CodeCubit, CodeState>(
          listenWhen: (previous, current) => previous.status != current.status,
          listener: _onState,
        ),
        BlocListener<CodeCubit, CodeState>(
          listenWhen: (previous, current) =>
              current.resendCount > previous.resendCount,
          listener: (context, _) =>
              AppSnackBar.show(context, l10n.authCodeResent),
        ),
      ],
      child: BlocBuilder<CodeCubit, CodeState>(
        builder: (context, state) {
          final wrong = state.status == CodeStatus.wrongCode;
          return Scaffold(
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppDimensions.screenPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AuthHeader(
                      title: l10n.authCodeTitle,
                      subtitle: l10n.authCodeSubtitle,
                    ),
                    const SizedBox(height: AppDimensions.spacingS),
                    Text(
                      formatPhoneForDisplay(phone),
                      style: AppTextStyles.body.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: AppTextButton(
                        label: l10n.authCodeChangeNumber,
                        underline: true,
                        color: AppColors.ink,
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                    ),
                    const SizedBox(height: 56),
                    AuthFieldLabel(l10n.authCodeFieldLabel),
                    OtpInput(
                      controller: _controller,
                      hasError: wrong,
                      enabled: !state.isVerifying,
                      semanticLabel: l10n.authCodeFieldLabel,
                      onChanged: (_) {
                        context.read<CodeCubit>().edited();
                        setState(() {});
                      },
                      onCompleted: (_) => _verify(),
                    ),
                    if (wrong) ...[
                      const SizedBox(height: AppDimensions.spacingS),
                      Text(
                        l10n.authCodeWrong,
                        style: AppTextStyles.captionM.copyWith(
                          color: AppColors.primary700,
                        ),
                      ),
                    ],
                    const SizedBox(height: 56),
                    if (state.resendIn > 0)
                      Text(
                        l10n.authCodeResendIn(_mmss(state.resendIn)),
                        style: AppTextStyles.bodyM.copyWith(
                          color: AppColors.ink600,
                        ),
                      )
                    else
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: AppTextButton(
                          label: l10n.authCodeResend,
                          onPressed: state.canResend
                              ? context.read<CodeCubit>().resend
                              : null,
                        ),
                      ),
                    const SizedBox(height: AppDimensions.spacingXS),
                    Text(
                      l10n.authCodeNetworkHint,
                      style: AppTextStyles.captionM.copyWith(
                        color: AppColors.ink600,
                      ),
                    ),
                    const SizedBox(height: AppDimensions.spacingM),
                    AppSafetyBanner(
                      title: l10n.authCodeSafetyTitle,
                      message: l10n.authCodeSafetyMessage,
                    ),
                  ],
                ),
              ),
            ),
            bottomNavigationBar: AppBottomActionBar(
              child: AppButton(
                label: l10n.authCodeVerify,
                onPressed: _controller.text.length == 6 && !state.isVerifying
                    ? _verify
                    : null,
              ),
            ),
          );
        },
      ),
    );
  }
}
