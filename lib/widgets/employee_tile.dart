import 'package:material_ui/material_ui.dart';

import '../models/employee.dart';

/// One row of the employee list: the name, the salary and a chevron that shows the row
/// opens a details screen.
class EmployeeTile extends StatelessWidget {
  const EmployeeTile({required this.employee, required this.onTap, super.key});

  final Employee employee;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        child: Text(employee.name.characters.first.toUpperCase()),
      ),
      title: Text(employee.name),
      subtitle: Text('Salary: ${employee.salary}'),
      trailing: const Icon(Icons.chevron_right),
    );
  }
}
