import 'package:dio/dio.dart';
import '../../../core/dio_client.dart';
import '../../../core/api_endpoints.dart';

class MovieService {
Future<Response> fetchPopularMovies({int page = 1}) {
  return DioClient.get(ApiEndpoints.popularMovies, queryParameters: {'page': page});
}
}