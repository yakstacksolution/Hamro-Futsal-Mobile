import 'package:flutter/material.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/bookings_phone_style.dart';
import 'package:hamro_futsal/core/theme/app_colors.dart';
import 'package:hamro_futsal/core/theme/futsal_theme.dart';
import 'package:hamro_futsal/core/utils/app_utils.dart';
import 'package:hamro_futsal/core/utils/dimens.dart';
import 'package:hamro_futsal/core/validation/app_validators.dart';
import 'package:hamro_futsal/core/widgets/custom_button.dart';
import 'package:hamro_futsal/core/widgets/custom_text_field.dart';
import 'package:hamro_futsal/features/opponent_match/data/model/opponent_match_model.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';

class OpponentSheetShell extends StatelessWidget {
  const OpponentSheetShell({
    super.key,
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final maxSheetHeight = MediaQuery.sizeOf(context).height * .86;

    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxSheetHeight),
        child: Container(
          decoration: BoxDecoration(
            color: BookingsColors.surface,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(AppDimens.radiusX24),
            ),
          ),
          padding: AppUtils().getPadding(
            left: AppDimens.paddingX20,
            top: AppDimens.paddingX14,
            right: AppDimens.paddingX20,
            bottom: AppDimens.paddingX36,
          ),
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: AppDimens.sizeX36,
                    height: AppDimens.sizeX3,
                    margin: AppUtils().getMargin(bottom: AppDimens.paddingX20),
                    decoration: BoxDecoration(
                      color: BookingsColors.cardBorder,
                      borderRadius: BorderRadius.circular(AppDimens.radiusX2),
                    ),
                  ),
                ),
                Text(
                  title,
                  style: FutsalTheme.getTextTheme(context).bodyTextLarge
                      ?.copyWith(
                        fontSize: AppDimens.fontBodyTextLarge,
                        fontWeight: FontWeight.w700,
                        color: BookingsColors.ink,
                      ),
                ),
                const SizedBox(height: AppDimens.sizeX16),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class VenuePickerSheet extends StatelessWidget {
  const VenuePickerSheet({
    super.key,
    required this.venues,
    required this.selected,
    required this.onSelect,
  });

  final List<String> venues;
  final String? selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final textTheme = FutsalTheme.getTextTheme(context);
    return OpponentSheetShell(
      title: StringConstants.chooseVenue,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: venues.map((v) {
          final active = v == selected;
          return Padding(
            padding: const EdgeInsets.only(bottom: AppDimens.paddingX8),
            child: Material(
              color: active
                  ? LightColor.secondaryColor.withValues(alpha: 0.08)
                  : BookingsColors.page,
              borderRadius: BorderRadius.circular(AppDimens.radiusX12),
              child: InkWell(
                borderRadius: BorderRadius.circular(AppDimens.radiusX12),
                onTap: () => onSelect(v),
                child: Container(
                  padding: AppUtils().getPadding(
                    symmetricHorizontal: AppDimens.paddingX14,
                    symmetricVertical: AppDimens.paddingX14,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppDimens.radiusX12),
                    border: Border.all(
                      color: active
                          ? LightColor.secondaryColor.withValues(alpha: 0.35)
                          : BookingsColors.cardBorder,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 18,
                        color: active
                            ? LightColor.secondaryColor
                            : BookingsColors.muted,
                      ),
                      const SizedBox(width: AppDimens.paddingX12),
                      Expanded(
                        child: Text(
                          v,
                          style: textTheme.bodyTextMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: BookingsColors.ink,
                          ),
                        ),
                      ),
                      if (active)
                        const Icon(
                          Icons.check_circle_rounded,
                          size: 18,
                          color: LightColor.secondaryColor,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class CreateTeamSheet extends StatefulWidget {
  const CreateTeamSheet({
    super.key,
    required this.onCreate,
    this.initialName,
    this.title,
    this.actionLabel,
    this.actionIcon = Icons.add_rounded,
  });

  final ValueChanged<String> onCreate;
  final String? initialName;
  final String? title;
  final String? actionLabel;
  final IconData actionIcon;

  @override
  State<CreateTeamSheet> createState() => _CreateTeamSheetState();
}

class _CreateTeamSheetState extends State<CreateTeamSheet> {
  late final _teamCtrl = TextEditingController(text: widget.initialName ?? '');

  @override
  void dispose() {
    _teamCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final trimmed = _teamCtrl.text.trim();
    final enabled = trimmed.isNotEmpty && trimmed != widget.initialName?.trim();
    return OpponentSheetShell(
      title: widget.title ?? StringConstants.createTeam,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SheetInput(
            controller: _teamCtrl,
            hint: StringConstants.teamName,
            icon: Icons.groups_2_outlined,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: AppDimens.sizeX20),
          CustomButton(
            text: widget.actionLabel ?? StringConstants.createTeam,
            icon: widget.actionIcon,
            minHeight: AppDimens.sizeX44,
            backgroundColor: LightColor.buttonColor,
            onPressed: enabled
                ? () {
                    final name = _teamCtrl.text.trim();
                    if (name.isEmpty) return;
                    widget.onCreate(name);
                  }
                : null,
          ),
        ],
      ),
    );
  }
}

class AddPlayerSheet extends StatefulWidget {
  const AddPlayerSheet({
    super.key,
    required this.teamName,
    required this.positions,
    required this.onAdd,
    this.initialPlayer,
  });

  final String teamName;

  final List<PlayerPositionModel> positions;
  final ValueChanged<PlayerModel> onAdd;

  final PlayerModel? initialPlayer;

  @override
  State<AddPlayerSheet> createState() => _AddPlayerSheetState();
}

class _AddPlayerSheetState extends State<AddPlayerSheet> {
  late final _nameCtrl = TextEditingController(
    text: widget.initialPlayer?.name ?? '',
  );
  late final _emailCtrl = TextEditingController(
    text: widget.initialPlayer?.email ?? '',
  );
  PlayerPositionModel? _position;

  bool get _isEdit => widget.initialPlayer != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialPlayer;
    if (initial == null) return;
    // Preselect the member's current position — by API row id first, then by
    // name (covers the static fallback list, which has no ids).
    final String currentName = initial.positionName.trim().isNotEmpty
        ? initial.positionName.trim()
        : initial.position.label;
    for (final p in widget.positions) {
      final bool sameId = p.id.isNotEmpty && p.id == initial.positionId.trim();
      if (sameId || p.name.toLowerCase() == currentName.toLowerCase()) {
        _position = p;
        break;
      }
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  String? get _emailError {
    final String text = _emailCtrl.text.trim();
    if (text.isEmpty) return null;
    return AppValidators.email(text);
  }

  bool get _canSubmit =>
      _nameCtrl.text.trim().isNotEmpty &&
      _position != null &&
      _emailError == null;

  @override
  Widget build(BuildContext context) {
    return OpponentSheetShell(
      title: _isEdit ? StringConstants.editPlayer : StringConstants.addPlayer,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SheetInput(
            controller: _nameCtrl,
            hint: StringConstants.playerNameHint,
            icon: Icons.person_outline_rounded,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: AppDimens.sizeX12),
          _SheetInput(
            controller: _emailCtrl,
            hint: StringConstants.playerEmailHint,
            icon: Icons.mail_outline_rounded,
            keyboardType: TextInputType.emailAddress,
            // Addresses are never capitalised, unlike the name above.
            textCapitalization: TextCapitalization.none,
            errorText: _emailError,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: AppDimens.sizeX14),
          Text(
            StringConstants.positionInTeam(widget.teamName),
            style: FutsalTheme.getTextTheme(context).bodyTextSmall?.copyWith(
              color: BookingsColors.muted,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppDimens.sizeX8),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: AppDimens.sizeX8,
            crossAxisSpacing: AppDimens.sizeX8,
            childAspectRatio: 3.2,
            children: widget.positions.map((p) {
              final active = _position == p;
              final textTheme = FutsalTheme.getTextTheme(context);
              return GestureDetector(
                onTap: () => setState(() => _position = p),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: active
                        ? LightColor.secondaryColor
                        : BookingsColors.page,
                    borderRadius: BorderRadius.circular(AppDimens.radiusX10),
                    border: Border.all(
                      color: active
                          ? LightColor.secondaryColor
                          : BookingsColors.cardBorder,
                    ),
                  ),
                  child: Text(
                    p.name,
                    style: textTheme.bodyTextSmall?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: active
                          ? LightColor.inverseTextColor
                          : BookingsColors.muted,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: AppDimens.sizeX20),
          CustomButton(
            text: _isEdit
                ? StringConstants.saveChangesTitle
                : StringConstants.addPlayer,
            icon: _isEdit ? Icons.check_rounded : Icons.person_add_outlined,
            minHeight: AppDimens.sizeX44,
            backgroundColor: LightColor.buttonColor,
            onPressed: _canSubmit
                ? () {
                    final name = _nameCtrl.text.trim();
                    final position = _position;
                    if (name.isEmpty || position == null) return;
                    widget.onAdd(
                      PlayerModel(
                        // Editing keeps the member id so the update hits
                        // the right `members/{member}/update` row.
                        id: widget.initialPlayer?.id ?? '',
                        name: name,
                        email: _emailCtrl.text.trim(),
                        // Local display enum; the API row id is what gets stored.
                        position: PlayerPositionX.fromAny(position.name),
                        positionName: position.name,
                        positionId: position.id,
                      ),
                    );
                  }
                : null,
          ),
        ],
      ),
    );
  }
}

class _SheetInput extends StatelessWidget {
  const _SheetInput({
    required this.controller,
    required this.hint,
    required this.icon,
    this.onChanged,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.words,
    this.errorText,
  });

  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final ValueChanged<String>? onChanged;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;

  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomTextField(
          controller: controller,
          labelText: hint,
          hintText: hint,
          icon: icon,
          onChanged: onChanged,
          keyboardType: keyboardType,
          textCapitalization: textCapitalization,
          textInputAction: TextInputAction.done,
          isRequired: false,
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          alignment: Alignment.topLeft,
          child: errorText == null
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.only(
                    top: AppDimens.paddingX4,
                    left: AppDimens.paddingX4,
                  ),
                  child: Text(
                    errorText!,
                    style: FutsalTheme.getTextTheme(context).bodyTextSmall
                        ?.copyWith(
                          color: LightColor.redColor,
                          fontSize: AppDimens.fontBodySubTitle,
                        ),
                  ),
                ),
        ),
      ],
    );
  }
}

/// The whole feature in two short lists: joining a match, and posting one.
class OpponentHowItWorksSheet extends StatelessWidget {
  const OpponentHowItWorksSheet({super.key, this.individual = false});

  /// About joining alone rather than with a team.
  final bool individual;

  static Future<void> show(BuildContext context, {bool individual = false}) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: LightColor.transparentColor,
        builder: (_) => OpponentHowItWorksSheet(individual: individual),
      );

  @override
  Widget build(BuildContext context) {
    final textTheme = FutsalTheme.getTextTheme(context);
    Widget section(String title, List<String> steps) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          title,
          style: textTheme.bodyTextMedium?.copyWith(
            color: BookingsColors.ink,
            fontWeight: FontWeight.w700,
          ),
        ),
        for (final (int i, String step) in steps.indexed)
          Padding(
            padding: const EdgeInsets.only(top: AppDimens.paddingX10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SizedBox(
                  width: AppDimens.sizeX24,
                  child: Text(
                    '${i + 1}.',
                    style: textTheme.bodyTextMedium?.copyWith(
                      color: LightColor.secondaryColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    step,
                    style: textTheme.bodyTextMedium?.copyWith(
                      color: BookingsColors.muted,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
    return OpponentSheetShell(
      title: StringConstants.howItWorks,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (individual)
            section(StringConstants.soloJoinGame, <String>[
              StringConstants.soloHowJoin1,
              StringConstants.soloHowJoin2,
              StringConstants.soloHowJoin3,
            ])
          else
            section(StringConstants.joinAMatch, <String>[
              StringConstants.joinMatchStep1,
              StringConstants.joinMatchStep2,
              StringConstants.joinMatchStep3,
            ]),
          const SizedBox(height: AppDimens.paddingX24),
          if (individual)
            section(StringConstants.soloHostGame, <String>[
              StringConstants.soloHowHost1,
              StringConstants.soloHowHost2,
              StringConstants.soloHowHost3,
            ])
          else
            section(StringConstants.postYourOwnMatch, <String>[
              StringConstants.postMatchStep1,
              StringConstants.postMatchStep2,
              StringConstants.postMatchStep3,
            ]),
          const SizedBox(height: AppDimens.paddingX24),
          Text(
            StringConstants.payAtTheVenueNote,
            style: textTheme.bodyTextSmall?.copyWith(
              color: BookingsColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}
