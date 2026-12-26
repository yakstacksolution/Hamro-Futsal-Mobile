import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hamro_futsal/core/api/api_client/result.dart';
import 'package:hamro_futsal/core/helper/exception_helper.dart';
import 'package:hamro_futsal/core/helper/response_helper.dart';
import 'package:hamro_futsal/core/widgets/custom_button.dart';
import 'package:hamro_futsal/features/auth/data/data_source/authentication_data_source.dart';
import 'package:hamro_futsal/features/auth/data/repositories/authentication_repository_impl.dart';
import 'package:hamro_futsal/features/auth/domain/otp_request_limit.dart';
import 'package:hamro_futsal/features/auth/domain/usecase/authentication_usecase.dart';
import 'package:hamro_futsal/features/auth/presentation/authentication_bloc/authentication_bloc.dart';
import 'package:hamro_futsal/features/auth/presentation/forgot_password_screen.dart';
import 'package:hamro_futsal/features/auth/presentation/otp_verification_screen.dart';
import 'package:hamro_futsal/features/auth/presentation/widgets/otp_countdown.dart';

DataError _limited([int seconds = 3570]) => DataError(
  'This exception was thrown because the response has a status code of 429',
  429,
  <String, dynamic>{
    'status': 'error',
    'code': 429,
    'message': 'Too many OTP requests. Please try again in $seconds seconds.',
    'data': <String, dynamic>{'retry_after': seconds},
  },
);

class _LimitedSource implements AuthRemoteDataSource {
  int calls = 0;

  @override
  Future<Result> forgotPassword(Map<String, dynamic> data) async {
    calls++;
    return Result.error(_limited());
  }

  @override
  Future<Result> resendOtp(Map<String, dynamic> data) async {
    calls++;
    return Result.error(_limited());
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUp(OtpRequestLimit.reset);
  tearDown(OtpRequestLimit.reset);

  group('a 429 answer', () {
    test('reads the wait from data and words it in minutes', () {
      final AppException error = ResponseHelper.error(_limited());

      expect(error, isA<TooManyRequestsException>());
      expect(error.statusCode, 429);
      expect(
        (error as TooManyRequestsException).retryAfter,
        const Duration(seconds: 3570),
      );
      expect(
        error.errorMessage,
        'Too many requests. Please try again in 60 minutes.',
      );
    });

    test('keeps seconds for a short wait', () {
      expect(
        ResponseHelper.error(_limited(45)).errorMessage,
        'Too many requests. Please try again in 45 seconds.',
      );
    });

    test('falls back to the Retry-After header', () {
      final AppException error = ResponseHelper.error(
        DataError('dio', 429, <String, dynamic>{
          'message': 'Too Many Attempts.',
        }, retryAfterSeconds: 60),
      );
      expect(
        (error as TooManyRequestsException).retryAfter,
        const Duration(minutes: 1),
      );
    });

    test('without a wait shows the server message, or a general one', () {
      expect(
        ResponseHelper.error(
          DataError('dio', 429, <String, dynamic>{'message': 'Slow down.'}),
        ).errorMessage,
        'Slow down.',
      );
      expect(
        ResponseHelper.error(DataError('dio', 429, null)).errorMessage,
        'Too many requests. Please try again later.',
      );
    });
  });

  test('a message beside a data object without one is still shown', () {
    final AppException error = ResponseHelper.error(
      DataError('dio', 409, <String, dynamic>{
        'message': 'Slot already taken.',
        'data': <String, dynamic>{'slot_id': 4},
      }),
    );
    expect(error.errorMessage, 'Slot already taken.');
  });

  test('clock adds the hour only when there is one', () {
    expect(OtpCountdown.clock(65), '1:05');
    expect(OtpCountdown.clock(3570), '59:30');
    expect(OtpCountdown.clock(3900), '1:05:00');
  });

  group('screens', () {
    Future<_LimitedSource> pump(WidgetTester tester, Widget screen) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(411, 891);
      addTearDown(tester.view.reset);
      OtpRequestLimit.now = tester.binding.clock.now;
      final _LimitedSource source = _LimitedSource();
      await tester.pumpWidget(
        BlocProvider<AuthenticationBloc>(
          create: (_) => AuthenticationBloc(
            AuthUseCase(AuthenticationRepositoryImpl(remoteDataSource: source)),
          ),
          child: ScreenUtilInit(
            designSize: const Size(375, 812),
            builder: (_, _) => MaterialApp(home: screen),
          ),
        ),
      );
      await tester.pump();
      return source;
    }

    testWidgets('forgot password counts down, then allows sending again', (
      WidgetTester tester,
    ) async {
      final _LimitedSource source = await pump(
        tester,
        const ForgotPasswordScreen(),
      );
      await tester.enterText(find.byType(TextField), 'player@example.com');
      await tester.pump();
      await tester.tap(find.text('Send OTP'));
      await tester.pump();
      await tester.pump();

      expect(source.calls, 1);
      expect(find.text('Try again in 59:30'), findsOneWidget);
      expect(find.textContaining('exception was thrown'), findsNothing);

      await tester.tap(find.text('Try again in 59:30'), warnIfMissed: false);
      await tester.pump(const Duration(seconds: 10));
      expect(source.calls, 1);
      expect(find.text('Try again in 59:20'), findsOneWidget);
      expect(find.byType(CustomButton), findsWidgets);

      // The limit belongs to that email only.
      await tester.enterText(find.byType(TextField), 'other@example.com');
      await tester.pump();
      expect(find.text('Send OTP'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Player@example.com');
      await tester.pump();
      expect(find.text('Try again in 59:20'), findsOneWidget);

      await tester.pump(const Duration(hours: 1));
      await tester.pump();
      expect(find.text('Send OTP'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 10));
    });

    testWidgets('resend waits as long as the server asks, also on return', (
      WidgetTester tester,
    ) async {
      const Widget screen = OtpVerificationScreen(email: 'player@example.com');
      final _LimitedSource source = await pump(tester, screen);
      expect(find.textContaining('30s', findRichText: true), findsWidgets);

      await tester.pump(const Duration(seconds: 31));
      final Finder resend = find.textContaining(
        'Resend OTP',
        findRichText: true,
      );
      await tester.ensureVisible(resend.last);
      await tester.tap(resend.last);
      await tester.pump();
      await tester.pump();

      expect(source.calls, 1);
      expect(find.textContaining('59:30', findRichText: true), findsWidgets);

      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 10));
      await pump(tester, screen);
      expect(find.textContaining('59:20', findRichText: true), findsWidgets);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 10));
    });
  });
}
