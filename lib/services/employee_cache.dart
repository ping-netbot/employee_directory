import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/employee.dart';

/// Stores the last fetched employee list on the device so it survives an app restart.
class EmployeeCache {
  const EmployeeCache();

  static const String _cacheKey = 'employee_list_cache';

  /// Reads the cached list, or null when nothing has been cached yet.
  Future<List<Employee>?> read() async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    final String? raw = preferences.getString(_cacheKey);
    if (raw == null || raw.isEmpty) {
      return null;
    }
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! List) {
        return null;
      }
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(Employee.fromJson)
          .toList(growable: false);
    } on FormatException {
      // A corrupted cache must never stop the app from starting.
      return null;
    }
  }

  /// Writes the list as JSON. Called after every successful fetch.
  Future<void> write(List<Employee> employees) async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    final String raw = jsonEncode(
      employees
          .map((Employee employee) => employee.toJson())
          .toList(growable: false),
    );
    await preferences.setString(_cacheKey, raw);
  }

  /// Drops the cache, used by the tests.
  Future<void> clear() async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    await preferences.remove(_cacheKey);
  }
}
