import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/media_item.dart';
import '../providers/watchlist_provider.dart';
import '../widgets/media_card.dart';
import 'detail_screen.dart';

class MyListScreen extends StatelessWidget {
  const MyListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final watchlist = context.watch<WatchlistProvider>();
    final planList = watchlist.byStatus('plan_to_watch');
    final watchingList = watchlist.byStatus('watching');
    final completedList = watchlist.byStatus('completed');

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Listem'),
          bottom: TabBar(
            tabs: [
              Tab(text: 'İzleyecek (${planList.length})'),
              Tab(text: 'İzliyorum (${watchingList.length})'),
              Tab(text: 'İzledim (${completedList.length})'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildGrid(
              context,
              planList,
              'İzleyecekler listen henüz boş.\nKeşfet sekmesinden film veya dizi ekleyebilirsin.',
            ),
            _buildGrid(
              context,
              watchingList,
              'Şu an izlediğin bir içerik yok.',
            ),
            _buildGrid(
              context,
              completedList,
              'Tamamladığın bir film veya dizi henüz yok.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGrid(
    BuildContext context,
    List<MediaItem> items,
    String emptyMessage,
  ) {
    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.bookmarks_outlined, size: 52, color: Colors.grey),
              const SizedBox(height: 12),
              Text(
                emptyMessage,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade400),
              ),
            ],
          ),
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 200,
        childAspectRatio: 0.65,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        String? badge;
        if (item.mediaType == 'tv' && item.status == 'watching') {
          badge = 'Bölüm ${item.currentEpisode}';
        } else if (item.userRating != null) {
          badge = 'Puanın: ${item.userRating}/10';
        }

        return MediaCard(
          item: item,
          badgeText: badge,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => DetailScreen(item: item),
              ),
            );
          },
        );
      },
    );
  }
}