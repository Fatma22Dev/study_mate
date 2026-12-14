import 'package:dio/dio.dart';

import '../models/quote.dart';

class QuoteService {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'https://dummyjson.com',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  Future<Quote> fetchRandomQuote() async {
    try {
      final response = await _dio.get('/quotes/random');
      return Quote.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw QuoteException(_messageFor(e));
    }
  }

  String _messageFor(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'The connection timed out. Please try again.';
      case DioExceptionType.connectionError:
        return 'No internet connection.';
      case DioExceptionType.badResponse:
        return 'Server error (${e.response?.statusCode}). Please try later.';
      default:
        return 'Something went wrong. Please try again.';
    }
  }
}

class QuoteException implements Exception {
  final String message;
  const QuoteException(this.message);
}
