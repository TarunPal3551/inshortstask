# Movies Database App

Flutter app for browsing movies using TMDB API. Shows trending and now playing movies, search functionality, and lets you bookmark favorites.

## Setup

1. Get your TMDB API key from https://www.themoviedb.org/settings/api

2. Add the API key:
   ```bash
   flutter run --dart-define=TMDB_API_KEY=your_key_here
   ```
   
   Or edit `lib/config/api_config.dart` and replace the placeholder key.

3. Install dependencies:
   ```bash
   flutter pub get
   ```

4. Generate code:
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

5. Run the app:
   ```bash
   flutter run
   ```

## Features

- Browse trending and now playing movies
- Search movies with auto-complete
- Bookmark movies for later
- Works offline (caches data locally)
- Share movies with deep links

## Tech Stack

- Flutter
- Provider for state management
- Retrofit for API calls
- SQLite for local storage

## Author

TARUN PAL
