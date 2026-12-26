import 'dart:convert';
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hamro_futsal/features/bookings/domain/model/booking_list_query.dart';
import 'package:hamro_futsal/core/helper/exception_helper.dart';
import 'package:hamro_futsal/features/bookings/data/model/booking_model.dart';
import 'package:hamro_futsal/features/bookings/data/model/booking_review_model.dart';
import 'package:hamro_futsal/features/bookings/domain/repository/booking_repository.dart';
import 'package:hamro_futsal/features/bookings/domain/model/paginated_bookings.dart';
import 'package:hamro_futsal/features/bookings/presentation/pages/booking_details_page.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/booking_list_card.dart';

void main() {
  testWidgets('renders booking and payment values from the API model', (
    WidgetTester tester,
  ) async {
    final BookingModel booking = BookingModel.fromJson(<String, dynamic>{
      'id': 7,
      'booking_code': 'BK-9BSUCLB3',
      'booking_type': 'online',
      'is_recurring': true,
      'recurrence_type': 'weekly',
      'recurrence_start_date': '2026-07-01',
      'recurrence_end_date': '2026-08-19',
      'booking_date': '2026-08-12',
      'start_time': '18:00:00',
      'end_time': '19:00:00',
      'subtotal': 1200,
      'discount_amount': 120,
      'payable_now': 600,
      'balance_due_later': 480,
      'total_amount': 1080,
      'payment_status': 'partial',
      'booking_status': 'pending',
      'venue': <String, dynamic>{'id': 1, 'name': 'Dhananjay sports'},
      'court': <String, dynamic>{'id': 6, 'name': 'Shidartha'},
      'coupon': <String, dynamic>{'id': 1, 'code': 'FIRSTBOOK'},
      'payment': <String, dynamic>{
        'id': 7,
        'payment_method': 'cash',
        'amount': 600,
        'verification_status': 'pending',
        'payment_proof_url': 'https://example.com/payment-proof.jpg',
        'has_payment_proof': true,
      },
    });

    final _FakeBookingRepository repository = _FakeBookingRepository(booking);
    bool cancelled = false;
    bool openedVenueChat = false;
    await tester.pumpWidget(
      MaterialApp(
        home: BookingDetailsPage(
          booking: booking,
          repository: repository,
          onCancelBooking: () => cancelled = true,
          onChatVenue: () => openedVenueChat = true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(repository.requestedBookingId, 7);
    expect(find.byKey(const Key('cancel-booking-button')), findsOneWidget);
    expect(find.text('Dhananjay sports'), findsWidgets);
    expect(find.text('Shidartha'), findsWidgets);
    // The page opens with the card of the bookings list.
    expect(find.byType(BookingListCard), findsOneWidget);
    expect(find.textContaining('Aug 12, 2026'), findsOneWidget);
    expect(find.text('6:00 – 7:00 PM'), findsOneWidget);
    expect(find.text('BK-9BSUCLB3'), findsOneWidget);
    expect(find.text('Type'), findsOneWidget);
    expect(find.text('Online'), findsOneWidget);
    expect(find.text('Weekly'), findsOneWidget);
    expect(find.text('Jul 01, 2026 – Aug 19, 2026'), findsOneWidget);
    expect(find.text('Online · Recurring'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Payment summary'),
      260,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Vendor'), findsOneWidget);
    expect(find.byKey(const Key('chat-venue-button')), findsOneWidget);
    expect(find.text('Discount (FIRSTBOOK)'), findsOneWidget);
    // The card at the top names the total too, and may still be on screen.
    final Finder onCard = find.descendant(
      of: find.byType(BookingListCard),
      matching: find.text('NPR 1,080'),
    );
    expect(
      find.text('NPR 1,080').evaluate().length - onCard.evaluate().length,
      1,
    );
    expect(find.text('Partial'), findsOneWidget);
    expect(find.text('Balance due later'), findsOneWidget);
    // How it was paid: the type, and the payment itself.
    expect(find.text('Payments'), findsOneWidget);
    expect(find.text('1 payment'), findsOneWidget);
    expect(find.text('Cash'), findsNWidgets(2)); // type tile + payment line
    expect(find.text('Pending'), findsWidgets);

    await tester.tap(find.byKey(const Key('cancel-booking-button')));
    await tester.tap(find.byKey(const Key('chat-venue-button')));
    expect(cancelled, isTrue);
    expect(openedVenueChat, isTrue);

    await tester.scrollUntilVisible(
      find.text('Submitted payment screenshot'),
      260,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Submitted payment screenshot'), findsOneWidget);
    expect(find.text('View full screen'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('payment-proof-preview')));
    await tester.tap(find.byKey(const Key('payment-proof-preview')));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Payment proof'), findsOneWidget);
  });

  testWidgets('payment summary lists each payment type and payment', (
    WidgetTester tester,
  ) async {
    // The live `GET /bookings/565`: 600 in cash and 200 online.
    final BookingModel booking = BookingModel.fromResponse(
      jsonDecode(
        File(
          'test/fixtures/booking_details_565_response.json',
        ).readAsStringSync(),
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: BookingDetailsPage(
          booking: booking,
          isFutsalView: true,
          repository: _FakeBookingRepository(booking),
        ),
      ),
    );
    await tester.pumpAndSettle();
    // A manual (walk-in) booking: the customer shows, with no chat button —
    // they have no app account to message.
    expect(booking.isManual, isTrue);
    await tester.scrollUntilVisible(
      find.text('9856325355'),
      260,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('9856325355'), findsOneWidget);
    expect(find.byKey(const Key('chat-customer-button')), findsNothing);
    await tester.scrollUntilVisible(
      find.text('Payments'),
      260,
      scrollable: find.byType(Scrollable).last,
    );

    expect(find.text('2 payments'), findsOneWidget);
    expect(find.text('Paid via Cash'), findsNothing);
    // Type tiles, then one line per payment: each type twice.
    expect(find.text('Cash'), findsNWidgets(2));
    expect(find.text('Online'), findsNWidgets(2));
    expect(find.text('NPR 600'), findsWidgets);
    expect(find.text('NPR 200'), findsNWidgets(2));
    expect(find.text('Verified'), findsWidgets);
    expect(find.text('Oct 01, 2026 · 10:10 PM'), findsNWidgets(2));
    expect(find.text('NPR 800'), findsOneWidget); // paid
    expect(find.text('NPR 400'), findsWidgets); // balance due
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows accept and reject actions for a pending futsal booking', (
    WidgetTester tester,
  ) async {
    final BookingModel booking = BookingModel.fromJson(<String, dynamic>{
      'id': 0,
      'booking_date': '2026-08-12',
      'start_time': '18:00:00',
      'end_time': '19:00:00',
      'booking_status': 'pending',
      'total_amount': 1080,
      'venue': <String, dynamic>{'id': 1, 'name': 'Dhananjay sports'},
      'court': <String, dynamic>{'id': 6, 'name': 'Shidartha'},
      // Payment already verified so the Accept action is enabled.
      'payment': <String, dynamic>{
        'id': 7,
        'payment_method': 'cash',
        'amount': 1080,
        'verification_status': 'verified',
        'has_payment_proof': true,
      },
    });
    bool accepted = false;
    bool rejected = false;
    bool openedChat = false;

    await tester.pumpWidget(
      MaterialApp(
        home: BookingDetailsPage(
          booking: booking,
          isFutsalView: true,
          repository: _FakeBookingRepository(booking),
          onAcceptBooking: () => accepted = true,
          onRejectBooking: () => rejected = true,
          onChatCustomer: () => openedChat = true,
        ),
      ),
    );

    expect(find.byKey(const Key('accept-booking-button')), findsOneWidget);
    expect(find.byKey(const Key('reject-booking-button')), findsOneWidget);
    expect(find.byKey(const Key('chat-customer-button')), findsOneWidget);

    await tester.tap(find.byKey(const Key('accept-booking-button')));
    await tester.tap(find.byKey(const Key('reject-booking-button')));
    await tester.tap(find.byKey(const Key('chat-customer-button')));

    expect(accepted, isTrue);
    expect(rejected, isTrue);
    expect(openedChat, isTrue);
  });

  testWidgets('verifying payment proof does not accept or refresh booking', (
    WidgetTester tester,
  ) async {
    final BookingModel booking = BookingModel.fromJson(<String, dynamic>{
      'id': 5,
      'booking_date': '2026-08-12',
      'start_time': '18:00:00',
      'end_time': '19:00:00',
      'booking_status': 'pending',
      'total_amount': 1080,
      'venue': <String, dynamic>{'id': 1, 'name': 'Dhananjay sports'},
      'court': <String, dynamic>{'id': 6, 'name': 'Shidartha'},
      'payment': <String, dynamic>{
        'id': 13,
        'payment_method': 'cash',
        'amount': 1080,
        'verification_status': 'pending',
        'has_payment_proof': true,
      },
    });
    final _FakeBookingRepository repository = _FakeBookingRepository(booking);

    await tester.pumpWidget(
      MaterialApp(
        home: BookingDetailsPage(
          booking: booking,
          isFutsalView: true,
          repository: repository,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(repository.getBookingDetailsCalls, 1);

    await tester.scrollUntilVisible(
      find.byKey(const Key('proof-accept-button')),
      500,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(find.byKey(const Key('proof-accept-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('proof-accept-button')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('payment-proof-actual-amount-field')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('payment-proof-remarks-field')),
      findsOneWidget,
    );

    await tester.enterText(
      find.byKey(const Key('payment-proof-actual-amount-field')),
      '1050',
    );
    await tester.enterText(
      find.byKey(const Key('payment-proof-remarks-field')),
      'Verified with bank statement',
    );
    await tester.tap(
      find.byKey(const Key('confirm-payment-proof-accept-button')),
    );
    await tester.pumpAndSettle();

    expect(repository.verifyPaymentCalls, 1);
    expect(repository.verifiedActualAmount, 1050);
    expect(repository.verifiedNote, 'Verified with bank statement');
    expect(repository.acceptBookingCalls, 0);
    expect(repository.getBookingDetailsCalls, 1);
  });

  testWidgets('rejecting payment proof asks for a reason', (
    WidgetTester tester,
  ) async {
    final BookingModel booking = BookingModel.fromJson(<String, dynamic>{
      'id': 5,
      'booking_date': '2026-08-12',
      'start_time': '18:00:00',
      'end_time': '19:00:00',
      'booking_status': 'pending',
      'total_amount': 1080,
      'venue': <String, dynamic>{'id': 1, 'name': 'Dhananjay sports'},
      'court': <String, dynamic>{'id': 6, 'name': 'Shidartha'},
      'payment': <String, dynamic>{
        'id': 13,
        'payment_method': 'cash',
        'amount': 1080,
        'verification_status': 'pending',
        'has_payment_proof': true,
      },
    });
    final _FakeBookingRepository repository = _FakeBookingRepository(booking);

    await tester.pumpWidget(
      MaterialApp(
        home: BookingDetailsPage(
          booking: booking,
          isFutsalView: true,
          repository: repository,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.byKey(const Key('proof-reject-button')),
      500,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(find.byKey(const Key('proof-reject-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('proof-reject-button')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('payment-proof-reject-reason-field')),
      findsOneWidget,
    );

    await tester.enterText(
      find.byKey(const Key('payment-proof-reject-reason-field')),
      'Wrong amount',
    );
    await tester.tap(
      find.byKey(const Key('confirm-payment-proof-reject-button')),
    );
    await tester.pumpAndSettle();

    expect(repository.rejectPaymentCalls, 1);
    expect(repository.rejectedNote, 'Wrong amount');
    expect(repository.acceptBookingCalls, 0);
  });
}

final class _FakeBookingRepository implements BookingRepository {
  @override
  Future<Either<AppException, BookingReviewModel?>> getBookingReview(
    int bookingId,
  ) async => right(null);

  @override
  Future<Either<AppException, BookingReviewModel>> submitBookingReview({
    required int bookingId,
    required double rating,
    required String review,
  }) async => right(BookingReviewModel(rating: rating, review: review));

  _FakeBookingRepository(this.booking);

  final BookingModel booking;
  int? requestedBookingId;
  int getBookingDetailsCalls = 0;
  int verifyPaymentCalls = 0;
  int rejectPaymentCalls = 0;
  int acceptBookingCalls = 0;
  double? verifiedActualAmount;
  String? verifiedNote;
  String? rejectedNote;

  @override
  Future<Either<AppException, BookingModel>> getBookingDetails(
    int bookingId,
  ) async {
    getBookingDetailsCalls++;
    requestedBookingId = bookingId;
    return right(booking);
  }

  @override
  Future<Either<AppException, PaginatedBookings>> getMyBookings(
    BookingListQuery query,
  ) async => right(
    PaginatedBookings(
      items: <BookingModel>[booking],
      currentPage: query.page,
      lastPage: query.page,
      perPage: query.perPage,
      total: 1,
      hasMorePages: false,
    ),
  );

  @override
  Future<Either<AppException, PaginatedBookings>> getFutsalBookings(
    BookingListQuery query,
  ) async => right(
    PaginatedBookings(
      items: <BookingModel>[booking],
      currentPage: query.page,
      lastPage: query.page,
      perPage: query.perPage,
      total: 1,
      hasMorePages: false,
    ),
  );

  @override
  Future<Either<AppException, BookingModel?>> cancelBooking(
    int bookingId,
  ) async => right(booking);

  @override
  Future<Either<AppException, bool>> getCancelBoundary(int bookingId) async =>
      right(true);

  @override
  Future<Either<AppException, BookingModel?>> verifyBookingPayment({
    required int bookingId,
    required int paymentId,
    required double actualAmount,
    String? note,
  }) async {
    verifyPaymentCalls++;
    verifiedActualAmount = actualAmount;
    verifiedNote = note;
    return right(booking);
  }

  @override
  Future<Either<AppException, BookingModel?>> rejectBookingPayment({
    required int bookingId,
    required int paymentId,
    String? note,
  }) async {
    rejectPaymentCalls++;
    rejectedNote = note;
    return right(booking);
  }

  @override
  Future<Either<AppException, BookingModel?>> acceptBooking({
    required int bookingId,
  }) async {
    acceptBookingCalls++;
    return right(booking);
  }

  @override
  Future<Either<AppException, BookingModel?>> rejectBooking({
    required int bookingId,
    String? note,
  }) async => right(booking);
}
