import 'package:material_ui/material_ui.dart';

import 'screens/employee_list_screen.dart';

/// The app shell: one theme and the list screen as the home screen.
class EmployeeDirectoryApp extends StatelessWidget {
  const EmployeeDirectoryApp({this.home, super.key});

  /// Overridden by the widget tests so they can inject a fake API.
  final Widget? home;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Employee directory',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2E5AAC)),
      ),
      home: home ?? const EmployeeListScreen(),
    );
  }
}
