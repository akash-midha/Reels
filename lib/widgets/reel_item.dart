import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../models/reel.dart';
import '../services/video_cache_service.dart';

class ReelItem extends StatefulWidget {
  const ReelItem({
    super.key,
    required this.reel,
    required this.isActive,
    required this.videoCache,
    required this.isLiked,
    required this.displayLikes,
    required this.onLikeTap,
  });

  final Reel reel;
  final bool isActive;
  final VideoCacheService videoCache;
  final bool isLiked;
  final int displayLikes;
  final VoidCallback onLikeTap;

  @override
  State<ReelItem> createState() => _ReelItemState();
}

class _ReelItemState extends State<ReelItem> {
  VideoPlayerController? _controller;
  bool _loading = true;
  Object? _error;

  @override
  void initState() {
    super.initState();
    if (widget.isActive) {
      _ensureLoadedAndPlay();
    }
  }

  @override
  void didUpdateWidget(covariant ReelItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.reel.id != oldWidget.reel.id) {
      _disposeController();
      if (widget.isActive) {
        _ensureLoadedAndPlay();
      }
      return;
    }
    if (widget.isActive != oldWidget.isActive) {
      if (widget.isActive) {
        _ensureLoadedAndPlay();
      } else {
        _controller?.pause();
      }
    }
  }

  @override
  void dispose() {
    _disposeController();
    super.dispose();
  }

  void _disposeController() {
    _controller?.dispose();
    _controller = null;
  }

  Future<void> _ensureLoadedAndPlay() async {
    final c = _controller;
    if (c != null && c.value.isInitialized) {
      await c.play();
      return;
    }
    await _loadVideo();
  }

  Future<void> _loadVideo() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final url = widget.reel.videoUrl;
      final cached = await widget.videoCache.getCachedFileIfAvailable(url);
      if (!mounted) return;

      late final VideoPlayerController next;
      if (cached != null) {
        next = VideoPlayerController.file(cached);
      } else {
        next = VideoPlayerController.networkUrl(Uri.parse(url));
      }
      await next.initialize();
      await next.setLooping(true);
      if (!mounted) return;
      _disposeController();
      _controller = next;
      setState(() => _loading = false);
      if (widget.isActive) {
        await next.play();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = e;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: Colors.black, child: _buildVideoLayer()),
        _BottomGradient(),
        _ReelOverlay(
          reel: widget.reel,
          isLiked: widget.isLiked,
          displayLikes: widget.displayLikes,
          onLikeTap: widget.onLikeTap,
        ),
      ],
    );
  }

  Widget _buildVideoLayer() {
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Could not load video\n$_error',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
        ),
      );
    }
    final c = _controller;
    if (c == null || !c.value.isInitialized) {
      if (!widget.isActive) {
        return const SizedBox.shrink();
      }
      if (_loading) {
        return const Center(
          child: SizedBox(
            width: 40,
            height: 40,
            child: CircularProgressIndicator(
              color: Colors.white54,
              strokeWidth: 2,
            ),
          ),
        );
      }
      return const SizedBox.shrink();
    }
    return FittedBox(
      fit: BoxFit.cover,
      clipBehavior: Clip.hardEdge,
      child: SizedBox(
        width: c.value.size.width,
        height: c.value.size.height,
        child: VideoPlayer(c),
      ),
    );
  }
}

class _BottomGradient extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.transparent,
              Colors.black.withValues(alpha: 0.55),
            ],
            stops: const [0.55, 1],
          ),
        ),
      ),
    );
  }
}

class _ReelOverlay extends StatelessWidget {
  const _ReelOverlay({
    required this.reel,
    required this.isLiked,
    required this.displayLikes,
    required this.onLikeTap,
  });

  final Reel reel;
  final bool isLiked;
  final int displayLikes;
  final VoidCallback onLikeTap;

  static String _formatLikes(int n) {
    if (n >= 1e6) return '${(n / 1e6).toStringAsFixed(1)}M';
    if (n >= 1e3) return '${(n / 1e3).toStringAsFixed(1)}K';
    return '$n';
  }

  @override
  Widget build(BuildContext context) {
    final caption = reel.caption.isNotEmpty ? reel.caption : reel.description;
    final sub = reel.caption.isNotEmpty && reel.description.isNotEmpty
        ? reel.description
        : '';

    return SafeArea(
      child: Stack(
        children: [
          Positioned(
            left: 16,
            right: 88,
            bottom: 24,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '@${reel.username}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    shadows: [Shadow(blurRadius: 8, color: Colors.black54)],
                  ),
                ),
                if (caption.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    caption,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      height: 1.25,
                      shadows: [Shadow(blurRadius: 6, color: Colors.black45)],
                    ),
                  ),
                ],
                if (sub.isNotEmpty && sub != caption) ...[
                  const SizedBox(height: 6),
                  Text(
                    sub,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 13,
                      height: 1.2,
                      shadows: const [Shadow(blurRadius: 6, color: Colors.black45)],
                    ),
                  ),
                ],
              ],
            ),
          ),
          Positioned(
            right: 12,
            bottom: 100,
            child: GestureDetector(
              onTap: onLikeTap,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.favorite,
                      color: isLiked ? Colors.redAccent : Colors.white,
                      size: 36,
                      shadows: const [
                        Shadow(blurRadius: 8, color: Colors.black45),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _formatLikes(displayLikes),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        shadows: [Shadow(blurRadius: 6, color: Colors.black45)],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
