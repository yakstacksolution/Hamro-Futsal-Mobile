import 'package:flutter/material.dart';
import 'package:hamro_futsal/core/theme/app_colors.dart';
import 'package:hamro_futsal/core/theme/futsal_text.dart';
import 'package:hamro_futsal/core/theme/futsal_theme.dart';
import 'package:hamro_futsal/core/utils/dimens.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';
import 'package:hamro_futsal/core/widgets/custom_button.dart';
import 'package:hamro_futsal/core/widgets/custom_cancel_button.dart';
import 'package:hamro_futsal/core/widgets/custom_text_field.dart';

class RejectBookingResult {
  const RejectBookingResult({this.note});
  final String? note;
}

/// Asks before a booking is turned down, with room for a reason.
class RejectBookingSheet extends StatefulWidget {
  const RejectBookingSheet({super.key});

  @override
  State<RejectBookingSheet> createState() => _RejectBookingSheetState();
}

class _RejectBookingSheetState extends State<RejectBookingSheet> {
  final TextEditingController _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  void _submit() {
    final String note = _noteController.text.trim();
    Navigator.of(
      context,
    ).pop(RejectBookingResult(note: note.isEmpty ? null : note));
  }

  @override
  Widget build(BuildContext context) {
    final FutsalTextTheme textTheme = FutsalTheme.getTextTheme(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          StringConstants.rejectBooking,
          style: textTheme.bodyTextLarge?.copyWith(
            color: LightColor.primaryTextColor,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          StringConstants.rejectBookingConfirmation,
          style: textTheme.bodyTextSmall?.copyWith(
            color: LightColor.secondaryTextColor,
          ),
        ),
        const SizedBox(height: 20),
        CustomTextField(
          key: const Key('reject-note-field'),
          labelText: StringConstants.rejectionReason,
          controller: _noteController,
          isRequired: false,
          maxLines: 3,
          minLines: 2,
          textCapitalization: TextCapitalization.sentences,
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: CustomCancelButton(
                onPressed: () => Navigator.of(context).pop(),
                minHeight: AppDimens.sizeX42,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: CustomButton(
                key: const Key('confirm-reject-booking-button'),
                text: StringConstants.reject,
                onPressed: _submit,
                backgroundColor: LightColor.redColor,
                minHeight: AppDimens.sizeX42,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
