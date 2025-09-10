import 'package:equatable/equatable.dart';

abstract class MovieEvent extends Equatable {
  const MovieEvent();

  @override
  List<Object?> get props => [];
}

class FetchMovies extends MovieEvent {
  
}

class FetchMoreMovies extends MovieEvent {
  final int page;
  const FetchMoreMovies(this.page);

  @override
  List<Object?> get props => [page];
}