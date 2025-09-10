import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:movie_list/features/movie/data/movie_repository.dart';
import 'package:movie_list/features/movie/data/movie_service.dart';
import 'package:movie_list/features/movie/presentation/bloc/movie_bloc.dart';
import 'package:movie_list/features/movie/presentation/bloc/movie_event.dart';
import 'package:movie_list/features/movie/presentation/bloc/movie_state.dart';
import '../../data/movie_model.dart';
import 'package:movie_list/data/local/app_database.dart';

class MovieListScreen extends StatefulWidget {
  const MovieListScreen({super.key});

  @override
  State<MovieListScreen> createState() => _MovieListScreenState();
}

class _MovieListScreenState extends State<MovieListScreen> {
  late ScrollController _scrollController;
  late MovieBloc _movieBloc;
  final appDatabase = AppDatabase();

  @override
  void initState() {
    super.initState();
    _movieBloc = MovieBloc(MovieRepository(MovieService()))..add(FetchMovies());
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      final state = _movieBloc.state;
      if (state is MovieLoaded) {
        _movieBloc.add(FetchMoreMovies(state.movies.length ~/ 20 + 1));
      }
    }
  }

  Future<void> _onRefresh() async {
    _movieBloc.add(FetchMovies());
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _movieBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<MovieBloc>.value(
      value: _movieBloc,
      child: Scaffold(
        appBar: AppBar(title: Text('Movies')),
        body: BlocBuilder<MovieBloc, MovieState>(
          builder: (context, state) {
            if (state is MovieLoading && state is! MovieLoaded) {
              return Center(child: CircularProgressIndicator());
            } else if (state is MovieLoaded) {
              final movies = state.movies;
              return StreamBuilder<List<int>>(
                stream: appDatabase.watchFavorites(),
                builder: (context, snapshot) {
                  final favoriteIds = snapshot.data ?? [];
                  return RefreshIndicator(
                    onRefresh: _onRefresh,
                    child: ListView.builder(
                      controller: _scrollController,
                      itemCount: movies.length,
                      itemBuilder: (context, index) {
                        final MovieModel movie = movies[index];
                        final isFavorite = favoriteIds.contains(movie.id);
                        return ListTile(
                          title: Text(movie.title),
                          subtitle: Text(movie.releaseDate),
                          trailing: IconButton(
                            icon: Icon(
                              isFavorite ? Icons.favorite : Icons.favorite_border,
                              color: isFavorite ? Colors.red : null,
                            ),
                            onPressed: () {
                              if (isFavorite) {
                                appDatabase.removeFavorite(movie.id);
                              } else {
                                appDatabase.addFavorite(movie.id);
                              }
                            },
                          ),
                          onTap: () {
                            context.go('/details/${movie.id}');
                          },
                        );
                      },
                    ),
                  );
                },
              );
            } else if (state is MovieError) {
              return Center(child: Text(state.message));
            } else {
              return Center(child: Text('Unknown state'));
            }
          },
        ),
      ),
    );
  }
}