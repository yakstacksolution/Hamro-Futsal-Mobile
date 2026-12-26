// ignore_for_file: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hamro_futsal/core/routers/app_router_params.dart';
import 'package:hamro_futsal/features/courts_details/presentation/page/court_details.dart';
import 'package:hamro_futsal/features/futsal_details/data/model/booking_checkout_route_args.dart';
import 'package:hamro_futsal/features/futsal_details/data/model/booking_draft.dart';
import 'package:hamro_futsal/features/futsal_details/data/model/booking_success_action.dart';
import 'package:hamro_futsal/features/futsal_details/data/model/time_slot_model.dart';
import 'package:hamro_futsal/features/futsal_details/data/model/venue_court_item_model.dart';
import 'package:hamro_futsal/features/futsal_details/data/repositories/futsal_details_repository_impl.dart';
import 'package:hamro_futsal/features/futsal_details/domain/usecase/check_recurring_availability_use_case.dart';
import 'package:hamro_futsal/features/futsal_details/domain/usecase/get_available_courts_use_case.dart';
import 'package:hamro_futsal/features/futsal_details/domain/usecase/get_venue_slots_use_case.dart';
import 'package:hamro_futsal/features/futsal_details/presentation/bloc/slots_selection/slots_selection_bloc.dart';
import 'package:hamro_futsal/features/futsal_details/presentation/view/slots_selection_page.dart';

const CourtDetailModel _venue = CourtDetailModel(
  venueId: 1,
  name: 'One Court Arena',
  location: 'Kathmandu',
  address: 'Kathmandu',
  price: 'Rs. 1150',
  rating: 0,
  reviewCount: 0,
  images: <String>[],
  isOpen: true,
  distance: '',
  features: <String>[],
  description: '',
  hostedByName: '',
  hostedByAvatar: '',
  hostedSince: '',
  hostedCourts: 1,
  responseRate: 0,
  policies: <String>[],
  rules: <String>[],
  reviews: <ReviewModel>[],
  openTime: '06:00',
  closeTime: '22:00',
  courtType: '5A',
  surfaceType: 'Turf',
  maxPlayers: 10,
);

SlotsSelectionState _slots({required int freeCourts}) => SlotsSelectionState(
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
  serverAvailableCount: freeCourts,
);

/// "Book a court now" waits for the finished booking to come back through the
/// slots page. The slot being booked is held, so by then a one-court venue has
/// nothing free and the page has taken its Book button away.
void main() {
  testWidgets('a finished booking comes back though its slot is now taken', (
    WidgetTester tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(411, 891);
    addTearDown(tester.view.reset);
    final FutsalDetailsRepositoryImpl repo = FutsalDetailsRepositoryImpl();
    final SlotsSelectionBloc bloc = SlotsSelectionBloc(
      GetAvailableCourtsUseCase(repo),
      GetVenueSlotsUseCase(repo),
      CheckRecurringAvailabilityUseCase(repo),
    );
    addTearDown(bloc.close);
    bloc.emit(_slots(freeCourts: 1));

    BookingDraft? returned;
    final GoRouter router = GoRouter(
      routes: <RouteBase>[
        GoRoute(
          path: '/',
          builder: (BuildContext context, _) => TextButton(
            onPressed: () async =>
                returned = await context.push<BookingDraft>('/slots'),
            child: const Text('Book a court now'),
          ),
        ),
        GoRoute(
          path: '/slots',
          builder: (_, _) => BlocProvider<SlotsSelectionBloc>.value(
            value: bloc,
            child: const SlotsSelectionPage(
              court: _venue,
              successAction: BookingSuccessAction.returnDraft,
            ),
          ),
        ),
        GoRoute(
          name: AppRouterParams.bookingCheckout.name,
          path: '/checkout',
          builder: (BuildContext context, GoRouterState state) => TextButton(
            onPressed: () => Navigator.of(context).pop(
              (state.extra! as BookingCheckoutRouteArgs).draft
                  .withCompletedBooking(total: 1150, id: 622),
            ),
            child: const Text('Done'),
          ),
        ),
      ],
    );
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, _) => MaterialApp.router(routerConfig: router),
      ),
    );
    Future<void> settle() async {
      for (int i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 300));
      }
      final Object? error = tester.takeException();
      if (error != null) expect('$error', contains('overflowed'));
    }

    await settle();
    await tester.tap(find.text('Book a court now'));
    await settle();
    await tester.tap(find.text('Book Now'));
    await settle();
    // Back from the payment photo: availability refreshes under checkout.
    bloc.emit(_slots(freeCourts: 0));
    await settle();
    await tester.tap(find.text('Done'));
    await settle();

    expect(returned?.bookingId, 622);
    expect(find.byType(SlotsSelectionPage), findsNothing);
  });
}
