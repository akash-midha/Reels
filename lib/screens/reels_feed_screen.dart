import 'dart:async';

import 'package:flutter/material.dart';

import '../models/reel.dart';
import '../services/reel_repository.dart';
import '../services/video_cache_service.dart';
import '../widgets/reel_item.dart';

/// How many videos ahead of the current index to warm in the disk cache.
const int kPreloadAhead = 4;

class ReelsFeedScreen extends StatefulWidget {
  ReelsFeedScreen({
    super.key,
    ReelRepository? repository,
    VideoCacheService? videoCache,
  })  : repository = repository ?? DemoReelRepository(),
        videoCache = videoCache ?? VideoCacheService();

  final ReelRepository repository;
  final VideoCacheService videoCache;

  @override
  State<ReelsFeedScreen> createState() => _ReelsFeedScreenState();
}

class _ReelsFeedScreenState extends State<ReelsFeedScreen> {
  final PageController _pageController = PageController();
  late final StreamSubscription<List<Reel>> _reelsSub;

  List<Reel> _reels = const [];
  Object? _streamError;
  bool _loading = true;
  int _currentIndex = 0;
  final Set<String> _userLikedReelIds = {};

  @override
  void initState() {
    super.initState();
    _reelsSub = widget.repository.watchReels().listen(
      _onReels,
      onError: (Object e, StackTrace _) {
        if (mounted) {
          setState(() {
            _streamError = e;
            _loading = false;
          });
        }
      },
    );
  }

  void _onReels(List<Reel> reels) {
    if (!mounted) return;
    var index = _currentIndex;
    var didClamp = false;
    if (reels.isNotEmpty && index >= reels.length) {
      index = reels.length - 1;
      didClamp = true;
    }
    setState(() {
      _reels = reels;
      _streamError = null;
      _loading = false;
      _currentIndex = reels.isEmpty ? 0 : index;
    });
    if (reels.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (didClamp && _pageController.hasClients) {
        _pageController.jumpToPage(_currentIndex);
      }
      _preloadAround(_currentIndex, reels);
    });
  }

  @override
  void dispose() {
    _reelsSub.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() => _currentIndex = index);
    _preloadAround(index, _reels);
  }

  void _toggleLike(String reelId) {
    setState(() {
      if (_userLikedReelIds.contains(reelId)) {
        _userLikedReelIds.remove(reelId);
      } else {
        _userLikedReelIds.add(reelId);
      }
    });
  }

  void _preloadAround(int index, List<Reel> reels) {
    if (reels.isEmpty) return;
    final urls = <String>[];
    for (var i = 0; i <= kPreloadAhead && index + i < reels.length; i++) {
      urls.add(reels[index + i].videoUrl);
    }
    widget.videoCache.preloadUrls(urls);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          _buildBody(),
          if (Navigator.canPop(context))
            SafeArea(
              child: Align(
                alignment: Alignment.topLeft,
                child: IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_streamError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Firestore error:\n$_streamError',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70),
          ),
        ),
      );
    }
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white54),
      );
    }
    if (_reels.isEmpty) {
      return const Center(
        child: Text(
          'No reels yet.\nAdd documents to the "reels" collection.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white70, height: 1.4),
        ),
      );
    }

    final reels = _reels;
    return PageView.builder(
      controller: _pageController,
      scrollDirection: Axis.vertical,
      itemCount: reels.length,
      onPageChanged: _onPageChanged,
      itemBuilder: (context, index) {
        final reel = reels[index];
        final liked = _userLikedReelIds.contains(reel.id);
        final displayLikes = reel.likes + (liked ? 1 : 0);
        return ReelItem(
          key: ValueKey(reel.id),
          reel: reel,
          isActive: index == _currentIndex,
          videoCache: widget.videoCache,
          isLiked: liked,
          displayLikes: displayLikes,
          onLikeTap: () => _toggleLike(reel.id),
        );
      },
    );
  }
}
