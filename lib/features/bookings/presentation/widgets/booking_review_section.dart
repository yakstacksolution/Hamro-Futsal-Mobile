import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hamro_futsal/core/theme/app_colors.dart';
import 'package:hamro_futsal/core/theme/futsal_theme.dart';
import 'package:hamro_futsal/core/utils/dimens.dart';
import 'package:hamro_futsal/core/widgets/custom_button.dart';
import 'package:hamro_futsal/core/widgets/custom_text_field.dart';
import 'package:hamro_futsal/features/bookings/data/model/booking_review_model.dart';
import 'package:hamro_futsal/features/bookings/presentation/bloc/booking_details_bloc/booking_details_bloc.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/bookings_phone_style.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';

class BookingReviewSection extends StatefulWidget {
  const BookingReviewSection({super.key, required this.bookingId});

  final int bookingId;

  @override
  State<BookingReviewSection> createState() => _BookingReviewSectionState();
}

class _BookingReviewSectionState extends State<BookingReviewSection> {
  final TextEditingController _reviewCtrl = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  int _rating = 0;
  bool _ratingMissing = false;

  @override
  void dispose() {
    _reviewCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final bool textValid = _formKey.currentState?.validate() ?? false;
    setState(() => _ratingMissing = _rating == 0);
    if (!textValid || _rating == 0) return;
    FocusScope.of(context).unfocus();
    context.read<BookingDetailsBloc>().add(
      SubmitBookingReviewEvent(
        bookingId: widget.bookingId,
        rating: _rating.toDouble(),
        review: _reviewCtrl.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BookingDetailsBloc, BookingDetailsState>(
      buildWhen: (BookingDetailsState p, BookingDetailsState c) =>
          p.reviewStatus != c.reviewStatus ||
          p.review != c.review ||
          p.reviewError != c.reviewError,
      builder: (BuildContext context, BookingDetailsState state) {
        if (state.isCheckingReview) return const _ReviewCheckingCard();
        if (state.hasReviewed && state.review != null) {
          return _SubmittedReviewCard(review: state.review!);
        }
        if (!state.canReview && !state.isSubmittingReview) {
          return const SizedBox.shrink();
        }
        return _ReviewForm(
          formKey: _formKey,
          controller: _reviewCtrl,
          rating: _rating,
          ratingMissing: _ratingMissing,
          isSubmitting: state.isSubmittingReview,
          errorText: state.reviewError,
          onRating: (int value) => setState(() {
            _rating = value;
            _ratingMissing = false;
          }),
          onSubmit: _submit,
        );
      },
    );
  }
}

class _ReviewForm extends StatelessWidget {
  const _ReviewForm({
    required this.formKey,
    required this.controller,
    required this.rating,
    required this.ratingMissing,
    required this.isSubmitting,
    required this.errorText,
    required this.onRating,
    required this.onSubmit,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController controller;
  final int rating;
  final bool ratingMissing;
  final bool isSubmitting;
  final String? errorText;
  final ValueChanged<int> onRating;
  final VoidCallback onSubmit;

  static List<String> get _ratingWords => <String>[
    StringConstants.ratingPoor,
    StringConstants.ratingFair,
    StringConstants.ratingGood,
    StringConstants.ratingGreat,
    StringConstants.ratingExcellent,
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = FutsalTheme.getTextTheme(context);
    return _ReviewCard(
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              StringConstants.howWasYourGame,
              style: textTheme.bodyTextMedium?.copyWith(
                color: BookingsColors.ink,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppDimens.sizeX2),
            Text(
              StringConstants.ratingHelpsOtherPlayers,
              style: textTheme.bodyTextSmall?.copyWith(
                color: BookingsColors.muted,
                height: 1.4,
              ),
            ),
            const SizedBox(height: AppDimens.sizeX12),
            Row(
              children: <Widget>[
                for (int star = 1; star <= 5; star++)
                  _StarButton(
                    filled: star <= rating,
                    onTap: isSubmitting ? null : () => onRating(star),
                  ),
                if (rating > 0) ...<Widget>[
                  const SizedBox(width: AppDimens.sizeX8),
                  Text(
                    _ratingWords[rating - 1],
                    style: textTheme.bodyTextSmall?.copyWith(
                      color: LightColor.brandTextColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ],
            ),
            if (ratingMissing) ...<Widget>[
              const SizedBox(height: AppDimens.sizeX4),
              Text(
                StringConstants.pickStarRatingFirst,
                style: textTheme.bodyTextSmall?.copyWith(
                  color: LightColor.redColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: AppDimens.sizeX12),
            CustomTextField(
              labelText: StringConstants.yourReview,
              hintText: StringConstants.reviewHint,
              controller: controller,
              minLines: 3,
              maxLines: 5,
              readOnly: isSubmitting,
              textCapitalization: TextCapitalization.sentences,
              keyboardType: TextInputType.multiline,
              textInputAction: TextInputAction.newline,
              ensureVisibleOnFocus: true,
              validator: (String? value) {
                final String text = value?.trim() ?? '';
                if (text.isEmpty) {
                  return StringConstants.writeAFewWordsAboutVenue;
                }
                if (text.length < 10) {
                  return StringConstants.aLittleMoreDetailPlease;
                }
                return null;
              },
              autovalidateMode: AutovalidateMode.onUserInteraction,
            ),
            if (errorText != null) ...<Widget>[
              const SizedBox(height: AppDimens.sizeX8),
              Text(
                errorText!,
                style: textTheme.bodyTextSmall?.copyWith(
                  color: LightColor.redColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: AppDimens.sizeX14),
            CustomButton(
              text: StringConstants.submitReview,
              icon: Icons.rate_review_outlined,
              isLoading: isSubmitting,
              onPressed: onSubmit,
            ),
          ],
        ),
      ),
    );
  }
}

class _SubmittedReviewCard extends StatelessWidget {
  const _SubmittedReviewCard({required this.review});

  final BookingReviewModel review;

  @override
  Widget build(BuildContext context) {
    final textTheme = FutsalTheme.getTextTheme(context);
    return _ReviewCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(_statusIcon, size: AppDimens.sizeX18, color: _statusColor),
              const SizedBox(width: AppDimens.sizeX6),
              Expanded(
                child: Text(
                  review.statusLabel.isEmpty
                      ? StringConstants.youReviewedThisBooking
                      : StringConstants.reviewStatus(
                          review.statusLabel.toLowerCase(),
                        ),
                  style: textTheme.bodyTextSmall?.copyWith(
                    color: BookingsColors.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (review.statusLabel.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimens.paddingX8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: _statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppDimens.radiusX20),
                    border: Border.all(
                      color: _statusColor.withValues(alpha: 0.28),
                    ),
                  ),
                  child: Text(
                    review.statusLabel,
                    style: textTheme.bodyMiniSubTitle?.copyWith(
                      color: _statusColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppDimens.sizeX10),
          Row(
            children: <Widget>[
              for (int star = 1; star <= 5; star++)
                Icon(
                  star <= review.rating.round()
                      ? Icons.star_rounded
                      : Icons.star_outline_rounded,
                  size: AppDimens.sizeX18,
                  color: LightColor.ratingColor,
                ),
              const SizedBox(width: AppDimens.sizeX8),
              Text(
                review.rating.toStringAsFixed(1),
                style: textTheme.bodyTextSmall?.copyWith(
                  color: BookingsColors.muted,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          if (review.review.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppDimens.sizeX10),
            Text(
              review.review,
              style: textTheme.bodyTextSmall?.copyWith(
                color: BookingsColors.muted,
                height: 1.55,
              ),
            ),
          ],
          if (review.displayDate.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppDimens.sizeX8),
            Text(
              review.displayDate,
              style: textTheme.bodyMiniSubTitle?.copyWith(
                color: BookingsColors.muted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Color get _statusColor {
    return switch (review.status.trim().toLowerCase()) {
      'pending' => LightColor.warningColor,
      'approved' => LightColor.brandTextColor,
      'rejected' => LightColor.redColor,
      _ => LightColor.brandTextColor,
    };
  }

  IconData get _statusIcon {
    return switch (review.status.trim().toLowerCase()) {
      'pending' => Icons.hourglass_top_rounded,
      'approved' => Icons.check_circle_rounded,
      'rejected' => Icons.cancel_rounded,
      _ => Icons.check_circle_rounded,
    };
  }
}

class _ReviewCheckingCard extends StatelessWidget {
  const _ReviewCheckingCard();

  @override
  Widget build(BuildContext context) {
    return _ReviewCard(
      child: Row(
        children: <Widget>[
          SizedBox(
            width: AppDimens.sizeX16,
            height: AppDimens.sizeX16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: LightColor.brandTextColor,
            ),
          ),
          const SizedBox(width: AppDimens.sizeX10),
          Text(
            StringConstants.checkingYourReview,
            style: FutsalTheme.getTextTheme(context).bodyTextSmall?.copyWith(
              color: BookingsColors.muted,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimens.paddingX14),
      decoration: BoxDecoration(
        color: BookingsColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusX14),
        border: Border.all(color: BookingsColors.cardBorder),
      ),
      child: child,
    );
  }
}

class _StarButton extends StatelessWidget {
  const _StarButton({required this.filled, required this.onTap});

  final bool filled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.only(right: AppDimens.paddingX4),
        child: AnimatedScale(
          duration: const Duration(milliseconds: 140),
          scale: filled ? 1.08 : 1,
          child: Icon(
            filled ? Icons.star_rounded : Icons.star_outline_rounded,
            size: AppDimens.sizeX32,
            color: filled ? LightColor.ratingColor : LightColor.iconGrey,
          ),
        ),
      ),
    );
  }
}
