import 'package:flutter/material.dart';
import 'package:flutter_application_1/service/apiserver.dart';
import '../models/movie.dart';

class MovieProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  List<Movie> trendingMovies = [];
  List<Movie> nowPlayingMovies = [];
  List<Movie> topRatedMovies = [];
  List<Movie> upcomingMovies = [];
  List<Movie> searchResults = [];
  List<dynamic> genres = [];
  bool isLoading = false;  
  bool isSearching = false; 
  String _lastQuery = '';

  Future<void> loadHome() async {
    isLoading = true;
    notifyListeners();
    try {
      genres = await _apiService.getGenres();
    } catch (e) {
      debugPrint('$e');
    }
    await Future.wait([
      _load(_apiService.getTrendingMovies, (m) => trendingMovies = m),
      _load(_apiService.getNowPlayingMovies, (m) => nowPlayingMovies = m),
      _load(_apiService.getTopRatedMovies, (m) => topRatedMovies = m),
      _load(_apiService.getUpcomingMovies, (m) => upcomingMovies = m),
    ]);
    isLoading = false;
    notifyListeners();
  }

  Future<void> _load(
    Future<List<Map<String, dynamic>>> Function() request,
    void Function(List<Movie>) save,
  ) async {
    try {
      final data = await request();
      save(data.map((json) => Movie.fromJson(json, genres)).toList());
    } catch (e) {
      debugPrint('$e');
    }
  }

  Future<void> searchMovies(String query) async {
    _lastQuery = query;
    isSearching = query.isNotEmpty;
    searchResults = [];
    notifyListeners();
    if (query.isEmpty) return;

    List<Movie> results = [];
    try {
      final data = await _apiService.searchMovies(query);
      results = data.map((json) => Movie.fromJson(json, genres)).toList();
    } catch (e) {
      debugPrint('$e');
    }
    if (query != _lastQuery) return;
    searchResults = results;
    isSearching = false;
    notifyListeners();
  }
}
