import 'package:http/http.dart' as http;
import 'dart:convert';

class ApiService {
  static const String _apiKey = String.fromEnvironment('TMDB_KEY');

  Future<Map<String, dynamic>> _get(String path, [Map<String, String> params = const {}]) async {
    final uri = Uri.https('api.themoviedb.org', '/3$path', {'api_key': _apiKey, ...params});
    final response = await http.get(uri);
    if (response.statusCode != 200) {
      throw Exception('Request $path failed: ${response.statusCode}');
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<List<Map<String, dynamic>>> _getList(String path, [Map<String, String> params = const {}]) async {
    final data = await _get(path, params);
    return (data['results'] as List).cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> getTrendingMovies() => _getList('/trending/movie/day');
  Future<List<Map<String, dynamic>>> getNowPlayingMovies() => _getList('/movie/now_playing');
  Future<List<Map<String, dynamic>>> getTopRatedMovies() => _getList('/movie/top_rated');
  Future<List<Map<String, dynamic>>> getUpcomingMovies() => _getList('/movie/upcoming');
  Future<List<Map<String, dynamic>>> searchMovies(String query) => _getList('/search/movie', {'query': query});

  Future<Map<String, dynamic>> getMovieDetails(int movieId) =>
      _get('/movie/$movieId', {'append_to_response': 'credits,videos'});

  Future<List<dynamic>> getGenres() async => (await _get('/genre/movie/list'))['genres'] as List;
}
