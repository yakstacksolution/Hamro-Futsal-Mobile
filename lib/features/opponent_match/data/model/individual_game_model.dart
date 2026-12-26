import 'package:equatable/equatable.dart';
import 'package:hamro_futsal/features/opponent_match/data/model/opponent_match_model.dart';

/// Who pays for the court of a game people join one by one.
enum IndividualCostRule { everyone, host }

class IndividualPlayer extends Equatable {
  const IndividualPlayer({
    required this.name,
    this.position,
    this.isHost = false,
    this.isMe = false,
  });

  final String name;

  /// Null when the player is happy to play anywhere.
  final PlayerPosition? position;
  final bool isHost;
  final bool isMe;

  @override
  List<Object?> get props => <Object?>[name, position, isHost, isMe];
}

/// A game that people join on their own, without a team.
class IndividualGame extends Equatable {
  const IndividualGame({
    required this.id,
    required this.startsAt,
    required this.slot,
    required this.venue,
    required this.format,
    required this.level,
    required this.totalPlayers,
    required this.players,
    this.friendsWithHost = 0,
    this.wantedPositions = const <PlayerPosition>[],
    this.courtFee = 0,
    this.costRule = IndividualCostRule.everyone,
    this.note = '',
    this.conversationId = 0,
  });

  final String id;
  final DateTime startsAt;

  /// "6:00 PM – 7:00 PM".
  final String slot;
  final String venue;
  final String format;
  final String level;

  /// Everyone on the court, the host included.
  final int totalPlayers;
  final List<IndividualPlayer> players;

  /// Places the host filled with people who are not on the app.
  final int friendsWithHost;

  /// Empty when any position is welcome.
  final List<PlayerPosition> wantedPositions;
  final int courtFee;
  final IndividualCostRule costRule;
  final String note;

  /// The game's group chat; 0 until the server has opened one.
  final int conversationId;

  int get joinedCount =>
      (players.length + friendsWithHost).clamp(0, totalPlayers);
  int get spotsLeft => totalPlayers - joinedCount;
  bool get isFull => spotsLeft == 0;

  IndividualPlayer? get _me {
    for (final IndividualPlayer player in players) {
      if (player.isMe) return player;
    }
    return null;
  }

  bool get isMine => _me?.isHost ?? false;
  bool get hasJoined => _me != null;

  String get hostName {
    for (final IndividualPlayer player in players) {
      if (player.isHost) return player.name;
    }
    return '';
  }

  /// What a joining player pays at the venue, rounded up to a whole rupee.
  int get pricePerPlayer =>
      costRule == IndividualCostRule.host || totalPlayers <= 0
      ? 0
      : (courtFee / totalPlayers).ceil();

  IndividualGame copyWith({
    List<IndividualPlayer>? players,
    int? conversationId,
  }) => IndividualGame(
    id: id,
    startsAt: startsAt,
    slot: slot,
    venue: venue,
    format: format,
    level: level,
    totalPlayers: totalPlayers,
    players: players ?? this.players,
    friendsWithHost: friendsWithHost,
    wantedPositions: wantedPositions,
    courtFee: courtFee,
    costRule: costRule,
    note: note,
    conversationId: conversationId ?? this.conversationId,
  );

  @override
  List<Object?> get props => <Object?>[
    id,
    startsAt,
    slot,
    venue,
    format,
    level,
    totalPlayers,
    players,
    friendsWithHost,
    wantedPositions,
    courtFee,
    costRule,
    note,
    conversationId,
  ];
}

/// What the host fills in; the server gives it an id.
class IndividualGameDraft {
  const IndividualGameDraft({
    required this.startsAt,
    required this.slot,
    required this.venue,
    required this.format,
    required this.level,
    required this.totalPlayers,
    required this.openSpots,
    required this.wantedPositions,
    required this.courtFee,
    required this.costRule,
    required this.note,
  });

  final DateTime startsAt;
  final String slot;
  final String venue;
  final String format;
  final String level;
  final int totalPlayers;
  final int openSpots;
  final List<PlayerPosition> wantedPositions;
  final int courtFee;
  final IndividualCostRule costRule;
  final String note;
}
