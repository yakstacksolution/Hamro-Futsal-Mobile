import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hamro_futsal/features/public/data/model/public_option_model.dart';
import 'package:hamro_futsal/features/public/domain/usecase/get_court_options_use_case.dart';

enum VenueTypesStatus { loading, success, failure }

final class VenueTypesState extends Equatable {
  const VenueTypesState({
    this.status = VenueTypesStatus.loading,
    this.types = const <PublicOptionModel>[],
  });

  final VenueTypesStatus status;
  final List<PublicOptionModel> types;

  @override
  List<Object?> get props => <Object?>[status, types];
}

/// Venue types from `/api/venue-types`, for vendor onboarding, the home
/// page and the Filters page. [VenueTypesCubit.mine] holds only the types of
/// the signed-in vendor's own venues, for filtering their bookings.
class VenueTypesCubit extends Cubit<VenueTypesState> {
  VenueTypesCubit(this._useCase)
    : _mineOnly = false,
      super(const VenueTypesState());

  VenueTypesCubit.mine(this._useCase)
    : _mineOnly = true,
      super(const VenueTypesState());

  final GetCourtOptionsUseCase _useCase;
  final bool _mineOnly;
  bool _isFetching = false;

  /// Fetches the types. Ones already loaded stay up while refreshing, and
  /// survive a refresh that fails.
  Future<void> load() async {
    if (_isFetching) return;
    _isFetching = true;
    final VenueTypesState previous = state;
    if (previous.types.isEmpty) emit(const VenueTypesState());
    final result = _mineOnly
        ? await _useCase.getMyVenueTypes()
        : await _useCase.getVenueTypes();
    _isFetching = false;
    if (isClosed) return;
    emit(
      result.fold(
        (_) => previous.types.isNotEmpty
            ? previous
            : const VenueTypesState(status: VenueTypesStatus.failure),
        (List<PublicOptionModel> types) => VenueTypesState(
          status: VenueTypesStatus.success,
          types: types
              .where(
                (PublicOptionModel type) =>
                    type.idAsInt != null && type.name.isNotEmpty,
              )
              .toList(growable: false),
        ),
      ),
    );
  }
}
