import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/media_item.dart';

class TmdbService {
  static const String _apiKey = 'TMDB_API_KEY_BURAYA';
  static const String _baseUrl = 'https://api.themoviedb.org/3';

  static bool get hasApiKey =>
      _apiKey != 'TMDB_API_KEY_BURAYA' && _apiKey.trim().isNotEmpty;

  Future<List<MediaItem>> getTrending() async {
    if (!hasApiKey) {
      return _sampleItems();
    }

    final uri = Uri.parse(
      '$_baseUrl/trending/all/week?api_key=$_apiKey&language=tr-TR',
    );
    return _fetchList(uri);
  }

  Future<List<MediaItem>> search(String query) async {
    final cleanQuery = query.trim();
    if (cleanQuery.isEmpty) return getTrending();

    if (!hasApiKey) {
      final lower = cleanQuery.toLowerCase();
      return _sampleItems()
          .where((item) => item.title.toLowerCase().contains(lower))
          .toList();
    }

    final uri = Uri.parse(
      '$_baseUrl/search/multi?api_key=$_apiKey&language=tr-TR&query=${Uri.encodeQueryComponent(cleanQuery)}',
    );
    return _fetchList(uri);
  }

  Future<List<MediaItem>> _fetchList(Uri uri) async {
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('TMDB isteği başarısız oldu (Kod: ${response.statusCode}).');
    }

    final data = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    final results = (data['results'] as List<dynamic>? ?? []);

    return results
        .where((json) {
          if (json is! Map) return false;
          final type = json['media_type'];
          return type == 'movie' || type == 'tv';
        })
        .map((json) => MediaItem.fromTmdbJson(json as Map<String, dynamic>))
        .toList();
  }

  // API anahtarı girilene kadar arayüzü test etmek için örnek liste
  List<MediaItem> _sampleItems() {
    return [
      MediaItem(
        tmdbId: 27205,
        mediaType: 'movie',
        title: 'Inception',
        overview: 'Rüyalar üzerinden bilinçaltına sızıp fikir yerleştiren bir ekip.',
        voteAverage: 8.4,
        releaseDate: '2010-07-16',
      ),
      MediaItem(
        tmdbId: 157336,
        mediaType: 'movie',
        title: 'Interstellar',
        overview: 'İnsanlığın geleceği için solucan deliğinden geçen bir astronot ekibi.',
        voteAverage: 8.4,
        releaseDate: '2014-11-05',
      ),
      MediaItem(
        tmdbId: 550,
        mediaType: 'movie',
        title: 'Fight Club',
        overview: 'Uykusuz bir ofis çalışanının gizemli bir yabancıyla kurduğu kulüp.',
        voteAverage: 8.4,
        releaseDate: '1999-10-15',
      ),
      MediaItem(
        tmdbId: 1396,
        mediaType: 'tv',
        title: 'Breaking Bad',
        overview: 'Bir kimya öğretmeninin ailesi için tehlikeli bir dünyaya adım atışı.',
        voteAverage: 8.9,
        releaseDate: '2008-01-20',
      ),
    ];
  }
}
