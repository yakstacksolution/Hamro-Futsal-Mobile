// ignore_for_file: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hamro_futsal/core/routers/app_router_params.dart';
import 'package:hamro_futsal/features/futsal_details/data/model/time_slot_model.dart';
import 'package:hamro_futsal/features/futsal_details/data/model/venue_court_item_model.dart';
import 'package:hamro_futsal/features/futsal_details/data/repositories/futsal_details_repository_impl.dart';
import 'package:hamro_futsal/features/futsal_details/domain/usecase/check_recurring_availability_use_case.dart';
import 'package:hamro_futsal/features/futsal_details/domain/usecase/get_available_courts_use_case.dart';
import 'package:hamro_futsal/features/futsal_details/domain/usecase/get_venue_slots_use_case.dart';
import 'package:hamro_futsal/features/futsal_details/presentation/bloc/slots_selection/slots_selection_bloc.dart';
import 'package:hamro_futsal/features/futsal_details/presentation/view/slots_selection_page.dart';
import 'package:hamro_futsal/core/theme/futsal_theme.dart';
import 'package:hamro_futsal/core/widgets/custom_button.dart';
import 'package:hamro_futsal/features/bookings/data/model/booking_model.dart';
import 'package:hamro_futsal/features/bookings/presentation/pages/manual_booking_page.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/booking_products_sheet.dart';
import 'package:hamro_futsal/features/courts/data/model/venue_court_model.dart';
import 'package:hamro_futsal/features/futsal_details/data/model/slots_selection_route_args.dart';
import 'package:hamro_futsal/features/vendor/presentation/models/vendor_onboarding_drafts.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:hamro_futsal/core/helper/exception_helper.dart';
import 'package:hamro_futsal/features/futsal_details/data/model/booking_recurrence.dart';
import 'package:hamro_futsal/features/futsal_details/data/model/booking_result_model.dart';
import 'package:hamro_futsal/features/futsal_details/data/model/create_booking_request.dart';
import 'package:hamro_futsal/features/futsal_details/domain/repository/futsal_details_repository.dart';

SlotsSelectionState _slots({bool recurring = false}) => SlotsSelectionState(
  status: SlotsSelectionStatus.success,
  venueId: 1,
  dates: <DateTime>[DateTime(2030, 3, 5)],
  timeSlots: const <TimeSlotModel>[
    TimeSlotModel(time: '4:00 PM', apiTime: '16:00', endTime: '5:00 PM'),
  ],
  courts: const <VenueCourtItemModel>[
    VenueCourtItemModel(
      id: 35,
      name: 'Court A',
      image: '',
      maxPlayers: 10,
      matchType: '5v5',
      courtType: 'Indoor',
      priceList: <CourtPriceRule>[],
      basePrice: 1150,
    ),
  ],
  selectedSlotIndex: 0,
  selectedCourtIndex: 0,
  serverAvailableCount: 1,
  bookingMode: recurring ? BookingMode.recurring : BookingMode.single,
);

/// Records the bookings asked for; [error] refuses them.
class _Repository implements FutsalDetailsRepository {
  final List<CreateBookingRequest> asked = <CreateBookingRequest>[];
  String? error;

  @override
  Future<Either<AppException, BookingResultModel>> createBooking(
    CreateBookingRequest request,
  ) async {
    asked.add(request);
    final String? reason = error;
    return reason == null
        ? right(const BookingResultModel())
        : left(DefaultException(errorMessage: reason, statusCode: 422));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw StateError('Unexpected call: ${invocation.memberName}');
}

/// The payment section of "Customer & payment", on Add booking and on the
/// sheet that collects what is due.
void main() {
  /// Fills in who it is for, picks the slot and opens the last step.
  Future<_Repository> addBooking(
    WidgetTester tester, {
    bool recurring = false,
    Size size = const Size(411, 1800),
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    final FutsalDetailsRepositoryImpl repo = FutsalDetailsRepositoryImpl();
    final SlotsSelectionBloc bloc = SlotsSelectionBloc(
      GetAvailableCourtsUseCase(repo),
      GetVenueSlotsUseCase(repo),
      CheckRecurringAvailabilityUseCase(repo),
    );
    addTearDown(bloc.close);
    bloc.emit(_slots(recurring: recurring));
    final _Repository bookings = _Repository();
    final GoRouter router = GoRouter(
      routes: <RouteBase>[
        GoRoute(path: '/', builder: (_, _) => const Text('bookings list')),
        GoRoute(
          path: '/add',
          builder: (_, _) => ManualBookingPage(
            initialVenues: <VenueCourtModel>[
              VenueCourtModel(
                id: 1,
                title: 'Goal Arena',
                address: 'Kathmandu',
                phone: '9800000000',
                status: 'active',
                courts: const <CourtDraft>[],
              ),
            ],
            loadCandidatesOnStart: false,
          ),
        ),
        GoRoute(
          name: AppRouterParams.slotsSelection.name,
          path: '/slots',
          builder: (_, GoRouterState state) {
            final SlotsSelectionRouteArgs args =
                state.extra! as SlotsSelectionRouteArgs;
            return BlocProvider<SlotsSelectionBloc>.value(
              value: bloc,
              child: SlotsSelectionPage(
                court: args.court,
                manualBooking: args.manualBooking,
                repository: bookings,
              ),
            );
          },
        ),
      ],
    );
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, _) => MaterialApp.router(
          theme: FutsalTheme.lightTheme,
          routerConfig: router,
        ),
      ),
    );
    unawaited(router.push('/add'));
    await tester.pumpAndSettle();
    // Set, not typed: typing searches the customers API.
    void fill(String field, String text) =>
        tester
                .widget<TextFormField>(
                  find.widgetWithText(TextFormField, field),
                )
                .controller!
                .text =
            text;
    fill('Customer name', 'Dhanan');
    fill('Phone number', '9800000000');
    // Payment is not asked for yet: what it comes to is not known.
    expect(find.text('25%'), findsNothing);
    final Finder next = find.widgetWithText(
      CustomButton,
      'Continue to slot selection',
    );
    expect(tester.getSize(next).height, 48);
    await tester.tap(next);
    for (int i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
    final Finder choose = find.byKey(const Key('slots-action'));
    // One size at every step.
    expect(tester.getSize(choose).height, 48);
    await tester.tap(choose);
    await tester.pumpAndSettle();
    expect(
      tester.getSize(find.byKey(const Key('manual-booking-confirm'))).height,
      48,
    );
    expect(bookings.asked, isEmpty);
    return bookings;
  }

  final Finder amount = find.widgetWithText(
    TextFormField,
    'Amount received (NPR)',
  );
  String shown(WidgetTester tester) =>
      tester.widget<TextFormField>(amount).controller!.text;
  final Finder confirm = find.byKey(const Key('manual-booking-confirm'));

  Future<void> book(WidgetTester tester) async {
    await tester.tap(confirm);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('one slot: the sheet takes the payment, then books', (
    WidgetTester tester,
  ) async {
    final _Repository bookings = await addBooking(tester);
    expect(find.text('Dhanan'), findsOneWidget);
    expect(find.text('Court A'), findsWidgets);
    await tester.tap(find.text('25%'));
    await tester.pumpAndSettle();
    expect(shown(tester), '288');
    expect(find.text('Partly paid · Cash'), findsOneWidget);
    await book(tester);
    final CreateBookingRequest sent = bookings.asked.single;
    expect(sent.paymentAmounts, <String, double>{'cash': 288});
    expect(sent.paymentStatus, 'partial');
    expect(sent.customerName, 'Dhanan');
    expect(sent.bookingDates, isEmpty);
    expect(sent.totalAmount, isNull);
    // Back on the list, with nothing left open.
    await tester.pumpAndSettle();
    expect(find.text('bookings list'), findsOneWidget);
  });

  testWidgets('several dates: the payment is for all of them together', (
    WidgetTester tester,
  ) async {
    final _Repository bookings = await addBooking(tester, recurring: true);
    final int dates = _slots(recurring: true).sessions;
    expect(dates, greaterThan(1));
    final int total = 1150 * dates;
    expect(find.text('Total · $dates sessions'), findsOneWidget);
    await tester.tap(find.text('50%'));
    await tester.pumpAndSettle();
    expect(shown(tester), '${total ~/ 2}');
    await tester.tap(find.text('Full'));
    await tester.pumpAndSettle();
    expect(shown(tester), '$total');
    expect(find.text('Paid · Cash'), findsOneWidget);
    await book(tester);
    final CreateBookingRequest sent = bookings.asked.single;
    expect(sent.bookingDates, hasLength(dates));
    expect(sent.paymentAmounts, <String, double>{'cash': total.toDouble()});
    expect(sent.paymentStatus, 'paid');
  });

  testWidgets('more than the total is not sent', (WidgetTester tester) async {
    final _Repository bookings = await addBooking(tester);
    await tester.enterText(amount, '1200');
    await book(tester);
    expect(bookings.asked, isEmpty);
    expect(find.textContaining('NPR 1,150'), findsWidgets);
  });

  testWidgets('without payment it is free', (WidgetTester tester) async {
    final _Repository bookings = await addBooking(tester);
    await tester.tap(find.byKey(const Key('manual-booking-enable-payment')));
    await tester.pumpAndSettle();
    expect(amount, findsNothing);
    await book(tester);
    expect(bookings.asked.single.totalAmount, 0);
    expect(bookings.asked.single.paymentAmounts, isEmpty);
    expect(bookings.asked.single.paymentStatus, 'pending');
  });

  testWidgets('refused, it stays open with what was entered', (
    WidgetTester tester,
  ) async {
    final _Repository bookings = await addBooking(tester);
    bookings.error = 'Slot already booked';
    await tester.enterText(amount, '500');
    await book(tester);
    expect(find.text('Slot already booked'), findsOneWidget);
    expect(shown(tester), '500');
    bookings.error = null;
    await book(tester);
    expect(bookings.asked, hasLength(2));
    expect(confirm, findsNothing);
  });

  for (final Size size in const <Size>[Size(320, 640), Size(1200, 900)]) {
    testWidgets('fits ${size.width}, keyboard open', (
      WidgetTester tester,
    ) async {
      final List<String> problems = <String>[];
      final _Repository bookings = await addBooking(tester);
      tester.view.physicalSize = size;
      tester.view.viewInsets = const FakeViewPadding(bottom: 280);
      final void Function(FlutterErrorDetails)? previous = FlutterError.onError;
      FlutterError.onError = (FlutterErrorDetails details) => problems.add(
        '${details.exception} ${details.context} ${details.library} '
        '${details.toString()}',
      );
      await tester.pumpAndSettle();
      FlutterError.onError = previous;
      expect(
        problems.where((String p) => p.contains('manual_booking_sheet')),
        isEmpty,
      );
      expect(
        tester.getRect(confirm).bottom,
        lessThanOrEqualTo(size.height - 280),
      );
      expect(bookings.asked, isEmpty);
    });
  }

  testWidgets('collecting a due offers the same amounts, by one method', (
    WidgetTester tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(411, 1200);
    addTearDown(tester.view.reset);
    BookingCollectDueResult? result;
    await tester.pumpWidget(
      MaterialApp(
        theme: FutsalTheme.lightTheme,
        home: Builder(
          builder: (BuildContext context) => Scaffold(
            body: TextButton(
              onPressed: () async => result = await showCollectBookingDueSheet(
                context,
                BookingModel.fromJson(<String, dynamic>{
                  'id': 501,
                  'booking_date': '2026-10-02',
                  'total_amount': 1200,
                  'paid_amount': 400,
                  'balance_due': 800,
                  'payment_status': 'partial',
                  'booking_status': 'completed',
                }),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Collect NPR 800'), findsOneWidget);
    // One request takes one method.
    expect(find.widgetWithText(TextButton, 'Add online'), findsNothing);
    await tester.tap(find.text('Online'));
    await tester.tap(find.text('50%'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Collect NPR 400'));
    await tester.pumpAndSettle();
    expect(result!.amount, 400);
    expect(result!.paymentMethod, BookingPaymentType.online);
  });
}
