import 'dart:async';
import 'dart:io';

import 'package:flutter_cache_manager/flutter_cache_manager.dart';

/// Extends HTTP cache validity so short `Cache-Control` from CDNs does not
/// force a full re-download every open.
class _FloorHttpFileService extends HttpFileService {
  _FloorHttpFileService(this._floor);

  final Duration _floor;

  @override
  Future<FileServiceResponse> get(
    String url, {
    Map<String, String>? headers,
  }) async {
    final inner = await super.get(url, headers: headers);
    return _FloorResponse(inner, _floor);
  }
}

class _FloorResponse implements FileServiceResponse {
  _FloorResponse(this._inner, this._floor) : _t = DateTime.now();

  final FileServiceResponse _inner;
  final Duration _floor;
  final DateTime _t;

  @override
  Stream<List<int>> get content => _inner.content;

  @override
  int? get contentLength => _inner.contentLength;

  @override
  int get statusCode => _inner.statusCode;

  @override
  DateTime get validTill {
    final min = _t.add(_floor);
    return _inner.validTill.isAfter(min) ? _inner.validTill : min;
  }

  @override
  String? get eTag => _inner.eTag;

  @override
  String get fileExtension => _inner.fileExtension;
}

final class ReelVideoCacheManager {
  ReelVideoCacheManager._();

  static final CacheManager instance = CacheManager(
    Config(
      'reelVideoV1',
      stalePeriod: const Duration(days: 365),
      maxNrOfCacheObjects: 100,
      fileService: _FloorHttpFileService(const Duration(days: 180)),
    ),
  );
}

/// Do not prefetch full file when HEAD says the asset is larger than this
/// (large demos still play via streaming in the player).
const int kMaxPrefetchVideoBytes = 28 * 1024 * 1024;

class VideoCacheService {
  VideoCacheService({CacheManager? cache})
      : _cache = cache ?? ReelVideoCacheManager.instance;

  final CacheManager _cache;

  Future<File> getVideoFile(String url) => _cache.getSingleFile(url);

  Future<File?> getCachedFileIfAvailable(String url) async {
    final info = await _cache.getFileFromCache(url);
    if (info == null) return null;
    final f = info.file;
    if (!await f.exists() || await f.length() == 0) return null;
    return f;
  }

  void preloadUrls(Iterable<String> urls) {
    for (final url in urls) {
      if (url.isEmpty) continue;
      unawaited(_preloadOne(url));
    }
  }

  Future<void> _preloadOne(String url) async {
    try {
      if (await getCachedFileIfAvailable(url) != null) return;
      if (!await _underMaxPrefetchSize(url)) return;
      await _cache.getSingleFile(url);
    } catch (_) {}
  }

  Future<bool> _underMaxPrefetchSize(String url) async {
    final client = HttpClient();
    HttpClientResponse? resp;
    try {
      final req = await client.headUrl(Uri.parse(url));
      resp = await req.close().timeout(const Duration(seconds: 12));
      final len = resp.contentLength;
      return len <= 0 || len <= kMaxPrefetchVideoBytes;
    } catch (_) {
      return true;
    } finally {
      await resp?.drain<void>();
      client.close(force: true);
    }
  }
}
