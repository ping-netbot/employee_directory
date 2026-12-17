import 'package:flutter_test/flutter_test.dart';

import 'package:employee_directory/models/employee.dart';

void main() {
  test('fromJson reads the fields the API sends', () {
    final Employee employee = Employee.fromJson(<String, dynamic>{
      'id': '7',
      'employee_name': '  Herrod Chandler ',
      'employee_salary': '137500',
      'employee_age': 59,
    });

    expect(employee.id, 7);
    expect(employee.name, 'Herrod Chandler');
    expect(employee.salary, 137500);
    expect(employee.age, 59);
  });

  test('fromJson survives missing and stringly typed values', () {
    final Employee employee = Employee.fromJson(<String, dynamic>{
      'id': null,
      'employee_salary': 320800.4,
    });

    expect(employee.id, 0);
    expect(employee.name, 'Unknown employee');
    expect(employee.salary, 320800);
    expect(employee.age, 0);
  });

  test('toJson round-trips through fromJson', () {
    const Employee original = Employee(
      id: 3,
      name: 'Ashton Cox',
      salary: 86000,
      age: 66,
    );
    final Employee copy = Employee.fromJson(original.toJson());

    expect(copy.id, original.id);
    expect(copy.name, original.name);
    expect(copy.salary, original.salary);
    expect(copy.age, original.age);
  });
}
