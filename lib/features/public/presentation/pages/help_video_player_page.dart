import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';
import 'package:hamro_futsal/core/theme/app_colors.dart';
import 'package:hamro_futsal/core/theme/futsal_theme.dart';
import 'package:hamro_futsal/core/utils/app_utils.dart';
import 'package:hamro_futsal/core/utils/custom_image_view.dart';
import 'package:hamro_futsal/core/utils/dimens.dart';
import 'package:hamro_futsal/core/utils/responsive.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';
import 'package:hamro_futsal/core/widgets/custom_app_bar.dart';
import 'package:hamro_futsal/features/public/data/model/help_video_model.dart';
import 'package:hamro_futsal/features/public/presentation/widgets/help_videos_tab.dart';

class HelpVideoPlayerPage extends StatefulWidget {
  const HelpVideoPlayerPage({
    super.key,
    required this.initial,
    required this.playlist,
  });

  final HelpVideo initial;

  final List<HelpVideo> playlist;

  @override
  State<HelpVideoPlayerPage> createState() => _HelpVideoPlayerPageState();
}

/// The embedded player runs in a webview: `webview_flutter` has no Windows
/// or Linux implementation, and YouTube refuses to play embeds inside the
/// macOS WKWebView (the page is loaded from a string, so it sends no
/// referrer — error 152/153). Desktop opens the video on YouTube instead.
bool get _supportsInlinePlayer =>
    kIsWeb ||
    defaultTargetPlatform == TargetPlatform.android ||
    defaultTargetPlatform == TargetPlatform.iOS;

class _HelpVideoPlayerPageState extends State<HelpVideoPlayerPage> {
  YoutubePlayerController? _controller;
  final ScrollController _scrollController = ScrollController();
  late HelpVideo _current = widget.initial;

  @override
  void initState() {
    super.initState();
    if (!_supportsInlinePlayer) {
      // The user tapped play: start it in the browser straight away.
      WidgetsBinding.instance.addPostFrameCallback((_) => _openOnYouTube());
      return;
    }
    _controller = YoutubePlayerController.fromVideoId(
      videoId: _current.youtubeId,
      autoPlay: true,
      params: const YoutubePlayerParams(
        showFullscreenButton: true,
        strictRelatedVideos: true,
        showVideoAnnotations: false,
      ),
    );
  }

  @override
  void dispose() {
    _controller?.close();
    _scrollController.dispose();
    super.dispose();
  }

  List<HelpVideo> get _upNext => widget.playlist
      // By guide, not by video id: several guides can share one video.
      .where((HelpVideo v) => v != _current)
      .toList(growable: false);

  Future<void> _openOnYouTube() async {
    final Uri uri = Uri.https('www.youtube.com', '/watch', <String, String>{
      'v': _current.youtubeId,
    });
    bool launched = false;
    try {
      launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
    if (!launched && mounted) {
      AppUtils().showSnackBar(
        context,
        MsgType.error,
        StringConstants.couldNotOpenThisLink,
      );
    }
  }

  void _select(HelpVideo video) {
    setState(() => _current = video);
    final YoutubePlayerController? controller = _controller;
    if (controller == null) {
      _openOnYouTube();
    } else {
      controller.loadVideoById(videoId: video.youtubeId);
    }
    // Bring the details of the new video back into view.
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  Widget _player(
    double maxWidth,
    double maxHeight, {
    double heightShare = 0.6,
  }) {
    final double width = math.min(maxWidth, maxHeight * heightShare * 16 / 9);
    return ColoredBox(
      color: Colors.black,
      child: Center(
        child: SizedBox(
          width: width,
          child: _controller == null
              ? _ExternalVideoCard(video: _current, onPlay: _openOnYouTube)
              : YoutubePlayer(
                  controller: _controller!,
                  backgroundColor: Colors.black,
                ),
        ),
      ),
    );
  }

  List<Widget> _upNextSlivers(List<HelpVideo> upNext) => <Widget>[
    SliverPadding(
      padding: AppUtils().getPadding(
        left: AppDimens.paddingX16,
        right: AppDimens.paddingX16,
        top: AppDimens.paddingX8,
        bottom: AppDimens.paddingX12,
      ),
      sliver: SliverToBoxAdapter(
        child: Text(
          StringConstants.upNext,
          style: FutsalTheme.getTextTheme(context).bodyTextSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: LightColor.primaryTextColor,
            letterSpacing: 0.2,
          ),
        ),
      ),
    ),
    SliverPadding(
      padding: AppUtils().getPadding(
        left: AppDimens.paddingX16,
        right: AppDimens.paddingX16,
        bottom: AppDimens.paddingX24,
      ),
      sliver: SliverList.separated(
        itemCount: upNext.length,
        separatorBuilder: (_, __) => const SizedBox(height: AppDimens.sizeX12),
        itemBuilder: (BuildContext context, int index) => HelpVideoRow(
          video: upNext[index],
          onTap: () => _select(upNext[index]),
        ),
      ),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final List<HelpVideo> upNext = _upNext;
    return Scaffold(
      backgroundColor: LightColor.background,
      appBar: CustomAppBar(title: StringConstants.videos),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            // Desktop: player and details on the left, "Up next" beside them.
            if (context.isDesktop && upNext.isNotEmpty) {
              const double sidebar = 380;
              return Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      children: <Widget>[
                        _player(
                          constraints.maxWidth - sidebar,
                          constraints.maxHeight,
                          heightShare: 0.7,
                        ),
                        Expanded(
                          child: SingleChildScrollView(
                            controller: _scrollController,
                            physics: const BouncingScrollPhysics(),
                            child: _VideoDetails(video: _current),
                          ),
                        ),
                      ],
                    ),
                  ),
                  VerticalDivider(width: 1, color: LightColor.dividerColor),
                  SizedBox(
                    width: sidebar,
                    child: CustomScrollView(
                      physics: const BouncingScrollPhysics(),
                      slivers: <Widget>[
                        const SliverToBoxAdapter(
                          child: SizedBox(height: AppDimens.paddingX8),
                        ),
                        ..._upNextSlivers(upNext),
                      ],
                    ),
                  ),
                ],
              );
            }
            return Column(
              children: <Widget>[
                // Pinned above the scrolling details, so the video keeps
                // playing in view while the user browses what is next.
                _player(constraints.maxWidth, constraints.maxHeight),
                Expanded(
                  child: CustomScrollView(
                    controller: _scrollController,
                    physics: const BouncingScrollPhysics(),
                    slivers: <Widget>[
                      SliverToBoxAdapter(child: _VideoDetails(video: _current)),
                      if (upNext.isNotEmpty) ..._upNextSlivers(upNext),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _VideoDetails extends StatelessWidget {
  const _VideoDetails({required this.video});

  final HelpVideo video;

  @override
  Widget build(BuildContext context) {
    final textTheme = FutsalTheme.getTextTheme(context);
    return Container(
      width: double.infinity,
      margin: AppUtils().getPadding(all: AppDimens.paddingX16),
      padding: AppUtils().getPadding(all: AppDimens.paddingX14),
      decoration: BoxDecoration(
        color: LightColor.cardColor,
        borderRadius: BorderRadius.circular(AppDimens.radiusX12),
        border: Border.all(color: LightColor.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (video.category != null || video.duration != null) ...<Widget>[
            Row(
              children: <Widget>[
                if (video.category != null)
                  Flexible(
                    child: Container(
                      padding: AppUtils().getPadding(
                        symmetricHorizontal: AppDimens.paddingX8,
                        symmetricVertical: AppDimens.paddingX4,
                      ),
                      decoration: BoxDecoration(
                        color: LightColor.secondaryColor.withValues(
                          alpha: 0.10,
                        ),
                        borderRadius: BorderRadius.circular(
                          AppDimens.radiusX20,
                        ),
                      ),
                      child: Text(
                        video.category!.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyMiniSubTitle?.copyWith(
                          color: LightColor.brandTextColor,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ),
                const Spacer(),
                if (video.duration != null) ...<Widget>[
                  Icon(
                    Icons.schedule_rounded,
                    size: AppDimens.sizeX14,
                    color: LightColor.secondaryTextColor,
                  ),
                  const SizedBox(width: AppDimens.sizeX4),
                  Text(
                    video.duration!,
                    style: textTheme.bodyMiniSubTitle?.copyWith(
                      color: LightColor.secondaryTextColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: AppDimens.sizeX8),
          ],
          Text(
            video.title,
            style: textTheme.bodyTextMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: LightColor.primaryTextColor,
              height: 1.3,
            ),
          ),
          if (video.description != null) ...<Widget>[
            const SizedBox(height: AppDimens.sizeX8),
            Text(
              video.description!,
              style: textTheme.bodyTextSmall?.copyWith(
                color: LightColor.secondaryTextColor,
                height: 1.5,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Desktop stand-in for the embedded player: the thumbnail, which opens the
/// video on YouTube in the browser.
class _ExternalVideoCard extends StatelessWidget {
  const _ExternalVideoCard({required this.video, required this.onPlay});

  final HelpVideo video;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    final textTheme = FutsalTheme.getTextTheme(context);
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Material(
        color: Colors.black,
        child: InkWell(
          onTap: onPlay,
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              CustomImageView(
                url: video.thumbnailUrl,
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover,
              ),
              const ColoredBox(color: Color(0x59000000)),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Container(
                      width: AppDimens.sizeX64,
                      height: AppDimens.sizeX64,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        size: 40,
                        color: Color(0xFFFF0000),
                      ),
                    ),
                    const SizedBox(height: AppDimens.sizeX12),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          StringConstants.watchOnYouTube,
                          style: textTheme.bodyTextMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: AppDimens.sizeX6),
                        const Icon(
                          Icons.open_in_new_rounded,
                          size: AppDimens.sizeX16,
                          color: Colors.white,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
