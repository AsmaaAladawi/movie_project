import 'package:flutter/material.dart';
import 'package:flutter_application_1/service/apiserver.dart';
import 'package:provider/provider.dart';
import '../providers/movie_provider.dart';
import '../models/movie.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

class MovieDetailsScreen extends StatefulWidget {
  final int movieId;

  MovieDetailsScreen({required this.movieId});

  @override
  State<MovieDetailsScreen> createState() => _MovieDetailsScreenState();
}

class _MovieDetailsScreenState extends State<MovieDetailsScreen> {
  late final Future<Map<String, dynamic>> _details;
  YoutubePlayerController? _controller;

  int get movieId => widget.movieId;

  @override
  void initState() {
    super.initState();
    _details = ApiService().getMovieDetails(movieId); // طلب واحد بس
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: _details,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(body: Center(child: customLoadingIndicator()));
        } else if (snapshot.hasError) {
          print('خطأ في جلب تفاصيل الفيلم $movieId: ${snapshot.error}');
          return Scaffold(
            appBar: AppBar(),
            body: Center(
              child: Text(
              'خطأ في تحميل التفاصيل: ${snapshot.error}',
              style: TextStyle(color: Colors.white),
              ),
            ),
          );
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          print('لا توجد بيانات للفيلم $movieId: ${snapshot.data}');
          return Scaffold(
            appBar: AppBar(),
            body: Center(
              child: Text(
              'لا توجد بيانات متاحة للفيلم',
              style: TextStyle(color: Colors.white),
              ),
            ),
          );
        }

        final movieJson = snapshot.data!;
        final movie = Movie.fromJson(movieJson, context.read<MovieProvider>().genres);

        return Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            title: Text(movie.title.isNotEmpty ? movie.title : 'بدون عنوان', style: TextStyle(color: Colors.white)),
            backgroundColor: Colors.redAccent,
          ),
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                    children: [
                      CachedNetworkImage(
                        imageUrl: movie.backdropPath != null
                            ? 'https://image.tmdb.org/t/p/w500${movie.backdropPath}'
                            : 'https://via.placeholder.com/500x200',
                        height: 250,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => customLoadingIndicator(),
                        errorWidget: (context, url, error) {
                          print('خطأ في تحميل الصورة: $error');
                          return Icon(Icons.error, color: Colors.white);
                        },
                      ),
                      Container(
                        height: 250,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Colors.transparent, Colors.black.withOpacity(0.8)],
                          ),
                        ),
                      ),
                    ],
                  ),
                Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        movie.title.isNotEmpty ? movie.title : 'بدون عنوان',
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'تاريخ الإصدار: ${movie.releaseDate.isNotEmpty ? movie.releaseDate : 'غير معروف'}',
                        style: TextStyle(color: Colors.white70),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'التقييم: ${movie.voteAverage.toStringAsFixed(1)}',
                        style: TextStyle(color: Colors.white70),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'المدة: ${movie.runtime > 0 ? '${movie.runtime} دقيقة' : 'غير معروف'}',
                        style: TextStyle(color: Colors.white70),
                      ),
                      SizedBox(height: 16),
                      Text(
                        'الأنواع: ${movie.genres.isNotEmpty ? movie.genres.join(', ') : 'غير معروف'}',
                        style: TextStyle(color: Colors.white70),
                      ),
                      SizedBox(height: 16),
                      Text(
                        'الوصف: ${movie.overview.isNotEmpty ? movie.overview : 'لا يوجد وصف'}',
                        style: TextStyle(color: Colors.white),
                      ),
                      SizedBox(height: 16),
                      if (movie.cast.isNotEmpty)
                        Text(
                          'الممثلون: ${movie.cast.join(', ')}',
                          style: TextStyle(color: Colors.white70),
                        ),
                      if (movie.trailerId != null && movie.trailerId!.isNotEmpty)
                        Padding(
                          padding: EdgeInsets.only(top: 16.0),
                          child: YoutubePlayer(
                            // بيتعمل أول مرة بس
                            controller: _controller ??= YoutubePlayerController(
                              initialVideoId: movie.trailerId!,
                              flags: YoutubePlayerFlags(autoPlay: false, enableCaption: false),
                            ),
                            showVideoProgressIndicator: true,
                            progressIndicatorColor: Colors.redAccent,
                            onReady: () {
                              print('تم تهيئة فيديو YouTube للفيلم $movieId');
                            },
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget customLoadingIndicator() {
    return Center(
      child: Container(
        width: 50,
        height: 50,
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Colors.redAccent),
          strokeWidth: 5,
        ),
      ),
    );
  }
}
