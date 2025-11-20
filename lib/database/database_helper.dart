/**
 * Created by TARUN PAL
 */

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/movie.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('movies.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE movies (
        id INTEGER PRIMARY KEY,
        title TEXT NOT NULL,
        overview TEXT,
        poster_path TEXT,
        backdrop_path TEXT,
        release_date TEXT,
        vote_average REAL,
        vote_count INTEGER,
        popularity REAL,
        category TEXT,
        saved_at INTEGER
      )
    ''');

    await db.execute('''
      CREATE TABLE bookmarked_movies (
        id INTEGER PRIMARY KEY,
        movie_id INTEGER UNIQUE NOT NULL,
        saved_at INTEGER NOT NULL,
        FOREIGN KEY (movie_id) REFERENCES movies(id)
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_movie_category ON movies(category)
    ''');

    await db.execute('''
      CREATE INDEX idx_bookmarked_movie_id ON bookmarked_movies(movie_id)
    ''');
  }

  Future<void> insertMovies(List<Movie> movies, String category) async {
    if (movies.isEmpty) return;
    
    final db = await database;
    final batch = db.batch();

    for (var movie in movies) {
      final movieJson = movie.toDatabaseJson();
      movieJson['category'] = category;
      movieJson['saved_at'] = DateTime.now().millisecondsSinceEpoch;

      batch.insert(
        'movies',
        movieJson,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
  }

  Future<List<Movie>> getMoviesByCategory(String category) async {
    final db = await database;
    final maps = await db.query(
      'movies',
      where: 'category = ?',
      whereArgs: [category],
      orderBy: 'saved_at DESC',
    );

    return maps.map((map) => Movie.fromDatabaseJson(map)).toList();
  }

  Future<void> bookmarkMovie(int movieId) async {
    final db = await database;
    await db.insert(
      'bookmarked_movies',
      {
        'movie_id': movieId,
        'saved_at': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> removeBookmark(int movieId) async {
    final db = await database;
    await db.delete(
      'bookmarked_movies',
      where: 'movie_id = ?',
      whereArgs: [movieId],
    );
  }

  Future<void> clearAllBookmarks() async {
    final db = await database;
    await db.delete('bookmarked_movies');
    await db.delete(
      'movies',
      where: 'category = ?',
      whereArgs: ['bookmarked'],
    );
  }

  Future<bool> isBookmarked(int movieId) async {
    final db = await database;
    final maps = await db.query(
      'bookmarked_movies',
      where: 'movie_id = ?',
      whereArgs: [movieId],
    );
    return maps.isNotEmpty;
  }

  Future<List<Movie>> getBookmarkedMovies() async {
    final db = await database;
    final maps = await db.rawQuery('''
      SELECT m.* FROM movies m
      INNER JOIN bookmarked_movies bm ON m.id = bm.movie_id
      ORDER BY bm.saved_at DESC
    ''');

    return maps.map((map) => Movie.fromDatabaseJson(map)).toList();
  }

  Future<Movie?> getMovieById(int movieId) async {
    final db = await database;
    final maps = await db.query(
      'movies',
      where: 'id = ?',
      whereArgs: [movieId],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return Movie.fromDatabaseJson(maps.first);
  }

  Future<void> clearCategory(String category) async {
    final db = await database;
    await db.delete(
      'movies',
      where: 'category = ?',
      whereArgs: [category],
    );
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}

