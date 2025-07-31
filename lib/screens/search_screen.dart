// ignore_for_file: unnecessary_null_comparison

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/movie_provider.dart';
import 'movie_details_screen.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:async';

class SearchScreen extends StatefulWidget {
  @override
  _SearchScreenState createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _controller.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(Duration(milliseconds: 500), () {
      if (mounted) {
        Provider.of<MovieProvider>(context, listen: false).searchMovies(query);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.redAccent,
        title: TextField(
          controller: _controller,
          decoration: InputDecoration(
            hintText: 'ابحث عن فيلم...',
            hintStyle: TextStyle(color: Colors.white70),
            border: InputBorder.none,
            filled: true,
            fillColor: Colors.white.withOpacity(0.1),
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
          style: TextStyle(color: Colors.white),
          onChanged: _onSearchChanged,
        ),
      ),
      body: Consumer<MovieProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return Center(child: customLoadingIndicator());
          }
          if (provider.searchResults.isEmpty) {
            return Center(
              child: Text(
                'لا توجد نتائج أو فشل البحث. حاول مرة أخرى.',
                style: TextStyle(color: Colors.white70),
              ),
            );
          }
          return ListView.builder(
            itemCount: provider.searchResults.length,
            itemBuilder: (context, index) {
              final movie = provider.searchResults[index];
              if (movie == null) return SizedBox.shrink();
              return Card(
                elevation: 5,
                margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: CachedNetworkImage(
                      imageUrl: movie.posterPath != null
                          ? 'https://image.tmdb.org/t/p/w500${movie.posterPath}'
                          : 'https://via.placeholder.com/50x75',
                      width: 50,
                      height: 75,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => customLoadingIndicator(),
                      errorWidget: (context, url, error) {
                        print('خطأ في تحميل الصورة: $error');
                        return Icon(Icons.error, color: Colors.white);
                      },
                    ),
                  ),
                  title: Text(
                    movie.title,
                    style: TextStyle(color: Colors.white),
                  ),
                  subtitle: Text(
                    movie.releaseDate,
                    style: TextStyle(color: Colors.white70),
                  ),
                  onTap: () {
                    if (movie.id != null) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => MovieDetailsScreen(movieId: movie.id),
                        ),
                      );
                    }
                  },
                ),
              );
            },
          );
        },
      ),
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