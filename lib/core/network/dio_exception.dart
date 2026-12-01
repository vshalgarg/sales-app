
import 'dart:io';

import 'package:dio/dio.dart';

class DioExceptions implements Exception {
  final DioException dioError;

  DioExceptions({required this.dioError});

  factory DioExceptions.fromDioError({
    required DioException dioError,
  }) {
    return DioExceptions(dioError: dioError);
  }

  String errorMessage() {
    switch (dioError.type) {
      case DioExceptionType.connectionTimeout:
        return "Connection timeout. Please try again.";

      case DioExceptionType.sendTimeout:
        return "Request timeout. Please try again.";

      case DioExceptionType.receiveTimeout:
        return "Server took too long to respond.";

      case DioExceptionType.badCertificate:
        return "SSL certificate error.";

      case DioExceptionType.connectionError:
        if (dioError.error is SocketException) {
          return "No internet connection.";
        }
        return "Connection error.";

      case DioExceptionType.cancel:
        return "Request cancelled.";

      case DioExceptionType.badResponse:
        return _handleStatusCode(
          dioError.response?.statusCode,
          dioError.response?.data,
        );

      case DioExceptionType.unknown:
        if (dioError.error is SocketException) {
          return "No internet connection.";
        }
        return "Something went wrong.";

      case DioExceptionType.transformTimeout:
        return "Response processing timed out. Please try again.";
    }
  }

  String _handleStatusCode(int? statusCode, dynamic data) {
    final serverMessage = _extractMessage(data);

    switch (statusCode) {
      case 400:
        return serverMessage ?? "Bad request.";

      case 401:
        return "Unauthorized.";

      case 403:
        return "Access denied.";

      case 404:
        return "Resource not found.";

      case 409:
        return serverMessage ?? "Conflict.";

      case 422:
        return serverMessage ?? "Validation failed.";

      case 500:
        return "Internal server error.";

      case 502:
        return "Bad gateway.";

      case 503:
        return "Service unavailable.";

      default:
        return serverMessage ?? "Something went wrong.";
    }
  }

  String? _extractMessage(dynamic data) {
    if (data is Map) {
      final message = data['message'];

      if (message is String && message.trim().isNotEmpty) {
        return message;
      }
    }

    return null;
  }
}
