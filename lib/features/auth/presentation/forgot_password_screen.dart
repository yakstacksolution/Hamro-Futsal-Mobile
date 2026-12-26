import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hamro_futsal/core/routers/app_router_params.dart';
import 'package:hamro_futsal/core/theme/app_colors.dart';
import 'package:hamro_futsal/core/theme/futsal_theme.dart';
import 'package:hamro_futsal/core/utils/app_utils.dart';
import 'package:hamro_futsal/core/utils/dimens.dart';
import 'package:hamro_futsal/core/widgets/custom_text_field.dart';
import 'package:hamro_futsal/features/auth/domain/otp_request_limit.dart';
import 'package:hamro_futsal/features/auth/presentation/authentication_bloc/authentication_bloc.dart';
import 'package:hamro_futsal/features/auth/presentation/widgets/auth_screen_frame.dart';
import 'package:hamro_futsal/features/auth/presentation/widgets/otp_countdown.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );

  String _email = '';

  /// Runs only while the server refuses to send this email another code.
  final OtpCountdown _limitCountdown = OtpCountdown();

  @override
  void dispose() {
    _limitCountdown.dispose();
    super.dispose();
  }

  void _followLimit() => _limitCountdown.followLimit(
    email: _email,
    purpose: OtpPurpose.passwordReset,
  );

  bool get _isEmailValid => _emailRegex.hasMatch(_email.trim());

  void _submit() {
    if (!_isEmailValid || _limitCountdown.value > 0) return;
    context.read<AuthenticationBloc>().add(
      ForgotPasswordEvent(email: _email.trim()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AuthenticationState state = context.watch<AuthenticationBloc>().state;
    final bool isSending = state.forgotPasswordStatus == AuthStatus.loading;

    return BlocListener<AuthenticationBloc, AuthenticationState>(
      listenWhen: (AuthenticationState previous, AuthenticationState current) =>
          previous.forgotPasswordStatus != current.forgotPasswordStatus,
      listener: (BuildContext context, AuthenticationState state) {
        if (state.forgotPasswordStatus == AuthStatus.failure) {
          _followLimit();
          AppUtils().showSnackBar(
            context,
            MsgType.error,
            state.errorMessage ?? StringConstants.couldNotSendOtpPleaseTryAgain,
          );
          return;
        }

        if (state.forgotPasswordStatus == AuthStatus.success) {
          AppUtils().showSnackBar(
            context,
            MsgType.success,
            state.successMessage.isNotEmpty
                ? state.successMessage
                : StringConstants.otpSentSuccessfully,
          );
          // The code is verified on its own screen first; that screen then
          // hands the proven code to the create-password step.
          context.pushNamed(
            AppRouterParams.otpVerification.name,
            extra: <String, dynamic>{
              'email': _email.trim(),
              'purpose': OtpPurpose.passwordReset,
            },
          );
        }
      },
      child: ValueListenableBuilder<int>(
        valueListenable: _limitCountdown,
        builder: (BuildContext context, int secondsLeft, _) =>
            _buildForm(isSending: isSending, secondsLeft: secondsLeft),
      ),
    );
  }

  Widget _buildForm({required bool isSending, required int secondsLeft}) {
    final bool isLimited = secondsLeft > 0;
    return AuthScreenFrame(
      isLoading: isSending,
      title: StringConstants.forgotPassword,
      subtitle: StringConstants.enterYourEmailAndWeWillSendYouAnOtpCode,
      headerIcon: Icons.lock_reset_rounded,
      primaryButtonLabel: isLimited
          ? StringConstants.tryAgainInTime(OtpCountdown.clock(secondsLeft))
          : StringConstants.sendOtp,
      primaryButtonEnabled: _isEmailValid && !isSending && !isLimited,
      onPrimaryTap: _submit,
      secondaryPrefixText: StringConstants.rememberPassword,
      secondaryActionText: StringConstants.backToSignIn,
      onSecondaryTap: () => context.goNamed(AppRouterParams.login.name),
      formFields: <Widget>[
        const SizedBox(height: AppDimens.sizeX12),
        CustomTextField(
          keyboardType: TextInputType.emailAddress,
          labelText: StringConstants.emailAddress,
          hintText: StringConstants.youExampleCom,
          icon: Icons.alternate_email_rounded,
          onChanged: (String value) {
            setState(() {
              _email = value;
            });
            _followLimit();
          },
        ),
        const SizedBox(height: AppDimens.sizeX14),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimens.paddingX12,
            vertical: AppDimens.paddingX10,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppDimens.radiusX12),
            color: LightColor.secondaryColor.withValues(alpha: 0.08),
          ),
          child: Row(
            children: <Widget>[
              Icon(
                Icons.info_outline_rounded,
                color: LightColor.secondaryColor.withValues(alpha: 0.9),
                size: AppDimens.sizeX18,
              ),
              const SizedBox(width: AppDimens.sizeX8),
              Expanded(
                child: Text(
                  isLimited
                      ? StringConstants.tooManyCodesForThisEmail
                      : StringConstants.weWillSendAVerificationCodeToThisEmail,
                  style: FutsalTheme.getTextTheme(context).bodyTextSmall
                      ?.copyWith(color: LightColor.secondaryTextColor),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
