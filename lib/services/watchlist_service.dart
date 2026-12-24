import 'package:hive_flutter/hive_flutter.dart';
import '../models/media_item.dart';

class WatchlistService {
  static const String _boxName = 'watchlist';

  Box get _box => Hive.box(_boxName);

  String _buildKey(String userId, String uniqueKey) => '${userId}_$uniqueKey';

  List<MediaItem> getItems(String userId) {
    final prefix = '${userId}_';
    final items = <MediaItem>[];

    for (final entry in _box.toMap().entries) {
      if (entry.key.toString().startsWith(prefix) && entry.value is Map) {
        items.add(MediaItem.fromMap(entry.value as Map));
      }
    }
    return items;
  }

  MediaItem? getItem(String userId, String uniqueKey) {
    final raw = _box.get(_buildKey(userId, uniqueKey));
    if (raw is Map) {
      return MediaItem.fromMap(raw);
    }
    return null;
  }

  Future<void> saveItem(String userId, MediaItem item) async {
    await _box.put(_buildKey(userId, item.uniqueKey), item.toMap());
  }

  Future<void> deleteItem(String userId, String uniqueKey) async {
    await _box.delete(_buildKey(userId, uniqueKey));
  }
}