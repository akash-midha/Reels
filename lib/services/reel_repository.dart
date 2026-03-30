import 'package:cloud_firestore/cloud_firestore.dart';

import '../data/demo_reels.dart';
import '../models/reel.dart';

abstract class ReelRepository {
  Stream<List<Reel>> watchReels({String? orderByField});
}

/// Streams reel documents from the `reels` collection.
class FirestoreReelRepository implements ReelRepository {
  FirestoreReelRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  /// Optional [orderByField] may require a composite index in the Firebase console.
  @override
  Stream<List<Reel>> watchReels({String? orderByField}) {
    Query<Map<String, dynamic>> q = _db.collection('reels');
    if (orderByField != null && orderByField.isNotEmpty) {
      q = q.orderBy(orderByField);
    }
    return q.snapshots().map(
          (snap) => snap.docs
              .map(Reel.fromDoc)
              .where((r) => r.videoUrl.isNotEmpty)
              .toList(),
        );
  }
}

/// Local list from [kDemoReels] — no network except for video files.
class DemoReelRepository implements ReelRepository {
  DemoReelRepository({List<Reel>? reels}) : _reels = reels ?? kDemoReels;

  final List<Reel> _reels;

  @override
  Stream<List<Reel>> watchReels({String? orderByField}) =>
      Stream<List<Reel>>.value(List.unmodifiable(_reels));
}
