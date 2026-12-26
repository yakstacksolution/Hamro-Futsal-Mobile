import 'package:dartz/dartz.dart' hide State;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hamro_futsal/core/helper/exception_helper.dart';
import 'package:hamro_futsal/features/bookings/data/model/booking_model.dart';
import 'package:hamro_futsal/features/bookings/domain/model/booking_list_query.dart';
import 'package:hamro_futsal/features/bookings/domain/model/paginated_bookings.dart';
import 'package:hamro_futsal/features/bookings/domain/repository/booking_repository.dart';
import 'package:hamro_futsal/features/bookings/presentation/bloc/booking_bloc/booking_bloc.dart';
import 'package:hamro_futsal/features/bookings/presentation/pages/bookings_page.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/booking_status_page.dart';
import 'package:hamro_futsal/features/profile/presentation/profile_bloc/profile_bloc.dart';
import 'package:hamro_futsal/features/profile/domain/usecase/profile_usecase.dart';
import 'package:hamro_futsal/features/public/data/model/public_option_model.dart';

import 'booking_venue_type_filter_test.dart' show Options, Profile;

/// A server that takes no notice of `search`, so its pages are gone through.
///
/// 130 bookings in the past, so the list does not read on by itself. Only the
/// 125th is Sunita's, and it is a confirmed one.
class Paged implements BookingRepository {
  final List<BookingListQuery> asked = <BookingListQuery>[];
  int failFromPage = 1000;

  /// The server's own limit on per_page.
  int cap = 100;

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
    if (q.perPage > 1) asked.add(q);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    if (q.perPage > 1 && q.page >= failFromPage) {
      return left(DefaultException(errorMessage: 'No signal', statusCode: 0));
    }
    final int size = q.perPage > cap ? cap : q.perPage;
    final List<BookingModel> rows = <BookingModel>[
      for (final BookingModel b in all)
        if (q.status == 'all' || b.status.value == q.status) b,
    ];
    final int last = (rows.length / size).ceil();
    return right(
      PaginatedBookings(
        items: rows.skip((q.page - 1) * size).take(size).toList(),
        currentPage: q.page,
        lastPage: last,
        perPage: size,
        total: rows.length,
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

const Key field = Key('booking-search-field');

void main() {
  Future<Paged> pump(
    WidgetTester tester, {
    Size size = const Size(384, 832),
    String role = 'vendor',
    int cap = 100,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    final Paged bookings = Paged()..cap = cap;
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
    return bookings;
  }

  Future<void> search(WidgetTester tester, String text) async {
    await tester.enterText(find.byKey(field), text);
    await tester.pump(const Duration(milliseconds: 3050));
    for (int i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 30));
    }
    await tester.pumpAndSettle();
  }

  final Finder older = find.text('Search older bookings');

  /// Asks for older bookings until [found] shows; how often that took.
  Future<int> searchOlder(WidgetTester tester, Finder found) async {
    int taps = 0;
    while (found.evaluate().isEmpty) {
      expect(taps, lessThan(20));
      await tester.tap(older);
      await tester.pumpAndSettle();
      taps++;
    }
    return taps;
  }

  for (final (String role, Size size, int cap) in const <(String, Size, int)>[
    ('vendor', Size(384, 832), 100),
    ('candidate', Size(384, 832), 100),
    ('vendor', Size(1200, 900), 100),
    // A server that never gives more than 15 at a time.
    ('vendor', Size(384, 832), 15),
  ]) {
    testWidgets('$role at ${size.width}, $cap a page: finds a later page', (
      WidgetTester tester,
    ) async {
      final Paged bookings = await pump(
        tester,
        role: role,
        size: size,
        cap: cap,
      );
      expect(bookings.asked, hasLength(1));
      // Asked for even with matches here.
      await search(tester, 'bk');
      expect(bookings.asked, hasLength(2));
      expect(bookings.asked.last.search, 'bk');
      bookings.asked.removeLast();
      final int first = cap < 50 ? cap : 50;
      await search(tester, 'bk-125-x');
      expect(bookings.asked, hasLength(2));
      expect(bookings.asked.last.search, 'bk-125-x');
      expect(find.textContaining('No matching'), findsOneWidget);
      // Older ones: a request a tap, and none by itself.
      final int taps = await searchOlder(
        tester,
        find.textContaining(role == 'vendor' ? 'Sunita Rai' : 'Goal Arena'),
      );
      expect(taps, (125 / first).ceil() - 1);
      expect(bookings.asked, hasLength(2 + taps));
      await search(tester, 'nobody at all');
      expect(find.textContaining('No matching'), findsOneWidget);
      expect(bookings.asked, hasLength(3 + taps));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('My bookings of a vendor searches on its own', (
    WidgetTester tester,
  ) async {
    await pump(tester);
    await search(tester, 'nobody at all');
    await tester.tap(find.text('My bookings'));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(find.byKey(field)).controller!.text, '');
    expect(find.textContaining('No matching'), findsNothing);
    await search(tester, 'bk-125-x');
    await searchOlder(tester, find.text('1 booking'));
  });

  testWidgets('the search goes along to another tab and back to All', (
    WidgetTester tester,
  ) async {
    await pump(tester);
    await search(tester, 'sunita');
    await searchOlder(tester, find.text('Sunita Rai'));
    for (final String tab in <String>['Confirmed', 'All']) {
      final Finder label = find.descendant(
        of: find.byKey(const Key('booking-status-tabs')),
        matching: find.textContaining(tab, findRichText: true),
      );
      await tester.ensureVisible(label.first);
      await tester.pumpAndSettle();
      await tester.tap(label.first);
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<BookingStatusPage>(find.byType(BookingStatusPage).first)
            .filter
            .name,
        tab.toLowerCase(),
      );
      expect(
        tester.widget<TextField>(find.byKey(field)).controller!.text,
        'sunita',
      );
      await searchOlder(tester, find.text('Sunita Rai'));
    }
  });

  for (final bool failing in <bool>[false, true]) {
    testWidgets('fits above the keyboard${failing ? ', failing' : ''}', (
      WidgetTester tester,
    ) async {
      final Paged bookings = await pump(tester);
      await search(tester, 'sunita');
      if (failing) {
        bookings.failFromPage = 2;
        await tester.tap(older);
        await tester.pumpAndSettle();
      }
      for (final double keyboard in <double>[300, 400, 480]) {
        tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$keyboard');
      }
      if (failing) return;
      await tester.ensureVisible(older);
      await tester.pumpAndSettle();
      await tester.tap(older);
      await tester.pumpAndSettle();
      expect(bookings.asked, hasLength(3));
    });
  }

  testWidgets('scrolling asks for nothing when the server did not search', (
    WidgetTester tester,
  ) async {
    final Paged bookings = await pump(tester);
    await search(tester, 'goal arena');
    expect(bookings.asked.map((BookingListQuery q) => q.page), <int>[1, 1]);
    for (int i = 0; i < 30; i++) {
      await tester.drag(find.byType(ListView).first, const Offset(0, -900));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pumpAndSettle();
    expect(bookings.asked, hasLength(2));
    await tester.tap(older);
    await tester.pumpAndSettle();
    expect(bookings.asked, hasLength(3));
    expect(bookings.asked.last.search, 'goal arena');
  });

  testWidgets('without signal it says so, not that nothing matches', (
    WidgetTester tester,
  ) async {
    final Paged bookings = await pump(tester);
    bookings.failFromPage = 1;
    await search(tester, 'sunita');
    expect(find.text('No signal'), findsOneWidget);
    expect(find.textContaining('No matching'), findsNothing);
    bookings.failFromPage = 1000;
    await tester.tap(find.textContaining('etry').first);
    await tester.pumpAndSettle();
    await searchOlder(tester, find.text('Sunita Rai'));
  });

  testWidgets('clearing brings the list back and scrolling still pages', (
    WidgetTester tester,
  ) async {
    final Paged bookings = await pump(tester);
    await search(tester, 'goal arena');
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    expect(find.text('130 bookings'), findsOneWidget);
    for (int i = 0; i < 40; i++) {
      await tester.drag(find.byType(ListView).first, const Offset(0, -900));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pumpAndSettle();
    expect(bookings.asked.last.page, 3);
  });

  testWidgets('a refresh reads the list and the search, once each', (
    WidgetTester tester,
  ) async {
    final Paged bookings = await pump(tester);
    await search(tester, 'nobody at all');
    bookings.asked.clear();
    tester
        .element(find.byType(BookingStatusPage).first)
        .read<BookingBloc>()
        .add(const ReloadBookingsEvent(mine: false));
    await tester.pumpAndSettle();
    expect(bookings.asked.map((BookingListQuery q) => q.search), <String>[
      '',
      'nobody at all',
    ]);
  });
}
