import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hamro_futsal/core/api/api_client/result.dart';
import 'package:hamro_futsal/core/routers/app_router_params.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';
import 'package:hamro_futsal/features/bookings/data/model/booking_model.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/booking_products_sheet.dart';

void main() {
  tearDown(() => debugFetchVenueProducts = null);

  final BookingModel booking = BookingModel(
    id: 5,
    venueId: 1,
    bookingRef: 'BK-5',
    courtName: 'Court A',
    futsalName: 'Goal Arena',
    date: DateTime(2026, 12, 24),
    startTime: '06:00',
    endTime: '07:00',
    status: BookingStatus.confirmed,
    amount: 1300,
  );

  Result failure(int code) =>
      Result.error(DataError('Venue not found.', code, null));
  Map<String, dynamic> row(
    int id,
    String name, {
    int venue = 1,
    bool active = true,
  }) => <String, dynamic>{
    'id': id,
    'venue_id': venue,
    'name': name,
    'price': 50,
    'is_active': active,
  };

  /// The shape `GET /products` answers with.
  Result reply(List<Map<String, dynamic>> items, {bool more = false}) =>
      Result.success(<String, dynamic>{
        'success': true,
        'data': <String, dynamic>{
          'items': items,
          'pagination': <String, dynamic>{'has_more_pages': more},
        },
      });
  Result products({bool active = true}) =>
      reply(<Map<String, dynamic>>[row(9, 'Water', active: active)]);

  Future<void> open(WidgetTester tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(500, 900);
    addTearDown(tester.view.reset);
    final GoRouter router = GoRouter(
      routes: <RouteBase>[
        GoRoute(
          path: '/',
          builder: (BuildContext context, _) => Scaffold(
            body: TextButton(
              onPressed: () => openBookingProductsSheet(context, booking),
              child: const Text('open'),
            ),
          ),
        ),
        GoRoute(
          name: AppRouterParams.products.name,
          path: AppRouterParams.products.path,
          builder: (BuildContext context, _) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('products page'),
            ),
          ),
        ),
      ],
    );
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'no products offers the products section, and reloads on return',
    (WidgetTester tester) async {
      debugFetchVenueProducts = (_, _) async => reply(<Map<String, dynamic>>[]);
      await open(tester);
      expect(find.text(StringConstants.noProductsForBooking), findsOneWidget);
      expect(find.text(StringConstants.addProductFirst), findsOneWidget);
      expect(find.text(StringConstants.couldNotLoadProducts), findsNothing);
      expect(find.text(StringConstants.total), findsNothing);

      await tester.tap(find.text(StringConstants.goToProducts));
      await tester.pumpAndSettle();
      expect(find.text('products page'), findsOneWidget);

      debugFetchVenueProducts = (_, _) async => products();
      await tester.tap(find.text('products page'));
      await tester.pumpAndSettle();
      expect(find.text('Water'), findsOneWidget);
      expect(find.text(StringConstants.total), findsOneWidget);
    },
  );

  testWidgets('switched-off products are not called missing', (
    WidgetTester tester,
  ) async {
    debugFetchVenueProducts = (_, _) async => products(active: false);
    await open(tester);
    expect(find.text(StringConstants.venueHasNoActiveProducts), findsOneWidget);
    expect(find.text(StringConstants.goToProducts), findsOneWidget);
  });

  testWidgets('a real failure still offers Retry', (WidgetTester tester) async {
    debugFetchVenueProducts = (_, _) async => failure(500);
    await open(tester);
    expect(find.text(StringConstants.couldNotLoadProducts), findsOneWidget);
    expect(find.text(StringConstants.goToProducts), findsNothing);
    debugFetchVenueProducts = (_, _) async => products();
    await tester.tap(find.text(StringConstants.retry));
    await tester.pumpAndSettle();
    expect(find.text('Water'), findsOneWidget);
  });

  testWidgets('lists every page of this venue, and no other venue', (
    WidgetTester tester,
  ) async {
    final List<(int, int)> asked = <(int, int)>[];
    debugFetchVenueProducts = (int venue, int page) async {
      asked.add((venue, page));
      return page == 1
          ? reply(<Map<String, dynamic>>[
              row(9, 'Water'),
              row(4, 'Elsewhere', venue: 2),
            ], more: true)
          : reply(<Map<String, dynamic>>[row(10, 'Juice')]);
    };
    await open(tester);
    expect(asked, <(int, int)>[(1, 1), (1, 2)]);
    expect(find.text('Water'), findsOneWidget);
    expect(find.text('Juice'), findsOneWidget);
    expect(find.text('Elsewhere'), findsNothing);
  });
}
