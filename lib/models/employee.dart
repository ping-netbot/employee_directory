/// One employee as returned by the API and as stored in the local cache.
///
/// The class is plain Dart with no Flutter dependency, so it can be tested on its own
/// and reused by any layer.
class Employee {
  const Employee({
    required this.id,
    required this.name,
    required this.salary,
    required this.age,
  });

  /// Builds an employee from one JSON object of the API response.
  ///
  /// The API sends every value as a string or a number depending on the field, so each
  /// field is read defensively and the numbers are parsed explicitly.
  factory Employee.fromJson(Map<String, dynamic> json) {
    return Employee(
      id: _readInt(json['id']),
      name: (json['employee_name'] as String?)?.trim() ?? 'Unknown employee',
      salary: _readInt(json['employee_salary']),
      age: _readInt(json['employee_age']),
    );
  }

  /// The employee id used by the API.
  final int id;

  /// The full name shown in the list and on the details screen.
  final String name;

  /// The annual salary in the API's currency.
  final int salary;

  /// The employee age, which the details screen shows as their position band.
  final int age;

  /// Turns the employee back into JSON so it can be written to the local cache.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'employee_name': name,
      'employee_salary': salary,
      'employee_age': age,
    };
  }

  /// Reads a value that may arrive as an int, a double or a string.
  static int _readInt(Object? value) {
    if (value is int) {
      return value;
    }
    if (value is double) {
      return value.round();
    }
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}
