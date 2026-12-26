import 'dart:async';
import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:hamro_futsal/core/helper/exception_helper.dart';
import 'package:hamro_futsal/core/helper/fcm_helper.dart';
import 'package:hamro_futsal/features/auth/data/model/token_model.dart';
import 'package:hamro_futsal/features/auth/domain/entities/auth_entities.dart';
import 'package:hamro_futsal/features/auth/domain/otp_request_limit.dart';
import 'package:hamro_futsal/features/auth/domain/usecase/authentication_usecase.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:hamro_futsal/core/config/app_environment.dart';
part 'authentication_event.dart';
part 'authentication_state.dart';

class AuthenticationBloc
    extends Bloc<AuthenticationEvent, AuthenticationState> {
  final AuthUseCase authUseCase;
  AuthenticationBloc(this.authUseCase) : super(const AuthenticationState()) {
    on<LoginEvent>(_onLogin);
    on<GoogleLoginEvent>(_onGoogleLogin);
    on<AppleLoginEvent>(_onAppleLogin);
    on<RegisterEvent>(_onRegister);
    on<OtpVerificationEvent>(_onOtpVerification);
    on<ResendOtpEvent>(_onResendOtp);
    on<ForgotPasswordEvent>(_onForgotPassword);
    on<ResetPasswordEvent>(_onResetPassword);
    on<LogoutEvent>(_onLogout);
  }

  void _onLogin(LoginEvent event, Emitter<AuthenticationState> emit) async {
    try {
      emit(
        state.copyWith(
          loginStatus: AuthStatus.loading,
          clearErrorMessage: true,
          clearErrorData: true,
          clearSuccessMessage: true,
        ),
      );
      Either<AppException, TokenModel> response = await authUseCase.signIn(
        SignInEntity(
          email: event.email,
          password: event.password,
          rememberMe: event.rememberMe,
        ),
      );
      response.fold(
        (AppException failure) {
          emit(
            state.copyWith(
              loginStatus: AuthStatus.failure,
              errorMessage: failure.errorMessage,
              loginErrorData: failure.data,
            ),
          );
        },
        (TokenModel token) {
          unawaited(FcmHelper().syncTokenAfterLogin());
          emit(
            state.copyWith(
              loginStatus: AuthStatus.success,
              successMessage: StringConstants.loginSuccessful,
              clearErrorMessage: true,
              clearErrorData: true,
            ),
          );
        },
      );
    } catch (error) {
      emit(
        state.copyWith(
          loginStatus: AuthStatus.failure,
          errorMessage: error.toString(),
          clearErrorData: true,
        ),
      );
    }
  }

  Future<void> _onGoogleLogin(
    GoogleLoginEvent event,
    Emitter<AuthenticationState> emit,
  ) async {
    try {
      emit(
        state.copyWith(
          googleLoginStatus: AuthStatus.loading,
          clearErrorMessage: true,
          clearErrorData: true,
          clearSuccessMessage: true,
        ),
      );
      final String serverClientId = AppEnvironment.read(
        'GOOGLE_SERVER_CLIENT_ID',
      );

      final String iosClientId = AppEnvironment.read('GOOGLE_IOS_CLIENT_ID');

      final GoogleSignIn googleSignIn = GoogleSignIn(
        scopes: const <String>['email', 'profile'],
        // Android reads default_web_client_id generated from google-services.json.
        // This keeps Play builds tied to the Firebase configuration being shipped.
        serverClientId: (!Platform.isAndroid && serverClientId.isNotEmpty)
            ? serverClientId
            : null,
        // macOS shares the iOS OAuth client. It must be passed explicitly: the
        // Apple plugin only builds a configuration (and so only honours
        // serverClientId) when it has a client id, and macOS ships no
        // GoogleService-Info.plist. Without it the ID token is issued for the
        // iOS client instead of the server's, and the API rejects it (422).
        clientId:
            ((Platform.isIOS || Platform.isMacOS) && iosClientId.isNotEmpty)
            ? iosClientId
            : null,
      );

      await googleSignIn.signOut();
      final GoogleSignInAccount? account = await googleSignIn.signIn();
      if (account == null) {
        emit(state.copyWith(googleLoginStatus: AuthStatus.initial));
        return;
      }

      final GoogleSignInAuthentication auth = await account.authentication;

      if ((auth.idToken ?? '').isEmpty) {
        emit(
          state.copyWith(
            googleLoginStatus: AuthStatus.failure,
            errorMessage:
                StringConstants.couldNotGetGoogleCredentialsPleaseTryAgain,
          ),
        );
        return;
      }

      final Either<AppException, TokenModel> response = await authUseCase
          .signInWithGoogle(GoogleSignInEntity(idToken: auth.idToken));
      response.fold(
        (AppException failure) {
          emit(
            state.copyWith(
              googleLoginStatus: AuthStatus.failure,
              errorMessage: failure.errorMessage,
              googleLoginErrorData: failure.data,
            ),
          );
        },
        (TokenModel token) {
          unawaited(FcmHelper().syncTokenAfterLogin());
          emit(
            state.copyWith(
              googleLoginStatus: AuthStatus.success,
              successMessage: StringConstants.loginSuccessful,
              clearErrorMessage: true,
              clearErrorData: true,
            ),
          );
        },
      );
    } on PlatformException catch (error) {
      // Keep a support reference without displaying native exception details,
      // which may contain account information. API error 10 identifies an OAuth
      // configuration failure; it must not be presented as a transient error.
      final status = RegExp(
        r'ApiException:\s*(\d+)',
      ).firstMatch(error.message ?? '')?.group(1);
      final message = status == '10'
          ? StringConstants.googleSignInNotConfigured
          : '${StringConstants.googleSignInFailedPleaseTryAgain} '
                '${StringConstants.googleErrorCode(status ?? error.code)}';
      emit(
        state.copyWith(
          googleLoginStatus: AuthStatus.failure,
          errorMessage: message,
          clearErrorData: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          googleLoginStatus: AuthStatus.failure,
          errorMessage: StringConstants.googleSignInFailedPleaseTryAgain,
          clearErrorData: true,
        ),
      );
    }
  }

  Future<void> _onAppleLogin(
    AppleLoginEvent event,
    Emitter<AuthenticationState> emit,
  ) async {
    try {
      emit(
        state.copyWith(
          appleLoginStatus: AuthStatus.loading,
          clearErrorMessage: true,
          clearErrorData: true,
          clearSuccessMessage: true,
        ),
      );

      if (!Platform.isIOS && !Platform.isMacOS) {
        emit(
          state.copyWith(
            appleLoginStatus: AuthStatus.failure,
            errorMessage: StringConstants.appleSignInIsNotAvailableOnThisDevice,
          ),
        );
        return;
      }

      if (!await SignInWithApple.isAvailable()) {
        emit(
          state.copyWith(
            appleLoginStatus: AuthStatus.failure,
            errorMessage: StringConstants.appleSignInIsNotAvailableOnThisDevice,
          ),
        );
        return;
      }

      final AuthorizationCredentialAppleID credential =
          await SignInWithApple.getAppleIDCredential(
            scopes: const <AppleIDAuthorizationScopes>[
              AppleIDAuthorizationScopes.email,
              AppleIDAuthorizationScopes.fullName,
            ],
          );

      final String idToken = credential.identityToken ?? '';
      if (idToken.isEmpty) {
        emit(
          state.copyWith(
            appleLoginStatus: AuthStatus.failure,
            errorMessage:
                StringConstants.couldNotGetAppleCredentialsPleaseTryAgain,
          ),
        );
        return;
      }

      final String fullName = <String?>[
        credential.givenName,
        credential.familyName,
      ].whereType<String>().where((String part) => part.isNotEmpty).join(' ');

      final Either<AppException, TokenModel> response = await authUseCase
          .signInWithApple(
            AppleSignInEntity(
              idToken: idToken,
              email: credential.email,
              fullName: fullName.isEmpty ? null : fullName,
            ),
          );
      response.fold(
        (AppException failure) {
          emit(
            state.copyWith(
              appleLoginStatus: AuthStatus.failure,
              errorMessage: failure.errorMessage,
              appleLoginErrorData: failure.data,
            ),
          );
        },
        (TokenModel token) {
          unawaited(FcmHelper().syncTokenAfterLogin());
          emit(
            state.copyWith(
              appleLoginStatus: AuthStatus.success,
              successMessage: StringConstants.loginSuccessful,
              clearErrorMessage: true,
              clearErrorData: true,
            ),
          );
        },
      );
    } on SignInWithAppleAuthorizationException catch (error) {
      if (error.code == AuthorizationErrorCode.canceled) {
        emit(state.copyWith(appleLoginStatus: AuthStatus.initial));
        return;
      }
      emit(
        state.copyWith(
          appleLoginStatus: AuthStatus.failure,
          errorMessage: error.message.isNotEmpty
              ? error.message
              : StringConstants.appleSignInFailedPleaseTryAgain,
          clearErrorData: true,
        ),
      );
    } on SignInWithAppleNotSupportedException {
      emit(
        state.copyWith(
          appleLoginStatus: AuthStatus.failure,
          errorMessage: StringConstants.appleSignInIsNotAvailableOnThisDevice,
          clearErrorData: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          appleLoginStatus: AuthStatus.failure,
          errorMessage: StringConstants.appleSignInFailedPleaseTryAgain,
          clearErrorData: true,
        ),
      );
    }
  }

  void _onRegister(
    RegisterEvent event,
    Emitter<AuthenticationState> emit,
  ) async {
    try {
      emit(
        state.copyWith(
          registrationStatus: AuthStatus.loading,
          clearErrorMessage: true,
          clearErrorData: true,
          clearSuccessMessage: true,
        ),
      );
      Either<AppException, TokenModel> response = await authUseCase.signUp(
        SignUpEntity(
          email: event.email,
          password: event.password,
          fullName: event.fullName,
          accountType: event.accountType,
          passwordConfirmation: event.passwordConfirmation,
          termAccepted: event.termsAccepted,
        ),
      );
      response.fold(
        (AppException failure) => emit(
          state.copyWith(
            registrationStatus: AuthStatus.failure,
            errorMessage: failure.errorMessage,
            registrationErrorData: failure.data,
          ),
        ),
        (TokenModel token) => emit(
          state.copyWith(
            registrationStatus: AuthStatus.success,
            successMessage: StringConstants.registrationSuccessful,
            clearErrorMessage: true,
            clearErrorData: true,
          ),
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          registrationStatus: AuthStatus.failure,
          errorMessage: error.toString(),
          clearErrorData: true,
        ),
      );
    }
  }

  FutureOr<void> _onOtpVerification(
    OtpVerificationEvent event,
    Emitter<AuthenticationState> emit,
  ) async {
    try {
      emit(
        state.copyWith(
          otpVerificationStatus: AuthStatus.loading,
          clearErrorMessage: true,
          clearErrorData: true,
          clearSuccessMessage: true,
        ),
      );

      final Either<AppException, Map<String, dynamic>>? response =
          await authUseCase.verifyOtp(
            OtpVerificationEntity(email: event.email, otp: event.otp),
          );

      if (response == null) {
        emit(
          state.copyWith(
            otpVerificationStatus: AuthStatus.failure,
            errorMessage: StringConstants.otpVerificationFailedPleaseTryAgain,
          ),
        );
        return;
      }

      response.fold(
        (AppException failure) => emit(
          state.copyWith(
            otpVerificationStatus: AuthStatus.failure,
            errorMessage: failure.errorMessage,
          ),
        ),
        (Map<String, dynamic> data) {
          unawaited(FcmHelper().syncTokenAfterLogin());
          emit(
            state.copyWith(
              otpVerificationStatus: AuthStatus.success,
              otpVerificationData: data,
              successMessage: StringConstants.otpVerifiedSuccessfullyShort,
              clearErrorMessage: true,
            ),
          );
        },
      );
    } catch (error) {
      emit(
        state.copyWith(
          otpVerificationStatus: AuthStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  /// Called before the failure is emitted, so that the screens already find the
  /// wait when they hear about it.
  void _rememberOtpLimit(
    AppException failure, {
    required String email,
    required String purpose,
  }) {
    if (failure is! TooManyRequestsException) return;
    final Duration? wait = failure.retryAfter;
    if (wait == null) return;
    OtpRequestLimit.block(email: email, purpose: purpose, duration: wait);
  }

  FutureOr<void> _onResendOtp(
    ResendOtpEvent event,
    Emitter<AuthenticationState> emit,
  ) async {
    try {
      emit(
        state.copyWith(
          resendOtpStatus: AuthStatus.loading,
          clearErrorMessage: true,
          clearErrorData: true,
          clearSuccessMessage: true,
        ),
      );

      final Either<AppException, Map<String, dynamic>>? response =
          await authUseCase.resendOtp(
            ResendOtpEntity(email: event.email, purpose: event.purpose),
          );

      if (response == null) {
        emit(
          state.copyWith(
            resendOtpStatus: AuthStatus.failure,
            errorMessage: StringConstants.resendOtpFailedPleaseTryAgain,
          ),
        );
        return;
      }

      response.fold(
        (AppException failure) {
          _rememberOtpLimit(
            failure,
            email: event.email,
            purpose: event.purpose ?? OtpPurpose.registration,
          );
          emit(
            state.copyWith(
              resendOtpStatus: AuthStatus.failure,
              errorMessage: failure.errorMessage,
            ),
          );
        },
        (Map<String, dynamic> data) => emit(
          state.copyWith(
            resendOtpStatus: AuthStatus.success,
            successMessage: StringConstants.otpResentSuccessfullyCheckEmail,
            clearErrorMessage: true,
          ),
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          resendOtpStatus: AuthStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  FutureOr<void> _onForgotPassword(
    ForgotPasswordEvent event,
    Emitter<AuthenticationState> emit,
  ) async {
    try {
      emit(
        state.copyWith(
          forgotPasswordStatus: AuthStatus.loading,
          clearErrorMessage: true,
          clearErrorData: true,
          clearSuccessMessage: true,
        ),
      );

      final Either<AppException, String>? response = await authUseCase
          .forgotPassword(ForgotPasswordOtpRequestEntity(email: event.email));

      if (response == null) {
        emit(
          state.copyWith(
            forgotPasswordStatus: AuthStatus.failure,
            errorMessage: StringConstants.couldNotSendOtpPleaseTryAgain,
          ),
        );
        return;
      }

      response.fold(
        (AppException failure) {
          _rememberOtpLimit(
            failure,
            email: event.email,
            purpose: OtpPurpose.passwordReset,
          );
          emit(
            state.copyWith(
              forgotPasswordStatus: AuthStatus.failure,
              errorMessage: failure.errorMessage,
            ),
          );
        },
        (String message) => emit(
          state.copyWith(
            forgotPasswordStatus: AuthStatus.success,
            successMessage: message.trim().isEmpty
                ? StringConstants.otpSentSuccessfully
                : message,
            clearErrorMessage: true,
          ),
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          forgotPasswordStatus: AuthStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  FutureOr<void> _onResetPassword(
    ResetPasswordEvent event,
    Emitter<AuthenticationState> emit,
  ) async {
    try {
      emit(
        state.copyWith(
          resetPasswordStatus: AuthStatus.loading,
          clearErrorMessage: true,
          clearErrorData: true,
          clearSuccessMessage: true,
        ),
      );

      final Either<AppException, String> response = await authUseCase
          .resetPassword(
            ResetPasswordEntity(
              email: event.email,
              otp: event.otp,
              password: event.password,
              passwordConfirmation: event.passwordConfirmation,
            ),
          );

      response.fold(
        (AppException failure) => emit(
          state.copyWith(
            resetPasswordStatus: AuthStatus.failure,
            errorMessage: failure.errorMessage,
          ),
        ),
        (String message) => emit(
          state.copyWith(
            resetPasswordStatus: AuthStatus.success,
            successMessage: message,
            clearErrorMessage: true,
          ),
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          resetPasswordStatus: AuthStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  FutureOr<void> _onLogout(
    LogoutEvent event,
    Emitter<AuthenticationState> emit,
  ) async {
    try {
      emit(
        state.copyWith(
          logoutStatus: AuthStatus.loading,
          clearErrorMessage: true,
          clearErrorData: true,
          clearSuccessMessage: true,
        ),
      );
      final Either<AppException, bool>? response = await authUseCase.logout();
      if (response == null) {
        emit(
          state.copyWith(
            logoutStatus: AuthStatus.failure,
            errorMessage: StringConstants.logoutFailedPleaseTryAgain,
          ),
        );
        return;
      }

      response.fold(
        (AppException failure) => emit(
          state.copyWith(
            logoutStatus: AuthStatus.failure,
            errorMessage: failure.errorMessage,
          ),
        ),
        (_) {
          // Forget the last pushed token so the next login re-registers it.
          FcmHelper().reset();
          emit(
            state.copyWith(
              logoutStatus: AuthStatus.success,
              successMessage: StringConstants.logoutSuccessful,
              clearErrorMessage: true,
              clearErrorData: true,
            ),
          );
        },
      );
    } catch (error) {
      emit(
        state.copyWith(
          logoutStatus: AuthStatus.failure,
          errorMessage: error.toString(),
          clearErrorData: true,
        ),
      );
    }
  }
}
