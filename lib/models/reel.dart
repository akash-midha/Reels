import 'package:cloud_firestore/cloud_firestore.dart';

class Reel {
  const Reel({
    required this.id,
    required this.videoUrl,
    required this.username,
    required this.caption,
    required this.description,
    required this.likes,
  });

  final String id;
  final String videoUrl;
  final String username;
  /// Short line shown on the reel (e.g. hook).
  final String caption;
  /// Longer text from Firestore (`description`).
  final String description;
  final int likes;

  factory Reel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return Reel(
      id: doc.id,
      videoUrl: (data['videoUrl'] as String?)?.trim() ?? '',
      username: (data['username'] as String?)?.trim() ?? 'user',
      caption: (data['caption'] as String?)?.trim() ?? '',
      description: (data['description'] as String?)?.trim() ?? '',
      likes: _asInt(data['likes']),
    );
  }

  static int _asInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    return 0;
  }
}
