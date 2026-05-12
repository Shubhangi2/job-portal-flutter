import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:job_portal/core/constants.dart';
import 'package:job_portal/core/failure.dart';
import 'package:job_portal/core/utility_functions.dart';

class ApiClient {
  final Dio _dio;

  ApiClient()
    : _dio = Dio(
        BaseOptions(
          baseUrl: Constants.BASE_URL,
          contentType: 'application/json',
          headers: {'Accept': 'application/json'},
        ),
      ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final String? token = options.extra['token'] as String?;
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (DioException error, handler) async {
          if (error.response?.statusCode == 401) {}
          return handler.next(error);
        },
      ),
    );
  }

  Options _options({String? token}) {
    return Options(extra: {'token': token});
  }

  Failure handleError(Object e) {
    if (e is DioException && e.response?.statusCode == 401) {
      return Failure("Unauthorized request");
    }
    String message = UtilityFunctions.getErrorMessage(e.toString());
    return Failure(message);
  }

  Future<Either<Failure, T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    required T Function(dynamic data) parser,
    required String customErrorMessage,
    String? token,
  }) async {
    try {
      final response = await _dio.get(
        path,
        queryParameters: queryParameters,
        options: _options(token: token),
      );
      if (response.statusCode == 200) {
        return right(parser(response.data));
      }
      return left(Failure(customErrorMessage));
    } catch (e) {
      return left(handleError(e));
    }
  }

  Future<Either<Failure, T>> post<T>(
    String path, {
    dynamic data,
    required T Function(dynamic data) parser,
    String? customErrorMessage,
    String? token,
  }) async {
    try {
      print(data);
      final response = await _dio.post(
        path,
        data: data,
        options: _options(token: token),
      );
      print(response.data);
      if (response.statusCode == 200) {
        return right(parser(response.data));
      }
      return left(Failure(customErrorMessage ?? "Request failed"));
    } catch (e) {
      print(e);
      return left(handleError(e));
    }
  }

  Future<Either<Failure, List<T>>> postList<T>(
    String path, {
    dynamic data,
    required T Function(dynamic json) fromJson,
    required String customErrorMessage,
    String? token,
  }) async {
    try {
      final response = await _dio.post(
        path,
        data: data,
        options: _options(token: token),
      );
      if (response.statusCode == 200) {
        if (response.data["data"] is List<dynamic>) {
          final List<T> resultList = (response.data["data"] as List)
              .map((e) => fromJson(e))
              .toList();
          return right(resultList);
        } else {
          return right([]);
        }
      }
      return left(Failure(customErrorMessage));
    } catch (e) {
      return left(handleError(e));
    }
  }

  Future<Either<Failure, List<T>>> getList<T>(
    String path, {
    required T Function(dynamic json) fromJson,
    required String customErrorMessage,
    String? token,
  }) async {
    try {
      final response = await _dio.get(path, options: _options(token: token));
      if (response.statusCode == 200) {
        if (response.data["data"] is List<dynamic>) {
          final List<T> resultList = (response.data["data"] as List)
              .map((e) => fromJson(e))
              .toList();
          return right(resultList);
        } else {
          return right([]);
        }
      }
      return left(Failure(customErrorMessage));
    } catch (e) {
      return left(handleError(e));
    }
  }

  Future<Either<Failure, String>> postSuccess(
    String path, {
    dynamic data,
    required String successMessage,
    required String customErrorMessage,
    String? token,
  }) async {
    try {
      final response = await _dio.post(
        path,
        data: data,
        options: _options(token: token),
      );
      if (response.statusCode == 200) {
        return right(successMessage);
      }
      return left(Failure(customErrorMessage));
    } catch (e) {
      return left(handleError(e));
    }
  }

  Future<Either<Failure, Response<dynamic>>> getRequest(
    String path, {
    required String successMessage,
    required String customErrorMessage,
    String? token,
  }) async {
    try {
      final response = await _dio.get(path, options: _options(token: token));
      return right(response);
    } catch (e) {
      return left(handleError(e));
    }
  }
}
