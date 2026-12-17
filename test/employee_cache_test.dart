import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:employee_directory/models/employee.dart';
import 'package:employee_directory/services/employee_cache.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const EmployeeCache cache = EmployeeCache();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('reading an empty cache returns null', () async {
    expect(await cache.read(), isNull);
  });

  test('a written list is read back with the same values', () async {
    const List<Employee> employees = <Employee>[
      Employee(id: 1, name: 'Tiger Nixon', salary: 320800, age: 61),
      Employee(id: 2, name: 'Garrett Winters', salary: 170750, age: 63),
    ];

    await cache.write(employees);
    final List<Employee>? restored = await cache.read();

    expect(restored, isNotNull);
    expect(restored!.length, 2);
    expect(restored.first.name, 'Tiger Nixon');
    expect(restored.last.salary, 170750);
  });

  test('a corrupted cache is ignored instead of crashing', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'employee_list_cache': 'not json at all',
    });

    expect(await cache.read(), isNull);
  });
}
