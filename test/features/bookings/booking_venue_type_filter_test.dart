import 'dart:async';

import 'package:dartz/dartz.dart' hide State;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hamro_futsal/core/helper/exception_helper.dart';
import 'package:hamro_futsal/features/bookings/data/model/booking_model.dart';
import 'package:hamro_futsal/features/bookings/domain/model/booking_date_filter.dart';
import 'package:hamro_futsal/features/bookings/domain/model/booking_list_query.dart';
import 'package:hamro_futsal/features/bookings/domain/model/paginated_bookings.dart';
import 'package:hamro_futsal/features/bookings/domain/repository/booking_repository.dart';
import 'package:hamro_futsal/features/bookings/domain/usecase/get_bookings_use_case.dart';
import 'package:hamro_futsal/features/bookings/presentation/bloc/booking_bloc/booking_bloc.dart';
import 'package:hamro_futsal/features/bookings/presentation/pages/bookings_page.dart';
import 'package:hamro_futsal/features/bookings/presentation/utils/booking_search.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/booking_status_page.dart';
import 'package:hamro_futsal/features/dashboard/presentation/page/dashboard_screen.dart';
import 'package:hamro_futsal/features/profile/data/model/profile_model.dart';
import 'package:hamro_futsal/features/profile/domain/repository/profile_repository.dart';
import 'package:hamro_futsal/features/profile/domain/usecase/profile_usecase.dart';
import 'package:hamro_futsal/features/profile/presentation/profile_bloc/profile_bloc.dart';
import 'package:hamro_futsal/features/public/data/model/public_option_model.dart';
import 'package:hamro_futsal/features/public/domain/repository/public_repository.dart';

const PublicOptionModel futsal = PublicOptionModel(
  id: '1',
  name: 'Futsal',
  slug: 'futsal',
  raw: <String, dynamic>{},
);
const PublicOptionModel cricksal = PublicOptionModel(
  id: '2',
  name: 'Cricksal',
  slug: 'cricksal',
  raw: <String, dynamic>{},
);

const Size phone = Size(384, 832);
const Key row = Key('booking-sports-menu');
const Key cricksalChoice = ValueKey<String>('booking-venue-type-2');

void main() {
  Future<(Bookings, Options)> pump(
    WidgetTester tester, {
    Size size = phone,
    String role = 'vendor',
    List<PublicOptionModel> types = const <PublicOptionModel>[futsal, cricksal],
    BookingModel? row,
    String? refusal,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    final Bookings bookings = Bookings()
      ..row = row
      ..refusal = refusal;
    final Options options = Options(types);
    final ProfileBloc profile = ProfileBloc(ProfileUseCase(Profile(role)))
      ..add(const FetchProfileEvent());
    addTearDown(profile.close);
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, _) => MaterialApp(
          home: Scaffold(
            body: BlocProvider<ProfileBloc>.value(
              value: profile,
              child: BookingsPage(
                repository: bookings,
                optionsRepository: options,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return (bookings, options);
  }

  /// The menu on phones, the side panel on wide screens.
  Future<void> choose(WidgetTester tester, Key choice) async {
    final Finder menu = find.byKey(const Key('booking-sports-menu'));
    if (menu.evaluate().isNotEmpty) {
      await tester.tap(menu.first);
      await tester.pumpAndSettle();
    }
    await tester.tap(find.byKey(choice));
    await tester.pumpAndSettle();
  }

  for (final Size size in const <Size>[phone, Size(820, 1180)]) {
    testWidgets(
      '${size.width.toInt()} px: a type filters, all of them clears',
      (WidgetTester tester) async {
        final (Bookings bookings, _) = await pump(tester, size: size);
        expect(bookings.futsal.last.containsKey('venue_type_id'), isFalse);

        await choose(tester, cricksalChoice);
        expect(bookings.futsal.last['venue_type_id'], 2);
        expect(bookings.futsal.last['page'], 1);

        // Another status keeps the chosen type.
        await tester.tap(
          size == phone
              ? find.textContaining('Pending', findRichText: true).first
              : find.byKey(const Key('bookings-panel-status-pending')),
        );
        await tester.pumpAndSettle();
        expect(bookings.futsal.last['status'], 'pending');
        expect(bookings.futsal.last['venue_type_id'], 2);

        if (size == phone) {
          await choose(tester, const ValueKey<String>('booking-venue-type-0'));
        } else {
          await tester.tap(find.text('All types'));
          await tester.pumpAndSettle();
        }
        expect(bookings.futsal.last.containsKey('venue_type_id'), isFalse);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('My Bookings has no venue types and sends none', (
    WidgetTester tester,
  ) async {
    final (Bookings bookings, _) = await pump(tester);
    await choose(tester, cricksalChoice);
    await tester.tap(find.text('My bookings'));
    await tester.pumpAndSettle();
    expect(find.byKey(row), findsNothing);
    expect(bookings.mine.last.containsKey('venue_type_id'), isFalse);
  });

  testWidgets('one type leaves nothing to choose', (WidgetTester tester) async {
    await pump(tester, types: const <PublicOptionModel>[futsal]);
    expect(find.byKey(row), findsNothing);
  });

  testWidgets('a player never asks for venue types', (
    WidgetTester tester,
  ) async {
    final (_, Options options) = await pump(tester, role: 'candidate');
    expect(options.calls, 0);
    expect(find.byKey(row), findsNothing);
  });

  testWidgets('a type the vendor no longer has stops filtering', (
    WidgetTester tester,
  ) async {
    addTearDown(() => DashboardScreen.selectedNavIndex.value = 0);
    final (Bookings bookings, Options options) = await pump(tester);
    await choose(tester, cricksalChoice);
    expect(bookings.futsal.last['venue_type_id'], 2);

    options.types = const <PublicOptionModel>[futsal];
    DashboardScreen.selectedNavIndex.value = 1;
    // In the app the dashboard's own rebuild brings the next frame.
    tester.binding.scheduleFrame();
    await tester.pumpAndSettle();
    expect(find.byKey(row), findsNothing);
    expect(bookings.futsal.last.containsKey('venue_type_id'), isFalse);
  });

  testWidgets('the search narrows as you type and clears', (
    WidgetTester tester,
  ) async {
    await pump(tester);
    expect(find.textContaining('Goal Arena'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('booking-search-field')),
      'nothing like it',
    );
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pumpAndSettle();
    expect(find.textContaining('Goal Arena'), findsNothing);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Goal Arena'), findsOneWidget);
    expect(find.byTooltip('Clear search'), findsNothing);
  });

  testWidgets('the filter button in the search opens the date filter', (
    WidgetTester tester,
  ) async {
    // Tall enough a phone for the sheet's wide test font.
    await pump(tester, size: const Size(590, 1000));
    await tester.tap(find.byIcon(Icons.tune_rounded));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
  });

  testWidgets('an empty type says so', (WidgetTester tester) async {
    final (Bookings bookings, _) = await pump(tester);
    bookings.empty = true;
    await choose(tester, cricksalChoice);
    expect(find.byType(BookingStatusPage), findsWidgets);
    expect(find.text('No bookings for this venue type.'), findsOneWidget);
  });

  group('phone list', () {
    BookingModel pending({String? verification, int id = 5}) => BookingModel(
      id: id,
      bookingRef: 'BK-$id',
      courtName: 'Court A',
      futsalName: 'Goal Arena',
      playerName: 'Sunita',
      date: DateTime.now(),
      startTime: '06:00',
      endTime: '07:00',
      status: BookingStatus.pending,
      amount: 1300,
      balanceDue: 1300,
      payments: <BookingPaymentModel>[
        BookingPaymentModel.fromJson(<String, dynamic>{
          'id': 1,
          'amount': 500,
          'verification_status': verification ?? 'pending',
        }),
      ],
    );
    const Key confirm = Key('confirm-booking-5');
    const Key decline = Key('decline-booking-5');

    testWidgets('Pending and Confirmed carry a number once it is known', (
      WidgetTester tester,
    ) async {
      final (Bookings bookings, _) = await pump(tester);
      // Not all here, so not known, and not worth a request of its own.
      expect(bookings.counts, isEmpty);
      for (final String label in <String>[
        'All',
        'Pending',
        'Confirmed',
        'Completed',
        'Cancelled',
      ]) {
        expect(
          find.descendant(
            of: find.byKey(const Key('booking-status-tabs')),
            matching: find.text(label, findRichText: true),
          ),
          findsOneWidget,
        );
      }
      bookings.row = pending();
      await choose(tester, cricksalChoice);
      expect(
        find.textContaining('Pending 1', findRichText: true),
        findsOneWidget,
      );
      expect(bookings.counts, isEmpty);
    });

    testWidgets('a card shows the payment from what the list sends', (
      WidgetTester tester,
    ) async {
      // The live list names no paid amount or balance, only these.
      final BookingModel booking = BookingModel.fromJson(<String, dynamic>{
        'id': 8,
        'booking_code': 'BK-VGPXGEP0',
        'booking_date': '2026-12-24',
        'start_time': '18:00',
        'end_time': '19:30',
        'booking_status': 'pending',
        'customer_name': 'Sunita',
        'customer_phone': '9800000000',
        'venue_type': <String, dynamic>{'id': 2, 'name': 'Cricksal'},
        'total_amount': 1200,
        'advance_amount': 600,
        'balance_due_later': 600,
        'payment_status': 'partial',
      });
      await pump(tester, row: booking);
      for (final String text in <String>[
        'Sunita',
        'NPR 1,200',
        'NPR 600 due',
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
      // The sport ends the line with the day.
      expect(find.textContaining(' · Cricksal'), findsOneWidget);
      expect(find.textContaining('1 h 30 m'), findsOneWidget);

      // A fresh page, or the first one would keep its list.
      await tester.pumpWidget(const SizedBox());
      await pump(
        tester,
        row: booking.copyWith(status: BookingStatus.cancelled),
      );
      expect(find.text('NPR 1,200'), findsOneWidget);
      expect(find.textContaining(' due'), findsNothing);
    });

    testWidgets('a verified booking is confirmed from its card', (
      WidgetTester tester,
    ) async {
      final (Bookings bookings, _) = await pump(
        tester,
        row: pending(verification: 'verified'),
      );
      expect(find.text('Needs your confirmation'), findsOneWidget);
      expect(find.text('6:00 – 7:00 AM'), findsOneWidget);
      await tester.tap(find.byKey(confirm));
      await tester.pumpAndSettle();
      expect(bookings.accepted, <int>[5]);
      expect(find.text('Booking accepted successfully.'), findsOneWidget);
      await tester.pump(const Duration(seconds: 6));
    });

    testWidgets('a refused confirm shows why and keeps the buttons', (
      WidgetTester tester,
    ) async {
      await pump(
        tester,
        row: pending(verification: 'verified'),
        refusal: 'Slot is gone',
      );
      await tester.tap(find.byKey(confirm));
      await tester.pumpAndSettle();
      expect(find.text('Slot is gone'), findsOneWidget);
      expect(find.byKey(confirm), findsOneWidget);
      await tester.pump(const Duration(seconds: 6));
    });

    testWidgets('decline asks first, and sends the reason', (
      WidgetTester tester,
    ) async {
      final (Bookings bookings, _) = await pump(tester, row: pending());
      await tester.tap(find.byKey(decline));
      await tester.pumpAndSettle();
      expect(bookings.rejected, isEmpty);
      await tester.enterText(
        find.byKey(const Key('reject-note-field')),
        'Court closed',
      );
      await tester.tap(find.byKey(const Key('confirm-reject-booking-button')));
      await tester.pumpAndSettle();
      expect(bookings.rejected, <(int, String?)>[(5, 'Court closed')]);
      await tester.pump(const Duration(seconds: 6));
    });

    testWidgets('the vendor adds from a floating button, clear of the list', (
      WidgetTester tester,
    ) async {
      await pump(tester, row: pending());
      final Rect button = tester.getRect(
        find.byKey(const Key('add-booking-button')),
      );
      expect(button.right, phone.width - 20);
      expect(button.bottom, lessThan(phone.height));
      expect(button.top, greaterThan(phone.height / 2));
      final ListView list = tester.widget<ListView>(
        find.byType(ListView).first,
      );
      expect(
        list.padding!.resolve(TextDirection.ltr).bottom,
        greaterThan(phone.height - button.top),
      );

      // Only the venue's list: gone on My bookings, back again after.
      await tester.tap(find.text('My bookings'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('add-booking-button')), findsNothing);
      await tester.tap(find.text('Venue bookings'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('add-booking-button')), findsOneWidget);
    });

    for (final String role in <String>['candidate', 'player', 'user']) {
      testWidgets('a $role has no switch, add button or decisions', (
        WidgetTester tester,
      ) async {
        final (Bookings bookings, _) = await pump(
          tester,
          role: role,
          row: pending(),
        );
        expect(find.byKey(const Key('add-booking-button')), findsNothing);
        expect(find.text('Venue bookings'), findsNothing);
        expect(find.text('My bookings'), findsNothing);
        expect(bookings.futsal, isEmpty);
        expect(bookings.mine, isNotEmpty);
        expect(find.byKey(confirm), findsNothing);
        expect(find.text('Today'), findsOneWidget);
      });
    }

    test('headings: today leads newest first, time runs on oldest first', () {
      final DateTime now = DateTime(2026, 12, 24, 23, 30);
      BookingModel on(int id, int day, [BookingStatus? status]) =>
          pending(id: id).copyWith(
            date: DateTime(2026, 12, 24 + day),
            status: status ?? BookingStatus.confirmed,
          );
      final List<BookingModel> rows = <BookingModel>[
        on(1, 5),
        on(2, 1),
        on(3, 0),
        on(4, -2),
        on(5, 9, BookingStatus.pending),
      ];
      List<BookingGroup> groups(BookingDateOrder order, bool pendingFirst) =>
          <BookingGroup>[
            for (final (BookingGroup group, _) in groupBookings(
              rows,
              pendingFirst: pendingFirst,
              order: order,
              now: now,
            ))
              group,
          ];
      expect(groups(BookingDateOrder.descending, true), BookingGroup.values);
      expect(groups(BookingDateOrder.ascending, false), <BookingGroup>[
        BookingGroup.earlier,
        BookingGroup.today,
        BookingGroup.tomorrow,
        BookingGroup.upcoming,
      ]);
    });
  });

  test('a slow reply for the previous type is ignored', () async {
    final Bookings bookings = Bookings()..hold = true;
    final BookingBloc bloc = BookingBloc(
      GetBookingsUseCase(bookings),
      settleFor: Duration.zero,
    );
    addTearDown(bloc.close);
    Future<void> settle() =>
        Future<void>.delayed(const Duration(milliseconds: 10));
    ApplyFutsalBookingsFiltersEvent only(int id) =>
        ApplyFutsalBookingsFiltersEvent(
          dateFilter: const BookingDateFilter.all(),
          order: BookingDateOrder.descending,
          venueTypeId: id,
        );

    bloc.add(only(1));
    await settle();
    bloc.add(only(2));
    await settle();
    expect(bookings.held, hasLength(2));

    bookings.held[1].complete(right(page(22)));
    await settle();
    bookings.held[0].complete(right(page(11)));
    await settle();
    expect(bloc.state.futsalBookings.map((BookingModel b) => b.id), <int>[22]);

    // The old reply first, too: the list keeps loading rather than show it.
    bloc.add(only(1));
    await settle();
    bloc.add(only(2));
    await settle();
    bookings.held[2].complete(
      left(DefaultException(errorMessage: 'offline', statusCode: 0)),
    );
    await settle();
    expect(bloc.state.futsalBookingsStatus, BookingLoadStatus.loading);
    bookings.held[3].complete(right(page(22)));
    await settle();
    expect(bloc.state.futsalBookingsStatus, BookingLoadStatus.success);
  });
}

PaginatedBookings page(int id, {int total = 1}) => PaginatedBookings(
  items: <BookingModel>[
    BookingModel(
      id: id,
      bookingRef: 'BK-$id',
      courtName: 'Court A',
      futsalName: 'Goal Arena',
      date: DateTime(2026, 9, 10),
      startTime: '18:00',
      endTime: '19:00',
      status: BookingStatus.pending,
      amount: 1800,
    ),
  ],
  currentPage: 1,
  lastPage: 1,
  perPage: 10,
  total: total,
  hasMorePages: false,
);

class Bookings implements BookingRepository {
  final List<Map<String, dynamic>> futsal = <Map<String, dynamic>>[];
  final List<Map<String, dynamic>> mine = <Map<String, dynamic>>[];
  final List<Completer<Either<AppException, PaginatedBookings>>> held =
      <Completer<Either<AppException, PaginatedBookings>>>[];
  bool hold = false;
  bool empty = false;

  Either<AppException, PaginatedBookings> get _reply => right(
    empty
        ? const PaginatedBookings(
            items: <BookingModel>[],
            currentPage: 1,
            lastPage: 1,
            perPage: 10,
            total: 0,
            hasMorePages: false,
          )
        : row == null
        // One row of many, so the tab numbers have to be asked for.
        ? page(1, total: 40)
        : PaginatedBookings(
            items: <BookingModel>[row!],
            currentPage: 1,
            lastPage: 1,
            perPage: 10,
            total: 1,
            hasMorePages: false,
          ),
  );

  /// What the light one-row requests behind the tab numbers asked for.
  final List<Map<String, dynamic>> counts = <Map<String, dynamic>>[];
  final List<int> accepted = <int>[];
  final List<(int, String?)> rejected = <(int, String?)>[];
  String? refusal;
  BookingModel? row;

  Either<AppException, BookingModel?> get _answer => refusal == null
      ? right(null)
      : left(ServerException(errorMessage: refusal!, statusCode: 422));

  @override
  Future<Either<AppException, BookingModel?>> acceptBooking({
    required int bookingId,
  }) async {
    accepted.add(bookingId);
    return _answer;
  }

  @override
  Future<Either<AppException, BookingModel?>> rejectBooking({
    required int bookingId,
    String? note,
  }) async {
    rejected.add((bookingId, note));
    return _answer;
  }

  Either<AppException, PaginatedBookings> _count(BookingListQuery query) {
    counts.add(query.toQueryParameters());
    return right(
      PaginatedBookings(
        items: const <BookingModel>[],
        currentPage: 1,
        lastPage: 1,
        perPage: 1,
        total: query.status == 'pending' ? 7 : 0,
        hasMorePages: false,
      ),
    );
  }

  @override
  Future<Either<AppException, PaginatedBookings>> getFutsalBookings(
    BookingListQuery query,
  ) async {
    if (query.perPage == 1) return _count(query);
    futsal.add(query.toQueryParameters());
    if (!hold) return _reply;
    held.add(Completer<Either<AppException, PaginatedBookings>>());
    return held.last.future;
  }

  @override
  Future<Either<AppException, PaginatedBookings>> getMyBookings(
    BookingListQuery query,
  ) async {
    if (query.perPage == 1) return _count(query);
    mine.add(query.toQueryParameters());
    return _reply;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class Options implements PublicRepository {
  Options(this.types);

  List<PublicOptionModel> types;
  int calls = 0;

  @override
  Future<Either<AppException, List<PublicOptionModel>>>
  getMyVenueTypes() async {
    calls++;
    return right(types);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class Profile implements ProfileRepository {
  Profile(this.role);

  final String role;

  @override
  Future<Either<AppException, ProfileModel>> getProfile() async => right(
    ProfileModel(
      status: 'success',
      message: 'OK',
      data: UserData(
        id: 1,
        fullName: 'Test User',
        email: 'user@example.com',
        role: role,
        requiresVendorOnboarding: false,
      ),
    ),
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
