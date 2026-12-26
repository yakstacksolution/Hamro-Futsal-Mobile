import 'package:flutter/material.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/bookings_phone_style.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/widgets/opponent_common.dart';

/// Stands in for individual games until they are ready.
class IndividualComingSoonPage extends StatelessWidget {
  const IndividualComingSoonPage({super.key, required this.onPlayWithTeam});

  /// Back to what works today: a match for a team.
  final VoidCallback onPlayWithTeam;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
     builder: (BuildContext context, BoxConstraints box) =>
        SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: box.maxHeight),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 72),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        Icons.sports_soccer_rounded,
                        size: 44,
                        color: BookingsColors.green,
                      ),
                      const SizedBox(height: 18),
                      Text(
                        StringConstants.individualComingSoon,
                        textAlign: TextAlign.center,
                        style: bookingsText(
                          context,
                          size: 20,
                          color: BookingsColors.ink,
                          weight: FontWeight.w700,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        StringConstants.individualComingSoonMessage,
                        textAlign: TextAlign.center,
                        style: bookingsText(
                          context,
                          size: 15,
                          color: BookingsColors.muted,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 24),
                      OpponentButton(
                        label: StringConstants.playWithTeam,
                        outlined: true,
                        onTap: onPlayWithTeam,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
  );
}
