import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:movie_list/data/local/tables/favorites_table.dart';
import 'package:path_provider/path_provider.dart';

import 'package:path/path.dart' as p;
part 'app_database.g.dart';

@DriftDatabase(tables: [Favorites])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  // --- Simple methods ---
  Future<void> addFavorite(int movieId) async =>
      await into(favorites).insertOnConflictUpdate(Favorite(movieId: movieId));

  Future<void> removeFavorite(int movieId) async =>
      await (delete(favorites)..where((t) => t.movieId.equals(movieId))).go();

  Future<bool> isFavorite(int movieId) async => (await (select(
    favorites,
  )..where((t) => t.movieId.equals(movieId))).get()).isNotEmpty;

  Stream<List<int>> watchFavorites() => select(
    favorites,
  ).watch().map((rows) => rows.map((r) => r.movieId).toList());
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'app_db.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
