import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/media_item.dart';
import '../providers/watchlist_provider.dart';

class DetailScreen extends StatefulWidget {
  final MediaItem item;

  const DetailScreen({super.key, required this.item});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late final TextEditingController _noteController;
  late String _status;
  late int _currentEpisode;
  int? _userRating;
  bool _isSaved = false;

  @override
  void initState() {
    super.initState();
    final savedItem =
        context.read<WatchlistProvider>().findByKey(widget.item.uniqueKey);

    if (savedItem != null) {
      _isSaved = true;
      _status = savedItem.status;
      _currentEpisode = savedItem.currentEpisode;
      _userRating = savedItem.userRating;
      _noteController = TextEditingController(text: savedItem.userNote ?? '');
    } else {
      _isSaved = false;
      _status = widget.item.status;
      _currentEpisode = widget.item.currentEpisode;
      _userRating = widget.item.userRating;
      _noteController = TextEditingController(text: widget.item.userNote ?? '');
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final noteText = _noteController.text.trim();
    final updatedItem = MediaItem(
      tmdbId: widget.item.tmdbId,
      mediaType: widget.item.mediaType,
      title: widget.item.title,
      overview: widget.item.overview,
      posterPath: widget.item.posterPath,
      voteAverage: widget.item.voteAverage,
      releaseDate: widget.item.releaseDate,
      status: _status,
      currentEpisode: _currentEpisode,
      userRating: _userRating,
      userNote: noteText.isEmpty ? null : noteText,
    );

    final alreadySaved = _isSaved;
    await context.read<WatchlistProvider>().saveItem(updatedItem);

    if (!mounted) return;
    setState(() => _isSaved = true);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          alreadySaved ? 'Değişiklikler kaydedildi.' : 'Listene eklendi.',
        ),
      ),
    );
  }

  Future<void> _remove() async {
    await context.read<WatchlistProvider>().removeItem(widget.item.uniqueKey);
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Listeden çıkarıldı.')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final year = item.releaseDate.length >= 4
        ? item.releaseDate.substring(0, 4)
        : 'Bilinmiyor';

    return Scaffold(
      appBar: AppBar(
        title: Text(item.title),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: SizedBox(
                        width: 130,
                        height: 195,
                        child: item.fullPosterUrl.isNotEmpty
                            ? CachedNetworkImage(
                                imageUrl: item.fullPosterUrl,
                                fit: BoxFit.cover,
                                placeholder: (context, url) => const Center(
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                ),
                                errorWidget: (context, url, error) =>
                                    _buildFallbackPoster(),
                              )
                            : _buildFallbackPoster(),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              Chip(
                                label: Text(
                                  item.mediaType == 'tv' ? 'Dizi' : 'Film',
                                ),
                              ),
                              Chip(label: Text(year)),
                              Chip(
                                avatar: const Icon(
                                  Icons.star,
                                  size: 16,
                                  color: Colors.amber,
                                ),
                                label: Text(item.voteAverage.toStringAsFixed(1)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Text(
                  'Özet',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Text(
                  item.overview.isEmpty ? 'Özet bulunmuyor.' : item.overview,
                  style: TextStyle(color: Colors.grey.shade300, height: 1.4),
                ),
                const SizedBox(height: 24),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'İzleme Durumu',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        SegmentedButton<String>(
                          segments: const [
                            ButtonSegment(
                              value: 'plan_to_watch',
                              label: Text('İzleyecek'),
                            ),
                            ButtonSegment(
                              value: 'watching',
                              label: Text('İzliyorum'),
                            ),
                            ButtonSegment(
                              value: 'completed',
                              label: Text('İzledim'),
                            ),
                          ],
                          selected: {_status},
                          onSelectionChanged: (selection) {
                            setState(() => _status = selection.first);
                          },
                        ),
                        if (item.mediaType == 'tv') ...[
                          const SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Kaldığın Bölüm',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                              Row(
                                children: [
                                  IconButton.outlined(
                                    onPressed: _currentEpisode > 0
                                        ? () => setState(() => _currentEpisode--)
                                        : null,
                                    icon: const Icon(Icons.remove),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    child: Text(
                                      '$_currentEpisode',
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  IconButton.outlined(
                                    onPressed: () =>
                                        setState(() => _currentEpisode++),
                                    icon: const Icon(Icons.add),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                        const SizedBox(height: 20),
                        Text(
                          _userRating == null
                              ? 'Kişisel Puanın (1–10)'
                              : 'Kişisel Puanın: $_userRating / 10',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: List.generate(10, (index) {
                            final score = index + 1;
                            final selected = _userRating == score;
                            return ChoiceChip(
                              label: Text('$score'),
                              selected: selected,
                              onSelected: (value) {
                                setState(() {
                                  _userRating = value ? score : null;
                                });
                              },
                            );
                          }),
                        ),
                        const SizedBox(height: 20),
                        TextField(
                          controller: _noteController,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'Kişisel Notun',
                            hintText: 'Bu film/dizi hakkında düşüncelerin...',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 20),
                        FilledButton.icon(
                          onPressed: _save,
                          icon: Icon(
                            _isSaved ? Icons.save : Icons.bookmark_add,
                          ),
                          label: Text(
                            _isSaved ? 'Değişiklikleri Kaydet' : 'Listeme Ekle',
                          ),
                        ),
                        if (_isSaved) ...[
                          const SizedBox(height: 10),
                          OutlinedButton.icon(
                            onPressed: _remove,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.redAccent,
                            ),
                            icon: const Icon(Icons.delete_outline),
                            label: const Text('Listeden Çıkar'),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFallbackPoster() {
    return Container(
      color: Colors.grey.shade900,
      child: Center(
        child: Icon(
          widget.item.mediaType == 'tv'
              ? Icons.tv_outlined
              : Icons.movie_outlined,
          size: 48,
          color: Colors.grey.shade600,
        ),
      ),
    );
  }
}