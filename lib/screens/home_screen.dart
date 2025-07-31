import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/movie_provider.dart';
import '../models/movie.dart';
import 'movie_details_screen.dart';
import 'search_screen.dart';
import 'package:cached_network_image/cached_network_image.dart';

class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final movieProvider = Provider.of<MovieProvider>(context, listen: false);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      movieProvider.fetchGenres().catchError((e) {
        print('خطأ في جلب الأنواع: $e');
      });
      movieProvider.fetchTrendingMovies().catchError((e) {
        print('خطأ في جلب الأفلام الرائجة: $e');
      });
      movieProvider.fetchNowPlayingMovies().catchError((e) {
        print('خطأ في جلب الأفلام المعروضة الآن: $e');
      });
      movieProvider.fetchTopRatedMovies().catchError((e) {
        print('خطأ في جلب الأفلام الأعلى تقييمًا: $e');
      });
      movieProvider.fetchUpcomingMovies().catchError((e) {
        print('خطأ في جلب الأفلام القادمة: $e');
      });
    });

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text('MovieVerse', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.redAccent,
        actions: [
          IconButton(
            icon: Icon(Icons.search, color: Colors.white),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => SearchScreen()));
            },
          ),
        ],
      ),
      body: Consumer<MovieProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return Center(child: customLoadingIndicator());
          }
          if (provider.trendingMovies.isEmpty &&
              provider.nowPlayingMovies.isEmpty &&
              provider.topRatedMovies.isEmpty &&
              provider.upcomingMovies.isEmpty) {
            return Center(
              child: Text(
                'فشل تحميل البيانات. تحقق من الاتصال بالإنترنت.',
                style: TextStyle(color: Colors.white),
              ),
            );
          }
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildMovieSection(context, 'الأفلام الرائجة', provider.trendingMovies),
                _buildMovieSection(context, 'المعروضة الآن', provider.nowPlayingMovies),
                _buildMovieSection(context, 'الأعلى تقييمًا', provider.topRatedMovies),
                _buildMovieSection(context, 'القادمة', provider.upcomingMovies),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildMovieSection(BuildContext context, String title, List<Movie> movies) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.all(12.0),
          child: Text(
            title,
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
          ),
        ),
        Container(
          height: 220,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: movies.length,
            itemBuilder: (context, index) {
              final movie = movies[index];
              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MovieDetailsScreen(movieId: movie.id),
                    ),
                  );
                },
                child: Hero(
                  tag: 'movie-${movie.id}-home', // وسم فريد مع -home
                  child: Card(
                    elevation: 8,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Container(
                      width: 140,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                            child: CachedNetworkImage(
                              imageUrl: movie.posterPath != null
                                  ? 'https://image.tmdb.org/t/p/w500${movie.posterPath}'
                                  : 'https://via.placeholder.com/140x180',
                              height: 180,
                              width: 140,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => customLoadingIndicator(),
                              errorWidget: (context, url, error) => Icon(Icons.error, color: Colors.white),
                            ),
                          ),
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.all(8.0),
                              child: Text(
                                movie.title,
                                style: TextStyle(fontSize: 14, color: Colors.white),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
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