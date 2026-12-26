import 'package:hamro_futsal/features/bookings/presentation/widgets/bookings_phone_style.dart';
import 'package:hamro_futsal/core/utils/bloc_safe_add.dart';
import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hamro_futsal/core/routers/app_router_params.dart';
import 'package:hamro_futsal/core/theme/app_colors.dart';
import 'package:hamro_futsal/core/theme/futsal_theme.dart';
import 'package:hamro_futsal/core/utils/app_utils.dart';
import 'package:hamro_futsal/core/utils/dimens.dart';
import 'package:hamro_futsal/core/utils/responsive.dart';
import 'package:hamro_futsal/core/widgets/acknowledge_sheet.dart';
import 'package:hamro_futsal/core/widgets/custom_app_bar.dart';
import 'package:hamro_futsal/core/widgets/custom_button.dart';
import 'package:hamro_futsal/core/widgets/custom_date_picker.dart';
import 'package:hamro_futsal/core/widgets/custom_text_field.dart';
import 'package:hamro_futsal/core/widgets/custom_time_picker_bottom_sheet.dart';
import 'package:hamro_futsal/features/bookings/data/model/booking_model.dart';
import 'package:hamro_futsal/features/courts_details/presentation/page/court_details.dart';
import 'package:hamro_futsal/features/futsal_details/data/model/booking_draft.dart';
import 'package:hamro_futsal/features/futsal_details/data/model/booking_success_action.dart';
import 'package:hamro_futsal/features/futsal_details/data/model/slots_selection_route_args.dart';
import 'package:hamro_futsal/features/opponent_match/data/model/individual_game_model.dart';
import 'package:hamro_futsal/features/opponent_match/data/model/opponent_match_model.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/bloc/individual_games_cubit/individual_games_cubit.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/bloc/opponent_match_bloc/opponent_match_bloc.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/models/opponent_cost_split.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/utils/opponent_ui_utils.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/widgets/existing_booking_sheet.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/widgets/individual_game_widgets.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/widgets/opponent_common.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/widgets/opponent_cost_split_card.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/widgets/opponent_sheets.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';
import 'package:hamro_futsal/features/public/data/model/public_venue_model.dart';
import 'package:hamro_futsal/features/public/data/repositories/public_repository_impl.dart';
import 'package:hamro_futsal/features/public/domain/repository/public_repository.dart';
import 'package:hamro_futsal/features/public/domain/usecase/get_public_venues_use_case.dart';
import 'package:hamro_futsal/features/public/data/model/public_option_model.dart';
import 'package:hamro_futsal/features/opponent_match/data/model/opponent_match_step_request.dart';
import 'package:hamro_futsal/features/public/domain/usecase/get_court_options_use_case.dart';
import 'package:hamro_futsal/features/public/presentation/bloc/public_court_options/public_court_options_bloc.dart';
import 'package:hamro_futsal/features/public/presentation/bloc/public_venue/public_venue_bloc.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/widgets/venue_search_sheet.dart';

enum _VenuePlan { alreadyBooked, findAvailable }

enum _BookedSource { existingBooking, manual }

enum _Step { match, venue, cost, publish }

extension _StepX on _Step {
  String get title => switch (this) {
    _Step.match => StringConstants.teamAndMatch,
    _Step.venue => StringConstants.court,
    _Step.cost => StringConstants.costSplit,
    _Step.publish => StringConstants.publish,
  };

  String get hint => switch (this) {
    _Step.match => StringConstants.teamAndMatchSubtitle,
    _Step.venue => StringConstants.attachTheCourtBooking,
    _Step.cost => StringConstants.whoPaysWhat,
    _Step.publish => StringConstants.reviewAndGoLive,
  };
}

const double _kWizardColumnMaxWidth = 760;

const double _kWizardTwoColumnMaxWidth = 1120;
const double _kWizardStepListWidth = 280;

class CreateOpponentRequestPage extends StatefulWidget {
  const CreateOpponentRequestPage({super.key, this.draft})
    : individualGames = null,
      optionsRepository = null;

  /// The same steps for a game people join one by one: players instead of a
  /// team, the same court step, and a price per player.
  const CreateOpponentRequestPage.individual({
    super.key,
    required IndividualGamesCubit games,
    @visibleForTesting this.optionsRepository,
  }) : draft = null,
       individualGames = games;

  final OpponentRequestModel? draft;

  /// Set only for a game people join one by one.
  final IndividualGamesCubit? individualGames;

  /// Where the match types come from; the server unless a test says otherwise.
  final PublicRepository? optionsRepository;

  @override
  State<CreateOpponentRequestPage> createState() =>
      _CreateOpponentRequestPageState();
}

class _CreateOpponentRequestPageState extends State<CreateOpponentRequestPage> {
  final _formKey = GlobalKey<FormState>();
  final _messageCtrl = TextEditingController(
    text: StringConstants.lookingForAFriendlyCompetitiveFutsalMatch,
  );
  final _venueNameCtrl = TextEditingController();
  final _venueLocationCtrl = TextEditingController();
  final _courtFeeCtrl = TextEditingController();
  late final PublicVenueBloc _publicVenueBloc;
  late final PublicCourtOptionsBloc _optionsBloc;

  StreamSubscription<PublicCourtOptionsState>? _optionsSub;

  _Step _step = _Step.match;

  Timer? _exitArmedTimer;

  bool get _exitArmed => _exitArmedTimer?.isActive ?? false;

  TeamModel? _team;

  /// Name of the team being created here, until the reloaded list has it.
  String? _pendingTeamName;

  /// Teams that existed before that, so the new one is told apart by id even
  /// when it shares a name.
  Set<String> _teamIdsBeforeCreate = const <String>{};

  PublicOptionModel? _format;

  OpponentLevelModel? _level;
  DateTime _date = DateTime.now();
  TimeOfDay _time = const TimeOfDay(hour: 18, minute: 0);
  _VenuePlan _venuePlan = _VenuePlan.alreadyBooked;
  _BookedSource _bookedSource = _BookedSource.existingBooking;

  TimeOfDay _externalStart = const TimeOfDay(hour: 18, minute: 0);
  TimeOfDay _externalEnd = const TimeOfDay(hour: 19, minute: 0);

  BookingModel? _existingBooking;

  PublicListingVenueModel? _preferredVenue;
  BookingDraft? _confirmedSlot;

  SplitMode _split = SplitMode.even;
  SplitBasis _basis = SplitBasis.teams;
  int _myPercent = 50;
  int _loserPercent = 70;
  bool _submitted = false;

  bool get _individual => widget.individualGames != null;

  /// Null until the host changes it: everyone but the host.
  int? _openSpots;
  final Set<PlayerPosition> _wantedPositions = <PlayerPosition>{};
  IndividualCostRule _costRule = IndividualCostRule.everyone;
  bool _posting = false;

  /// Both sides of the match type: "5v5" is ten players.
  int get _totalPlayers {
    final PublicOptionModel? format = _resolveFormat(
      _optionsBloc.state.matchFormats,
    );
    final RegExpMatch? size = RegExp(r'\d+').firstMatch(format?.name ?? '');
    final int side = int.tryParse(size?.group(0) ?? '') ?? 5;
    return side.clamp(1, 11) * 2;
  }

  int get _spotsToFill =>
      (_openSpots ?? _totalPlayers - 1).clamp(1, _totalPlayers - 1);

  bool _draftApplied = false;

  int? _serverCourtFee;

  bool _editSheetOpen = false;

  final ValueNotifier<int> _editRevision = ValueNotifier<int>(0);

  bool _draftHydrated = false;

  @override
  void initState() {
    super.initState();
    if (_individual) _messageCtrl.clear();
    _publicVenueBloc = PublicVenueBloc(
      GetPublicVenuesUseCase(PublicRepositoryImpl()),
      perPage: 100,
    );
    _optionsBloc = PublicCourtOptionsBloc(
      GetCourtOptionsUseCase(
        widget.optionsRepository ?? PublicRepositoryImpl(),
      ),
    )..add(const FetchPublicMatchFormatsEvent());
    if (widget.draft != null) {
      _optionsSub = _optionsBloc.stream.listen((_) {
        if (!mounted) return;
        _applyDraftSelections(context.read<OpponentMatchBloc>().state);
      });
    }

    final OpponentRequestModel? draft = widget.draft;
    if (draft != null) {
      // The kickoff the match step captured; the venue step has not run on a
      // step-1 draft, so this is `preferred_date` + `preferred_time`.
      _date = draft.dateTime;
      _time = TimeOfDay(
        hour: draft.dateTime.hour,
        minute: draft.dateTime.minute,
      );
      _step = _stepFromMainStep(draft.mainStep);
    }

    // The id lives on the shared bloc, so a previous run of this wizard could
    // still be holding one. Seeding it here means opening the page either
    // starts a new request or, when resuming, patches the draft being
    // completed.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final OpponentMatchBloc bloc = context.read<OpponentMatchBloc>();
      bloc.add(ResetOpponentMatchStepEvent(draftRequestId: draft?.id ?? ''));
      // The list row is only a summary — refetch the request so the wizard
      // autofills from the server's authoritative copy.
      if (draft != null) bloc.add(LoadOpponentDraftEvent(draft.id));
      _applyDraftSelections(bloc.state);
    });
  }

  static T? _firstOrNull<T>(Iterable<T> items, bool Function(T) test) {
    for (final T item in items) {
      if (test(item)) return item;
    }
    return null;
  }

  _Step _stepFromMainStep(int mainStep) => switch (mainStep) {
    2 => _Step.venue,
    3 => _Step.cost,
    4 => _Step.publish,
    _ => _Step.match,
  };

  void _hydrateFromDraft(OpponentRequestModel draft) {
    // The kickoff the match step saved — not the booked slot, which `dateTime`
    // prefers and which the venue step owns. Only the booked-elsewhere branch
    // shows a date picker now, and it is seeded from this.
    final DateTime preferred = draft.preferredDateTime ?? draft.dateTime;
    _date = preferred;
    _time = TimeOfDay(hour: preferred.hour, minute: preferred.minute);
    _step = _stepFromMainStep(draft.mainStep);
    if (draft.message.isNotEmpty) _messageCtrl.text = draft.message;

    // The split rule the cost step saved, so resuming shows what was submitted
    // rather than the card's defaults.
    if (draft.splitType.isNotEmpty) {
      _split = draft.splitType.toLowerCase() == 'custom'
          ? SplitMode.custom
          : SplitMode.even;
      _basis = draft.splitBasis.toLowerCase() == 'result'
          ? SplitBasis.result
          : SplitBasis.teams;
      final int percent = draft.requestingTeamPercent;
      // A result-based rule may legitimately be 100 (loser pays it all), so
      // only the fixed per-side split rejects the extremes.
      if (percent > 0 && percent <= 100) {
        if (_basis == SplitBasis.result) {
          _loserPercent = percent;
        } else if (percent < 100) {
          _myPercent = percent;
        }
      }
    }

    final String source = draft.venueSource.toLowerCase();
    if (source.isEmpty) return;
    if (source == 'booking' || draft.venueBookingId.isNotEmpty) {
      _venuePlan = _VenuePlan.alreadyBooked;
      _bookedSource = _BookedSource.existingBooking;
      // The payload nests the whole booking, which is the same shape the
      // bookings list serves — so the selection is restored, not just its
      // branch, and the step is complete without re-picking.
      if (draft.venueBooking.isNotEmpty) {
        _existingBooking = BookingModel.fromJson(draft.venueBooking);
      }
      return;
    }
    _venuePlan = _VenuePlan.alreadyBooked;
    _bookedSource = _BookedSource.manual;
    // Only the venue name — the manual form has no court field, so joining the
    // court in would send it back as part of the venue's name.
    _venueNameCtrl.text = draft.venueName;
    _venueLocationCtrl.text = draft.venueAddress;
    if (draft.totalFee > 0) _courtFeeCtrl.text = draft.totalFee.toString();
    // The window the venue step saved, so re-submitting keeps it rather than
    // silently replacing it with this branch's defaults.
    final TimeOfDay? start = draft.venueStartTime == null
        ? null
        : _parseApiTime(draft.venueStartTime!);
    final TimeOfDay? end = draft.venueEndTime == null
        ? null
        : _parseApiTime(draft.venueEndTime!);
    if (start != null) _externalStart = start;
    if (end != null) _externalEnd = end;
    if (start != null && !_externalWindowValid) {
      _externalEnd = TimeOfDay(
        hour: (start.hour + 1) % 24,
        minute: start.minute,
      );
    }
    // The external branch's own date, when it differs from the preferred one.
    if (draft.dateTime != draft.preferredDateTime) _date = draft.dateTime;
  }

  void _syncServerCourtFee(OpponentMatchState state) {
    final int? fee = state.draftDetail?.totalFee;
    if (fee == null || fee <= 0 || fee == _serverCourtFee || !mounted) return;
    setState(() => _serverCourtFee = fee);
  }

  void _applyDraftSelections(OpponentMatchState state) {
    if (widget.draft == null || !mounted) return;
    // The fetched copy wins over the list row it was opened with.
    final OpponentRequestModel draft = state.draftDetail ?? widget.draft!;

    if (state.draftDetail != null && !_draftHydrated) {
      _draftHydrated = true;
      setState(() => _hydrateFromDraft(state.draftDetail!));
    }
    if (_draftApplied) return;

    final List<PublicOptionModel> formats = _optionsBloc.state.matchFormats;

    final TeamModel? team =
        _team ??
        _firstOrNull<TeamModel>(
          state.teams,
          (TeamModel t) => t.id == draft.requesterTeamId,
        );
    final PublicOptionModel? format =
        _format ??
        _firstOrNull<PublicOptionModel>(
          formats,
          (PublicOptionModel f) => f.id == draft.matchFormatId,
        );
    final OpponentLevelModel? level =
        _level ??
        _firstOrNull<OpponentLevelModel>(
          state.levels,
          (OpponentLevelModel l) => l.id == draft.opponentLevelId,
        );

    if (team == _team && format == _format && level == _level) return;

    setState(() {
      _team = team;
      _format = format;
      _level = level;
      // Every list that had something to match has now been consulted.
      _draftApplied =
          (team != null || state.teams.isNotEmpty) &&
          (format != null || formats.isNotEmpty) &&
          (level != null || state.levels.isNotEmpty);
    });
  }

  @override
  void setState(VoidCallback fn) {
    super.setState(fn);
    // Cheap and synchronous: an open edit sheet is rebuilt from the same state
    // the page just changed, so the two never disagree.
    _editRevision.value++;
  }

  @override
  void dispose() {
    _editRevision.dispose();
    _messageCtrl.dispose();
    _venueNameCtrl.dispose();
    _venueLocationCtrl.dispose();
    _courtFeeCtrl.dispose();
    _exitArmedTimer?.cancel();
    _optionsSub?.cancel();
    _publicVenueBloc.close();
    _optionsBloc.close();
    super.dispose();
  }

  // ───────────────────────────── derived state ─────────────────────────────

  int? get _enteredCourtFee => int.tryParse(_courtFeeCtrl.text.trim());

  int? get _resolvedCourtFee => _localCourtFee ?? _serverCourtFee;

  int? get _localCourtFee {
    if (_venuePlan == _VenuePlan.alreadyBooked) {
      return _bookedSource == _BookedSource.existingBooking
          ? _existingBooking?.bookingTotal.round()
          : _enteredCourtFee;
    }
    final BookingDraft? booking = _confirmedSlot;
    if (booking?.bookingTotal != null) return booking!.bookingTotal!.round();
    final double subtotal = booking?.subtotal ?? 0;
    return subtotal > 0 ? subtotal.round() : null;
  }

  String get _formatLabel => _format?.name ?? '';

  MatchFormat get _formatTier => MatchFormat.values.firstWhere(
    (MatchFormat f) => f.label.toLowerCase() == _formatLabel.toLowerCase(),
    orElse: () => MatchFormat.fiveASide,
  );

  OpponentCostSplit get _cost => OpponentCostSplit(
    format: _formatTier,
    split: _split,
    basis: _basis,
    myPercent: _myPercent,
    loserPercent: _loserPercent,
    playerCount: _team?.players.length ?? 0,
    // A real booked court's fee is the actual amount; the format table is only
    // the fallback while no venue has been settled.
    overrideCourtFee: _resolvedCourtFee,
  );

  DateTime get _kickoff {
    final BookingModel? booking = _existingBooking;
    if (_venuePlan == _VenuePlan.alreadyBooked &&
        _bookedSource == _BookedSource.existingBooking &&
        booking != null) {
      return _combine(booking.date, _parseApiTime(booking.startTime) ?? _time);
    }
    final BookingDraft? slot = _confirmedSlot;
    if (_venuePlan == _VenuePlan.findAvailable && slot != null) {
      return _bookingDateTime(slot);
    }
    // Booked elsewhere: the window the user typed is the kickoff.
    if (_venuePlan == _VenuePlan.alreadyBooked &&
        _bookedSource == _BookedSource.manual) {
      return _combine(_date, _externalStart);
    }
    return _combine(_date, _time);
  }

  String get _kickoffWhen => _slotLabel.isEmpty
      ? OpponentFmt.friendlyDateTime(_kickoff)
      : OpponentFmt.friendlyDate(_kickoff);

  String get _slotLabel {
    final BookingModel? booking = _existingBooking;
    if (_venuePlan == _VenuePlan.alreadyBooked &&
        _bookedSource == _BookedSource.existingBooking &&
        booking != null) {
      return booking.displayTimeRange;
    }
    final BookingDraft? slot = _confirmedSlot;
    if (_venuePlan == _VenuePlan.findAvailable && slot != null) {
      final String? end = slot.endTime?.trim();
      return end == null || end.isEmpty
          ? slot.selectedTime
          : '${slot.selectedTime} – $end';
    }
    if (_venuePlan == _VenuePlan.alreadyBooked &&
        _bookedSource == _BookedSource.manual) {
      return '${OpponentFmt.time(_externalStart)} – '
          '${OpponentFmt.time(_externalEnd)}';
    }
    return OpponentFmt.slot(_time);
  }

  String get _venueLabelText {
    if (_venuePlan == _VenuePlan.alreadyBooked) {
      if (_bookedSource == _BookedSource.existingBooking) {
        final BookingModel? booking = _existingBooking;
        if (booking == null) return '';
        return <String>[
          booking.courtName,
          booking.futsalName,
          booking.futsalAddress ?? '',
        ].where((s) => s.trim().isNotEmpty).join(', ');
      }
      return <String>[
        _venueNameCtrl.text.trim(),
        _venueLocationCtrl.text.trim(),
      ].where((s) => s.isNotEmpty).join(', ');
    }
    final PublicListingVenueModel? venue = _preferredVenue;
    final BookingDraft? slot = _confirmedSlot;
    if (venue == null || slot == null) return '';
    return _venueLabel(venue, courtName: slot.courtName);
  }

  static int _minutes(TimeOfDay time) => time.hour * 60 + time.minute;

  bool get _externalWindowValid =>
      _minutes(_externalEnd) > _minutes(_externalStart);

  bool get _venueSettled {
    if (_venuePlan == _VenuePlan.alreadyBooked) {
      if (_bookedSource == _BookedSource.existingBooking) {
        return _existingBooking != null;
      }
      return _venueNameCtrl.text.trim().isNotEmpty &&
          _venueLocationCtrl.text.trim().isNotEmpty &&
          (_enteredCourtFee ?? 0) > 0 &&
          _externalWindowValid;
    }
    return _preferredVenue?.id != null && _confirmedSlot != null;
  }

  String _stepTitle(_Step step) => !_individual
      ? step.title
      : switch (step) {
          _Step.match => StringConstants.soloGameAndPlayers,
          _Step.cost => StringConstants.soloWhoPays,
          _ => step.title,
        };

  bool _stepComplete(_Step step) => switch (step) {
    // The format needs a server id to be submittable, so a step whose lookup
    // has not landed yet is not complete even though a pill looks selected.
    _Step.match => (_individual || _team != null) && _selectedFormatId != null,
    _Step.venue => _venueSettled,
    _Step.cost => true,
    _Step.publish => true,
  };

  // ───────────────────────────── step handling ─────────────────────────────

  void _goTo(_Step step) {
    setState(() {
      _submitted = false;
      _step = step;
    });
  }

  Future<void> _next() async {
    if (_step == _Step.publish) {
      await _publish();
      return;
    }
    setState(() => _submitted = true);
    if (_step == _Step.venue &&
        _venuePlan == _VenuePlan.alreadyBooked &&
        _bookedSource == _BookedSource.manual &&
        !(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    if (!_stepComplete(_step)) {
      AppUtils().showSnackBar(context, MsgType.info, _stepHint(_step));
      return;
    }
    // A step advances only once its call succeeded. The wizard builds one
    // request on the server step by step, so moving on after a rejected save
    // would carry the user forward on answers the server never stored — and
    // every later step patches that same id, so they would all fail too.
    // The reason is already on screen; the step stays put so it can be fixed.
    // Step one opens the request (or patches the one it already opened).
    if (_step == _Step.match && !await _saveMatchStep()) return;
    // Step two attaches the venue to that id. Only the "already booked on this
    // platform" branch has an endpoint so far; the other branches still carry
    // their venue through to publish.
    if (_step == _Step.venue && !await _saveVenueStep()) return;
    // Step three replaces the split rule on that same id.
    if (_step == _Step.cost && !await _saveCostStep()) return;
    if (!mounted) return;

    HapticFeedback.selectionClick();
    _goTo(_Step.values[_step.index + 1]);
  }

  Future<bool> _saveMatchStep() async {
    // An individual game is sent whole when it is posted.
    if (_individual) return true;
    final OpponentMatchBloc bloc = context.read<OpponentMatchBloc>();
    final int? teamId = int.tryParse(_team?.id ?? '');
    final int? formatId = _selectedFormatId;
    final int? levelId = int.tryParse(
      _resolveLevel(_levelOptions(bloc.state)).id,
    );

    if (teamId == null || formatId == null || levelId == null) {
      AppUtils().showSnackBar(
        context,
        MsgType.error,
        StringConstants.someMatchDetailsStillLoading,
        key: 'opponent_match_step_ids',
      );
      return false;
    }

    bloc.addIfOpen(
      SaveOpponentMatchStepEvent(
        OpponentMatchStepRequest(
          teamId: teamId,
          matchFormatId: formatId,
          opponentLevelId: levelId,
        ),
      ),
    );

    final OpponentMatchState result = await bloc.stream.firstWhere(
      (OpponentMatchState s) =>
          s.matchStepStatus != OpponentMatchStatus.loading,
    );
    if (!mounted) return false;

    if (result.matchStepStatus == OpponentMatchStatus.failure) {
      AppUtils().showSnackBar(
        context,
        MsgType.error,
        result.matchStepError ?? StringConstants.somethingWentWrong,
        key: 'opponent_match_step_failed',
      );
      return false;
    }
    return true;
  }

  Future<bool> _saveVenueStep() async {
    // An individual game is sent whole when it is posted.
    if (_individual) return true;
    final OpponentVenueStepRequest? request = _venueStepRequest();
    if (request == null) return false;

    final OpponentMatchBloc bloc = context.read<OpponentMatchBloc>();
    bloc.addIfOpen(SaveOpponentVenueStepEvent(request));

    final OpponentMatchState result = await bloc.stream.firstWhere(
      (OpponentMatchState s) =>
          s.venueStepStatus != OpponentMatchStatus.loading,
    );
    if (!mounted) return false;

    if (result.venueStepStatus == OpponentMatchStatus.failure) {
      AppUtils().showSnackBar(
        context,
        MsgType.error,
        result.venueStepError ?? StringConstants.somethingWentWrong,
        key: 'opponent_venue_step_failed',
      );
      return false;
    }
    // Read the request back: the venue step is what settles the court fee, and
    // for a platform booking the server is the only one that knows it.
    if (result.draftRequestId.isNotEmpty) {
      bloc.addIfOpen(LoadOpponentDraftEvent(result.draftRequestId));
    }
    return true;
  }

  OpponentVenueStepRequest? _venueStepRequest() {
    if (_venuePlan == _VenuePlan.alreadyBooked) {
      if (_bookedSource == _BookedSource.existingBooking) {
        final BookingModel? booking = _existingBooking;
        return booking == null
            ? null
            : OpponentVenueStepRequest.existingBooking(booking.id);
      }
      // Booked elsewhere: the court is only known by what the user typed —
      // including the match date, which this branch picks itself.
      final String venueName = _venueNameCtrl.text.trim();
      if (venueName.isEmpty) return null;
      if (!_externalWindowValid) return null;
      return OpponentVenueStepRequest.external(
        venueName: venueName,
        courtName: '',
        address: _venueLocationCtrl.text.trim(),
        date: _date,
        // The match day this branch picked, which step one no longer asks for.
        preferredDate: _date,
        startTime: (hour: _externalStart.hour, minute: _externalStart.minute),
        endTime: (hour: _externalEnd.hour, minute: _externalEnd.minute),
        feeAmount: _enteredCourtFee ?? 0,
      );
    }

    // Find-available: once the slot is booked on this platform it has an id, so
    // it goes as a booking; before that it is described like an external court.
    final PublicListingVenueModel? venue = _preferredVenue;
    final BookingDraft? slot = _confirmedSlot;
    if (slot == null) return null;
    final int? bookingId = slot.bookingId;
    if (bookingId != null) {
      return OpponentVenueStepRequest.existingBooking(bookingId);
    }
    final TimeOfDay start =
        _parseApiTime(slot.apiTime ?? slot.selectedTime) ?? _time;
    // The server requires both ends of an external window, so an unstated end
    // becomes the usual one-hour slot rather than a 422.
    final TimeOfDay end =
        (slot.apiEndTime == null ? null : _parseApiTime(slot.apiEndTime!)) ??
        TimeOfDay(hour: (start.hour + 1) % 24, minute: start.minute);
    return OpponentVenueStepRequest.external(
      venueName: venue?.name ?? '',
      courtName: slot.courtName,
      address: venue?.address ?? '',
      date: slot.selectedDate,
      // Same payload shape, so the match day travels here too — the slot's own
      // date is the day being played.
      preferredDate: slot.selectedDate,
      startTime: (hour: start.hour, minute: start.minute),
      endTime: (hour: end.hour, minute: end.minute),
      feeAmount: _resolvedCourtFee ?? 0,
    );
  }

  Future<bool> _saveCostStep() async {
    // An individual game is sent whole when it is posted.
    if (_individual) return true;
    final OpponentMatchBloc bloc = context.read<OpponentMatchBloc>();
    bloc.add(SaveOpponentCostStepEvent(_costStepRequest()));

    final OpponentMatchState result = await bloc.stream.firstWhere(
      (OpponentMatchState s) => s.costStepStatus != OpponentMatchStatus.loading,
    );
    if (!mounted) return false;

    if (result.costStepStatus == OpponentMatchStatus.failure) {
      AppUtils().showSnackBar(
        context,
        MsgType.error,
        result.costStepError ?? StringConstants.somethingWentWrong,
        key: 'opponent_cost_step_failed',
      );
      return false;
    }
    return true;
  }

  OpponentCostStepRequest _costStepRequest() {
    if (_split == SplitMode.even) return const OpponentCostStepRequest.even();
    return _basis == SplitBasis.result
        ? OpponentCostStepRequest.custom(
            basis: OpponentSplitBasis.result,
            requestingTeamPercent: _loserPercent,
          )
        : OpponentCostStepRequest.custom(
            basis: OpponentSplitBasis.team,
            requestingTeamPercent: _myPercent,
          );
  }

  int? get _selectedFormatId {
    final PublicOptionModel? format = _resolveFormat(
      _optionsBloc.state.matchFormats,
    );
    return format == null ? null : int.tryParse(format.id);
  }

  void _back() {
    if (_step == _Step.match) {
      Navigator.of(context).pop();
      return;
    }
    _goTo(_Step.values[_step.index - 1]);
  }

  void _handleSystemBack() {
    if (_step != _Step.match) {
      _goTo(_Step.values[_step.index - 1]);
      return;
    }
    if (_exitArmed) {
      _exitArmedTimer?.cancel();
      Navigator.of(context).pop();
      return;
    }
    HapticFeedback.selectionClick();
    AppUtils().showSnackBar(
      context,
      MsgType.info,
      StringConstants.pressBackAgainToLeaveRequest,
      key: 'opponent_request_exit_hint',
    );
    // Only a press that follows this one closely counts as confirmation.
    _exitArmedTimer?.cancel();
    _exitArmedTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() {});
    });
    setState(() {});
  }

  String _stepHint(_Step step) => switch (step) {
    _Step.match =>
      !_individual && _team == null
          ? StringConstants.selectTheTeamThatWillPlay
          : StringConstants.pickAMatchTypeToContinue,
    _Step.venue =>
      _venuePlan != _VenuePlan.alreadyBooked
          ? StringConstants.pickVenueThenConfirmSlot
          : _bookedSource == _BookedSource.existingBooking
          ? StringConstants.selectBookingThatHostsMatch
          : !_externalWindowValid
          ? StringConstants.endTimeMustBeAfterStartTime
          : StringConstants.fillInExternalVenueDetails,
    _ => StringConstants.completeThisStepToContinue,
  };

  // ───────────────────────────── venue pickers ─────────────────────────────

  Future<void> _pickDate() async {
    final picked = await showCustomDatePicker(
      context,
      title: StringConstants.matchDate,
      initialDate: _date,
      minDate: DateTime.now().subtract(const Duration(days: 1)),
      maxDate: DateTime.now().add(const Duration(days: 180)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  void _selectVenuePlan(_VenuePlan plan) {
    setState(() {
      _venuePlan = plan;
      _submitted = false;
    });
    if (plan == _VenuePlan.findAvailable &&
        _publicVenueBloc.state.status == PublicVenueStatus.idle) {
      _publicVenueBloc.add(const FetchPublicVenuesEvent());
    }
  }

  void _selectBooked(_BookedSource source) {
    _selectVenuePlan(_VenuePlan.alreadyBooked);
    setState(() => _bookedSource = source);
  }

  void _openCreateTeamSheet() {
    if (_pendingTeamName != null) return;
    final bloc = context.read<OpponentMatchBloc>();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: LightColor.transparentColor,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: CreateTeamSheet(
          onCreate: (name) {
            Navigator.pop(ctx);
            if (!mounted) return;
            setState(() {
              _pendingTeamName = name;
              _teamIdsBeforeCreate = <String>{
                for (final TeamModel team in bloc.state.teams) team.id,
              };
            });
            // An older error must not read as this team failing.
            bloc.addIfOpen(const ClearOpponentMessagesEvent());
            bloc.addIfOpen(CreateTeamEvent(name));
          },
        ),
      ),
    );
  }

  /// Selects the team created from this page as soon as the list has it.
  void _onTeamCreated(OpponentMatchState state) {
    final String? name = _pendingTeamName;
    if (name == null) return;
    final String? error = state.errorMessage;
    if (error != null) {
      setState(() => _pendingTeamName = null);
      // Default key on purpose: the screen underneath reports the same error,
      // and sharing its key keeps that to one message.
      AppUtils().showSnackBar(context, MsgType.error, error);
      context.read<OpponentMatchBloc>().add(const ClearOpponentMessagesEvent());
      return;
    }
    final List<TeamModel> added = <TeamModel>[
      for (final TeamModel team in state.teams)
        if (!_teamIdsBeforeCreate.contains(team.id)) team,
    ];
    if (added.isEmpty) return;
    final TeamModel created =
        _firstOrNull<TeamModel>(
          added,
          (TeamModel t) =>
              t.name.trim().toLowerCase() == name.trim().toLowerCase(),
        ) ??
        added.first;
    setState(() {
      _pendingTeamName = null;
      _team = created;
    });
  }

  Future<void> _pickExistingBooking() async {
    final BookingModel? booking = await showExistingBookingSheet(context);
    if (booking == null || !mounted) return;
    setState(() {
      _existingBooking = booking;
      _date = booking.date;
      _time = _parseApiTime(booking.startTime) ?? _time;
    });
  }

  Future<void> _pickPreferredVenue() async {
    if (_publicVenueBloc.state.status == PublicVenueStatus.idle) {
      _publicVenueBloc.add(const FetchPublicVenuesEvent());
    }
    final PublicListingVenueModel? selected = await showVenueSearchSheet(
      context,
      bloc: _publicVenueBloc,
    );
    if (selected == null || !mounted) return;
    setState(() {
      _preferredVenue = selected;
      // A new venue invalidates the slot confirmed for the previous one.
      _confirmedSlot = null;
    });
  }

  Future<void> _confirmVenueBooking() async {
    final PublicListingVenueModel? venue = _preferredVenue;
    if (venue == null || venue.id == null) {
      AppUtils().showSnackBar(
        context,
        MsgType.info,
        StringConstants.selectBookableVenueFirst,
      );
      return;
    }
    HapticFeedback.mediumImpact();
    final BookingDraft? booking = await context.pushNamed<BookingDraft>(
      AppRouterParams.slotsSelection.name,
      extra: SlotsSelectionRouteArgs(
        court: _courtFromVenue(venue),
        initialDate: _date,
        initialStartTime: _apiTime(_time),
        // This wizard owns what happens next: it needs the confirmed draft
        // back to attach to the request, so checkout must not navigate away.
        successAction: BookingSuccessAction.returnDraft,
      ),
    );
    if (booking == null || !mounted) return;
    // Land back on the venue step, not the next one: the confirmed card is the
    // receipt for what was just booked, and the user gets to see it before the
    // wizard moves on.
    setState(() {
      _confirmedSlot = booking;
      _date = booking.selectedDate;
      _time = _parseApiTime(booking.apiTime ?? '') ?? _time;
      _submitted = false;
    });
    HapticFeedback.selectionClick();

    // Unclosable on purpose: attaching the booking and moving the wizard on
    // both happen after this, so the user has to have seen it. Awaiting it is
    // what replaces the old "let the card paint first" delay.
    await showAcknowledgeSheet(
      context: context,
      title: StringConstants.bookingCompleted,
      message: StringConstants.bookingCompletedMessage,
      details: <AcknowledgeLine>[
        if (_venueLabelText.isNotEmpty)
          (icon: Icons.location_on_outlined, text: _venueLabelText),
        (
          icon: Icons.schedule_outlined,
          text: _slotLabel.isEmpty
              ? _kickoffWhen
              : '$_kickoffWhen · $_slotLabel',
        ),
        if ((_resolvedCourtFee ?? 0) > 0)
          (
            icon: Icons.payments_outlined,
            text: StringConstants.amountCourtFee(
              OpponentFmt.npr(_resolvedCourtFee!),
            ),
          ),
        if (booking.bookingId != null)
          (
            icon: Icons.confirmation_number_outlined,
            text: StringConstants.bookingNumber(booking.bookingId!),
          ),
      ],
    );
    if (!mounted) return;

    // No booking id means the court was chosen but not booked on this platform,
    // so there is nothing to attach — the user continues from the step as usual.
    if (booking.bookingId == null) return;
    // Reached from a summary edit sheet: it saves and closes on its own terms.
    if (_editSheetOpen) return;

    // `PUT /auth/opponent-requests/{id}/venue` with
    // {"venue_source": "booking", "booking_id": <id>} — built by
    // [_venueStepRequest] from this very slot.
    // Same rule as Continue: a rejected venue save keeps the user on the step.
    if (!await _saveVenueStep() || !mounted) return;
    _goTo(_Step.cost);
  }

  // ───────────────────────────── summary editing ─────────────────────────────

  Future<void> _openEditSheet({
    required String title,
    required IconData icon,
    required List<Widget> Function(OpponentMatchState state) body,
    required Future<bool> Function() save,
    String? Function()? validate,
  }) async {
    final OpponentMatchBloc bloc = context.read<OpponentMatchBloc>();
    _editSheetOpen = true;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: BookingsColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimens.radiusX20),
        ),
      ),
      builder: (BuildContext sheetContext) =>
          BlocProvider<OpponentMatchBloc>.value(
            // The bloc is provided inside this page's route, which a sheet route
            // cannot see — hand it over explicitly.
            value: bloc,
            child: _EditSheet(
              title: title,
              icon: icon,
              revision: _editRevision,
              body: body,
              save: save,
              validate: validate,
            ),
          ),
    );
    _editSheetOpen = false;
    if (mounted) setState(() {});
  }

  Future<void> _editTeam() => _openEditSheet(
    title: StringConstants.team,
    icon: Icons.shield_outlined,
    body: _teamSection,
    save: _saveMatchStep,
    validate: () =>
        _team == null ? StringConstants.selectTheTeamThatWillPlay : null,
  );

  Future<void> _editMatchDetails() => _openEditSheet(
    title: StringConstants.matchFormat,
    icon: Icons.sports_soccer_rounded,
    body: _matchDetailsSection,
    save: _saveMatchStep,
    validate: () => _selectedFormatId == null
        ? StringConstants.pickAMatchTypeToContinue
        : null,
  );

  Future<void> _editVenue() => _openEditSheet(
    title: StringConstants.kickoffAndVenue,
    icon: Icons.stadium_outlined,
    body: (_) => _venueSection(),
    save: _saveVenueStep,
    validate: () => _venueSettled ? null : _stepHint(_Step.venue),
  );

  Future<void> _editCostSplit() => _openEditSheet(
    title: StringConstants.costSplit,
    icon: Icons.pie_chart_outline_rounded,
    body: (_) => _costSection(),
    save: _saveCostStep,
  );

  // ───────────────────────────── publish ─────────────────────────────

  Future<void> _publish() async {
    setState(() => _submitted = true);
    if (!_individual && _team == null) {
      AppUtils().showSnackBar(context, MsgType.info, _stepHint(_Step.match));
      _goTo(_Step.match);
      return;
    }
    if (!_venueSettled) {
      AppUtils().showSnackBar(context, MsgType.info, _stepHint(_Step.venue));
      _goTo(_Step.venue);
      return;
    }

    if (_individual) {
      await _postIndividualGame();
      return;
    }

    final OpponentMatchBloc bloc = context.read<OpponentMatchBloc>();
    HapticFeedback.mediumImpact();
    bloc.add(PublishOpponentRequestEvent(message: _messageCtrl.text.trim()));

    final OpponentMatchState result = await bloc.stream.firstWhere(
      (OpponentMatchState s) => s.publishStatus != OpponentMatchStatus.loading,
    );
    if (!mounted) return;

    if (result.publishStatus == OpponentMatchStatus.failure) {
      AppUtils().showSnackBar(
        context,
        MsgType.error,
        result.publishError ?? StringConstants.somethingWentWrong,
        key: 'opponent_publish_failed',
      );
      return;
    }
    Navigator.of(context).pop(true);
  }

  Future<void> _postIndividualGame() async {
    if (_posting) return;
    HapticFeedback.mediumImpact();
    setState(() => _posting = true);
    final String? error = await widget.individualGames!.post(
      IndividualGameDraft(
        startsAt: _kickoff,
        slot: _slotLabel,
        venue: _venueLabelText,
        format:
            _resolveFormat(_optionsBloc.state.matchFormats)?.name ??
            _formatLabel,
        level: _resolveLevel(
          _levelOptions(context.read<OpponentMatchBloc>().state),
        ).name,
        totalPlayers: _totalPlayers,
        openSpots: _spotsToFill,
        wantedPositions: _sortedWantedPositions,
        courtFee: _resolvedCourtFee ?? 0,
        costRule: _costRule,
        note: _messageCtrl.text.trim(),
      ),
    );
    if (!mounted) return;
    setState(() => _posting = false);
    if (error != null) {
      AppUtils().showSnackBar(context, MsgType.error, error);
      return;
    }
    Navigator.of(context).pop(true);
  }

  List<PlayerPosition> get _sortedWantedPositions => <PlayerPosition>[
    for (final PlayerPosition position in PlayerPosition.values)
      if (_wantedPositions.contains(position)) position,
  ];

  // ───────────────────────────── helpers ─────────────────────────────

  List<OpponentLevelModel> _levelOptions(OpponentMatchState state) =>
      state.levels.isEmpty ? OpponentLevelModel.defaults : state.levels;

  OpponentLevelModel _resolveLevel(List<OpponentLevelModel> levels) =>
      _level ?? levels.first;

  PublicOptionModel? _resolveFormat(List<PublicOptionModel> formats) {
    if (formats.isEmpty) return null;
    final PublicOptionModel? picked = _format;
    if (picked == null) return formats.first;
    return formats.firstWhere(
      (PublicOptionModel f) => f.id == picked.id,
      orElse: () => formats.first,
    );
  }

  DateTime _combine(DateTime date, TimeOfDay time) =>
      DateTime(date.year, date.month, date.day, time.hour, time.minute);

  String _apiTime(TimeOfDay time) =>
      '${time.hour.toString().padLeft(2, '0')}:'
      '${time.minute.toString().padLeft(2, '0')}';

  TimeOfDay? _parseApiTime(String raw) {
    final parts = raw.trim().split(':');
    if (parts.length < 2) return null;
    final int? hour = int.tryParse(parts[0]);
    final int? minute = int.tryParse(
      parts[1].length > 2 ? parts[1].substring(0, 2) : parts[1],
    );
    if (hour == null || minute == null || hour > 23 || minute > 59) return null;
    return TimeOfDay(hour: hour, minute: minute);
  }

  DateTime _bookingDateTime(BookingDraft booking) {
    final TimeOfDay time = _parseApiTime(booking.apiTime ?? '') ?? _time;
    return _combine(booking.selectedDate, time);
  }

  String _venueLabel(
    PublicListingVenueModel venue, {
    required String courtName,
  }) {
    final String venueName = venue.name?.trim() ?? '';
    final String location = venue.exactLocation?.trim().isNotEmpty == true
        ? venue.exactLocation!.trim()
        : venue.address?.trim() ?? '';
    return <String>[
      courtName,
      if (venueName.isNotEmpty && venueName != courtName) venueName,
      location,
    ].where((String value) => value.isNotEmpty).join(', ');
  }

  CourtDetailModel _courtFromVenue(PublicListingVenueModel venue) {
    final List<String> images = <String>[
      if (venue.featureImage?.trim().isNotEmpty == true)
        venue.featureImage!.trim(),
      ...?venue.galleryImages
          ?.map((VenueGalleryImageModel image) => image.imageUrl?.trim() ?? '')
          .where((String image) => image.isNotEmpty),
    ];
    final String location = venue.address?.trim() ?? '';
    final String exactLocation = venue.exactLocation?.trim().isNotEmpty == true
        ? venue.exactLocation!.trim()
        : location;
    final String courtType =
        venue.courtTypes
            ?.map((CourtTypeModel type) => type.name?.trim() ?? '')
            .firstWhere((String name) => name.isNotEmpty, orElse: () => '') ??
        '';
    return CourtDetailModel(
      venueId: venue.id,
      venueSlug: venue.slug,
      name: venue.name?.trim().isNotEmpty == true
          ? venue.name!.trim()
          : StringConstants.futsalVenue,
      location: location,
      address: exactLocation,
      price: venue.price == null
          ? ''
          : StringConstants.rsAmount(venue.price!.toStringAsFixed(0)),
      rating: 0,
      reviewCount: 0,
      images: images,
      isOpen: venue.isOpen ?? false,
      distance: '',
      features: <String>[
        if (courtType.isNotEmpty) courtType,
        if ((venue.maxPlayer ?? 0) > 0)
          StringConstants.maxPlayersLabel(venue.maxPlayer!),
      ],
      description: '',
      hostedByName: '',
      hostedByAvatar: '',
      hostedSince: '',
      hostedCourts: 0,
      responseRate: 0,
      policies: const <String>[],
      rules: const <String>[],
      reviews: const <ReviewModel>[],
      openTime: venue.minTime ?? '',
      closeTime: venue.maxTime ?? '',
      courtType: courtType,
      surfaceType: '',
      maxPlayers: venue.maxPlayer ?? 0,
    );
  }

  // ───────────────────────────── build ─────────────────────────────

  @override
  Widget build(BuildContext context) {
    // `canPop: false` hands the system back gesture to [_handleSystemBack];
    // programmatic pops (publishing, the Back button on the first step) are
    // unaffected.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (didPop) return;
        _handleSystemBack();
      },
      child: Scaffold(
        backgroundColor: BookingsColors.page,
        appBar: CustomAppBar(
          backgroundColor: BookingsColors.page,
          title: _individual
              ? StringConstants.soloHostGame
              : widget.draft == null
              ? StringConstants.newRequest
              : StringConstants.completeRequest,
          // The visible arrow steps back through the wizard too, instead of
          // abandoning it from step three.
          onBack: _back,
        ),
        body: SafeArea(
          top: false,
          child: BlocConsumer<OpponentMatchBloc, OpponentMatchState>(
            // Teams and levels arrive after the page opens; a resumed draft
            // re-selects itself as soon as they do.
            listener: (context, state) {
              _syncServerCourtFee(state);
              _onTeamCreated(state);
              _applyDraftSelections(state);
              if (state.draftStatus == OpponentMatchStatus.failure) {
                AppUtils().showSnackBar(
                  context,
                  MsgType.error,
                  state.draftError ?? StringConstants.somethingWentWrong,
                  key: 'opponent_draft_load_failed',
                );
              }
            },
            builder: (context, state) {
              // Hold the form back until the draft's own data is in, so the user
              // never edits fields that are about to be overwritten.
              if (widget.draft != null &&
                  !_draftHydrated &&
                  state.isLoadingDraft) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: LightColor.secondaryColor,
                  ),
                );
              }
              // Only steps already satisfied can be jumped to, so the wizard
              // can't be skipped forward.
              void onStepTap(_Step step) {
                if (step.index <= _step.index) _goTo(step);
              }

              final List<Widget> fields = switch (_step) {
                _Step.match =>
                  _individual ? _playersStep(state) : _matchStep(state),
                _Step.venue => _venueStep(),
                _Step.cost => _individual ? _priceSection() : _costStep(),
                _Step.publish =>
                  _individual ? _postStep(state) : _publishStep(state),
              };
              final bool wide = context.isTabletOrWider;
              final Widget form = Form(
                key: _formKey,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  child: ListView(
                    key: ValueKey<_Step>(_step),
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                      AppDimens.paddingX20,
                      AppDimens.paddingX16,
                      AppDimens.paddingX20,
                      AppDimens.paddingX28,
                    ),
                    // Tablet / desktop: each row at the column width, its
                    // content left-aligned; the list still builds lazily.
                    children: !wide
                        ? fields
                        : <Widget>[
                            for (final Widget field in fields)
                              Align(
                                alignment: Alignment.topCenter,
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: _kWizardColumnMaxWidth,
                                  ),
                                  child: SizedBox(
                                    width: double.infinity,
                                    child: field,
                                  ),
                                ),
                              ),
                          ],
                  ),
                ),
              );

              // Desktop: the steps down the left, the form and its actions on
              // the right — the window-wide bottom bar is not used.
              if (context.isDesktop) {
                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: _kWizardTwoColumnMaxWidth,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        SizedBox(
                          width: _kWizardStepListWidth,
                          child: _VerticalStepList(
                            titleOf: _stepTitle,
                            current: _step,
                            isComplete: _stepComplete,
                            onTap: onStepTap,
                          ),
                        ),
                        VerticalDivider(
                          width: 1,
                          thickness: 1,
                          color: BookingsColors.cardBorder,
                        ),
                        Expanded(
                          child: Column(
                            children: <Widget>[
                              Expanded(child: form),
                              _wizardActions(state, inline: true),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return Column(
                children: [
                  _StepTracker(
                    current: _step,
                    titleOf: _stepTitle,
                    onTap: onStepTap,
                  ),
                  Expanded(child: form),
                ],
              );
            },
          ),
        ),
        // Desktop keeps the actions under the form instead.
        bottomNavigationBar: context.isDesktop
            ? null
            : BlocBuilder<OpponentMatchBloc, OpponentMatchState>(
                buildWhen: (a, b) =>
                    a.matchStepStatus != b.matchStepStatus ||
                    a.venueStepStatus != b.venueStepStatus ||
                    a.costStepStatus != b.costStepStatus ||
                    a.publishStatus != b.publishStatus ||
                    a.draftStatus != b.draftStatus,
                builder: (context, state) => _wizardActions(state),
              ),
      ),
    );
  }

  Widget _wizardActions(OpponentMatchState state, {bool inline = false}) {
    return _BottomBar(
      inline: inline,
      text: _step == _Step.publish
          ? _individual
                ? StringConstants.soloPostGame
                : StringConstants.publishRequest
          : StringConstants.continueLabel,
      onNext: _next,
      onBack: _back,
      backText: _step == _Step.match
          ? StringConstants.cancel
          : StringConstants.back,
      isBusy:
          _posting ||
          state.isSavingMatchStep ||
          state.isSavingVenueStep ||
          state.isSavingCostStep ||
          state.isPublishing ||
          (widget.draft != null && !_draftHydrated && state.isLoadingDraft),
    );
  }

  // ── Step 1: team + match details ──

  List<Widget> _matchStep(OpponentMatchState state) => <Widget>[
    ..._teamSection(state),
    const SizedBox(height: AppDimens.paddingX18),
    ..._matchDetailsSection(state),
  ];

  List<Widget> _teamSection(OpponentMatchState state) => <Widget>[
    OpponentSectionLabel(StringConstants.whichTeamWillPlay),
    // Teams arrive asynchronously, so "no teams" is only true once the fetch
    // has actually settled — otherwise a slow load looked like an empty roster.
    if (state.teams.isEmpty &&
        (state.teamsStatus == OpponentMatchStatus.initial ||
            state.teamsStatus == OpponentMatchStatus.loading))
      const OpponentCard(
        child: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: AppDimens.paddingX16),
            child: SizedBox(
              width: AppDimens.sizeX24,
              height: AppDimens.sizeX24,
              child: CircularProgressIndicator(
                strokeWidth: 2.4,
                color: LightColor.secondaryColor,
              ),
            ),
          ),
        ),
      )
    else if (state.teams.isEmpty &&
        state.teamsStatus == OpponentMatchStatus.failure)
      _StepMessageCard(
        icon: Icons.wifi_off_rounded,
        title: StringConstants.couldNotLoadYourTeamsTitle,
        message: state.errorMessage ?? StringConstants.tryAgain,
        actionLabel: StringConstants.retry,
        actionIcon: Icons.refresh_rounded,
        onAction: () =>
            context.read<OpponentMatchBloc>().add(const LoadTeamsEvent()),
      )
    else if (state.teams.isEmpty)
      _StepMessageCard(
        icon: Icons.groups_2_outlined,
        title: StringConstants.noTeamsYet,
        message: StringConstants.noTeamsYetCreateRequestMessage,
        actionLabel: StringConstants.createTeam,
        actionIcon: Icons.add_rounded,
        onAction: _openCreateTeamSheet,
      )
    else ...<Widget>[
      ...state.teams.map(
        (team) => Padding(
          padding: AppUtils().getPadding(bottom: AppDimens.paddingX10),
          child: _SelectableTile(
            title: team.name,
            subtitle:
                '${StringConstants.playerCount(team.players.length)}'
                '${team.positionSummary.isEmpty ? '' : ' · ${team.positionSummary}'}',
            icon: Icons.shield_outlined,
            selected: team.id == _team?.id,
            onTap: () => setState(() => _team = team),
          ),
        ),
      ),
      _CreateTeamTile(
        creating: _pendingTeamName != null,
        onTap: _openCreateTeamSheet,
      ),
    ],
    if (_submitted && _team == null) ...<Widget>[
      const SizedBox(height: AppDimens.paddingX8),
      _ValidationNote(message: _stepHint(_Step.match)),
    ],
  ];

  List<Widget> _matchDetailsSection(OpponentMatchState state) => <Widget>[
    OpponentSectionLabel(StringConstants.match),
    OpponentCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          OpponentFieldLabel(StringConstants.matchType),
          // Formats come from `/match-formate` because the request payload
          // carries `match_format_id` — there is no id to send for a locally
          // defined 5v5/6v6/7v7.
          BlocBuilder<PublicCourtOptionsBloc, PublicCourtOptionsState>(
            bloc: _optionsBloc,
            builder: (context, optionsState) {
              final formats = optionsState.matchFormats;

              if (formats.isEmpty) {
                return optionsState.isLoadingMatchFormats
                    ? const _PillRowLoading()
                    : _InlineRetry(
                        message: StringConstants.couldNotLoadMatchTypes,
                        onRetry: () => _optionsBloc.add(
                          const FetchPublicMatchFormatsEvent(),
                        ),
                      );
              }

              return _PillRow(
                children: formats
                    .map(
                      (f) => OpponentPillChip(
                        label: f.name,
                        active: _resolveFormat(formats)?.id == f.id,
                        padding: _kPillRowPadding,
                        onTap: () => setState(() => _format = f),
                      ),
                    )
                    .toList(),
              );
            },
          ),
          const SizedBox(height: AppDimens.paddingX14),
          OpponentFieldLabel(
            _individual
                ? StringConstants.soloSkillLevel
                : StringConstants.opponentLevel,
          ),
          // Same row treatment and the same pill height as Match Type, so the
          // two fields sit on a shared grid instead of looking like unrelated
          // controls that happen to share a card.
          _PillRow(
            children: _levelOptions(state)
                .map(
                  (l) => OpponentPillChip(
                    label: l.name,
                    active: _resolveLevel(_levelOptions(state)) == l,
                    padding: _kPillRowPadding,
                    onTap: () => setState(() => _level = l),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    ),
  ];

  // ── A game people join one by one ──

  List<Widget> _playersStep(OpponentMatchState state) => <Widget>[
    ..._matchDetailsSection(state),
    const SizedBox(height: 24),
    ..._playersSection(),
  ];

  List<Widget> _playersSection() => <Widget>[
    // The match type sets how many play, and it loads after the page opens.
    BlocBuilder<PublicCourtOptionsBloc, PublicCourtOptionsState>(
      bloc: _optionsBloc,
      builder: (BuildContext context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          OpponentSectionLabel(StringConstants.soloPlayersNeeded),
          OpponentCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _CountStepper(
                  value: _spotsToFill,
                  min: 1,
                  max: _totalPlayers - 1,
                  onChanged: (int v) => setState(() => _openSpots = v),
                ),
                const SizedBox(height: 14),
                PlacesBar(
                  taken: _totalPlayers - _spotsToFill,
                  total: _totalPlayers,
                ),
                const SizedBox(height: 8),
                Text(
                  StringConstants.soloPlayersNeededHint(
                    _totalPlayers,
                    _totalPlayers - _spotsToFill,
                  ),
                  style: bookingsText(
                    context,
                    size: 14,
                    color: BookingsColors.muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
    const SizedBox(height: 24),
    OpponentSectionLabel(StringConstants.soloWhichPositions),
    Wrap(
      spacing: 8,
      runSpacing: 8,
      children: <Widget>[
        IntrinsicWidth(
          child: OpponentPillChip(
            label: StringConstants.soloAnyPosition,
            active: _wantedPositions.isEmpty,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            onTap: () => setState(_wantedPositions.clear),
          ),
        ),
        for (final PlayerPosition position in PlayerPosition.values)
          IntrinsicWidth(
            child: OpponentPillChip(
              label: position.label,
              active: _wantedPositions.contains(position),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              onTap: () => setState(() {
                if (!_wantedPositions.remove(position)) {
                  _wantedPositions.add(position);
                }
              }),
            ),
          ),
      ],
    ),
  ];

  /// Rounded up, as on the game's own card.
  int get _pricePerPlayer => ((_resolvedCourtFee ?? 0) / _totalPlayers).ceil();

  List<Widget> _priceSection() => <Widget>[
    OpponentOptionTile(
      title: StringConstants.soloEveryonePays,
      subtitle: StringConstants.amountPerPlayer(
        OpponentFmt.npr(_pricePerPlayer),
      ),
      icon: Icons.groups_2_outlined,
      selected: _costRule == IndividualCostRule.everyone,
      onTap: () => setState(() => _costRule = IndividualCostRule.everyone),
    ),
    const SizedBox(height: AppDimens.paddingX10),
    OpponentOptionTile(
      title: StringConstants.soloIPay,
      subtitle: StringConstants.soloIPayHint,
      icon: Icons.person_outline_rounded,
      selected: _costRule == IndividualCostRule.host,
      onTap: () => setState(() => _costRule = IndividualCostRule.host),
    ),
    const SizedBox(height: 14),
    Text(
      '${StringConstants.totalCourtFee}: '
      '${OpponentFmt.npr(_resolvedCourtFee ?? 0)}',
      style: bookingsText(context, size: 14, color: BookingsColors.muted),
    ),
  ];

  List<Widget> _postStep(OpponentMatchState state) => <Widget>[
    OpponentCard(
      child: Column(
        children: <Widget>[
          _SummaryRow(
            icon: Icons.sports_soccer_rounded,
            label: StringConstants.match,
            value:
                '${_resolveFormat(_optionsBloc.state.matchFormats)?.name ?? ''}'
                ' · ${_resolveLevel(_levelOptions(state)).name}',
            onEdit: () => _goTo(_Step.match),
          ),
          const SizedBox(height: 14),
          _SummaryRow(
            icon: Icons.groups_2_outlined,
            label: StringConstants.soloPlayers,
            value:
                '${StringConstants.soloSpotsToFill(_spotsToFill)} · '
                '${_wantedPositions.isEmpty ? StringConstants.soloAnyPosition : _sortedWantedPositions.map((PlayerPosition p) => p.label).join(', ')}',
            onEdit: () => _goTo(_Step.match),
          ),
          const SizedBox(height: 14),
          _SummaryRow(
            icon: Icons.schedule_outlined,
            label: StringConstants.kickoff,
            value:
                '$_kickoffWhen'
                '${_slotLabel.isEmpty ? '' : ' · $_slotLabel'}',
            onEdit: () => _goTo(_Step.venue),
          ),
          const SizedBox(height: 14),
          _SummaryRow(
            icon: Icons.location_on_outlined,
            label: StringConstants.venue,
            value: _venueLabelText.isEmpty
                ? StringConstants.notSet
                : _venueLabelText,
            onEdit: () => _goTo(_Step.venue),
          ),
          const SizedBox(height: 14),
          _SummaryRow(
            icon: Icons.payments_outlined,
            label: StringConstants.soloWhoPays,
            value: _costRule == IndividualCostRule.host
                ? StringConstants.soloIPay
                : StringConstants.amountPerPlayer(
                    OpponentFmt.npr(_pricePerPlayer),
                  ),
            onEdit: () => _goTo(_Step.cost),
          ),
        ],
      ),
    ),
    const SizedBox(height: 24),
    OpponentSectionLabel(StringConstants.soloNoteToPlayers),
    CustomTextField(
      controller: _messageCtrl,
      labelText: StringConstants.message,
      hintText: StringConstants.soloNoteHint,
      maxLines: 3,
      minLines: 3,
      textInputAction: TextInputAction.newline,
      textCapitalization: TextCapitalization.sentences,
      isRequired: false,
    ),
    const SizedBox(height: AppDimens.paddingX12),
    Text(
      StringConstants.soloPublishHint,
      style: bookingsText(context, size: 14, color: BookingsColors.muted),
    ),
  ];

  // ── Step 2: venue ──

  List<Widget> _venueStep() => _venueSection();

  List<Widget> _venueSection() => <Widget>[
    OpponentSectionLabel(StringConstants.whereWillYouPlay),
    OpponentOptionTile(
      title: StringConstants.useMyBooking,
      subtitle: StringConstants.useMyBookingHint,
      icon: Icons.event_available_outlined,
      selected:
          _venuePlan == _VenuePlan.alreadyBooked &&
          _bookedSource == _BookedSource.existingBooking,
      onTap: () => _selectBooked(_BookedSource.existingBooking),
    ),
    const SizedBox(height: AppDimens.paddingX10),
    OpponentOptionTile(
      title: StringConstants.bookedElsewhere,
      subtitle: StringConstants.bookedElsewhereHint,
      icon: Icons.edit_outlined,
      selected:
          _venuePlan == _VenuePlan.alreadyBooked &&
          _bookedSource == _BookedSource.manual,
      onTap: () => _selectBooked(_BookedSource.manual),
    ),
    const SizedBox(height: AppDimens.paddingX10),
    OpponentOptionTile(
      title: StringConstants.bookACourtNow,
      subtitle: StringConstants.bookACourtNowHint,
      icon: Icons.search_rounded,
      selected: _venuePlan == _VenuePlan.findAvailable,
      onTap: () => _selectVenuePlan(_VenuePlan.findAvailable),
    ),
    const SizedBox(height: AppDimens.paddingX18),
    if (_venuePlan == _VenuePlan.findAvailable)
      ..._findAvailableBranch()
    else ...<Widget>[
      if (_bookedSource == _BookedSource.existingBooking)
        ..._existingBookingFields()
      else
        ..._manualVenueFields(),
      if (_submitted && !_venueSettled) ...<Widget>[
        const SizedBox(height: AppDimens.paddingX8),
        _ValidationNote(message: _stepHint(_Step.venue)),
      ],
    ],
  ];

  List<Widget> _existingBookingFields() {
    final BookingModel? booking = _existingBooking;
    return <Widget>[
      _PickerTile(
        icon: Icons.event_available_outlined,
        label: booking == null
            ? StringConstants.chooseFromYourBookings
            : <String>[
                booking.courtName,
                booking.futsalName,
              ].where((s) => s.trim().isNotEmpty).join(' · '),
        value: booking == null
            ? StringConstants.bookingDetailsFilledInForYou
            : '${OpponentFmt.shortDate(booking.date)}'
                  '${booking.displayTimeRange.isEmpty ? '' : ' · ${booking.displayTimeRange}'}'
                  ' · ${OpponentFmt.npr(booking.bookingTotal.round())}',
        selected: booking != null,
        actionLabel: booking == null
            ? StringConstants.select
            : StringConstants.change,
        onTap: _pickExistingBooking,
      ),
    ];
  }

  List<Widget> _manualVenueFields() => <Widget>[
    CustomTextField(
      controller: _venueNameCtrl,
      labelText: StringConstants.venueName,
      hintText: StringConstants.enterTheBookedVenue,
      icon: Icons.stadium_outlined,
      textCapitalization: TextCapitalization.words,
      onChanged: (_) => setState(() {}),
      autovalidateMode: _submitted
          ? AutovalidateMode.always
          : AutovalidateMode.disabled,
      validator: (String? value) => value?.trim().isEmpty ?? true
          ? StringConstants.enterTheVenueName
          : null,
    ),
    const SizedBox(height: AppDimens.paddingX14),
    CustomTextField(
      controller: _venueLocationCtrl,
      labelText: StringConstants.venueLocation,
      hintText: StringConstants.areaCityOrFullAddress,
      icon: Icons.location_on_outlined,
      textCapitalization: TextCapitalization.words,
      onChanged: (_) => setState(() {}),
      autovalidateMode: _submitted
          ? AutovalidateMode.always
          : AutovalidateMode.disabled,
      validator: (String? value) => value?.trim().isEmpty ?? true
          ? StringConstants.enterTheVenueLocation
          : null,
    ),
    const SizedBox(height: AppDimens.paddingX14),
    CustomTextField(
      controller: _courtFeeCtrl,
      labelText: StringConstants.totalCourtFeeRs,
      hintText: StringConstants.whatYouPaidForTheCourt,
      icon: Icons.payments_outlined,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      // The cost-split preview recomputes from the real fee as it's typed.
      onChanged: (_) => setState(() {}),
      autovalidateMode: _submitted
          ? AutovalidateMode.always
          : AutovalidateMode.disabled,
      validator: (String? value) =>
          (int.tryParse(value?.trim() ?? '') ?? 0) <= 0
          ? StringConstants.enterTheTotalCourtFee
          : null,
    ),
    const SizedBox(height: AppDimens.paddingX14),
    OpponentSectionLabel(StringConstants.bookedDateAndTime),
    OpponentCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: <Widget>[
          OpponentPickerRow(
            icon: Icons.calendar_month_outlined,
            label: StringConstants.matchDate,
            value: OpponentFmt.shortDate(_date),
            onTap: _pickDate,
          ),
          const OpponentRowDivider(),
          OpponentPickerRow(
            icon: Icons.play_circle_outline,
            label: StringConstants.startTime,
            value: OpponentFmt.time(_externalStart),
            onTap: _pickExternalStart,
          ),
          const OpponentRowDivider(),
          OpponentPickerRow(
            icon: Icons.stop_circle_outlined,
            label: StringConstants.endTime,
            value: OpponentFmt.time(_externalEnd),
            onTap: _pickExternalEnd,
          ),
        ],
      ),
    ),
    if (_submitted && !_externalWindowValid) ...<Widget>[
      const SizedBox(height: AppDimens.paddingX6),
      Padding(
        padding: const EdgeInsets.only(left: AppDimens.paddingX4),
        child: Text(
          StringConstants.endTimeMustBeAfterStartTime,
          style: FutsalTheme.getTextTheme(context).bodyTextSmall?.copyWith(
            color: LightColor.redColor,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    ],
  ];

  Future<void> _pickExternalStart() async {
    final TimeOfDay? picked = await customCupertinoTimePicker(
      context,
      StringConstants.startTime,
      initialTime: _externalStart,
    );
    if (picked == null) return;
    setState(() {
      _externalStart = picked;
      if (!_externalWindowValid) {
        _externalEnd = TimeOfDay(
          hour: (picked.hour + 1) % 24,
          minute: picked.minute,
        );
      }
    });
  }

  Future<void> _pickExternalEnd() async {
    final TimeOfDay? picked = await customCupertinoTimePicker(
      context,
      StringConstants.endTime,
      initialTime: _externalEnd,
    );
    if (picked != null) setState(() => _externalEnd = picked);
  }

  List<Widget> _findAvailableBranch() => <Widget>[
    BlocBuilder<PublicVenueBloc, PublicVenueState>(
      bloc: _publicVenueBloc,
      builder: (context, venueState) {
        if ((venueState.status == PublicVenueStatus.idle ||
                venueState.status == PublicVenueStatus.loading) &&
            venueState.venues.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(AppDimens.paddingX12),
              child: CircularProgressIndicator(
                color: LightColor.secondaryColor,
              ),
            ),
          );
        }
        final PublicListingVenueModel? venue = _preferredVenue;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _PickerTile(
              icon: Icons.stadium_outlined,
              label: venue == null
                  ? StringConstants.preferredVenue
                  : venue.name?.trim() ?? StringConstants.preferredVenue,
              value: venue == null
                  ? StringConstants.searchVenueToCheckSlots
                  : (venue.exactLocation?.trim().isNotEmpty == true
                        ? venue.exactLocation!.trim()
                        : venue.address?.trim() ?? ''),
              selected: venue != null,
              actionLabel: venue == null
                  ? StringConstants.search
                  : StringConstants.change,
              onTap: _pickPreferredVenue,
            ),
            if (venueState.status == PublicVenueStatus.failure) ...<Widget>[
              const SizedBox(height: AppDimens.paddingX10),
              _InlineRetry(
                message:
                    venueState.errorMessage ??
                    StringConstants.couldNotLoadVenues,
                onRetry: () =>
                    _publicVenueBloc.add(const FetchPublicVenuesEvent()),
              ),
            ],
            const SizedBox(height: AppDimens.paddingX10),
            _PickerTile(
              icon: Icons.schedule_outlined,
              label: StringConstants.findAndBookACourtNow,
              value: _confirmedSlot == null
                  ? StringConstants.chooseCourtDateAndSlot
                  : '${_confirmedSlot!.courtName} · '
                        '${OpponentFmt.shortDate(_confirmedSlot!.selectedDate)} · '
                        '$_slotLabel',
              selected: _confirmedSlot != null,
              enabled: venue?.id != null,
              actionLabel: _confirmedSlot == null
                  ? StringConstants.open
                  : StringConstants.change,
              onTap: _confirmVenueBooking,
            ),
          ],
        );
      },
    ),
    if (_confirmedSlot != null) ...<Widget>[
      const SizedBox(height: AppDimens.paddingX14),
      _ConfirmedVenueCard(
        title: StringConstants.venueBookingConfirmed,
        venue: _venueLabelText,
        when: _kickoffWhen,
        slot: _slotLabel,
        fee: _resolvedCourtFee ?? 0,
        reference: _confirmedSlot!.bookingId == null
            ? ''
            : '#${_confirmedSlot!.bookingId}',
      ),
    ],
    if (_submitted && !_venueSettled) ...<Widget>[
      const SizedBox(height: AppDimens.paddingX8),
      _ValidationNote(message: _stepHint(_Step.venue)),
    ],
  ];

  // ── Step 3: cost split ──

  List<Widget> _costStep() => _costSection();

  List<Widget> _costSection() => <Widget>[
    OpponentSectionLabel(StringConstants.whoPaysForTheCourt),
    OpponentCostSplitCard(
      cost: _cost,
      onSplit: (v) => setState(() => _split = v),
      onBasisChange: (v) => setState(() => _basis = v),
      onPercentChange: (v) => setState(() => _myPercent = v),
      onLoserPctChange: (v) => setState(() => _loserPercent = v),
    ),
  ];

  // ── Step 4: message + publish ──

  List<Widget> _publishStep(OpponentMatchState state) {
    final cost = _cost;
    final int totalFee = cost.courtFee;
    final String feeLabel = cost.hasCourtFee
        ? StringConstants.amountTotal(OpponentFmt.npr(totalFee))
        : '${StringConstants.courtFee} '
              '${StringConstants.courtFeeNotSetYet.toLowerCase()}';
    final level = _resolveLevel(_levelOptions(state));
    return <Widget>[
      OpponentSectionLabel(StringConstants.reviewAndPublish),
      OpponentCard(
        child: Column(
          children: <Widget>[
            _SummaryRow(
              icon: Icons.shield_outlined,
              label: StringConstants.team,
              value: _team == null
                  ? '—'
                  : '${_team!.name} · '
                        '${StringConstants.playersCount(_team!.players.length)}',
              onEdit: _editTeam,
            ),
            const SizedBox(height: AppDimens.paddingX10),
            _SummaryRow(
              icon: Icons.sports_soccer_rounded,
              label: StringConstants.match,
              value: '$_formatLabel · ${level.name}',
              onEdit: _editMatchDetails,
            ),
            const SizedBox(height: AppDimens.paddingX10),
            _SummaryRow(
              icon: Icons.schedule_outlined,
              label: StringConstants.kickoff,
              value:
                  '$_kickoffWhen'
                  '${_slotLabel.isEmpty ? '' : ' · $_slotLabel'}',
              onEdit: _editVenue,
            ),
            const SizedBox(height: AppDimens.paddingX10),
            _SummaryRow(
              icon: Icons.location_on_outlined,
              label: StringConstants.venue,
              value: _venueLabelText.isEmpty
                  ? StringConstants.notSet
                  : _venueLabelText,
              onEdit: _editVenue,
            ),
            const SizedBox(height: AppDimens.paddingX10),
            _SummaryRow(
              icon: Icons.payments_outlined,
              label: StringConstants.costSplit,
              value:
                  '$feeLabel · '
                  '${cost.isResultBased ? StringConstants.loserPaysPercent(_loserPercent) : StringConstants.youPayPercent(cost.myPct ?? 0)}',
              onEdit: _editCostSplit,
            ),
          ],
        ),
      ),
      const SizedBox(height: AppDimens.paddingX18),
      OpponentSectionLabel(StringConstants.addAMessageOptional),
      CustomTextField(
        controller: _messageCtrl,
        labelText: StringConstants.message,
        hintText: StringConstants.message,
        maxLines: 3,
        minLines: 3,
        textInputAction: TextInputAction.newline,
        textCapitalization: TextCapitalization.sentences,
        isRequired: false,
      ),
      const SizedBox(height: AppDimens.paddingX12),
      Text(
        StringConstants.reviewAndPublishMessage,
        style: FutsalTheme.getTextTheme(
          context,
        ).bodyTextSmall?.copyWith(color: BookingsColors.muted, height: 1.4),
      ),
    ];
  }
}

class _EditSheet extends StatefulWidget {
  const _EditSheet({
    required this.title,
    required this.icon,
    required this.revision,
    required this.body,
    required this.save,
    this.validate,
  });

  final String title;
  final IconData icon;
  final ValueListenable<int> revision;
  final List<Widget> Function(OpponentMatchState state) body;
  final Future<bool> Function() save;

  final String? Function()? validate;

  @override
  State<_EditSheet> createState() => _EditSheetState();
}

class _EditSheetState extends State<_EditSheet> {
  bool _saving = false;

  Future<void> _save() async {
    final String? problem = widget.validate?.call();
    if (problem != null) {
      AppUtils().showSnackBar(context, MsgType.info, problem);
      return;
    }
    setState(() => _saving = true);
    final bool ok = await widget.save();
    if (!mounted) return;
    setState(() => _saving = false);
    // The save reports its own failure; keep the sheet up so the change is not
    // silently lost.
    if (ok) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = FutsalTheme.getTextTheme(context);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          // Tall enough for the venue branch, short enough to still read as a
          // sheet over the summary it edits.
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.86,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const SizedBox(height: AppDimens.paddingX12),
              Container(
                width: AppDimens.sizeX36,
                height: AppDimens.sizeX4,
                decoration: BoxDecoration(
                  color: BookingsColors.cardBorder,
                  borderRadius: BorderRadius.circular(AppDimens.radiusX4),
                ),
              ),
              Padding(
                padding: AppUtils().getPadding(
                  symmetricHorizontal: AppDimens.paddingX20,
                  symmetricVertical: AppDimens.paddingX14,
                ),
                child: Row(
                  children: <Widget>[
                    Icon(
                      widget.icon,
                      size: AppDimens.sizeX20,
                      color: LightColor.secondaryColor,
                    ),
                    const SizedBox(width: AppDimens.paddingX10),
                    Expanded(
                      child: Text(
                        widget.title,
                        style: textTheme.bodyTextLarge?.copyWith(
                          color: BookingsColors.ink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: _saving
                          ? null
                          : () => Navigator.of(context).pop(),
                      icon: Icon(
                        Icons.close_rounded,
                        size: AppDimens.sizeX20,
                        color: BookingsColors.muted,
                      ),
                      tooltip: StringConstants.cancel,
                    ),
                  ],
                ),
              ),
              Divider(
                height: 1,
                thickness: 0.5,
                color: BookingsColors.cardBorder,
              ),
              Flexible(
                child: BlocBuilder<OpponentMatchBloc, OpponentMatchState>(
                  builder: (BuildContext context, OpponentMatchState state) =>
                      ValueListenableBuilder<int>(
                        valueListenable: widget.revision,
                        builder: (BuildContext context, _, _) => ListView(
                          physics: const BouncingScrollPhysics(),
                          padding: EdgeInsets.fromLTRB(
                            AppDimens.paddingX20,
                            AppDimens.paddingX16,
                            AppDimens.paddingX20,
                            AppDimens.paddingX16,
                          ),
                          shrinkWrap: true,
                          children: widget.body(state),
                        ),
                      ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  AppDimens.paddingX20,
                  AppDimens.paddingX8,
                  AppDimens.paddingX20,
                  AppDimens.paddingX16,
                ),
                child: CustomButton(
                  text: StringConstants.saveChanges,
                  isLoading: _saving,
                  onPressed: _save,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepMessageCard extends StatelessWidget {
  const _StepMessageCard({
    required this.icon,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.actionIcon,
    required this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String actionLabel;
  final IconData actionIcon;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final textTheme = FutsalTheme.getTextTheme(context);

    return OpponentCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  title,
                  style: textTheme.bodyTextMedium?.copyWith(
                    color: BookingsColors.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.paddingX8),
          Text(
            message,
            style: textTheme.bodyTextSmall?.copyWith(
              color: BookingsColors.muted,
              height: 1.4,
            ),
          ),
          const SizedBox(height: AppDimens.paddingX14),
          Align(
            alignment: Alignment.centerLeft,
            child: SizedBox(
              height: AppDimens.sizeX44,
              child: CustomButton(
                text: actionLabel,
                icon: actionIcon,
                onPressed: onAction,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

const EdgeInsets _kPillRowPadding = EdgeInsets.symmetric(
  horizontal: AppDimens.paddingX6,
);

class _PillWrap extends StatelessWidget {
  const _PillWrap({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppDimens.paddingX8,
      runSpacing: AppDimens.paddingX8,
      children: children,
    );
  }
}

class _PillRow extends StatelessWidget {
  const _PillRow({required this.children});

  final List<Widget> children;

  static const int _maxInRow = 4;

  @override
  Widget build(BuildContext context) {
    if (children.length > _maxInRow) return _PillWrap(children: children);

    return Row(
      children: <Widget>[
        for (int i = 0; i < children.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(width: AppDimens.paddingX8),
          Expanded(child: children[i]),
        ],
      ],
    );
  }
}

/// Where the wizard stands: one bar per step, then the step's name.
class _StepTracker extends StatelessWidget {
  const _StepTracker({
    required this.current,
    required this.titleOf,
    required this.onTap,
  });

  final _Step current;
  final String Function(_Step) titleOf;
  final ValueChanged<_Step> onTap;

  @override
  Widget build(BuildContext context) => Center(
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _kWizardColumnMaxWidth),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                for (final _Step step in _Step.values) ...<Widget>[
                  if (step.index > 0) const SizedBox(width: 6),
                  Expanded(
                    child: Semantics(
                      label: titleOf(step),
                      button: step.index < current.index,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        // Only steps already reached can be reopened.
                        onTap: step.index < current.index
                            ? () => onTap(step)
                            : null,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            height: 4,
                            decoration: BoxDecoration(
                              color: step.index <= current.index
                                  ? BookingsColors.greenFill
                                  : BookingsColors.fieldBorder,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    titleOf(current),
                    style: bookingsText(
                      context,
                      size: 20,
                      color: BookingsColors.ink,
                      weight: FontWeight.w700,
                      height: 1.3,
                    ),
                  ),
                ),
                Text(
                  '${current.index + 1}/${_Step.values.length}',
                  style: bookingsText(
                    context,
                    size: 14,
                    color: BookingsColors.muted,
                    weight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class _VerticalStepList extends StatelessWidget {
  const _VerticalStepList({
    required this.titleOf,
    required this.current,
    required this.isComplete,
    required this.onTap,
  });

  final String Function(_Step) titleOf;
  final _Step current;
  final bool Function(_Step) isComplete;
  final ValueChanged<_Step> onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = FutsalTheme.getTextTheme(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppDimens.paddingX20,
        AppDimens.paddingX20,
        AppDimens.paddingX16,
        AppDimens.paddingX20,
      ),
      children: <Widget>[
        for (final _Step step in _Step.values)
          Builder(
            builder: (BuildContext context) {
              final bool active = step == current;
              final bool done = step.index < current.index && isComplete(step);
              final bool reachable = step.index <= current.index;
              final Color accent = active || done
                  ? LightColor.secondaryColor
                  : BookingsColors.muted;
              return Padding(
                padding: const EdgeInsets.only(bottom: AppDimens.paddingX6),
                child: Material(
                  color: active
                      ? LightColor.secondaryColor.withValues(alpha: 0.08)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppDimens.radiusX10),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppDimens.radiusX10),
                    onTap: reachable ? () => onTap(step) : null,
                    child: Padding(
                      padding: const EdgeInsets.all(AppDimens.paddingX12),
                      child: Row(
                        children: <Widget>[
                          Container(
                            width: AppDimens.sizeX28,
                            height: AppDimens.sizeX28,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: active || done
                                  ? LightColor.secondaryColor
                                  : BookingsColors.page,
                              shape: BoxShape.circle,
                              border: Border.all(color: accent),
                            ),
                            child: done
                                ? Icon(
                                    Icons.check_rounded,
                                    size: 15,
                                    color: LightColor.inverseTextColor,
                                  )
                                : Text(
                                    '${step.index + 1}',
                                    style: textTheme.bodyTextSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: active
                                          ? LightColor.inverseTextColor
                                          : BookingsColors.muted,
                                    ),
                                  ),
                          ),
                          const SizedBox(width: AppDimens.sizeX12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  titleOf(step),
                                  style: textTheme.bodyTextSmall?.copyWith(
                                    color: active || done
                                        ? BookingsColors.ink
                                        : BookingsColors.muted,
                                    fontWeight: active
                                        ? FontWeight.w700
                                        : FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: AppDimens.sizeX2),
                                Text(
                                  step.hint,
                                  style: textTheme.bodyTextSmall?.copyWith(
                                    color: BookingsColors.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}

/// Minus, the number, plus.
class _CountStepper extends StatelessWidget {
  const _CountStepper({
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget button(IconData icon, int next) => IconButton.outlined(
      key: ValueKey<String>(next < value ? 'fewer-players' : 'more-players'),
      onPressed: next < min || next > max ? null : () => onChanged(next),
      style: IconButton.styleFrom(
        fixedSize: const Size(44, 44),
        foregroundColor: BookingsColors.ink,
        side: BorderSide(color: BookingsColors.fieldBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      icon: Icon(icon, size: 20),
    );
    return Row(
      children: <Widget>[
        button(Icons.remove_rounded, value - 1),
        Expanded(
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: bookingsText(
              context,
              size: 26,
              color: BookingsColors.ink,
              weight: FontWeight.w700,
              height: 1.2,
            ),
          ),
        ),
        button(Icons.add_rounded, value + 1),
      ],
    );
  }
}

class _PillRowLoading extends StatelessWidget {
  const _PillRowLoading();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppDimens.sizeX40,
      alignment: Alignment.centerLeft,
      child: SizedBox(
        width: AppDimens.sizeX18,
        height: AppDimens.sizeX18,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(LightColor.secondaryColor),
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.text,
    required this.onNext,
    required this.onBack,
    required this.backText,
    this.isBusy = false,
    this.inline = false,
  });

  final bool inline;

  final String text;
  final VoidCallback onNext;
  final VoidCallback onBack;
  final String backText;

  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final Widget buttons = Row(
      children: <Widget>[
        Expanded(
          child: OpponentButton(
            label: backText,
            height: 48,
            outlined: true,
            onTap: isBusy ? null : onBack,
          ),
        ),
        const SizedBox(width: AppDimens.paddingX12),
        Expanded(
          flex: 2,
          child: OpponentButton(
            label: text,
            height: 48,
            busy: isBusy,
            onTap: onNext,
          ),
        ),
      ],
    );
    if (!inline) return OpponentBottomBar(child: buttons);
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppDimens.paddingX20,
        AppDimens.paddingX12,
        AppDimens.paddingX20,
        AppDimens.paddingX16,
      ),
      decoration: BoxDecoration(
        color: BookingsColors.page,
        border: Border(top: BorderSide(color: BookingsColors.cardBorder)),
      ),
      child: Align(
        alignment: Alignment.topCenter,
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _kWizardColumnMaxWidth),
          child: buttons,
        ),
      ),
    );
  }
}

/// Last row of the team list: same shape as a team, but an action.
class _CreateTeamTile extends StatelessWidget {
  const _CreateTeamTile({required this.creating, required this.onTap});

  final bool creating;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: LightColor.transparentColor,
      borderRadius: BorderRadius.circular(AppDimens.radiusX12),
      child: InkWell(
        onTap: creating ? null : onTap,
        borderRadius: BorderRadius.circular(AppDimens.radiusX12),
        child: Container(
          constraints: const BoxConstraints(minHeight: AppDimens.sizeX48),
          padding: AppUtils().getPadding(all: AppDimens.paddingX12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppDimens.radiusX12),
            border: Border.all(color: BookingsColors.cardBorder),
          ),
          child: Row(
            children: <Widget>[
              SizedBox.square(
                dimension: AppDimens.sizeX20,
                child: creating
                    ? const CircularProgressIndicator(
                        strokeWidth: 2,
                        color: LightColor.secondaryColor,
                      )
                    : const Icon(
                        Icons.add_rounded,
                        size: AppDimens.sizeX20,
                        color: LightColor.secondaryColor,
                      ),
              ),
              const SizedBox(width: AppDimens.paddingX12),
              Expanded(
                child: Text(
                  StringConstants.createNewTeam,
                  style: FutsalTheme.getTextTheme(context).bodyTextMedium
                      ?.copyWith(
                        color: LightColor.secondaryColor,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SelectableTile extends StatelessWidget {
  const _SelectableTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = FutsalTheme.getTextTheme(context);
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(AppDimens.radiusX12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimens.radiusX12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: AppUtils().getPadding(all: AppDimens.paddingX12),
          decoration: BoxDecoration(
            color: BookingsColors.surface,
            borderRadius: BorderRadius.circular(AppDimens.radiusX12),
            border: Border.all(
              color: selected
                  ? LightColor.secondaryColor
                  : BookingsColors.cardBorder,
            ),
          ),
          child: Row(
            children: <Widget>[
              Icon(
                icon,
                size: AppDimens.sizeX20,
                color: selected
                    ? LightColor.secondaryColor
                    : BookingsColors.muted,
              ),
              const SizedBox(width: AppDimens.paddingX12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodyTextMedium?.copyWith(
                        color: BookingsColors.ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppDimens.sizeX2),
                    Text(
                      subtitle,
                      style: textTheme.bodyTextSmall?.copyWith(
                        color: BookingsColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                color: selected
                    ? LightColor.secondaryColor
                    : BookingsColors.muted,
                size: AppDimens.sizeX20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PickerTile extends StatelessWidget {
  const _PickerTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.selected,
    required this.actionLabel,
    required this.onTap,
    this.enabled = true,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool selected;
  final String actionLabel;
  final VoidCallback onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final textTheme = FutsalTheme.getTextTheme(context);
    final Color accent = !enabled
        ? BookingsColors.muted
        : selected
        ? LightColor.secondaryColor
        : BookingsColors.muted;
    return Opacity(
      opacity: enabled ? 1 : 0.55,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppDimens.radiusX10),
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(AppDimens.radiusX10),
          child: Container(
            padding: AppUtils().getPadding(all: AppDimens.paddingX12),
            decoration: BoxDecoration(
              color: BookingsColors.surface,
              borderRadius: BorderRadius.circular(AppDimens.radiusX12),
              border: Border.all(
                color: selected
                    ? LightColor.secondaryColor.withValues(alpha: 0.55)
                    : BookingsColors.cardBorder,
              ),
            ),
            child: Row(
              children: <Widget>[
                Icon(icon, size: AppDimens.sizeX20, color: accent),
                const SizedBox(width: AppDimens.paddingX12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyTextSmall?.copyWith(
                          color: BookingsColors.ink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppDimens.sizeX2),
                      Text(
                        value,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyTextSmall?.copyWith(
                          color: BookingsColors.muted,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppDimens.paddingX8),
                Text(
                  actionLabel,
                  style: textTheme.bodyTextSmall?.copyWith(
                    color: LightColor.secondaryColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: AppDimens.sizeX18,
                  color: BookingsColors.muted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ConfirmedVenueCard extends StatelessWidget {
  const _ConfirmedVenueCard({
    required this.title,
    required this.venue,
    required this.when,
    required this.slot,
    required this.fee,
    this.reference = '',
  });

  final String title;
  final String venue;
  final String when;
  final String slot;
  final int fee;
  final String reference;

  @override
  Widget build(BuildContext context) {
    final textTheme = FutsalTheme.getTextTheme(context);
    return Container(
      width: double.infinity,
      padding: AppUtils().getPadding(all: AppDimens.paddingX14),
      decoration: BoxDecoration(
        color: BookingsColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusX14),
        border: Border.all(color: BookingsColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(
                Icons.check_circle_rounded,
                size: AppDimens.sizeX18,
                color: LightColor.secondaryColor,
              ),
              const SizedBox(width: AppDimens.paddingX8),
              Text(
                title,
                style: textTheme.bodyTextSmall?.copyWith(
                  color: LightColor.secondaryColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.paddingX10),
          _MiniLine(icon: Icons.location_on_outlined, text: venue),
          const SizedBox(height: AppDimens.paddingX6),
          _MiniLine(
            icon: Icons.schedule_outlined,
            text: slot.isEmpty ? when : '$when · $slot',
          ),
          if (fee > 0) ...<Widget>[
            const SizedBox(height: AppDimens.paddingX6),
            _MiniLine(
              icon: Icons.payments_outlined,
              text: StringConstants.amountCourtFee(OpponentFmt.npr(fee)),
            ),
          ],
          if (reference.trim().isNotEmpty) ...<Widget>[
            const SizedBox(height: AppDimens.paddingX6),
            _MiniLine(
              icon: Icons.confirmation_number_outlined,
              text: StringConstants.bookingReferenceLine(reference.trim()),
            ),
          ],
        ],
      ),
    );
  }
}

class _MiniLine extends StatelessWidget {
  const _MiniLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, size: 14, color: BookingsColors.muted),
        const SizedBox(width: AppDimens.paddingX8),
        Expanded(
          child: Text(
            text,
            style: FutsalTheme.getTextTheme(context).bodyTextSmall?.copyWith(
              color: BookingsColors.ink,
              fontWeight: FontWeight.w600,
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onEdit,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final textTheme = FutsalTheme.getTextTheme(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, size: AppDimens.sizeX18, color: BookingsColors.muted),
        const SizedBox(width: AppDimens.paddingX10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                label,
                style: textTheme.bodyTextSmall?.copyWith(
                  color: BookingsColors.muted,
                ),
              ),
              const SizedBox(height: AppDimens.sizeX2),
              Text(
                value,
                style: textTheme.bodyTextSmall?.copyWith(
                  color: BookingsColors.ink,
                  fontWeight: FontWeight.w600,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppDimens.paddingX8),
        InkWell(
          onTap: onEdit,
          borderRadius: BorderRadius.circular(AppDimens.radiusX6),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            child: Text(
              StringConstants.edit,
              style: textTheme.bodyTextSmall?.copyWith(
                color: LightColor.secondaryColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _InlineRetry extends StatelessWidget {
  const _InlineRetry({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final textTheme = FutsalTheme.getTextTheme(context);

    return Container(
      padding: AppUtils().getPadding(
        symmetricHorizontal: AppDimens.paddingX10,
        symmetricVertical: AppDimens.paddingX8,
      ),
      decoration: BoxDecoration(
        color: LightColor.redLightColor.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(AppDimens.radiusX10),
      ),
      child: Row(
        children: <Widget>[
          Icon(
            Icons.cloud_off_rounded,
            size: AppDimens.sizeX16,
            color: LightColor.redColor,
          ),
          const SizedBox(width: AppDimens.paddingX8),
          Expanded(
            child: Text(
              message,
              style: textTheme.bodyTextSmall?.copyWith(
                color: BookingsColors.ink,
                fontWeight: FontWeight.w600,
                height: 1.3,
              ),
            ),
          ),
          const SizedBox(width: AppDimens.paddingX6),
          InkWell(
            onTap: onRetry,
            borderRadius: BorderRadius.circular(AppDimens.radiusX6),
            child: Padding(
              padding: AppUtils().getPadding(
                symmetricHorizontal: AppDimens.paddingX6,
                symmetricVertical: AppDimens.paddingX2,
              ),
              child: Text(
                StringConstants.retry,
                style: textTheme.bodyTextSmall?.copyWith(
                  color: LightColor.secondaryColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ValidationNote extends StatelessWidget {
  const _ValidationNote({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Icon(
          Icons.error_outline_rounded,
          size: AppDimens.sizeX16,
          color: LightColor.redColor,
        ),
        const SizedBox(width: AppDimens.paddingX6),
        Expanded(
          child: Text(
            message,
            style: FutsalTheme.getTextTheme(context).bodyMiniSubTitle?.copyWith(
              color: LightColor.redColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
