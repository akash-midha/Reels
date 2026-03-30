import '../models/reel.dart';

/// Built-in reels so the app runs without Firestore. URLs are public Google sample MP4s.
const List<Reel> kDemoReels = [
  Reel(
    id: 'demo_blazes',
    videoUrl:
        'https://storage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4',
    username: 'sample_tv',
    caption: 'Short vertical-style sample',
    description: 'From Google’s GTV sample bucket — good for testing playback.',
    likes: 45200,
  ),
  Reel(
    id: 'demo_escapes',
    videoUrl:
        'https://storage.googleapis.com/gtv-videos-bucket/sample/ForBiggerEscapes.mp4',
    username: 'travel_reels',
    caption: 'Another quick sample clip',
    description: 'Swipe up for the next reel.',
    likes: 89100,
  ),
  Reel(
    id: 'demo_fun',
    videoUrl:
        'https://storage.googleapis.com/gtv-videos-bucket/sample/ForBiggerFun.mp4',
    username: 'fun_feed',
    caption: 'Fun sample — loops while you scroll',
    description: 'Uses the same CDN as Chromecast demo videos.',
    likes: 210300,
  ),
  Reel(
    id: 'demo_bunny',
    videoUrl:
        'https://storage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
    username: 'open_movie',
    caption: 'Big Buck Bunny (longer file)',
    description: 'Heavier download — useful to see caching after first play.',
    likes: 990000,
  ),
  Reel(
    id: 'demo_elephants',
    videoUrl:
        'https://storage.googleapis.com/gtv-videos-bucket/sample/ElephantsDream.mp4',
    username: 'blender_studio',
    caption: 'Elephants Dream — open movie',
    description: 'Another longer sample for preload testing.',
    likes: 156000,
  ),
  Reel(
    id: 'demo_joyrides',
    videoUrl:
        'https://storage.googleapis.com/gtv-videos-bucket/sample/ForBiggerJoyrides.mp4',
    username: 'road_trips',
    caption: 'Joyrides — Chromecast sample',
    description: 'Same public bucket; good for testing another short MP4.',
    likes: 67200,
  ),
  Reel(
    id: 'demo_meltdowns',
    videoUrl:
        'https://storage.googleapis.com/gtv-videos-bucket/sample/ForBiggerMeltdowns.mp4',
    username: 'drama_clips',
    caption: 'Meltdowns sample',
    description: 'Another GTV demo clip for variety in the feed.',
    likes: 83400,
  ),
  Reel(
    id: 'demo_subaru',
    videoUrl:
        'https://storage.googleapis.com/gtv-videos-bucket/sample/SubaruOutbackOnStreetAndDirt.mp4',
    username: 'auto_shorts',
    caption: 'Subaru on street and dirt',
    description: 'Longer automotive sample from the bucket.',
    likes: 128000,
  ),
  Reel(
    id: 'demo_bullrun',
    videoUrl:
        'https://storage.googleapis.com/gtv-videos-bucket/sample/WeAreGoingOnBullrun.mp4',
    username: 'bullrun_tv',
    caption: 'Going on Bullrun',
    description: 'Extra reel for scrolling and preload behavior.',
    likes: 41500,
  ),
];
