import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../models/anime.dart';
import '../services/library_service.dart';
import '../l10n/app_localizations.dart';

class PlayerScreen extends StatefulWidget {
  static const String route = '/player';
  final Anime anime;
  const PlayerScreen({
    super.key,
    required this.anime,
  });

  @override
  State<PlayerScreen> createState() =>
      _PlayerScreenState();
}

class _PlayerScreenState
    extends State<PlayerScreen> {
  late VideoPlayerController _controller;
  bool _ready = false;
  bool _error = false;

  @override
  void initState() {
    super.initState();

    // ghi lịch sử khi bắt đầu phát
    WidgetsBinding.instance.addPostFrameCallback((
      _,
    ) {
      library.addToHistory(widget.anime.id);
    });

    _controller =
        VideoPlayerController.networkUrl(
            Uri.parse(widget.anime.trailerUrl),
          )
          ..setLooping(true)
          ..initialize()
              .then((_) {
                if (!mounted) return;
                setState(() {
                  _ready = true;
                });
                _controller.play();
              })
              .catchError((_) {
                if (!mounted) return;
                setState(() {
                  _error = true;
                });
              });

    _controller.setVolume(1.0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _togglePlay() {
    if (!_ready || _error) return;
    setState(() {
      _controller.value.isPlaying
          ? _controller.pause()
          : _controller.play();
    });
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.anime;

    return Scaffold(
      appBar: AppBar(
        title: Text(a.title),
        actions: [
          IconButton(
            tooltip: AppLocalizations.of(context).translate('player_favorite_tooltip'),
            icon: AnimatedBuilder(
              animation: library,
              builder: (_, __) => Icon(
                library.isFavorite(a.id)
                    ? Icons.favorite
                    : Icons.favorite_border,
              ),
            ),
            onPressed: () =>
                library.toggleFavorite(a.id),
          ),
          IconButton(
            tooltip: AppLocalizations.of(context).translate('player_download_tooltip'),
            icon: AnimatedBuilder(
              animation: library,
              builder: (_, __) => Icon(
                library.isDownloaded(a.id)
                    ? Icons.download_done
                    : Icons
                          .download_for_offline_outlined,
              ),
            ),
            onPressed: () =>
                library.isDownloaded(a.id)
                ? library.removeDownload(a.id)
                : library.addDownload(a.id),
          ),
        ],
      ),
      body: Center(
        child: AspectRatio(
          aspectRatio: _ready && !_error
              ? _controller.value.aspectRatio
              : 16 / 9,
          child: _error
              ? const _PlayerError()
              : !_ready
              ? const _PlayerLoading()
              : Stack(
                  alignment:
                      Alignment.bottomCenter,
                  children: [
                    VideoPlayer(_controller),
                    _ControlsOverlay(
                      controller: _controller,
                      onToggle: _togglePlay,
                    ),
                    VideoProgressIndicator(
                      _controller,
                      allowScrubbing: true,
                      padding:
                          const EdgeInsets.only(
                            bottom: 4,
                          ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _PlayerLoading extends StatelessWidget {
  const _PlayerLoading();
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: SizedBox(
        height: 32,
        width: 32,
        child: CircularProgressIndicator(
          strokeWidth: 2.6,
        ),
      ),
    );
  }
}

class _PlayerError extends StatelessWidget {
  const _PlayerError();
  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black12,
      child: Center(
        child: Text(
          AppLocalizations.of(context).translate('player_error'),
        ),
      ),
    );
  }
}

class _ControlsOverlay extends StatelessWidget {
  const _ControlsOverlay({
    required this.controller,
    required this.onToggle,
  });
  final VideoPlayerController controller;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final isPlaying = controller.value.isPlaying;
    return Stack(
      children: <Widget>[
        Positioned.fill(
          child: Material(
            color: Colors.transparent,
            child: InkWell(onTap: onToggle),
          ),
        ),
        Center(
          child: AnimatedOpacity(
            opacity: isPlaying ? 0.0 : 1.0,
            duration: const Duration(
              milliseconds: 200,
            ),
            child: IconButton(
              iconSize: 72,
              onPressed: onToggle,
              icon: const Icon(
                Icons.play_circle_filled,
              ),
            ),
          ),
        ),
        Positioned(
          right: 8,
          top: 8,
          child: IconButton(
            tooltip: controller.value.volume == 0
                ? AppLocalizations.of(context).translate('unmute')
                : AppLocalizations.of(context).translate('mute'),
            icon: Icon(
              controller.value.volume == 0
                  ? Icons.volume_off
                  : Icons.volume_up,
            ),
            onPressed: () {
              final vol =
                  controller.value.volume == 0
                  ? 1.0
                  : 0.0;
              controller.setVolume(vol);
            },
          ),
        ),
      ],
    );
  }
}
