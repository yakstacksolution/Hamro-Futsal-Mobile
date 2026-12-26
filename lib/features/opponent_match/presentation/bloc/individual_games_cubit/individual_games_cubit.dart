import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hamro_futsal/core/helper/exception_helper.dart';
import 'package:hamro_futsal/features/opponent_match/data/model/individual_game_model.dart';
import 'package:hamro_futsal/features/opponent_match/data/model/opponent_match_model.dart';
import 'package:hamro_futsal/features/opponent_match/domain/repository/individual_game_repository.dart';

class IndividualGamesState extends Equatable {
  const IndividualGamesState({
    this.games = const <IndividualGame>[],
    this.isLoading = true,
    this.loadError,
    this.busyId = '',
  });

  final List<IndividualGame> games;
  final bool isLoading;
  final String? loadError;

  /// The game being joined, left or cancelled.
  final String busyId;

  /// Games of other people that still have a place.
  List<IndividualGame> get open => <IndividualGame>[
    for (final IndividualGame game in games)
      if (!game.hasJoined && !game.isFull) game,
  ];

  /// Games I host or joined.
  List<IndividualGame> get mine => <IndividualGame>[
    for (final IndividualGame game in games)
      if (game.hasJoined) game,
  ];

  IndividualGame? byId(String id) {
    for (final IndividualGame game in games) {
      if (game.id == id) return game;
    }
    return null;
  }

  @override
  List<Object?> get props => <Object?>[games, isLoading, loadError, busyId];
}

/// The actions answer with an error message, or null when they worked.
class IndividualGamesCubit extends Cubit<IndividualGamesState> {
  IndividualGamesCubit(this._repository) : super(const IndividualGamesState());

  final IndividualGameRepository _repository;

  bool get isPreview => _repository.isPreview;

  Future<void> load() async {
    emit(IndividualGamesState(games: state.games));
    final Either<AppException, List<IndividualGame>> result = await _repository
        .getGames();
    if (isClosed) return;
    emit(
      result.fold(
        (AppException failure) => IndividualGamesState(
          games: state.games,
          isLoading: false,
          loadError: failure.errorMessage,
        ),
        (List<IndividualGame> games) => _with(games),
      ),
    );
  }

  Future<String?> join(String id, {PlayerPosition? position}) =>
      _replace(id, () => _repository.join(id, position: position));

  Future<String?> leave(String id) => _replace(id, () => _repository.leave(id));

  Future<String?> post(IndividualGameDraft draft) async {
    final Either<AppException, IndividualGame> result = await _repository.post(
      draft,
    );
    if (isClosed) return null;
    return result.fold((AppException failure) => failure.errorMessage, (
      IndividualGame game,
    ) {
      emit(_with(<IndividualGame>[game, ...state.games]));
      return null;
    });
  }

  Future<String?> cancel(String id) async {
    if (state.busyId.isNotEmpty) return null;
    emit(_with(state.games, busyId: id));
    final Either<AppException, Unit> result = await _repository.cancel(id);
    if (isClosed) return null;
    return result.fold(
      (AppException failure) {
        emit(_with(state.games));
        return failure.errorMessage;
      },
      (_) {
        emit(
          _with(<IndividualGame>[
            for (final IndividualGame game in state.games)
              if (game.id != id) game,
          ]),
        );
        return null;
      },
    );
  }

  Future<String?> _replace(
    String id,
    Future<Either<AppException, IndividualGame>> Function() call,
  ) async {
    if (state.busyId.isNotEmpty) return null;
    emit(_with(state.games, busyId: id));
    final Either<AppException, IndividualGame> result = await call();
    if (isClosed) return null;
    return result.fold(
      (AppException failure) {
        emit(_with(state.games));
        return failure.errorMessage;
      },
      (IndividualGame updated) {
        emit(
          _with(<IndividualGame>[
            for (final IndividualGame game in state.games)
              if (game.id == id) updated else game,
          ]),
        );
        return null;
      },
    );
  }

  static IndividualGamesState _with(
    List<IndividualGame> games, {
    String busyId = '',
  }) => IndividualGamesState(
    games: <IndividualGame>[...games]
      ..sort(
        (IndividualGame a, IndividualGame b) =>
            a.startsAt.compareTo(b.startsAt),
      ),
    isLoading: false,
    busyId: busyId,
  );
}
