# Reels (Flutter)

Short vertical video feed: **home → full-screen reels**, **likes**, **disk cache**, and optional **Firestore**.

## Quick start (demo, no Firebase)

```bash
flutter pub get && flutter run
```

Default data is `lib/data/demo_reels.dart` (`kDemoReels`): captions, like counts, and public sample MP4 URLs.

To use Firestore instead, set `kUseFirestore = true` in `lib/main.dart`, run `flutterfire configure`, and add documents to the `reels` collection (schema below).

---

## How the code is organized

| Piece | Role |
|--------|------|
| `lib/main.dart` | `WidgetsFlutterBinding`, optional Firebase init, `MaterialApp` with a **warm yellow** dark `ColorScheme`, `home: HomeScreen(...)`. |
| `lib/screens/home_screen.dart` | Simple gradient + title + **Start scrolling** → pushes `ReelsFeedScreen`. |
| `lib/screens/reels_feed_screen.dart` | Subscribes to `ReelRepository.watchReels()`, vertical `PageView`, tracks active index, **session likes** (`Set` of liked ids), **preload** next reels, **back** when the route can pop. |
| `lib/widgets/reel_item.dart` | One reel: loads video, **file from cache if present** else **network stream** (`VideoPlayerController.networkUrl`), play/pause when `isActive`, overlay + **heart** (toggle like / count +1). |
| `lib/services/reel_repository.dart` | `DemoReelRepository` (static list) or `FirestoreReelRepository` (snapshots of `reels`). |
| `lib/services/video_cache_service.dart` | `flutter_cache_manager` with a dedicated cache id, **longer HTTP cache validity** (wrapper around `HttpFileService`), `getCachedFileIfAvailable`, full download via `getSingleFile`, **prefetch** with **HEAD** to skip files larger than `kMaxPrefetchVideoBytes`. |
| `lib/models/reel.dart` | `Reel` model + `fromDoc` for Firestore. |
| `lib/data/demo_reels.dart` | Built-in `List<Reel>` for offline demo. |

### Playback and cache

- **Small / cached clips:** If the file is already on disk (`getFileFromCache`), playback uses `VideoPlayerController.file`.
- **Large or first-time clips:** Uses **streaming** (`VideoPlayerController.networkUrl`) so playback is not blocked until a full download finishes.
- **Preload:** After each page change, the next `kPreloadAhead` URLs are passed to `preloadUrls`. Only assets under **28 MB** (after HEAD) are fully prefetched; bigger ones rely on streaming when opened.

### Likes

- Likes are kept in `ReelsFeedScreen` as `_userLikedReelIds`. The UI shows **base `likes` + 1** when the id is in the set. Tapping the heart toggles membership (not persisted to Firestore in this demo).

### Theme

- `ColorScheme.fromSeed(seedColor: 0xFFF2C84A, brightness: dark)` for a **gold / yellow** accent on a dark surface.

---

## Firebase (optional)

1. Create a project, enable **Firestore**.
2. `dart pub global activate flutterfire_cli` → `flutterfire configure` (updates `lib/firebase_options.dart` and platform files).
3. Add `google-services.json` (Android) and `GoogleService-Info.plist` (iOS) if needed.

Example read-only rules for a public feed:

```text
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /reels/{id} {
      allow read: if true;
      allow write: if false;
    }
  }
}
```

## Firestore `reels` document fields

| Field | Type | Notes |
|--------|------|--------|
| `videoUrl` | string | HTTPS URL; progressive MP4 works well with `video_player`. |
| `username` | string | Shown as `@username`. |
| `caption` | string | Main on-screen line. |
| `description` | string | Secondary line when caption is set. |
| `likes` | number | Shown as the base count before the user’s +1. |

---

## Commands

```bash
flutter pub get
flutter run
flutter test
```

 (`flutter pub get` — fix typo - user will notice)

Let me fix README typo `pubkey` -> `pub get`
</think>


<｜tool▁calls▁begin｜><｜tool▁call▁begin｜>
StrReplace