import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:employee_directory/models/employee.dart';
import 'package:employee_directory/screens/employee_list_screen.dart';
import 'package:employee_directory/services/employee_api.dart';
import 'package:employee_directory/services/employee_cache.dart';

/// An API double that returns a fixed list, so the screen can be tested without a network.
class _FakeEmployeeApi extends EmployeeApi {
  _FakeEmployeeApi(this._employees);

  final List<Employee> _employees;

  @override
  Future<List<Employee>> fetchEmployees() async => _employees;
}

/// An API double that always fails, to test the error panel.
class _FailingEmployeeApi extends EmployeeApi {
  @override
  Future<List<Employee>> fetchEmployees() async {
    throw const EmployeeApiException(
      'No internet connection. Check your network and try again.',
    );
  }
}

Widget _wrap(Widget child) {
  return MaterialApp(home: child);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('the empty state invites the first fetch', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_wrap(const EmployeeListScreen()));
    await tester.pumpAndSettle();

    expect(
      find.text('No employees yet. Tap the button to fetch the list.'),
      findsOneWidget,
    );
    expect(find.text('Fetch employees'), findsOneWidget);
  });

  testWidgets(
    'a fetch fills the list and tapping a row opens the details screen',
    (WidgetTester tester) async {
      final _FakeEmployeeApi api = _FakeEmployeeApi(const <Employee>[
        Employee(id: 1, name: 'Tiger Nixon', salary: 320800, age: 61),
        Employee(id: 2, name: 'Garrett Winters', salary: 170750, age: 63),
      ]);
      await tester.pumpWidget(_wrap(EmployeeListScreen(api: api)));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Fetch employees'));
      await tester.pumpAndSettle();

      expect(find.text('Tiger Nixon'), findsOneWidget);
      expect(find.text('Salary: 320800'), findsOneWidget);

      await tester.tap(find.text('Tiger Nixon'));
      await tester.pumpAndSettle();

      expect(find.text('Employee details'), findsOneWidget);
      expect(find.text('Team member, age 61'), findsOneWidget);
    },
  );

  testWidgets('a failed fetch shows the friendly error and the retry button', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _wrap(EmployeeListScreen(api: _FailingEmployeeApi())),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Fetch employees'));
    await tester.pumpAndSettle();

    expect(
      find.text('No internet connection. Check your network and try again.'),
      findsOneWidget,
    );
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('cached employees are shown on start, before any fetch', (
    WidgetTester tester,
  ) async {
    const EmployeeCache cache = EmployeeCache();
    await cache.write(const <Employee>[
      Employee(id: 9, name: 'Cached Colleen', salary: 100000, age: 40),
    ]);

    await tester.pumpWidget(_wrap(const EmployeeListScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Cached Colleen'), findsOneWidget);
    expect(find.text('Showing the list saved on this device.'), findsOneWidget);
  });
}
