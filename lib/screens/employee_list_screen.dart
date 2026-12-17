import 'package:material_ui/material_ui.dart';

import '../models/employee.dart';
import '../services/employee_api.dart';
import '../services/employee_cache.dart';
import '../widgets/app_loading_indicator.dart';
import '../widgets/employee_tile.dart';
import '../widgets/error_message.dart';
import 'employee_details_screen.dart';

/// The main screen: a button that fetches the employee list, the list itself, the
/// loading state, the error state and the cached data that loads on start.
class EmployeeListScreen extends StatefulWidget {
  const EmployeeListScreen({this.api, this.cache, super.key});

  /// Injected so the tests can run without a network.
  final EmployeeApi? api;

  /// Injected so the tests can control the stored cache.
  final EmployeeCache? cache;

  @override
  State<EmployeeListScreen> createState() => _EmployeeListScreenState();
}

class _EmployeeListScreenState extends State<EmployeeListScreen> {
  late final EmployeeApi _api = widget.api ?? EmployeeApi();
  late final EmployeeCache _cache = widget.cache ?? const EmployeeCache();

  List<Employee> _employees = const <Employee>[];
  bool _isLoading = false;
  bool _isFromCache = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    // On start the app shows whatever was cached last time, before any network call.
    _loadCachedEmployees();
  }

  Future<void> _loadCachedEmployees() async {
    final List<Employee>? cached = await _cache.read();
    if (cached == null || cached.isEmpty || !mounted) {
      return;
    }
    setState(() {
      _employees = cached;
      _isFromCache = true;
    });
  }

  /// Fetches the list, shows the spinner while it runs, then caches what came back.
  Future<void> _fetchEmployees() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final List<Employee> fetched = await _api.fetchEmployees();
      await _cache.write(fetched);
      if (!mounted) {
        return;
      }
      setState(() {
        _employees = fetched;
        _isFromCache = false;
        _isLoading = false;
      });
    } on EmployeeApiException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isLoading = false;
        _errorMessage = error.message;
      });
    }
  }

  void _openDetails(Employee employee) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) =>
            EmployeeDetailsScreen(employee: employee),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Employee directory')),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton.icon(
                  onPressed: _isLoading ? null : _fetchEmployees,
                  icon: const Icon(Icons.download),
                  label: const Text('Fetch employees'),
                ),
              ),
            ),
            if (_isFromCache)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text('Showing the list saved on this device.'),
              ),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  /// Chooses between the spinner, the error panel, the empty state and the list.
  Widget _buildBody() {
    if (_isLoading) {
      return const AppLoadingIndicator(label: 'Loading employees...');
    }
    if (_errorMessage != null) {
      return ErrorMessage(message: _errorMessage!, onRetry: _fetchEmployees);
    }
    if (_employees.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text('No employees yet. Tap the button to fetch the list.'),
        ),
      );
    }
    return ListView.separated(
      itemCount: _employees.length,
      separatorBuilder: (BuildContext context, int index) =>
          const Divider(height: 1),
      itemBuilder: (BuildContext context, int index) {
        final Employee employee = _employees[index];
        return EmployeeTile(
          employee: employee,
          onTap: () => _openDetails(employee),
        );
      },
    );
  }
}
