import 'package:drift/drift.dart';


class Favorites extends Table {
  IntColumn get movieId => integer()(); // coming from API

  @override
  Set<Column> get primaryKey => {movieId}; // make movieId the primary key
}
