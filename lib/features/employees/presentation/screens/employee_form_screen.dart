import 'package:flutter/material.dart';
import '../../data/models/employee.dart';
import '../../domain/entities/employee_department.dart';
import '../../../../core/common_widgets/theme_toggle_button.dart';

class EmployeeFormScreen extends StatefulWidget {
  final Employee? employee;

  const EmployeeFormScreen({super.key, this.employee});

  @override
  State<EmployeeFormScreen> createState() => _EmployeeFormScreenState();
}

class _EmployeeFormScreenState extends State<EmployeeFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _jobTitleController;
  late final TextEditingController _salaryController;

  late EmployeeDepartment _selectedDepartment;
  late bool _isFavorite;

  bool get isEditing => widget.employee != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.employee?.fullName ?? '',
    );
    _jobTitleController = TextEditingController(
      text: widget.employee?.jobTitle ?? '',
    );
    _salaryController = TextEditingController(
      text: isEditing ? widget.employee!.salary.toString() : '',
    );
    _selectedDepartment =
        widget.employee?.department ?? EmployeeDepartment.engineering;
    _isFavorite = widget.employee?.isFavourite ?? false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _jobTitleController.dispose();
    _salaryController.dispose();
    super.dispose();
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final newEmployee = Employee(
        id: isEditing ? widget.employee!.id : 0,
        fullName: _nameController.text.trim(),
        jobTitle: _jobTitleController.text.trim(),
        department: _selectedDepartment,
        salary: int.parse(_salaryController.text.trim()),
        isFavourite: _isFavorite,
      );

      Navigator.pop(context, newEmployee);
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = isEditing ? 'Edit Employee' : 'Add Employee';

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bannerColor = isDark
        ? const Color(0xFF0D7A81).withOpacity(0.2)
        : const Color(0xFFE0F2F1);
    final bannerTextColor = isDark ? Colors.white : const Color(0xFF0D7A81);

    return Scaffold(
      appBar: AppBar(title: Text(title), actions: const [ThemeToggleButton()]),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: bannerColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: bannerTextColor,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Full name',
                  hintText: 'Example: Mariam Ahmed',
                  prefixIcon: const Icon(Icons.person_outline),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                validator: (value) => (value == null || value.isEmpty)
                    ? 'Full name is required'
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _jobTitleController,
                decoration: InputDecoration(
                  labelText: 'Job title',
                  hintText: 'Example: Flutter Developer',
                  prefixIcon: const Icon(Icons.work_outline),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                validator: (value) => (value == null || value.isEmpty)
                    ? 'Job title is required'
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _salaryController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Salary',
                  hintText: 'Example: 22000',
                  prefixIcon: const Icon(Icons.payments_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty)
                    return 'Salary is required';
                  final salary = int.tryParse(value);
                  if (salary == null) return 'Salary must be a valid number';
                  if (salary < 3000 || salary > 200000)
                    return 'Salary must be between 3000 and 200000';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<EmployeeDepartment>(
                value: _selectedDepartment,
                decoration: InputDecoration(
                  labelText: 'Department',
                  prefixIcon: const Icon(Icons.account_tree_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                items: EmployeeDepartment.values.map((dept) {
                  return DropdownMenuItem(value: dept, child: Text(dept.label));
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedDepartment = value);
                  }
                },
              ),
              const SizedBox(height: 16),
              Card(
                elevation: 0,
                color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                shape: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey.shade400),
                ),
                child: SwitchListTile(
                  title: const Text('Mark as favorite'),
                  secondary: const Icon(Icons.favorite_border),
                  value: _isFavorite,
                  activeColor: const Color(0xFF0D7A81),
                  onChanged: (value) => setState(() => _isFavorite = value),
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton.icon(
                  onPressed: _submitForm,
                  icon: const Icon(Icons.save_outlined),
                  label: Text(isEditing ? 'Save Employee' : 'Add Employee'),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF0D7A81),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                  label: const Text('Cancel'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF0D7A81),
                    side: const BorderSide(color: Color(0xFF0D7A81)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
