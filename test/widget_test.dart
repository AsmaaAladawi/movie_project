import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/models/movie.dart';

void main() {
  test('Movie.fromJson reads genres and default values', () {
    final movie = Movie.fromJson(
      {'id': 1, 'genre_ids': [28]},
      [{'id': 28, 'name': 'Action'}],
    );
    expect(movie.genres, ['Action']);
    expect(movie.title, 'Unknown Title');
  });
}
