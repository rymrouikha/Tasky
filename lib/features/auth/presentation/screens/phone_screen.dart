import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/config/service_locator.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/utils/validators.dart';
import 'package:tasky/core/widgets/app_widgets.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/features/auth/logic/phone_cubit.dart';
import 'package:tasky/features/auth/presentation/screens/code_screen.dart';
import 'package:tasky/features/auth/presentation/widgets/auth_widgets.dart';
import 'package:tasky/l10n/app_localizations.dart';

/// A2 "Bienvenue sur Tasky": sign in or create an account with a phone
/// number (the same flow: A3 decides whether the number is new).
class PhoneScreen extends StatelessWidget {
  const PhoneScreen({super.key});

  /// Route name, so A4 "Se connecter" can come back here.
  static const routeName = 'auth/phone';

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => PhoneCubit(getIt<AppRepositories>().auth),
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
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  /// The formatter keeps at most 9 digits, so 9 means complete.
  bool get _looksComplete =>
      _controller.text.replaceAll(RegExp(r'\D'), '').length == 9;

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<PhoneCubit>().submit(_controller.text);
  }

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
          body: SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: const EdgeInsets.all(AppDimensions.screenPadding),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AuthHeader(
                          title: l10n.authPhoneTitle,
                          subtitle: l10n.authPhoneSubtitle,
                        ),
                        const SizedBox(height: 72),
                        AuthFieldLabel(l10n.authPhoneLabel),
                        Form(
                          key: _formKey,
                          child: AppTextField(
                            hint: l10n.authPhoneHint,
                            helperText: l10n.authPhoneHelper,
                            controller: _controller,
                            focusNode: _focusNode,
                            prefixText: '+213',
                            keyboardType: TextInputType.phone,
                            textInputAction: TextInputAction.done,
                            inputFormatters: const [PhoneNumberFormatter()],
                            validator: Validators.phone(l10n.authPhoneInvalid),
                            errorText: state.status == PhoneStatus.invalidNumber
                                ? l10n.authPhoneInvalid
                                : null,
                            onChanged: (_) {
                              context.read<PhoneCubit>().edited();
                              setState(() {});
                            },
                            onSubmitted: (_) => _submit(),
                          ),
                        ),
                        const SizedBox(height: AppDimensions.spacingXL),
                        AppSafetyBanner(
                          title: l10n.authPhoneSafeTitle,
                          message: l10n.authPhoneSafeMessage,
                        ),
                        const Spacer(),
                        const SizedBox(height: AppDimensions.spacingXL),
                        // Same flow for a new number: the field is the way in.
                        AuthFooterLink(
                          question: l10n.authPhoneNewQuestion,
                          linkLabel: l10n.authPhoneCreateAccount,
                          onTap: _focusNode.requestFocus,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: AppBottomActionBar(
            child: AppButton(
              label: l10n.authPhoneContinue,
              onPressed: _looksComplete && !state.isSending ? _submit : null,
            ),
          ),
        );
      },
    );
  }
}
