import 'movie_service.dart';
import 'movie_model.dart';

class MovieRepository {
  final MovieService service;

  MovieRepository(this.service);

Future<List<MovieModel>> getPopularMovies({int page = 1}) async {
  final response = await service.fetchPopularMovies(page: page);
  final results = response.data['results'] as List<dynamic>;
  return results.map((json) => MovieModel.fromJson(json)).toList();
}
}