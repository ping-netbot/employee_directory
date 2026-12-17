import 'package:material_ui/material_ui.dart';

import '../models/employee.dart';

/// The details screen. The employee arrives through the constructor, which is how the
/// list passes data to this screen without a second network call.
class EmployeeDetailsScreen extends StatelessWidget {
  const EmployeeDetailsScreen({required this.employee, super.key});

  final Employee employee;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Employee details')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: <Widget>[
            Center(
              child: CircleAvatar(
                radius: 44,
                child: Text(
                  employee.name.characters.first.toUpperCase(),
                  style: const TextStyle(fontSize: 32),
                ),
              ),
            ),
            const SizedBox(height: 20),
            _DetailRow(label: 'Name', value: employee.name),
            _DetailRow(
              label: 'Position',
              value: 'Team member, age ${employee.age}',
            ),
            _DetailRow(label: 'Salary', value: '${employee.salary}'),
            _DetailRow(label: 'Employee ID', value: '${employee.id}'),
          ],
        ),
      ),
    );
  }
}

/// One labelled line of the details list.
class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
