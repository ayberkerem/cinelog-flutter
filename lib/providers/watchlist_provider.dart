import 'package:flutter/material.dart';
import '../models/media_item.dart';
import '../services/watchlist_service.dart';

class WatchlistProvider extends ChangeNotifier {
  final WatchlistService _service = WatchlistService();
  String? _currentUser;
  List<MediaItem> _items = [];

  List<MediaItem> get items => List.unmodifiable(_items);

  void syncUser(String? userId) {
    if (_currentUser == userId) return;
    _currentUser = userId;
    _items = userId == null ? [] : _service.getItems(userId);
  }

  List<MediaItem> byStatus(String status) {
    return _items.where((item) => item.status == status).toList();
  }

  MediaItem? findByKey(String uniqueKey) {
    for (final item in _items) {
      if (item.uniqueKey == uniqueKey) return item;
    }
    return null;
  }

  bool isSaved(String uniqueKey) => findByKey(uniqueKey) != null;

  // Profil ekranındaki istatistikler
  int get planToWatchCount => byStatus('plan_to_watch').length;
  int get watchingCount => byStatus('watching').length;
  int get completedCount => byStatus('completed').length;

  double get averageUserRating {
    final rated = _items.where((item) => item.userRating != null).toList();
    if (rated.isEmpty) return 0.0;
    final sum = rated.fold<int>(0, (acc, item) => acc + item.userRating!);
    return sum / rated.length;
  }

  Future<void> saveItem(MediaItem item) async {
    if (_currentUser == null) return;
    await _service.saveItem(_currentUser!, item);
    _items = _service.getItems(_currentUser!);
    notifyListeners();
  }

  Future<void> removeItem(String uniqueKey) async {
    if (_currentUser == null) return;
    await _service.deleteItem(_currentUser!, uniqueKey);
    _items = _service.getItems(_currentUser!);
    notifyListeners();
  }

  Future<void> updateEpisode(String uniqueKey, int delta) async {
    final item = findByKey(uniqueKey);
    if (item == null || _currentUser == null) return;

    final next = item.currentEpisode + delta;
    item.currentEpisode = next < 0 ? 0 : next;
    await saveItem(item);
  }
}