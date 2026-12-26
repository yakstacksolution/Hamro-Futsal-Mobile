import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart' show TimeOfDay;
import 'package:hamro_futsal/core/helper/exception_helper.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';
import 'package:hamro_futsal/features/opponent_match/data/model/individual_game_model.dart';
import 'package:hamro_futsal/features/opponent_match/data/model/opponent_match_model.dart';
import 'package:hamro_futsal/features/opponent_match/domain/repository/individual_game_repository.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/utils/opponent_ui_utils.dart';

/// Individual games are off for now: their tab shows a "coming soon" page.
/// Set this to true once a real [IndividualGameRepository] is in place, and
/// the whole section (list, details, joining, hosting) is back.
const bool kIndividualGamesEnabled = false;

/// Sample games kept in memory, to try the screens with. Nothing is sent.
class PreviewIndividualGameRepository implements IndividualGameRepository {
  PreviewIndividualGameRepository({DateTime? now})
    : _games = _samples(now ?? DateTime.now());

  /// One copy for the whole run, so a joined game is still joined on return.
  static final PreviewIndividualGameRepository instance =
      PreviewIndividualGameRepository();

  final List<IndividualGame> _games;
  int _nextId = 100;

  @override
  bool get isPreview => true;

  @override
  Future<Either<AppException, List<IndividualGame>>> getGames() async =>
      right(List<IndividualGame>.unmodifiable(_games));

  @override
  Future<Either<AppException, IndividualGame>> join(
    String id, {
    PlayerPosition? position,
  }) async => _change(id, (IndividualGame game) {
    if (game.hasJoined || game.isFull) return null;
    return game.copyWith(
      players: <IndividualPlayer>[
        ...game.players,
        IndividualPlayer(
          name: StringConstants.soloYou,
          position: position,
          isMe: true,
        ),
      ],
    );
  });

  @override
  Future<Either<AppException, IndividualGame>> leave(String id) async =>
      _change(
        id,
        (IndividualGame game) => game.isMine
            ? null
            : game.copyWith(
                players: <IndividualPlayer>[
                  for (final IndividualPlayer player in game.players)
                    if (!player.isMe) player,
                ],
              ),
      );

  @override
  Future<Either<AppException, IndividualGame>> post(
    IndividualGameDraft draft,
  ) async {
    final IndividualGame game = IndividualGame(
      id: 'preview-${_nextId++}',
      startsAt: draft.startsAt,
      slot: draft.slot,
      venue: draft.venue,
      format: draft.format,
      level: draft.level,
      totalPlayers: draft.totalPlayers,
      players: <IndividualPlayer>[
        IndividualPlayer(
          name: StringConstants.soloYou,
          isHost: true,
          isMe: true,
        ),
      ],
      friendsWithHost: draft.totalPlayers - draft.openSpots - 1,
      wantedPositions: draft.wantedPositions,
      courtFee: draft.courtFee,
      costRule: draft.costRule,
      note: draft.note,
    );
    _games.insert(0, game);
    return right(game);
  }

  @override
  Future<Either<AppException, Unit>> cancel(String id) async {
    _games.removeWhere((IndividualGame game) => game.id == id && game.isMine);
    return right(unit);
  }

  Either<AppException, IndividualGame> _change(
    String id,
    IndividualGame? Function(IndividualGame game) change,
  ) {
    final int index = _games.indexWhere((IndividualGame g) => g.id == id);
    final IndividualGame? next = index < 0 ? null : change(_games[index]);
    if (next == null) {
      return left(
        DefaultException(
          errorMessage: StringConstants.soloGameNotAvailable,
          statusCode: 409,
        ),
      );
    }
    _games[index] = next;
    return right(next);
  }

  static List<IndividualGame> _samples(DateTime now) {
    DateTime at(int days, int hour) =>
        DateTime(now.year, now.month, now.day + days, hour);
    IndividualGame game(
      String id, {
      required int days,
      required int hour,
      required String venue,
      required String format,
      required String level,
      required int total,
      required int fee,
      required List<(String, PlayerPosition?)> players,
      List<PlayerPosition> wanted = const <PlayerPosition>[],
      IndividualCostRule rule = IndividualCostRule.everyone,
      String note = '',
    }) => IndividualGame(
      id: id,
      startsAt: at(days, hour),
      slot: OpponentFmt.slot(TimeOfDay(hour: hour, minute: 0)),
      venue: venue,
      format: format,
      level: level,
      totalPlayers: total,
      courtFee: fee,
      costRule: rule,
      note: note,
      wantedPositions: wanted,
      players: <IndividualPlayer>[
        for (final (int i, (String, PlayerPosition?) p) in players.indexed)
          IndividualPlayer(name: p.$1, position: p.$2, isHost: i == 0),
      ],
    );
    return <IndividualGame>[
      game(
        'preview-1',
        days: 1,
        hour: 18,
        venue: 'Sample Arena, Court A',
        format: '5v5',
        level: 'Intermediate',
        total: 10,
        fee: 1500,
        wanted: const <PlayerPosition>[
          PlayerPosition.goalkeeper,
          PlayerPosition.defender,
        ],
        note: 'Friendly game after work. Bring a dark and a light shirt.',
        players: const <(String, PlayerPosition?)>[
          ('Sample host', PlayerPosition.midfielder),
          ('Player 2', PlayerPosition.forward),
          ('Player 3', PlayerPosition.forward),
          ('Player 4', PlayerPosition.defender),
          ('Player 5', null),
          ('Player 6', PlayerPosition.midfielder),
          ('Player 7', PlayerPosition.defender),
        ],
      ),
      game(
        'preview-2',
        days: 2,
        hour: 7,
        venue: 'Sample Futsal Park, Court 2',
        format: '6v6',
        level: 'Beginner',
        total: 12,
        fee: 1800,
        rule: IndividualCostRule.host,
        players: const <(String, PlayerPosition?)>[
          ('Sample host', PlayerPosition.goalkeeper),
          ('Player 2', PlayerPosition.defender),
          ('Player 3', null),
          ('Player 4', PlayerPosition.forward),
        ],
      ),
      game(
        'preview-3',
        days: 3,
        hour: 19,
        venue: 'Sample Indoor, Court 1',
        format: '5v5',
        level: 'Advanced',
        total: 10,
        fee: 2000,
        wanted: const <PlayerPosition>[PlayerPosition.forward],
        players: const <(String, PlayerPosition?)>[
          ('Sample host', PlayerPosition.defender),
          ('Player 2', PlayerPosition.goalkeeper),
          ('Player 3', PlayerPosition.midfielder),
          ('Player 4', PlayerPosition.midfielder),
          ('Player 5', PlayerPosition.defender),
          ('Player 6', PlayerPosition.goalkeeper),
          ('Player 7', PlayerPosition.defender),
          ('Player 8', PlayerPosition.forward),
          ('Player 9', PlayerPosition.midfielder),
        ],
      ),
    ];
  }
}
