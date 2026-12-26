import 'package:dartz/dartz.dart';
import 'package:hamro_futsal/core/helper/exception_helper.dart';
import 'package:hamro_futsal/features/opponent_match/data/model/individual_game_model.dart';
import 'package:hamro_futsal/features/opponent_match/data/model/opponent_match_model.dart';

/// Games people join one by one. The screens only know this interface, so the
/// server is connected by writing one class that implements it.
abstract class IndividualGameRepository {
  /// True while nothing leaves the phone; the screens then say so.
  bool get isPreview;

  Future<Either<AppException, List<IndividualGame>>> getGames();

  Future<Either<AppException, IndividualGame>> join(
    String id, {
    PlayerPosition? position,
  });

  Future<Either<AppException, IndividualGame>> leave(String id);

  Future<Either<AppException, IndividualGame>> post(IndividualGameDraft draft);

  Future<Either<AppException, Unit>> cancel(String id);
}
