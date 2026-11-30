import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';

import '../../theme/ec_colors.dart';
import '../../theme/ec_theme.dart';
import '../../widgets/ec_kit.dart';
import '../../widgets/ec_widgets.dart'
    show ecSnack, EcButton, EcButtonStyle, EcCard;
import 'emergency_media.dart';

class EmergencyVideoPlayer extends StatefulWidget {
  const EmergencyVideoPlayer({super.key, required this.media});

  final EmergencyMedia media;

  @override
  State<EmergencyVideoPlayer> createState() => _EmergencyVideoPlayerState();
}

class _EmergencyVideoPlayerState extends State<EmergencyVideoPlayer> {
  VideoPlayerController? _controller;
  MediaDownloadStatus? _status;
  bool _loading = true;
  bool _downloading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final status = await EmergencyMediaStore.status(widget.media);
    try {
      final controller = await EmergencyMediaStore.controller(widget.media);
      if (!mounted) return;
      setState(() {
        _status = status;
        _controller = controller;
        _loading = false;
      });
      await _controller?.setLooping(false);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _status = status;
        _error = '$error';
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _download() async {
    setState(() => _downloading = true);
    try {
      await EmergencyMediaStore.download(widget.media);
      final status = await EmergencyMediaStore.status(widget.media);
      if (!mounted) return;
      setState(() => _status = status);
      ecSnack(context, 'Video downloaded for offline use.');
    } catch (error) {
      if (mounted) ecSnack(context, '$error');
    } finally {
      if (mounted) setState(() => _downloading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final media = widget.media;
    return Scaffold(
      backgroundColor: EcColors.bg,
      body: Stack(
        children: [
          const Positioned.fill(child: EcAmbient()),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
              children: [
                Row(
                  children: [
                    EcIconCircleButton(
                      icon: Icons.arrow_back_rounded,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        media.title,
                        style: EcTheme.h3.copyWith(fontSize: 16),
                      ),
                    ),
                    EcPill(
                      label: 'INSTRUCTIONAL VIDEO',
                      color: EcColors.blue800,
                      soft: EcColors.blueSoft,
                      fontSize: 9,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: AspectRatio(
                    aspectRatio: _controller?.value.aspectRatio ?? 16 / 9,
                    child: _loading
                        ? const Center(child: CircularProgressIndicator())
                        : _controller == null
                            ? Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: Text(
                                    _error == null
                                        ? 'This video is not available yet. '
                                              'Written guidance remains available offline.'
                                        : 'Could not open the video. '
                                              'Written guidance remains available offline.',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              )
                            : Stack(
                                alignment: Alignment.center,
                                children: [
                                  VideoPlayer(_controller!),
                                  GestureDetector(
                                    onTap: () {
                                      final controller = _controller!;
                                      setState(() {
                                        if (controller.value.isPlaying) {
                                          controller.pause();
                                        } else {
                                          controller.play();
                                        }
                                      });
                                    },
                                    child: Container(
                                      width: 54,
                                      height: 54,
                                      decoration: BoxDecoration(
                                        color: Colors.black54,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.white54,
                                        ),
                                      ),
                                      child: Icon(
                                        _controller!.value.isPlaying
                                            ? Icons.pause_rounded
                                            : Icons.play_arrow_rounded,
                                        color: Colors.white,
                                        size: 30,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                  ),
                ),
                const SizedBox(height: 14),
                EcCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(media.title, style: EcTheme.h3),
                      const SizedBox(height: 3),
                      Text(
                        '${media.organization} · ${media.category}',
                        style: EcTheme.small,
                      ),
                      if (media.description.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          media.description,
                          style: EcTheme.body.copyWith(height: 1.45),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          EcPill(
                            label: media.language.toUpperCase(),
                            color: EcColors.ink2,
                            soft: EcColors.canvasAlt,
                          ),
                          if (media.duration.isNotEmpty)
                            EcPill(
                              label: media.duration,
                              color: EcColors.ink2,
                              soft: EcColors.canvasAlt,
                            ),
                          EcPill(
                            label: _status?.downloaded == true
                                ? 'Available offline'
                                : media.offlineAllowed &&
                                        EmergencyMediaStore.supportsOfflineDownload
                                    ? 'Offline download available'
                                    : 'Online only',
                            color: _status?.downloaded == true
                                ? EcColors.emerald700
                                : media.offlineAllowed &&
                                        EmergencyMediaStore.supportsOfflineDownload
                                    ? EcColors.blue800
                                    : EcColors.amber800,
                            soft: _status?.downloaded == true
                                ? EcColors.mint
                                : media.offlineAllowed &&
                                        EmergencyMediaStore.supportsOfflineDownload
                                    ? EcColors.blueSoft
                                    : EcColors.amberSoft,
                          ),
                        ],
                      ),
                      if (media.reviewedAt != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          'Last reviewed ${_date(media.reviewedAt!)}',
                          style: EcTheme.tiny.copyWith(fontSize: 9.5),
                        ),
                      ],
                      if (media.offlineAllowed &&
                          EmergencyMediaStore.supportsOfflineDownload &&
                          _status?.downloaded != true) ...[
                        const SizedBox(height: 10),
                        EcButton(
                          label: _downloading
                              ? 'Downloading…'
                              : 'Download for offline use',
                          icon: Icons.download_rounded,
                          style: EcButtonStyle.secondary,
                          height: 42,
                          onPressed: _downloading ? null : _download,
                        ),
                      ],
                      if (media.sourceUrl.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        TextButton.icon(
                          onPressed: () => _openSource(media.sourceUrl),
                          icon: const Icon(
                            Icons.open_in_new_rounded,
                            size: 15,
                          ),
                          label: const Text('Open original source'),
                        ),
                      ],
                      const SizedBox(height: 4),
                      Text(
                        'Instructional video only. It does not replace practical '
                        'first-aid training.',
                        style: EcTheme.tiny.copyWith(fontSize: 9.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openSource(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasScheme) return;
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && mounted) {
      ecSnack(context, 'Could not open the original source.');
    }
  }

  String _date(DateTime value) {
    final local = value.toLocal();
    return '${local.year}-${local.month.toString().padLeft(2, '0')}-'
        '${local.day.toString().padLeft(2, '0')}';
  }
}
