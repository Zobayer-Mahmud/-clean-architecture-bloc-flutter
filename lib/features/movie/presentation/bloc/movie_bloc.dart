import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie_list/features/movie/data/movie_model.dart';
import 'package:movie_list/features/movie/data/movie_repository.dart';
import 'package:movie_list/features/movie/presentation/bloc/movie_event.dart';
import 'package:movie_list/features/movie/presentation/bloc/movie_state.dart';

class MovieBloc extends Bloc<MovieEvent, MovieState> {
  final MovieRepository repository;
  int currentPage = 1;
  List<MovieModel> allMovies = [];

  MovieBloc(this.repository) : super(MovieLoading()) {
    on<FetchMovies>((event, emit) async {
      emit(MovieLoading());
      try {
        currentPage = 1;
        allMovies = await repository.getPopularMovies(page: currentPage);
        emit(MovieLoaded(allMovies));
      } catch (e) {
        emit(MovieError('Failed to load movies'));
      }
    });

    on<FetchMoreMovies>((event, emit) async {
      try {
        currentPage = event.page;
        final newMovies = await repository.getPopularMovies(page: currentPage);
        allMovies.addAll(newMovies);
        emit(MovieLoaded(List.from(allMovies)));
      } catch (e) {
        emit(MovieError('Failed to load more movies'));
      }
    });
  }
}
