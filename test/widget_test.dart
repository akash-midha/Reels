import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reels_app/models/reel.dart';
import 'package:reels_app/services/video_cache_service.dart';
import 'package:reels_app/widgets/reel_item.dart';

void main() {
  testWidgets('ReelItem shows @username in overlay', (WidgetTester tester) async {
    const reel = Reel(
      id: 't1',
      videoUrl: 'https://example.com/clip.mp4',
      username: 'demo',
      caption: 'Hello',
      description: 'More text',
      likes: 1200,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 400,
            height: 800,
            child: ReelItem(
              reel: reel,
              isActive: false,
              videoCache: VideoCacheService(),
              isLiked: false,
              displayLikes: reel.likes,
              onLikeTap: () {},
            ),
          ),
        ),
      ),
    );

    expect(find.text('@demo'), findsOneWidget);
    expect(find.text('Hello'), findsOneWidget);
  });
}
