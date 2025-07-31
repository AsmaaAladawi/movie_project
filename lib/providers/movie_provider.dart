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

 
  Future<void> fetchGenres() async {
    isLoading = true;
    notifyListeners();
    try {
      genres = await _apiService.getGenres();
    } catch (e) {
      print('خطأ في جلب الأنواع: $e');
    }
    isLoading = false;
    notifyListeners();
  }

 
  Future<void> fetchTrendingMovies() async {
    isLoading = true;
    notifyListeners();
    try {
      final moviesJson = await _apiService.getTrendingMovies();
      trendingMovies = moviesJson.map((json) => Movie.fromJson(json, genres)).toList();
    } catch (e) {
      print('خطأ في جلب الأفلام الرائجة: $e');
    }
    isLoading = false;
    notifyListeners();
  }

 
  Future<void> fetchNowPlayingMovies() async {
    isLoading = true;
    notifyListeners();
    try {
      final moviesJson = await _apiService.getNowPlayingMovies();
      nowPlayingMovies = moviesJson.map((json) => Movie.fromJson(json, genres)).toList();
    } catch (e) {
      print('خطأ في جلب الأفلام المعروضة الآن: $e');
    }
    isLoading = false;
    notifyListeners();
  }


  Future<void> fetchTopRatedMovies() async {
    isLoading = true;
    notifyListeners();
    try {
      final moviesJson = await _apiService.getTopRatedMovies();
      topRatedMovies = moviesJson.map((json) => Movie.fromJson(json, genres)).toList();
    } catch (e) {
      print('خطأ في جلب الأفلام الأعلى تقييمًا: $e');
    }
    isLoading = false;
    notifyListeners();
  }

  // جلب الأفلام القادمة
  Future<void> fetchUpcomingMovies() async {
    isLoading = true;
    notifyListeners();
    try {
      final moviesJson = await _apiService.getUpcomingMovies();
      upcomingMovies = moviesJson.map((json) => Movie.fromJson(json, genres)).toList();
    } catch (e) {
      print('خطأ في جلب الأفلام القادمة: $e');
    }
    isLoading = false;
    notifyListeners();
  }


  Future<void> searchMovies(String query) async {
    isLoading = true;
    notifyListeners();
    try {
      if (query.isEmpty) {
        searchResults = [];
      } else {
        final moviesJson = await _apiService.searchMovies(query);
        searchResults = moviesJson.map((json) => Movie.fromJson(json, genres)).toList();
      }
    } catch (e) {
      print('خطأ في البحث عن الأفلام: $e');
      searchResults = [];
    }
    isLoading = false;
    notifyListeners();
  }
}