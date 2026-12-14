# MovieVerse

A Flutter movie app built as my ITI training graduation project. It uses the TMDB API, and the interface is in Arabic.
## Screenshots

 <img src="screenshots/search.jpg" width="250"> <img src="screenshots/details.jpg" width="250">
## Features
- Trending, now playing, top rated and upcoming movies
- Search with debounce
- Movie details: rating, runtime, genres, overview and cast
- YouTube trailer (Android / iOS)

## Tech Stack
- Flutter & Dart
- Provider (state management)
- http (REST API)
- cached_network_image
- youtube_player_flutter

## Project Structure
```
lib/
  models/     data classes
  service/    API requests
  providers/  app state
  screens/    UI
```

## Getting Started
1. Get a free API key from [TMDB](https://www.themoviedb.org/settings/api).
2. Clone and run:
```bash
git clone https://github.com/AsmaaAladawi/movie_project.git
cd movie_project
flutter pub get
flutter run --dart-define=TMDB_KEY=your_key
```

## Tests
```bash
flutter test
```

This product uses the TMDB API but is not endorsed or certified by TMDB.
