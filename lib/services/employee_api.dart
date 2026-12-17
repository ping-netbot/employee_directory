import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;

import '../models/employee.dart';

/// Raised when the employee list cannot be fetched, with a message that is safe to show.
class EmployeeApiException implements Exception {
  const EmployeeApiException(this.message);

  /// A short, user-facing reason the fetch failed.
  final String message;

  @override
  String toString() => message;
}

/// Talks to the dummy REST API and returns parsed employees.
///
/// The Dio implementation is the one the app uses. The http implementation from phase 1
/// is kept because the phase asked for it explicitly, and it is the reference for the
/// JSON parsing both of them share.
class EmployeeApi {
  EmployeeApi({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: 'https://dummy.restapiexample.com/api/v1',
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 15),
              responseType: ResponseType.json,
            ),
          );

  static const String employeesPath = '/employees';

  final Dio _dio;

  /// Fetches the list with the http package (phase 1).
  Future<List<Employee>> fetchWithHttp() async {
    final Uri uri = Uri.parse(
      'https://dummy.restapiexample.com/api/v1$employeesPath',
    );
    final http.Response response = await http.get(uri);
    if (response.statusCode != 200) {
      throw EmployeeApiException('The server answered ${response.statusCode}.');
    }
    return _parsePayload(jsonDecode(response.body));
  }

  /// Fetches the list with Dio (phase 2), with the error handling the brief asks for.
  Future<List<Employee>> fetchEmployees() async {
    try {
      final Response<dynamic> response = await _dio.get<dynamic>(employeesPath);
      return _parsePayload(response.data);
    } on DioException catch (error) {
      // DioException covers timeouts, no connection, DNS failures and non-2xx answers.
      throw EmployeeApiException(_messageFor(error));
    } on FormatException {
      throw const EmployeeApiException(
        'The server sent a response we could not read.',
      );
    }
  }

  /// Reads the data array out of the API envelope and maps it to employees.
  List<Employee> _parsePayload(Object? payload) {
    final Object? decoded = payload is String ? jsonDecode(payload) : payload;
    if (decoded is! Map<String, dynamic>) {
      throw const EmployeeApiException(
        'The server sent an unexpected response.',
      );
    }
    final Object? data = decoded['data'];
    if (data is! List) {
      throw const EmployeeApiException(
        'The response did not contain an employee list.',
      );
    }
    return data
        .whereType<Map<String, dynamic>>()
        .map(Employee.fromJson)
        .toList(growable: false);
  }

  /// Turns a Dio failure into one sentence a user can act on.
  String _messageFor(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return 'The server took too long to answer. Please try again.';
      case DioExceptionType.connectionError:
        return 'No internet connection. Check your network and try again.';
      case DioExceptionType.badResponse:
        return 'The server answered ${error.response?.statusCode ?? 'with an error'}.';
      case DioExceptionType.transformTimeout:
        return 'The server took too long to answer. Please try again.';
      case DioExceptionType.badCertificate:
      case DioExceptionType.cancel:
      case DioExceptionType.unknown:
        return 'Could not load the employees. Please try again.';
    }
  }
}
