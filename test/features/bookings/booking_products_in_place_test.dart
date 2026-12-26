import 'dart:convert';
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hamro_futsal/core/api/api_client/result.dart';
import 'package:hamro_futsal/core/helper/exception_helper.dart';
import 'package:hamro_futsal/features/bookings/data/model/booking_model.dart';
import 'package:hamro_futsal/features/bookings/domain/model/booking_list_query.dart';
import 'package:hamro_futsal/features/bookings/domain/model/paginated_bookings.dart';
import 'package:hamro_futsal/features/bookings/domain/repository/booking_repository.dart';
import 'package:hamro_futsal/features/bookings/domain/usecase/get_bookings_use_case.dart';
import 'package:hamro_futsal/features/bookings/presentation/bloc/booking_bloc/booking_bloc.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/booking_list_card.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/booking_products_sheet.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/booking_status_page.dart';

/// Selling products on a booking changes that card only: the list keeps its
/// order, its loaded pages and its scroll offset.
void main() {
  late _Repository repository;
  late BookingBloc bloc;

  setUp(() {
    repository = _Repository();
    bloc = BookingBloc(GetBookingsUseCase(repository));
  });
  tearDown(() => bloc.close());

  List<int> ids(BookingStatusFilter filter) => <int>[
    for (final BookingModel b in bloc.state.futsalSlice(filter).bookings) b.id,
  ];

  /// Two pages of the All list.
  Future<void> loadTwoPages() async {
    bloc.add(const FetchFutsalBookingsEvent());
    await bloc.stream.firstWhere((BookingState s) => s.refreshTick == 1);
    bloc.add(const FetchFutsalBookingsEvent(loadMore: true, silent: true));
    await bloc.stream.firstWhere((BookingState s) => s.refreshTick == 2);
  }

  test('only that booking changes, where it was', () async {
    await loadTwoPages();
    final List<BookingModel> before = bloc.state.futsalBookings;
    expect(before, hasLength(20));
    final int listRequests = repository.listRequests;

    bloc.add(FutsalBookingUpdatedEvent(before[14].withProductsFrom(_sold(15))));
    await bloc.stream.firstWhere((BookingState s) => s.refreshTick == 3);

    final List<BookingModel> after = bloc.state.futsalBookings;
    expect(ids(BookingStatusFilter.all), <int>[
      for (final BookingModel b in before) b.id,
    ]);
    final BookingModel changed = after.singleWhere(
      (BookingModel b) => b.id == 15,
    );
    expect(changed.extraItemsCount, 3);
    expect(changed.amount, 1650);
    // The details answer names neither; the list's own are kept.
    expect(changed.playerName, 'Customer 15');
    expect(changed.venueType, 'Cricksal');
    for (int i = 0; i < after.length; i++) {
      if (after[i].id != 15) expect(identical(after[i], before[i]), isTrue);
    }
    // The list was not asked for again.
    expect(repository.listRequests, listRequests);
  });

  for (final (String name, Size size) in const <(String, Size)>[
    ('phone', Size(411, 800)),
    ('wide', Size(1100, 700)),
  ]) {
    testWidgets('$name: the list stays where it was scrolled to', (
      WidgetTester tester,
    ) async {
      // Made here, so its futures run on the test's own clock.
      final BookingBloc bloc = BookingBloc(GetBookingsUseCase(repository));
      addTearDown(bloc.close);
      List<int> ids() => <int>[
        for (final BookingModel b in bloc.state.futsalBookings) b.id,
      ];
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BlocProvider<BookingBloc>.value(
              value: bloc,
              child: const BookingStatusPage(
                kind: BookingListKind.futsal,
                filter: BookingStatusFilter.all,
              ),
            ),
          ),
        ),
      );
      bloc.add(const FetchFutsalBookingsEvent());
      await tester.pumpAndSettle();
      final Finder list = find.byType(ListView).first;
      await tester.drag(list, const Offset(0, -500));
      await tester.pumpAndSettle();
      final ScrollableState scrollable = tester.state<ScrollableState>(
        find.descendant(of: list, matching: find.byType(Scrollable)).first,
      );
      final double offset = scrollable.position.pixels;
      expect(offset, greaterThan(0));
      final List<int> order = ids();

      bloc.add(
        FutsalBookingUpdatedEvent(
          bloc.state.futsalBookings[5].withProductsFrom(_sold(6)),
        ),
      );
      // Every frame of the update, not only where it ends up.
      for (int i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 30));
        expect(scrollable.position.pixels, offset);
        expect(find.byType(LinearProgressIndicator), findsNothing);
      }
      await tester.pumpAndSettle();
      expect(scrollable.position.pixels, offset);
      expect(ids(), order);
      expect(
        bloc.state.futsalBookings
            .singleWhere((BookingModel b) => b.id == 6)
            .extraItemsCount,
        3,
      );
      if (name == 'phone') expect(find.byType(BookingListCard), findsWidgets);
    });
  }

  for (final bool answers in const <bool>[true, false]) {
    testWidgets(
      'saving products: ${answers ? 'the card follows the answer alone' : 'no booking in the answer reads the list'}',
      (WidgetTester tester) async {
        final BookingBloc bloc = BookingBloc(GetBookingsUseCase(repository));
        addTearDown(bloc.close);
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(411, 900);
        addTearDown(tester.view.reset);
        debugFetchVenueProducts = (_, _) async =>
            Result.success(<String, dynamic>{
              'data': <String, dynamic>{
                'items': <Map<String, dynamic>>[
                  <String, dynamic>{
                    'id': 6,
                    'name': 'Pani',
                    'price': 50,
                    'is_active': true,
                  },
                ],
              },
            });
        Map<String, dynamic>? sent;
        debugSaveBookingProducts = (_, Map<String, dynamic> data) async {
          sent = data;
          if (!answers) {
            return Result.success(<String, dynamic>{'status': 'success'});
          }
          return Result.success(
            jsonDecode(
              File(
                'test/fixtures/booking_extra_items_response.json',
              ).readAsStringSync(),
            ),
          );
        };
        addTearDown(() {
          debugFetchVenueProducts = null;
          debugSaveBookingProducts = null;
        });
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: BlocProvider<BookingBloc>.value(
                value: bloc,
                child: const BookingStatusPage(
                  kind: BookingListKind.futsal,
                  filter: BookingStatusFilter.all,
                ),
              ),
            ),
          ),
        );
        bloc.add(const FetchFutsalBookingsEvent());
        await tester.pumpAndSettle();
        final Finder products = find.byKey(const Key('products-booking-6'));
        await tester.scrollUntilVisible(products, 200);
        await tester.pumpAndSettle();
        final Offset place = tester.getTopLeft(products);
        final int listRequests = repository.listRequests;

        await tester.tap(products);
        await tester.pumpAndSettle();
        await tester.tap(find.byIcon(Icons.add_rounded).last);
        await tester.pumpAndSettle();
        await tester.tap(find.byIcon(Icons.add_rounded).last);
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('save-booking-products')));
        await tester.pumpAndSettle();

        expect(sent, <String, dynamic>{
          'extra_items': <Map<String, dynamic>>[
            <String, dynamic>{'product_id': 6, 'quantity': 2},
          ],
        });
        if (!answers) {
          expect(repository.listRequests, greaterThan(listRequests));
          await tester.pump(const Duration(seconds: 5));
          await tester.pumpAndSettle();
          return;
        }
        final BookingModel changed = bloc.state.futsalBookings[5];
        expect(changed.id, 6);
        expect(changed.extraItemsCount, 2);
        expect(changed.grandTotal, 2500);
        expect(changed.balanceDue, 1600);
        expect(changed.playerName, 'Customer 6');
        expect(tester.getTopLeft(products), place);
        // And on the card itself, not only behind it.
        final Finder card = find.ancestor(
          of: products,
          matching: find.byType(BookingListCard),
        );
        Finder onCard(String text) =>
            find.descendant(of: card, matching: find.textContaining(text));
        expect(onCard('Products (2)'), findsOneWidget);
        expect(onCard('2,500'), findsOneWidget);
        expect(onCard('1,600'), findsOneWidget);
        // Nothing more was asked of the server.
        expect(repository.listRequests, listRequests);
        expect(repository.detailRequests, 0);
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
      },
    );
  }
}

BookingModel _booking(int id) => BookingModel(
  id: id,
  bookingRef: 'HF-$id',
  courtName: 'Court A',
  futsalName: 'Goal Arena',
  venueId: 1,
  date: DateTime(2030, 3, 5),
  startTime: '18:00',
  endTime: '19:00',
  status: BookingStatus.confirmed,
  amount: 1500,
  playerName: 'Customer $id',
  venueType: 'Cricksal',
);

/// The answer to selling three waters: no customer and no venue type in it.
BookingModel _sold(int bookingId) => BookingModel(
  id: bookingId,
  bookingRef: 'HF-$bookingId',
  courtName: 'Court A',
  futsalName: 'Goal Arena',
  date: DateTime(2030, 3, 5),
  startTime: '18:00',
  endTime: '19:00',
  status: BookingStatus.confirmed,
  amount: 1650,
  extraItems: const <BookingExtraItemModel>[
    BookingExtraItemModel(
      id: 1,
      productId: 9,
      name: 'Cold water',
      quantity: 3,
      unitPrice: 50,
      totalAmount: 150,
    ),
  ],
);

final class _Repository implements BookingRepository {
  int listRequests = 0;
  int detailRequests = 0;

  @override
  Future<Either<AppException, PaginatedBookings>> getFutsalBookings(
    BookingListQuery query,
  ) async {
    listRequests++;
    return right(
      PaginatedBookings(
        items: <BookingModel>[
          for (int i = 1; i <= 10; i++) _booking((query.page - 1) * 10 + i),
        ],
        currentPage: query.page,
        lastPage: 2,
        perPage: 10,
        total: 20,
        hasMorePages: query.page < 2,
      ),
    );
  }

  @override
  Future<Either<AppException, BookingModel>> getBookingDetails(
    int bookingId,
  ) async {
    detailRequests++;
    return right(_sold(bookingId));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
