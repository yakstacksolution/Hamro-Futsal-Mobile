import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hamro_futsal/core/theme/app_colors.dart';
import 'package:hamro_futsal/core/theme/futsal_theme.dart';
import 'package:hamro_futsal/core/utils/dimens.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';
import 'package:hamro_futsal/core/widgets/custom_dropdown_field.dart';
import 'package:hamro_futsal/features/public/data/model/public_option_model.dart';
import 'package:hamro_futsal/features/public/data/repositories/public_repository_impl.dart';
import 'package:hamro_futsal/features/public/domain/usecase/get_court_options_use_case.dart';
import 'package:hamro_futsal/features/public/presentation/bloc/venue_types/venue_types_cubit.dart';

/// Venue type picker, filled from `/api/venue-types`.
class VenueTypeDropdown extends StatelessWidget {
  const VenueTypeDropdown({
    super.key,
    required this.selectedId,
    required this.onChanged,
    this.selectedName = '',
    this.readOnly = false,
    this.useCase,
  });

  final int? selectedId;

  /// The saved type's name, so it still shows while the list is loading, when
  /// it failed to load, or when the type is no longer offered.
  final String selectedName;

  /// Approved venues keep their type: shown, but not changeable.
  final bool readOnly;
  final void Function(int id, String name) onChanged;
  final GetCourtOptionsUseCase? useCase;

  @override
  Widget build(BuildContext context) {
    // Locked, the list is only worth fetching to name an unnamed type.
    final bool needsList =
        !readOnly || (selectedId != null && selectedName.isEmpty);
    return BlocProvider<VenueTypesCubit>(
      key: ValueKey<bool>(needsList),
      create: (_) {
        final VenueTypesCubit cubit = VenueTypesCubit(
          useCase ?? GetCourtOptionsUseCase(PublicRepositoryImpl()),
        );
        if (needsList) cubit.load();
        return cubit;
      },
      child: BlocBuilder<VenueTypesCubit, VenueTypesState>(
        builder: (BuildContext context, VenueTypesState state) {
          final bool failed = state.status == VenueTypesStatus.failure;
          final int? savedId = selectedId;
          final Map<int, String> names = <int, String>{
            for (final PublicOptionModel type in state.types)
              type.idAsInt!: type.name,
          };
          if (savedId != null && selectedName.isNotEmpty) {
            names.putIfAbsent(savedId, () => selectedName);
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              CustomDropdownField<int>(
                labelText: StringConstants.venueType,
                icon: readOnly
                    ? Icons.lock_outline_rounded
                    : Icons.category_outlined,
                enabled: !readOnly,
                hintText: switch (state.status) {
                  _ when !needsList => '—',
                  VenueTypesStatus.loading => StringConstants.loadingVenueTypes,
                  VenueTypesStatus.failure =>
                    StringConstants.couldNotLoadVenueTypes,
                  VenueTypesStatus.success => StringConstants.selectVenueType,
                },
                initialValue: selectedId,
                items: <DropdownMenuItem<int>>[
                  for (final MapEntry<int, String> type in names.entries)
                    DropdownMenuItem<int>(
                      value: type.key,
                      child: Text(type.value),
                    ),
                ],
                onChanged: (int? id) {
                  if (id != null) onChanged(id, names[id] ?? '');
                },
              ),
              if (readOnly)
                Padding(
                  padding: const EdgeInsets.only(top: AppDimens.paddingX4),
                  child: Text(
                    StringConstants.venueTypeLockedAfterApproval,
                    style: FutsalTheme.getTextTheme(context).bodyTextSmall
                        ?.copyWith(color: LightColor.secondaryTextColor),
                  ),
                ),
              if (failed)
                TextButton.icon(
                  onPressed: context.read<VenueTypesCubit>().load,
                  icon: const Icon(Icons.refresh_rounded),
                  label: Text(StringConstants.retry),
                ),
            ],
          );
        },
      ),
    );
  }
}
