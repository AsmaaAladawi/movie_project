class Movie {
  final int id;
  final String title;
  final String overview;
  final String? posterPath;
  final String? backdropPath;
  final String releaseDate;
  final double voteAverage;
  final int runtime;
  final List<String> genres;
  final List<String> cast;
  final String? trailerId;

  Movie({
    required this.id,
    required this.title,
    required this.overview,
    this.posterPath,
    this.backdropPath,
    required this.releaseDate,
    required this.voteAverage,
    required this.runtime,
    required this.genres,
    required this.cast,
    this.trailerId,
  });

  factory Movie.fromJson(Map<String, dynamic> json, List<dynamic> genresList) {
    String? trailerId;
    if (json['videos'] != null && json['videos']['results'] != null && (json['videos']['results'] as List).isNotEmpty) {
      for (var video in json['videos']['results']) {
        if (video['type'] == 'Trailer' && video['site'] == 'YouTube') {
          trailerId = video['key'] as String?;
          break;
        }
      }
    }

    List<String> genres = [];
    if (json['genres'] != null) {
      genres = (json['genres'] as List).map<String>((g) => g['name'] as String? ?? 'Unknown').toList();
    } else if (json['genre_ids'] != null) {
      genres = (json['genre_ids'] as List).map<String>((id) {
        final genre = genresList.firstWhere(
          (g) => g['id'] == id,
          orElse: () => {'name': 'Unknown'},
        );
        return genre['name'] as String? ?? 'Unknown';
      }).toList();
    }

    List<String> cast = [];
    if (json['credits'] != null && json['credits']['cast'] != null) {
      cast = (json['credits']['cast'] as List).take(5).map<String>((c) => c['name'] as String? ?? 'Unknown').toList();
    }

    return Movie(
      id: json['id'] as int? ?? 0,
      title: json['title'] as String? ?? 'Unknown Title',
      overview: json['overview'] as String? ?? 'No overview available',
      posterPath: json['poster_path'] as String?,
      backdropPath: json['backdrop_path'] as String?,
      releaseDate: json['release_date'] as String? ?? 'Unknown',
      voteAverage: (json['vote_average'] as num? ?? 0.0).toDouble(),
      runtime: json['runtime'] as int? ?? 0,
      genres: genres,
      cast: cast,
      trailerId: trailerId,
    );
  }
}