import 'dart:async';

import 'package:dartz/dartz.dart' hide State;
import 'package:flutter_test/flutter_test.dart';
import 'package:hamro_futsal/core/helper/exception_helper.dart';
import 'package:hamro_futsal/core/helper/share_preferences.dart';
import 'package:hamro_futsal/features/public/data/model/public_venue_model.dart';
import 'package:hamro_futsal/features/public/domain/repository/public_repository.dart';
import 'package:hamro_futsal/features/public/domain/usecase/get_public_venues_use_case.dart';
import 'package:hamro_futsal/features/public/presentation/bloc/public_venue/public_venue_bloc.dart';
import 'package:hamro_futsal/features/public/presentation/models/venue_filter.dart';

const VenueFilter _futsal = VenueFilter(venueTypeId: 1);
const VenueFilter _cricksal = VenueFilter(venueTypeId: 2);

void main() {
  late _Repo repo;
  late PublicVenueBloc bloc;

  setUpAll(() {
    if (!AppSettings().isInitialized) AppSettings().init(_MemoryPreferences());
  });
  setUp(() {
    repo = _Repo();
    bloc = PublicVenueBloc(
      GetPublicVenuesUseCase(repo),
      perPage: 1,
      originResolver: () => null,
    );
  });
  tearDown(() => bloc.close());

  Future<void> settle() => Future<void>.delayed(Duration.zero);
  List<String?> names() => <String?>[
    for (final PublicListingVenueModel venue in bloc.state.venues) venue.name,
  ];

  test('every page is requested with the venue type', () async {
    bloc.add(const FetchPublicVenuesEvent(filter: _futsal));
    await settle();
    repo.answer('Futsal A', hasMore: true);
    await settle();
    bloc.add(const LoadMorePublicVenuesEvent());
    await settle();
    repo.answer('Futsal B');
    await settle();

    expect(names(), <String>['Futsal A', 'Futsal B']);
    expect(repo.payloads, <Map<String, dynamic>>[
      <String, dynamic>{'page': 1, 'per_page': 1, 'venue_type_id': 1},
      <String, dynamic>{'page': 2, 'per_page': 1, 'venue_type_id': 1},
    ]);
  });

  test('all sports sends no venue type', () {
    expect(
      _futsal.copyWith(clearVenueTypeId: true).toVenueListPayload(),
      isNot(contains('venue_type_id')),
    );
  });

  test("one sport's venues never show under another", () async {
    bloc.add(const FetchPublicVenuesEvent(filter: _futsal));
    await settle();
    repo.answer('Futsal A');
    await settle();

    bloc.add(const FetchPublicVenuesEvent(filter: _cricksal));
    await settle();
    expect(bloc.state.status, PublicVenueStatus.loading);
    expect(names(), isEmpty);

    repo.fail();
    await settle();
    expect(bloc.state.status, PublicVenueStatus.failure);
    expect(names(), isEmpty);
  });

  test('a slow answer for the previous sport is ignored', () async {
    bloc.add(const FetchPublicVenuesEvent(filter: _futsal));
    await settle();
    final _Pending slow = repo.pending.removeLast();
    bloc.add(const FetchPublicVenuesEvent(filter: _cricksal));
    await settle();
    repo.answer('Cricksal A');
    await settle();
    slow.complete(_page('Futsal A'));
    await settle();
    expect(names(), <String>['Cricksal A']);
  });

  test('a refresh, or a new position, keeps the venues up', () async {
    bloc.add(const FetchPublicVenuesEvent(filter: _futsal));
    await settle();
    repo.answer('Futsal A');
    await settle();
    bloc.add(
      FetchPublicVenuesEvent(
        filter: _futsal.copyWith(latitude: 27.7, longitude: 85.3),
      ),
    );
    await settle();
    expect(names(), <String>['Futsal A']);
  });
}

typedef _Pending = Completer<Either<AppException, PublicListingVenuePage>>;

Either<AppException, PublicListingVenuePage> _page(
  String name, {
  int page = 1,
  bool hasMore = false,
}) => right(
  PublicListingVenuePage(
    venues: <PublicListingVenueModel>[
      PublicListingVenueModel(id: name.hashCode, name: name),
    ],
    page: page,
    perPage: 1,
    total: hasMore ? 2 : 1,
    paginationMetaData: <String, dynamic>{'has_more_pages': hasMore},
  ),
);

final class _Repo implements PublicRepository {
  final List<Map<String, dynamic>> payloads = <Map<String, dynamic>>[];
  final List<_Pending> pending = <_Pending>[];

  void answer(String name, {bool hasMore = false}) =>
      pending.removeLast().complete(
        _page(name, page: payloads.last['page'] as int, hasMore: hasMore),
      );

  void fail() => pending.removeLast().complete(
    left(DefaultException(errorMessage: 'offline', statusCode: 0)),
  );

  @override
  Future<Either<AppException, PublicListingVenuePage>> getVenueList({
    int page = 1,
    int perPage = 1,
    VenueFilter? filter,
    double? latitude,
    double? longitude,
  }) {
    payloads.add(filter!.toVenueListPayload(page: page, perPage: perPage));
    final _Pending answer = _Pending();
    pending.add(answer);
    return answer.future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

final class _MemoryPreferences implements Preferences {
  final Map<String, Object> _values = <String, Object>{};

  @override
  String? getString(String key) => _values[key] as String?;
  @override
  Future<bool> setString(String key, String value) async {
    _values[key] = value;
    return true;
  }

  @override
  List<String> getStringList(String key) =>
      (_values[key] as List<String>?) ?? <String>[];
  @override
  Future<bool> setStringList(String key, List<String> value) async {
    _values[key] = value;
    return true;
  }

  @override
  bool? getBool(String key) => _values[key] as bool?;
  @override
  Future<bool> setBool(String key, bool value) async {
    _values[key] = value;
    return true;
  }

  @override
  double? getDouble(String key) => _values[key] as double?;
  @override
  Future<bool> setDouble(String key, double value) async {
    _values[key] = value;
    return true;
  }

  @override
  int? getInt(String key) => _values[key] as int?;
  @override
  Future<bool> setInt(String key, int value) async {
    _values[key] = value;
    return true;
  }

  @override
  bool containsKey(String key) => _values.containsKey(key);

  @override
  Future<bool> remove(String key) async {
    _values.remove(key);
    return true;
  }
}
