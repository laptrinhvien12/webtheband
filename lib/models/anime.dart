class Anime {
  final String id;
  final String title;
  final String posterUrl;
  final String description;
  final List<String> genres;
  final String trailerUrl;
  final String? country;
  final String? language;

  Anime({
    required this.id,
    required this.title,
    required this.posterUrl,
    required this.description,
    required this.genres,
    required this.trailerUrl,
    this.country,
    this.language,
  });

  factory Anime.fromJson(
    Map<String, dynamic> j,
  ) => Anime(
    id: j['id'],
    title: j['title'],
    posterUrl: j['posterUrl'],
    description: j['description'] ?? '',
    genres: (j['genres'] as List)
        .map((e) => e.toString())
        .toList(),
    trailerUrl: j['trailerUrl'] ?? '',
    country: j['country'],
    language: j['language'],
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'posterUrl': posterUrl,
    'description': description,
    'genres': genres,
    'trailerUrl': trailerUrl,
    if (country != null) 'country': country,
    if (language != null) 'language': language,
  };
}
