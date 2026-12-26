import 'package:dartz/dartz.dart' hide State;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hamro_futsal/core/helper/bookings_changed_signal.dart';
import 'package:hamro_futsal/core/helper/exception_helper.dart';
import 'package:hamro_futsal/features/bookings/data/model/booking_model.dart';
import 'package:hamro_futsal/features/bookings/domain/model/booking_date_filter.dart';
import 'package:hamro_futsal/features/bookings/domain/model/booking_list_query.dart';
import 'package:hamro_futsal/features/bookings/domain/model/paginated_bookings.dart';
import 'package:hamro_futsal/features/bookings/domain/repository/booking_repository.dart';
import 'package:hamro_futsal/features/bookings/presentation/pages/bookings_page.dart';
import 'package:hamro_futsal/features/profile/presentation/profile_bloc/profile_bloc.dart';
import 'package:hamro_futsal/features/profile/domain/usecase/profile_usecase.dart';
import 'package:hamro_futsal/features/public/data/model/public_option_model.dart';

import 'package:hamro_futsal/features/dashboard/presentation/page/dashboard_screen.dart';
import 'package:hamro_futsal/features/bookings/domain/usecase/get_bookings_use_case.dart';
import 'package:hamro_futsal/features/bookings/presentation/bloc/booking_bloc/booking_bloc.dart';
import 'package:hamro_futsal/features/bookings/presentation/utils/booking_search.dart'
    show bookingFallsWithinDateRange;
import 'package:hamro_futsal/features/bookings/presentation/widgets/booking_status_page.dart';

import 'booking_venue_type_filter_test.dart' show Options, Profile;

/// 130 bookings in the past, so the list does not read on by itself.
class Paged implements BookingRepository {
  final List<BookingListQuery> asked = <BookingListQuery>[];
  int failFromPage = 1000;

  /// Answers 429 while set.
  Duration? refuseFor;

  /// Bookings whose status changed on the server.
  final Map<int, BookingStatus> moved = <int, BookingStatus>{};

  /// The server's own limit on per_page.
  int cap = 100;

  List<BookingModel> rows = all;

  /// A server that does not know the dates asked for.
  bool ignoresDates = false;

  static final List<BookingModel> all = <BookingModel>[
    for (int i = 1; i <= 130; i++)
      BookingModel(
        id: i,
        bookingRef: 'BK-$i-X',
        courtName: 'Court ${i.isEven ? 'A' : 'B'}',
        futsalName: 'Goal Arena',
        playerName: i == 125 ? 'Sunita Rai' : 'Player $i',
        playerPhone: i == 125 ? '+977 980-1234567' : '9811111111',
        date: DateTime(2025, 6, 30).subtract(Duration(days: i)),
        startTime: '06:00',
        endTime: '07:00',
        status: i.isOdd ? BookingStatus.confirmed : BookingStatus.completed,
        amount: 1000,
      ),
  ];

  Future<Either<AppException, PaginatedBookings>> _page(
    BookingListQuery q,
  ) async {
    asked.add(q);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    if (refuseFor != null) {
      return left(
        TooManyRequestsException(
          errorMessage: 'Slow down',
          retryAfter: refuseFor,
        ),
      );
    }
    if (q.perPage > 1 && q.page >= failFromPage) {
      return left(DefaultException(errorMessage: 'No signal', statusCode: 0));
    }
    final int size = q.perPage > cap ? cap : q.perPage;
    final List<BookingModel> found =
        <BookingModel>[
          for (final BookingModel b in rows.map(
            (BookingModel b) => b.copyWith(status: moved[b.id]),
          ))
            if ((q.status == 'all' || b.status.value == q.status) &&
                (ignoresDates ||
                    bookingFallsWithinDateRange(
                      b,
                      fromDate: q.dateFilter.from,
                      toDate: q.dateFilter.to,
                    )) &&
                '${b.bookingRef} ${b.playerName}'.toLowerCase().contains(
                  q.search,
                ))
              b,
        ]..sort(
          (BookingModel a, BookingModel b) =>
              q.order == BookingDateOrder.ascending
              ? a.date.compareTo(b.date)
              : b.date.compareTo(a.date),
        );
    final int last = (found.length / size).ceil();
    return right(
      PaginatedBookings(
        items: found.skip((q.page - 1) * size).take(size).toList(),
        currentPage: q.page,
        lastPage: last,
        perPage: size,
        total: found.length,
        hasMorePages: q.page < last,
      ),
    );
  }

  @override
  Future<Either<AppException, PaginatedBookings>> getMyBookings(
    BookingListQuery query,
  ) => _page(query);

  @override
  Future<Either<AppException, PaginatedBookings>> getFutsalBookings(
    BookingListQuery query,
  ) => _page(query);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// What was sent since the last look: 'status/perPage'.
List<String> sent(Paged bookings) {
  final List<String> result = <String>[
    for (final BookingListQuery q in bookings.asked)
      '${q.status}/${q.perPage}${q.search.isEmpty ? '' : '?${q.search}'}',
  ];
  bookings.asked.clear();
  return result;
}

void main() {
  Future<Paged> pump(
    WidgetTester tester, {
    Size size = const Size(384, 832),
    String role = 'vendor',
    int cap = 100,
    List<BookingModel>? rows,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    final Paged bookings = Paged()
      ..cap = cap
      ..rows = rows ?? Paged.all;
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
                optionsRepository: Options(const <PublicOptionModel>[]),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    // Past the wait of whatever was selected on opening.
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    return bookings;
  }

  Future<void> openStatus(WidgetTester tester, String name) async {
    final Finder label = find
        .descendant(
          of: find.byKey(const Key('booking-status-tabs')),
          matching: find.textContaining(name, findRichText: true),
        )
        .first;
    await tester.ensureVisible(label);
    await tester.pumpAndSettle();
    await tester.tap(label);
    await tester.pumpAndSettle();
  }

  testWidgets('moving between tabs asks for each list once', (
    WidgetTester tester,
  ) async {
    addTearDown(() => DashboardScreen.selectedNavIndex.value = 0);
    final Paged bookings = await pump(tester);
    expect(sent(bookings), <String>['all/50']);
    await openStatus(tester, 'Pending');
    expect(sent(bookings), <String>['pending/50']);
    await openStatus(tester, 'Confirmed');
    expect(sent(bookings), <String>['confirmed/50']);
    for (final String name in <String>['Pending', 'All', 'Confirmed', 'All']) {
      await openStatus(tester, name);
      expect(sent(bookings), isEmpty, reason: name);
    }

    await tester.tap(find.text('My bookings'));
    await tester.pumpAndSettle();
    expect(sent(bookings), hasLength(1));
    await tester.tap(find.text('Venue bookings'));
    await tester.pumpAndSettle();
    expect(sent(bookings), isEmpty);

    for (int i = 0; i < 3; i++) {
      for (final int index in <int>[0, 1]) {
        DashboardScreen.selectedNavIndex.value = index;
        tester.binding.scheduleFrame();
        await tester.pumpAndSettle();
      }
    }
    expect(sent(bookings), isEmpty);
  });

  testWidgets('a booking just made is read at once', (
    WidgetTester tester,
  ) async {
    final Paged bookings = await pump(tester);
    sent(bookings);
    BookingsPage.requestedList.value = BookingListKind.mine;
    await tester.pumpAndSettle();
    expect(sent(bookings), <String>['all/50']);
    BookingsPage.requestedList.value = BookingListKind.mine;
    await tester.pumpAndSettle();
    expect(sent(bookings), hasLength(1));
  });

  List<BookingModel> ahead(int count) => <BookingModel>[
    for (int i = count; i > 0; i--)
      Paged.all[i].copyWith(date: DateTime.now().add(Duration(days: i))),
  ];

  testWidgets('more ahead than a page holds: read again from today on', (
    WidgetTester tester,
  ) async {
    final Paged bookings = await pump(tester, rows: ahead(120));
    expect(bookings.asked, hasLength(2));
    expect(bookings.asked.last.order, BookingDateOrder.ascending);
    expect(find.text('Tomorrow'), findsOneWidget);
  });

  testWidgets('a list that is all here counts its tabs', (
    WidgetTester tester,
  ) async {
    final Paged bookings = await pump(tester, rows: ahead(50));
    expect(sent(bookings), <String>['all/50']);
    expect(
      find.textContaining('Confirmed 25', findRichText: true),
      findsOneWidget,
    );
  });

  for (final String role in <String>['vendor', 'candidate']) {
    testWidgets('$role: asks once, 3 seconds after the last letter', (
      WidgetTester tester,
    ) async {
      final Paged bookings = await pump(tester, role: role);
      sent(bookings);
      final Finder field = find.byKey(const Key('booking-search-field'));
      Future<List<String>> type(String text) async {
        for (int i = 1; i <= text.length; i++) {
          await tester.enterText(field, text.substring(0, i));
          await tester.pump(const Duration(milliseconds: 900));
        }
        await tester.pump(const Duration(milliseconds: 1900));
        expect(bookings.asked, isEmpty);
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pumpAndSettle();
        return sent(bookings);
      }

      // Also with a match among the rows here.
      expect(await type('bk-12-x'), <String>['all/50?bk-12-x']);
      expect(find.text('1 booking'), findsOneWidget);
      expect(await type('sunita rai'), <String>['all/50?sunita rai']);
      expect(find.text('1 booking'), findsOneWidget);
      expect(await type('nobody'), <String>['all/50?nobody']);
      expect(find.textContaining('No matching'), findsOneWidget);
      expect(await type('~'), <String>['all/50?~']);

      // Search on the keyboard does not wait, and is not asked twice.
      await tester.enterText(field, 'sunita');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pump(const Duration(milliseconds: 50));
      expect(sent(bookings), <String>['all/50?sunita']);
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      expect(sent(bookings), isEmpty);

      // Cleared before the 3 seconds are over, nothing goes out.
      await tester.enterText(field, 'player');
      await tester.pump(const Duration(seconds: 1));
      await tester.enterText(field, '');
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      expect(sent(bookings), isEmpty);
      expect(find.text('130 bookings'), findsOneWidget);
    });
  }

  testWidgets('a short list is searched on the server too', (
    WidgetTester tester,
  ) async {
    final Paged bookings = await pump(tester, rows: ahead(5));
    sent(bookings);
    await tester.enterText(
      find.byKey(const Key('booking-search-field')),
      'nobody',
    );
    await tester.pump(const Duration(seconds: 1));
    // Not "no match" before the server was asked.
    expect(find.textContaining('No matching'), findsNothing);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(sent(bookings), <String>['all/50?nobody']);
    expect(find.textContaining('No matching'), findsOneWidget);
  });

  testWidgets('scrolling reads the next page of what was found', (
    WidgetTester tester,
  ) async {
    final Paged bookings = await pump(tester);
    sent(bookings);
    // All but Sunita's.
    await tester.enterText(
      find.byKey(const Key('booking-search-field')),
      'player',
    );
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.text('129 bookings'), findsOneWidget);
    for (int i = 0; i < 60; i++) {
      await tester.drag(find.byType(ListView).first, const Offset(0, -900));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pumpAndSettle();
    expect(
      bookings.asked.map((BookingListQuery q) => (q.search, q.page)),
      <(String, int)>[('player', 1), ('player', 2), ('player', 3)],
    );
  });

  group('the bloc', () {
    late Paged bookings;
    late BookingBloc bloc;
    late DateTime now;
    setUp(() {
      now = DateTime(2026);
      bookings = Paged();
      bloc = BookingBloc(
        GetBookingsUseCase(bookings),
        now: () => now,
        settleFor: const Duration(milliseconds: 10),
      );
    });
    tearDown(() => bloc.close());

    Future<List<String>> after(BookingEvent event) async {
      bloc.add(event);
      await Future<void>.delayed(const Duration(milliseconds: 90));
      return sent(bookings);
    }

    const FetchFutsalBookingsEvent all = FetchFutsalBookingsEvent.select(
      BookingStatusFilter.all,
    );
    const FetchFutsalBookingsEvent confirmed = FetchFutsalBookingsEvent.select(
      BookingStatusFilter.confirmed,
    );
    test('a list is read again once it is a minute old', () async {
      expect(await after(all), hasLength(1));
      now = now.add(const Duration(seconds: 59));
      expect(await after(all), isEmpty);
      now = now.add(const Duration(seconds: 2));
      expect(await after(all), hasLength(1));
      expect(bloc.state.futsalBookings, hasLength(50));
    });

    test('a reload reads now, and the other tabs when next opened', () async {
      await after(all);
      await after(confirmed);
      expect(await after(const ReloadBookingsEvent(mine: false)), <String>[
        'confirmed/50',
      ]);
      expect(await after(all), <String>['all/50']);
    });

    test('nothing moved: reading again leaves tabs and numbers', () async {
      await after(confirmed);
      await after(all);
      expect(await after(const FetchFutsalBookingsEvent(force: true)), <String>[
        'all/50',
      ]);
      expect(await after(confirmed), isEmpty);
    });

    test('a moved booking renews the numbers and the other tabs', () async {
      await after(confirmed);
      await after(all);
      bookings.moved[2] = BookingStatus.confirmed;
      expect(await after(const FetchFutsalBookingsEvent(force: true)), <String>[
        'all/50',
      ]);
      expect(await after(confirmed), <String>['confirmed/50']);

      final BookingModel row = bloc.state.futsalBookings.first;
      expect(await after(FutsalBookingUpdatedEvent(row)), isEmpty);
      expect(
        await after(
          FutsalBookingUpdatedEvent(
            row.copyWith(status: BookingStatus.completed),
          ),
        ),
        // Reckoned here: one fewer confirmed, or whatever it was.
        isEmpty,
      );
    });

    test(
      'a booking changed on another page is read on the next look',
      () async {
        await after(all);
        BookingsChangedSignal.instance.raise();
        await Future<void>.delayed(const Duration(milliseconds: 90));
        expect(sent(bookings), isEmpty);
        expect(await after(all), <String>['all/50']);
      },
    );

    test('running through tabs asks for the last one only', () async {
      await after(all);
      bloc
        ..add(
          const FetchFutsalBookingsEvent.select(BookingStatusFilter.pending),
        )
        ..add(confirmed)
        ..add(
          const FetchFutsalBookingsEvent.select(BookingStatusFilter.completed),
        );
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.futsalSelectedFilter, BookingStatusFilter.completed);
      expect(sent(bookings), isEmpty);
      await Future<void>.delayed(const Duration(milliseconds: 90));
      expect(sent(bookings), <String>['completed/50']);
    });

    test('running through dates asks for the last one only', () async {
      await after(all);
      for (int day = 1; day <= 5; day++) {
        bloc.add(
          ApplyFutsalBookingsFiltersEvent(
            dateFilter: BookingDateFilter.day(DateTime(2026, 1, day)),
            order: BookingDateOrder.descending,
          ),
        );
      }
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.futsalSelected.isIdle, isTrue);
      expect(sent(bookings), isEmpty);
      await Future<void>.delayed(const Duration(milliseconds: 90));
      expect(
        bookings.asked.map((BookingListQuery q) => q.dateFilter).toSet(),
        <BookingDateFilter>{BookingDateFilter.day(DateTime(2026, 1, 5))},
      );
      expect(sent(bookings), <String>['all/50']);
    });

    test('a decided booking moves the numbers without asking', () async {
      await after(confirmed);
      await after(all);
      final int before =
          bloc.state.futsalCounts[BookingStatusFilter.confirmed]!;
      final BookingModel row = bloc.state.futsalBookings.firstWhere(
        (BookingModel b) => b.status == BookingStatus.confirmed,
      );
      expect(
        await after(
          FutsalBookingUpdatedEvent(
            row.copyWith(status: BookingStatus.completed),
          ),
        ),
        isEmpty,
      );
      expect(
        bloc.state.futsalCounts[BookingStatusFilter.confirmed],
        before - 1,
      );
    });

    const SearchBookingsEvent sunita = SearchBookingsEvent(
      mine: false,
      query: 'sunita',
    );

    test('a search is asked once, and follows the tab', () async {
      bloc
        ..add(all)
        ..add(sunita);
      await Future<void>.delayed(const Duration(milliseconds: 90));
      expect(
        sent(bookings),
        unorderedEquals(<String>['all/50', 'all/50?sunita']),
      );
      expect(await after(confirmed), <String>[
        'confirmed/50',
        'confirmed/50?sunita',
      ]);
      // Looked for already.
      expect(await after(sunita), isEmpty);
      expect(
        await after(const SearchBookingsEvent(mine: false, query: '')),
        isEmpty,
      );
      expect(bloc.state.futsalBookings, hasLength(50));
    });

    test('an answer to what was typed before is dropped', () async {
      await after(all);
      bloc
        ..add(sunita)
        ..add(const SearchBookingsEvent(mine: false, query: 'nobody'));
      await Future<void>.delayed(const Duration(milliseconds: 90));
      expect(bloc.state.futsalSearch.query, 'nobody');
      expect(bloc.state.futsalSearch.found.bookings, isEmpty);
    });

    test(
      'a found booking changes in place, and is read after a change',
      () async {
        await after(all);
        await after(sunita);
        final BookingModel row = bloc.state.futsalSearch.found.bookings.single;
        await after(
          FutsalBookingUpdatedEvent(
            row.copyWith(status: BookingStatus.completed),
          ),
        );
        expect(
          bloc.state.futsalSearch.found.bookings.single.status,
          BookingStatus.completed,
        );
        expect(bloc.state.futsalBookings, hasLength(50));
        BookingsChangedSignal.instance.raise();
        await Future<void>.delayed(Duration.zero);
        expect(await after(all), <String>['all/50', 'all/50?sunita']);
      },
    );

    test('refused for too many requests, it waits as told', () async {
      await after(all);
      now = now.add(const Duration(minutes: 2));
      bookings.refuseFor = const Duration(seconds: 45);
      expect(await after(all), hasLength(1));
      expect(bloc.state.futsalBookings, hasLength(50));
      now = now.add(const Duration(seconds: 44));
      expect(await after(all), isEmpty);
      bookings.refuseFor = null;
      now = now.add(const Duration(seconds: 2));
      expect(await after(all), hasLength(1));
    });

    /// Days from today, 2026-01-01, in the order they are loaded.
    List<int> days() => <int>[
      for (final BookingModel b in bloc.state.futsalBookings)
        (b.date.difference(DateTime(2026)).inHours / 24).round(),
    ];
    List<BookingModel> around({
      required int past,
      required int ahead,
    }) => <BookingModel>[
      for (int i = -past; i < ahead; i++)
        Paged.all.first.copyWith(id: i + 1000, date: DateTime(2026, 1, 1 + i)),
    ];
    const FetchFutsalBookingsEvent more = FetchFutsalBookingsEvent(
      loadMore: true,
    );

    test('pages run from today on, then back through the past', () async {
      bookings.rows = around(past: 70, ahead: 80);
      expect(await after(all), hasLength(2));
      final List<int> expected = <int>[
        for (int i = 0; i < 80; i++) i,
        for (int i = 1; i <= 70; i++) -i,
      ];
      expect(days(), expected.take(50));
      expect(bloc.state.futsalTotal, 150);
      for (final int held in <int>[80, 130, 150]) {
        expect(bloc.state.futsalHasMorePages, isTrue);
        expect(await after(more), hasLength(1));
        expect(days(), expected.take(held));
        expect(bloc.state.futsalTotal, 150);
      }
      expect(bloc.state.futsalHasMorePages, isFalse);
      expect(await after(more), isEmpty);
      expect(bloc.state.futsalCounts[BookingStatusFilter.confirmed], 150);
      // From the start again.
      expect(
        await after(const FetchFutsalBookingsEvent(force: true)),
        hasLength(2),
      );
      expect(days(), expected.take(50));
      expect(await after(more), hasLength(1));
      expect(days(), expected.take(80));
    });

    test('all that is ahead on the first page: one request a page', () async {
      bookings.rows = around(past: 100, ahead: 20);
      expect(await after(all), hasLength(1));
      expect(await after(more), hasLength(1));
      expect(await after(more), hasLength(1));
      expect(days().toSet(), hasLength(120));
      expect(bloc.state.futsalHasMorePages, isFalse);
    });

    test('nothing over: it ends with what is ahead', () async {
      bookings.rows = around(past: 0, ahead: 60);
      await after(all);
      await after(more);
      expect(days(), <int>[for (int i = 0; i < 60; i++) i]);
      expect(bloc.state.futsalHasMorePages, isFalse);
    });

    test('inside chosen dates, it stays inside them', () async {
      bookings
        ..cap = 5
        ..rows = around(past: 70, ahead: 80);
      await after(
        ApplyFutsalBookingsFiltersEvent(
          dateFilter: BookingDateFilter.range(
            from: DateTime(2025, 12, 29),
            to: DateTime(2026, 1, 8),
          ),
          order: BookingDateOrder.descending,
        ),
      );
      await after(more);
      await after(more);
      expect(days(), <int>[0, 1, 2, 3, 4, 5, 6, 7, -1, -2, -3]);
      expect(bloc.state.futsalHasMorePages, isFalse);
    });

    test('oldest first is read straight through', () async {
      bookings.rows = around(past: 10, ahead: 80);
      await after(
        const ApplyFutsalBookingsFiltersEvent(
          dateFilter: BookingDateFilter.all(),
          order: BookingDateOrder.ascending,
        ),
      );
      await after(more);
      expect(days(), <int>[for (int i = -10; i < 80; i++) i]);
    });

    test('a next page that fails is asked for again', () async {
      bookings.rows = around(past: 70, ahead: 80);
      await after(all);
      bookings.failFromPage = 2;
      await after(more);
      expect(bloc.state.futsalSelected.loadMoreFailed, isTrue);
      expect(days(), hasLength(50));
      bookings.failFromPage = 1000;
      await after(more);
      expect(days(), hasLength(80));
    });

    test('a server that ignores the dates still gives every page', () async {
      bookings
        ..ignoresDates = true
        ..rows = around(past: 70, ahead: 80);
      await after(all);
      await after(more);
      await after(more);
      expect(days().toSet(), hasLength(150));
      expect(bloc.state.futsalHasMorePages, isFalse);
    });

    test('found by search, the nearest come first too', () async {
      bookings.rows = <BookingModel>[
        ...around(past: 60, ahead: 60),
        for (int i = 0; i < 80; i++)
          Paged.all.first.copyWith(
            id: 5000 + i,
            playerName: 'Sunita',
            date: DateTime(2027, 1, 1 + i),
          ),
      ];
      await after(all);
      expect(await after(sunita), hasLength(2));
      expect(bloc.state.futsalSearch.found.bookings.first.date, DateTime(2027));
      await after(const SearchOlderBookingsEvent(mine: false));
      expect(bloc.state.futsalSearch.found.bookings, hasLength(80));
      expect(bloc.state.futsalSearch.found.hasMorePages, isFalse);
    });
  });
}
