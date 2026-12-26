import 'dart:convert';
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hamro_futsal/core/api/api_client/result.dart';
import 'package:hamro_futsal/core/helper/exception_helper.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';
import 'package:hamro_futsal/features/bookings/data/model/booking_model.dart';
import 'package:hamro_futsal/features/bookings/data/model/booking_review_model.dart';
import 'package:hamro_futsal/features/bookings/domain/model/booking_list_query.dart';
import 'package:hamro_futsal/features/bookings/domain/model/paginated_bookings.dart';
import 'package:hamro_futsal/features/bookings/domain/repository/booking_repository.dart';
import 'package:hamro_futsal/features/bookings/domain/usecase/get_bookings_use_case.dart';
import 'package:hamro_futsal/features/bookings/presentation/bloc/booking_bloc/booking_bloc.dart';
import 'package:hamro_futsal/features/bookings/presentation/pages/booking_details_page.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/booking_list_card.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/booking_products_sheet.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/booking_status_page.dart';

/// Confirm → Complete, driven through the real buttons and sheet, with the
/// live `POST /bookings/561/complete` answer standing in for the server.
void main() {
  late BookingModel confirmed;
  late BookingModel completed;
  late int sent;

  setUp(() {
    confirmed = BookingModel.fromResponse(
      jsonDecode(
        File(
          'test/fixtures/futsal_bookings_confirmed_response.json',
        ).readAsStringSync(),
      ),
    );
    completed = BookingModel.fromResponse(
      jsonDecode(
        File('test/fixtures/booking_complete_response.json').readAsStringSync(),
      ),
    );
    sent = 0;
    debugSendCompleteBooking =
        (
          int bookingId, {
          BookingCompleteResult? result,
          List<Map<String, dynamic>>? extraItems,
        }) async {
          sent++;
          return BookingCompletionResponse(success: true, booking: completed);
        };
  });
  tearDown(() => debugSendCompleteBooking = null);

  /// The status on the card the details page opens with.
  BookingStatus shownStatus(WidgetTester tester) => tester
      .widget<BookingListCard>(find.byType(BookingListCard))
      .booking
      .status;

  Future<void> completeThroughSheet(WidgetTester tester) async {
    await tester.pumpAndSettle();
    // The sheet's own Complete button — the last one on screen.
    await tester.tap(find.text('Complete').last);
    await tester.pumpAndSettle();
  }

  testWidgets('details page: completes, says so, and settles the page', (
    WidgetTester tester,
  ) async {
    // The details endpoint answers with the server's current booking.
    final _FakeRepository repository = _FakeRepository(confirmed);
    BookingModel? reported;
    await tester.pumpWidget(
      MaterialApp(
        home: BookingDetailsPage(
          booking: confirmed,
          isFutsalView: true,
          repository: repository,
          onBookingUpdated: (BookingModel b) => reported = b,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(shownStatus(tester), BookingStatus.confirmed);

    await tester.tap(find.byKey(const Key('complete-booking-button')));
    repository.booking = completed;
    await completeThroughSheet(tester);

    expect(sent, 1);
    expect(shownStatus(tester), BookingStatus.completed);
    expect(find.byKey(const Key('complete-booking-button')), findsNothing);
    expect(find.text(StringConstants.bookingConfirmedToCompleted), findsOne);
    expect(reported?.id, 561);
    expect(reported?.status, BookingStatus.completed);
    expect(reported?.paidAmount, 2500);
    // Let the top snackbar run out.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  Future<void> pumpConfirmed(
    WidgetTester tester,
    _FakeRepository repository, {
    ValueChanged<BookingModel>? onUpdated,
  }) async {
    await tester.binding.setSurfaceSize(const Size(390, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        home: BookingDetailsPage(
          booking: confirmed,
          isFutsalView: true,
          repository: repository,
          onBookingUpdated: onUpdated,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> rejectThroughSheet(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('reject-booking-button')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('reject-note-field')),
      'Court flooded',
    );
    await tester.tap(find.byKey(const Key('confirm-reject-booking-button')));
    await tester.pumpAndSettle();
  }

  testWidgets('futsal side: a confirmed booking is rejected with a reason', (
    WidgetTester tester,
  ) async {
    final _FakeRepository repository = _FakeRepository(confirmed);
    BookingModel? reported;
    await pumpConfirmed(
      tester,
      repository,
      onUpdated: (BookingModel b) => reported = b,
    );
    await rejectThroughSheet(tester);

    expect(repository.rejectNotes, <String?>['Court flooded']);
    expect(shownStatus(tester), BookingStatus.rejected);
    expect(find.byKey(const Key('reject-booking-button')), findsNothing);
    expect(find.byKey(const Key('complete-booking-button')), findsNothing);
    expect(reported?.id, confirmed.id);
    expect(reported?.status, BookingStatus.rejected);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('futsal side: a refused reject keeps the booking confirmed', (
    WidgetTester tester,
  ) async {
    final _FakeRepository repository = _FakeRepository(confirmed)
      ..refuseReject = true;
    BookingModel? reported;
    await pumpConfirmed(
      tester,
      repository,
      onUpdated: (BookingModel b) => reported = b,
    );
    await rejectThroughSheet(tester);

    expect(find.text('Booking is already confirmed'), findsOneWidget);
    expect(shownStatus(tester), BookingStatus.confirmed);
    expect(reported, isNull);
    expect(find.byKey(const Key('reject-booking-button')), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('a second complete is possible after the first returns', (
    WidgetTester tester,
  ) async {
    // The request used to wait on itself: the first never returned, and
    // every later tap for that booking was swallowed as "already running".
    final Future<BookingCompletionResponse> first = completeBooking(561);
    await tester.pump();
    expect((await first).success, isTrue);
    final Future<BookingCompletionResponse> second = completeBooking(561);
    await tester.pump();
    expect((await second).success, isTrue);
    expect(sent, 2);
  });

  for (final Size size in const <Size>[Size(590, 1000), Size(820, 1180)]) {
    testWidgets('list card at ${size.width.toInt()} px: completes and leaves', (
      WidgetTester tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.reset);
      final _FakeRepository repository = _FakeRepository(confirmed);
      final BookingBloc bloc = BookingBloc(GetBookingsUseCase(repository));
      addTearDown(bloc.close);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BlocProvider<BookingBloc>.value(
              value: bloc,
              child: const BookingStatusPage(
                kind: BookingListKind.futsal,
                filter: BookingStatusFilter.confirmed,
              ),
            ),
          ),
        ),
      );
      bloc.add(
        const FetchFutsalBookingsEvent(
          filter: BookingStatusFilter.confirmed,
          force: true,
        ),
      );
      await tester.pumpAndSettle();
      expect(
        bloc.state.futsalSlice(BookingStatusFilter.confirmed).bookings,
        hasLength(1),
      );

      await tester.tap(find.text('Complete'));
      // The server has it completed now, so the list's refetch drops it too.
      repository.listItems = const <BookingModel>[];
      await completeThroughSheet(tester);

      expect(sent, 1);
      expect(find.text(StringConstants.bookingConfirmedToCompleted), findsOne);
      expect(
        bloc.state.futsalSlice(BookingStatusFilter.confirmed).bookings,
        isEmpty,
      );
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });
  }

  testWidgets('phone card: adds products, and only on a confirmed booking', (
    WidgetTester tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(590, 1000);
    addTearDown(tester.view.reset);
    int? askedVenue;
    debugFetchVenueProducts = (int venue, _) async {
      askedVenue = venue;
      return Result.success(<String, dynamic>{
        'data': <String, dynamic>{
          'items': <Map<String, dynamic>>[
            <String, dynamic>{
              'id': 9,
              'name': 'Cold water',
              'price': 50,
              'is_active': true,
            },
          ],
        },
      });
    };
    addTearDown(() => debugFetchVenueProducts = null);

    Future<void> show(BookingListKind kind, BookingModel booking) async {
      final BookingBloc bloc = BookingBloc(
        GetBookingsUseCase(_FakeRepository(booking)),
      );
      addTearDown(bloc.close);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BlocProvider<BookingBloc>.value(
              value: bloc,
              child: BookingStatusPage(
                kind: kind,
                filter: BookingStatusFilter.all,
              ),
            ),
          ),
        ),
      );
      bloc.add(
        kind == BookingListKind.futsal
            ? const FetchFutsalBookingsEvent(
                filter: BookingStatusFilter.all,
                force: true,
              )
            : const FetchMyBookingsEvent(
                filter: BookingStatusFilter.all,
                force: true,
              ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(BookingListCard), findsOneWidget);
    }

    final Finder products = find.byKey(Key('products-booking-${confirmed.id}'));
    final Finder complete = find.byKey(Key('complete-booking-${confirmed.id}'));

    await show(BookingListKind.futsal, completed);
    expect(products, findsNothing);
    expect(complete, findsNothing);

    // A player cannot do either on their own booking.
    await show(BookingListKind.mine, confirmed);
    expect(products, findsNothing);
    expect(complete, findsNothing);

    await show(BookingListKind.futsal, confirmed);
    expect(complete, findsOneWidget);
    await tester.tap(products);
    await tester.pumpAndSettle();
    expect(askedVenue, confirmed.venueId);
    expect(find.text('Cold water'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

final class _FakeRepository implements BookingRepository {
  _FakeRepository(this.booking) : listItems = <BookingModel>[booking];

  BookingModel booking;
  List<BookingModel> listItems;
  final List<String?> rejectNotes = <String?>[];
  bool refuseReject = false;

  @override
  Future<Either<AppException, PaginatedBookings>> getMyBookings(
    BookingListQuery query,
  ) => getFutsalBookings(query);

  @override
  Future<Either<AppException, BookingModel?>> rejectBooking({
    required int bookingId,
    String? note,
  }) async {
    rejectNotes.add(note);
    if (refuseReject) {
      return left(
        DefaultException(
          errorMessage: 'Booking is already confirmed',
          statusCode: 422,
        ),
      );
    }
    booking = booking.copyWith(status: BookingStatus.rejected);
    return right(null);
  }

  @override
  Future<Either<AppException, BookingModel>> getBookingDetails(
    int bookingId,
  ) async => right(booking);

  @override
  Future<Either<AppException, BookingReviewModel?>> getBookingReview(
    int bookingId,
  ) async => right(null);

  @override
  Future<Either<AppException, PaginatedBookings>> getFutsalBookings(
    BookingListQuery query,
  ) async => right(
    PaginatedBookings(
      items: listItems,
      currentPage: 1,
      lastPage: 1,
      perPage: query.perPage,
      total: listItems.length,
      hasMorePages: false,
    ),
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
