// Shared building blocks for the Services screens: nav tile, empty state
// and the pay-to QR carousel.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hamro_futsal/core/theme/app_colors.dart';
import 'package:hamro_futsal/core/widgets/attachment_viewer.dart';
import 'package:hamro_futsal/core/theme/futsal_theme.dart';
import 'package:hamro_futsal/core/utils/custom_image_view.dart';
import 'package:hamro_futsal/core/utils/dimens.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';
import 'package:hamro_futsal/features/services/data/model/service_qr_code.dart';
import 'package:hamro_futsal/features/futsal_details/data/model/payment_qr_model.dart';

class ServiceNavTile extends StatelessWidget {
  const ServiceNavTile({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle = '',
    this.iconColor,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  final Color? iconColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = FutsalTheme.getTextTheme(context);
    final Color accent = iconColor == null
        ? LightColor.brandTextColor
        : LightColor.categoryAccent(iconColor!);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimens.paddingX14,
            vertical: AppDimens.paddingX12,
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: LightColor.categoryContainer(accent),
                  borderRadius: BorderRadius.circular(AppDimens.radiusX10),
                ),
                child: Icon(icon, size: 18, color: accent),
              ),
              const SizedBox(width: AppDimens.paddingX12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodyTextSmall?.copyWith(
                        color: LightColor.primaryTextColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (subtitle.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyTextSmall?.copyWith(
                          color: LightColor.hintTextColor,
                          fontSize: AppDimens.fontBodySubTitle,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: LightColor.iconGrey,
                size: AppDimens.sizeX20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ServiceEmptyState extends StatelessWidget {
  const ServiceEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final textTheme = FutsalTheme.getTextTheme(context);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.paddingX32,
        vertical: AppDimens.paddingX40,
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: LightColor.categoryContainer(LightColor.secondaryColor),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 28,
              color: LightColor.brandTextColor.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: AppDimens.paddingX14),
          Text(
            title,
            style: textTheme.bodyTextMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: LightColor.primaryTextColor,
            ),
          ),
          const SizedBox(height: AppDimens.paddingX6),
          Text(
            body,
            textAlign: TextAlign.center,
            style: textTheme.bodyTextSmall?.copyWith(
              color: LightColor.secondaryTextColor,
            ),
          ),
        ],
      ),
    );
  }
}

class ServiceQrCarouselCard extends StatefulWidget {
  const ServiceQrCarouselCard({
    super.key,
    required this.codes,
    required this.amountLabel,
    required this.amountValue,
    this.fallbackQr,
    this.fallbackPayeeName = '',
    this.payeePhone = '',
  });

  final List<ServiceQrCode> codes;

  final String amountLabel;
  final String amountValue;

  final PaymentQrModel? fallbackQr;
  final String fallbackPayeeName;
  final String payeePhone;

  @override
  State<ServiceQrCarouselCard> createState() => _ServiceQrCarouselCardState();
}

class _ServiceQrCarouselCardState extends State<ServiceQrCarouselCard> {
  final PageController _controller = PageController();
  int _index = 0;

  static const double _qrSize = AppDimens.sizeX180;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<ServiceQrCode> get _slides => widget.codes.isNotEmpty
      ? widget.codes
      : <ServiceQrCode>[
          ServiceQrCode(
            title: widget.fallbackPayeeName,
            qr: widget.fallbackQr ?? const PaymentQrModel(),
          ),
        ];

  Widget? _downloadAction(ServiceQrCode code, {Color? color}) {
    if (!code.hasQr) return null;
    return AttachmentDownloadAction(
      key: ValueKey<String>('settlement-qr-download-${code.id}'),
      bytes: code.qr.qrImageBytes,
      url: code.qr.qrImageUrl,
      fileName: _fileName(code),
      color: color,
      tooltip: StringConstants.saveQrCode,
    );
  }

  String _fileName(ServiceQrCode code) {
    final String label =
        (code.title.isEmpty ? widget.fallbackPayeeName : code.title)
            .trim()
            .toLowerCase()
            .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
            .replaceAll(RegExp(r'^-+|-+$'), '');
    return label.isEmpty ? 'commission-qr' : 'commission-qr-$label';
  }

  void _zoom(ServiceQrCode code) {
    if (!code.hasQr) return;
    final Widget? saveAction = _downloadAction(
      code,
      color: LightColor.onQrSurface,
    );
    showDialog<void>(
      context: context,
      builder: (BuildContext context) => Dialog(
        backgroundColor: LightColor.qrSurface,
        insetPadding: const EdgeInsets.all(AppDimens.paddingX24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusX16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppDimens.paddingX24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              _QrImage(qr: code.qr, size: AppDimens.sizeX250),
              if (code.title.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppDimens.sizeX12),
                Text(
                  code.title,
                  textAlign: TextAlign.center,
                  style: FutsalTheme.getTextTheme(context).bodyTextMedium
                      ?.copyWith(
                        color: LightColor.onQrSurface,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ],
              if (saveAction != null) saveAction,
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = FutsalTheme.getTextTheme(context);
    final List<ServiceQrCode> slides = _slides;
    final bool isSlider = slides.length > 1;
    final int active = _index.clamp(0, slides.length - 1);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimens.paddingX14),
      decoration: BoxDecoration(
        color: LightColor.cardColor,
        borderRadius: BorderRadius.circular(AppDimens.radiusX12),
        border: Border.all(color: LightColor.dividerColor),
      ),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                Icons.qr_code_2_rounded,
                size: AppDimens.sizeX18,
                color: LightColor.brandTextColor,
              ),
              const SizedBox(width: AppDimens.paddingX6),
              Expanded(
                child: Text(
                  isSlider
                      ? StringConstants.scanAnyQrToPay
                      : StringConstants.scanToPay,
                  style: textTheme.bodyTextSmall?.copyWith(
                    color: LightColor.primaryTextColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (isSlider)
                Text(
                  '${active + 1}/${slides.length}',
                  style: textTheme.bodyMiniSubTitle?.copyWith(
                    color: LightColor.secondaryTextColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              // Downloads the slide the vendor is looking at, not the first.
              ?_downloadAction(slides[active]),
            ],
          ),
          const SizedBox(height: AppDimens.paddingX12),
          SizedBox(
            // The card is sized to its content rather than a guessed constant:
            // the QR box plus the single label line under it.
            height: _qrSize + AppDimens.sizeX24,
            child: PageView.builder(
              controller: _controller,
              itemCount: slides.length,
              physics: isSlider
                  ? const BouncingScrollPhysics()
                  : const NeverScrollableScrollPhysics(),
              onPageChanged: (int i) => setState(() => _index = i),
              itemBuilder: (BuildContext context, int i) {
                final ServiceQrCode code = slides[i];
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    GestureDetector(
                      onTap: () => _zoom(code),
                      child: Container(
                        padding: const EdgeInsets.all(AppDimens.paddingX8),
                        decoration: BoxDecoration(
                          color: LightColor.qrSurface,
                          borderRadius: BorderRadius.circular(
                            AppDimens.radiusX10,
                          ),
                        ),
                        child: _QrImage(
                          qr: code.qr,
                          size: _qrSize - AppDimens.sizeX16,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppDimens.sizeX6),
                    Text(
                      code.title.isEmpty
                          ? widget.fallbackPayeeName
                          : code.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodyTextSmall?.copyWith(
                        color: LightColor.primaryTextColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          if (isSlider) ...<Widget>[
            const SizedBox(height: AppDimens.sizeX10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List<Widget>.generate(slides.length, (int i) {
                final bool isActive = i == active;
                return GestureDetector(
                  onTap: () => _controller.animateToPage(
                    i,
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutCubic,
                  ),
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimens.paddingX2,
                      vertical: AppDimens.paddingX4,
                    ),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOut,
                      height: AppDimens.sizeX6,
                      // The active dot stretches instead of only recolouring,
                      // so position reads without counting dots.
                      width: isActive ? AppDimens.sizeX18 : AppDimens.sizeX6,
                      decoration: BoxDecoration(
                        color: isActive
                            ? LightColor.brandTextColor
                            : LightColor.dividerColor,
                        borderRadius: BorderRadius.circular(
                          AppDimens.radiusX50,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ],
          const SizedBox(height: AppDimens.paddingX12),
          Divider(height: 1, thickness: 1, color: LightColor.dividerColor),
          const SizedBox(height: AppDimens.paddingX12),
          _RecipientRow(
            label: widget.amountLabel,
            value: widget.amountValue,
            emphasise: true,
          ),
        ],
      ),
    );
  }
}

class _QrImage extends StatelessWidget {
  const _QrImage({required this.qr, required this.size});

  final PaymentQrModel qr;
  final double size;

  @override
  Widget build(BuildContext context) {
    final Uint8List? bytes = qr.qrImageBytes;
    if (bytes != null) {
      return Image.memory(
        bytes,
        width: size,
        height: size,
        fit: BoxFit.contain,
        gaplessPlayback: true,
        errorBuilder: (_, __, ___) => _placeholder(),
      );
    }
    final String? url = qr.qrImageUrl;
    if (url != null && url.isNotEmpty) {
      return CustomImageView(
        url: url,
        width: size,
        height: size,
        fit: BoxFit.contain,
      );
    }
    return _placeholder();
  }

  Widget _placeholder() => SizedBox(
    width: size,
    height: size,
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Icon(
          Icons.qr_code_2_rounded,
          size: size * 0.4,
          color: LightColor.onQrSurfaceMuted,
        ),
        const SizedBox(height: AppDimens.sizeX6),
        Text(
          StringConstants.qrUnavailable,
          style: TextStyle(
            color: LightColor.onQrSurfaceMuted,
            fontSize: AppDimens.sizeX12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    ),
  );
}

class _RecipientRow extends StatelessWidget {
  const _RecipientRow({
    required this.label,
    required this.value,
    this.emphasise = false,
  });

  final String label;
  final String value;
  final bool emphasise;

  @override
  Widget build(BuildContext context) {
    final textTheme = FutsalTheme.getTextTheme(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: textTheme.bodyTextSmall?.copyWith(
              color: LightColor.secondaryTextColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Text(
          value,
          style: textTheme.bodyTextSmall?.copyWith(
            color: emphasise
                ? LightColor.brandTextColor
                : LightColor.primaryTextColor,
            fontWeight: emphasise ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
