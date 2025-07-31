import 'package:http/http.dart' as http;
import 'dart:convert';

class ApiService {
  static const String _baseUrl = 'https://api.themoviedb.org/3';
  static const String _apiKey = '242c5f2fabab567819c840c05d3a5880'; // تأكد من أن هذا المفتاح صالح

  // جلب الأفلام الرائجة
  Future<List<Map<String, dynamic>>> getTrendingMovies() async {
    final response = await http.get(Uri.parse('$_baseUrl/trending/movie/day?api_key=$_apiKey'));
    if (response.statusCode == 200) {
      return (jsonDecode(response.body)['results'] as List).cast<Map<String, dynamic>>();
    } else {
      print('خطأ في جلب الأفلام الرائجة: ${response.statusCode} - ${response.body}');
      throw Exception('Failed to load trending movies');
    }
  }

  // جلب الأفلام المعروضة الآن
  Future<List<Map<String, dynamic>>> getNowPlayingMovies() async {
    final response = await http.get(Uri.parse('$_baseUrl/movie/now_playing?api_key=$_apiKey'));
    if (response.statusCode == 200) {
      return (jsonDecode(response.body)['results'] as List).cast<Map<String, dynamic>>();
    } else {
      print('خطأ في جلب الأفلام المعروضة الآن: ${response.statusCode} - ${response.body}');
      throw Exception('Failed to load now playing movies');
    }
  }

  // جلب الأفلام الأعلى تقييمًا
  Future<List<Map<String, dynamic>>> getTopRatedMovies() async {
    final response = await http.get(Uri.parse('$_baseUrl/movie/top_rated?api_key=$_apiKey'));
    if (response.statusCode == 200) {
      return (jsonDecode(response.body)['results'] as List).cast<Map<String, dynamic>>();
    } else {
      print('خطأ في جلب الأفلام الأعلى تقييمًا: ${response.statusCode} - ${response.body}');
      throw Exception('Failed to load top rated movies');
    }
  }

  // جلب الأفلام القادمة
  Future<List<Map<String, dynamic>>> getUpcomingMovies() async {
    final response = await http.get(Uri.parse('$_baseUrl/movie/upcoming?api_key=$_apiKey'));
    if (response.statusCode == 200) {
      return (jsonDecode(response.body)['results'] as List).cast<Map<String, dynamic>>();
    } else {
      print('خطأ في جلب الأفلام القادمة: ${response.statusCode} - ${response.body}');
      throw Exception('Failed to load upcoming movies');
    }
  }

  // جلب تفاصيل الفيلم مع بيانات إضافية (فيديوهات وممثلين)
  Future<Map<String, dynamic>> getMovieDetails(int movieId) async {
    final response = await http.get(Uri.parse('$_baseUrl/movie/$movieId?api_key=$_apiKey&append_to_response=credits,videos'));
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      print('خطأ في جلب تفاصيل الفيلم $movieId: ${response.statusCode} - ${response.body}');
      throw Exception('Failed to load movie details for ID $movieId');
    }
  }

  // جلب الأنواع (genres)
  Future<List<dynamic>> getGenres() async {
    final response = await http.get(Uri.parse('$_baseUrl/genre/movie/list?api_key=$_apiKey'));
    if (response.statusCode == 200) {
      return (jsonDecode(response.body)['genres'] as List).cast<dynamic>();
    } else {
      print('خطأ في جلب الأنواع: ${response.statusCode} - ${response.body}');
      throw Exception('Failed to load genres');
    }
  }

  // جلب نتائج البحث
  Future<List<Map<String, dynamic>>> searchMovies(String query) async {
    final response = await http.get(Uri.parse('$_baseUrl/search/movie?api_key=$_apiKey&query=$query'));
    if (response.statusCode == 200) {
      return (jsonDecode(response.body)['results'] as List).cast<Map<String, dynamic>>();
    } else {
      print('خطأ في البحث عن الأفلام: ${response.statusCode} - ${response.body}');
      throw Exception('Failed to search movies');
    }
  }
}