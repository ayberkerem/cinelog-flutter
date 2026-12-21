class MediaItem {
  final int tmdbId;
  final String mediaType; // 'movie' veya 'tv'
  final String title;
  final String overview;
  final String? posterPath;
  final double voteAverage;
  final String releaseDate;

  // Kullanıcıya özel alanlar
  String status; // 'plan_to_watch', 'watching', 'completed'
  int currentEpisode;
  int? userRating; // 1 - 10 arası
  String? userNote;

  MediaItem({
    required this.tmdbId,
    required this.mediaType,
    required this.title,
    required this.overview,
    this.posterPath,
    this.voteAverage = 0.0,
    this.releaseDate = '',
    this.status = 'plan_to_watch',
    this.currentEpisode = 0,
    this.userRating,
    this.userNote,
  });

  // Hive için benzersiz anahtar (Örn: "movie_550")
  String get uniqueKey => '${mediaType}_$tmdbId';

  String get fullPosterUrl => posterPath != null
      ? 'https://image.tmdb.org/t/p/w500$posterPath'
      : '';

  // TMDB API JSON'ından dönüştürme
  factory MediaItem.fromTmdbJson(Map<String, dynamic> json, {String? forcedType}) {
    final type = forcedType ?? json['media_type'] ?? (json['title'] != null ? 'movie' : 'tv');
    return MediaItem(
      tmdbId: json['id'] ?? 0,
      mediaType: type,
      title: json['title'] ?? json['name'] ?? 'İsimsiz',
      overview: json['overview'] ?? 'Özet bulunmuyor.',
      posterPath: json['poster_path'],
      voteAverage: (json['vote_average'] as num?)?.toDouble() ?? 0.0,
      releaseDate: json['release_date'] ?? json['first_air_date'] ?? '',
    );
  }

  // Hive'a kaydetmek için Map'e dönüştürme
  Map<String, dynamic> toMap() {
    return {
      'tmdbId': tmdbId,
      'mediaType': mediaType,
      'title': title,
      'overview': overview,
      'posterPath': posterPath,
      'voteAverage': voteAverage,
      'releaseDate': releaseDate,
      'status': status,
      'currentEpisode': currentEpisode,
      'userRating': userRating,
      'userNote': userNote,
    };
  }

  // Hive'dan okurken nesneye dönüştürme
  factory MediaItem.fromMap(Map<dynamic, dynamic> map) {
    return MediaItem(
      tmdbId: map['tmdbId'] ?? 0,
      mediaType: map['mediaType'] ?? 'movie',
      title: map['title'] ?? 'İsimsiz',
      overview: map['overview'] ?? '',
      posterPath: map['posterPath'],
      voteAverage: (map['voteAverage'] as num?)?.toDouble() ?? 0.0,
      releaseDate: map['releaseDate'] ?? '',
      status: map['status'] ?? 'plan_to_watch',
      currentEpisode: map['currentEpisode'] ?? 0,
      userRating: map['userRating'],
      userNote: map['userNote'],
    );
  }
}