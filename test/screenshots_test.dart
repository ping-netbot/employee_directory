import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:employee_directory/models/employee.dart';
import 'package:employee_directory/screens/employee_details_screen.dart';
import 'package:employee_directory/screens/employee_list_screen.dart';
import 'package:employee_directory/services/employee_api.dart';
import 'package:employee_directory/services/employee_cache.dart';

/// An API double that never answers, so the loading state can be captured.
class _PendingApi extends EmployeeApi {
  @override
  Future<List<Employee>> fetchEmployees() => Completer<List<Employee>>().future;
}

/// An API double that returns a fixed list straight away.
class _SampleApi extends EmployeeApi {
  @override
  Future<List<Employee>> fetchEmployees() async => _sampleEmployees;
}

const List<Employee> _sampleEmployees = <Employee>[
  Employee(id: 1, name: 'Tiger Nixon', salary: 320800, age: 61),
  Employee(id: 2, name: 'Garrett Winters', salary: 170750, age: 63),
  Employee(id: 3, name: 'Ashton Cox', salary: 86000, age: 66),
  Employee(id: 4, name: 'Cedric Kelly', salary: 433060, age: 22),
  Employee(id: 5, name: 'Airi Satou', salary: 162700, age: 33),
  Employee(id: 6, name: 'Brielle Williamson', salary: 372000, age: 61),
];

/// Loads a real font so the rendered text is readable in the captured images.
Future<void> _loadFont() async {
  final File file = File('test/fonts/AppFont.ttf');
  final Uint8List bytes = await file.readAsBytes();
  final FontLoader loader = FontLoader('AppFont')
    ..addFont(Future<ByteData>.value(ByteData.view(bytes.buffer)));
  await loader.load();

  // The Material icon font as well, otherwise every icon renders as an empty box.
  final File iconFile = File('test/fonts/MaterialIcons-Regular.otf');
  final Uint8List iconBytes = await iconFile.readAsBytes();
  final FontLoader iconLoader = FontLoader('MaterialIcons')
    ..addFont(Future<ByteData>.value(ByteData.view(iconBytes.buffer)));
  await iconLoader.load();
}

Widget _app(Widget home) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      fontFamily: 'AppFont',
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2E5AAC)),
    ),
    home: home,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await _loadFont();
  });

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('capture the employee list screen', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 860));
    await tester.pumpWidget(_app(EmployeeListScreen(api: _SampleApi())));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Fetch employees'));
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/employee_list.png'),
    );
  });

  testWidgets('capture the loading indicator', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 860));
    await tester.pumpWidget(_app(EmployeeListScreen(api: _PendingApi())));
    await tester.pump();

    await tester.tap(find.text('Fetch employees'));
    await tester.pump();

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/employee_loading.png'),
    );
  });

  testWidgets('capture the details screen', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 860));
    await tester.pumpWidget(
      _app(EmployeeDetailsScreen(employee: _sampleEmployees[0])),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/employee_details.png'),
    );
  });

  testWidgets('capture the cached list on start', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 860));
    const EmployeeCache cache = EmployeeCache();
    await cache.write(_sampleEmployees);

    await tester.pumpWidget(_app(const EmployeeListScreen()));
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/employee_cached.png'),
    );
  });
}
