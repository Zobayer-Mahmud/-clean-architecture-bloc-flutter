import '../features/movie/data/movie_service.dart';
import '../features/movie/data/movie_repository.dart';

final movieService = MovieService();
final movieRepository = MovieRepository(movieService);