import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tech_company_manager/core/common_widgets/theme_toggle_button.dart';

import '../../../../core/theme/theme_cubit.dart';
import '../../data/models/employee.dart';
import '../../domain/entities/employee_department.dart';
import '../bloc/employee_cubit.dart';
import '../bloc/employee_state.dart';
import 'employee_form_screen.dart';

class EmployeesScreen extends StatefulWidget {
  const EmployeesScreen({super.key});

  @override
  State<EmployeesScreen> createState() => _EmployeesScreenState();
}

class _EmployeesScreenState extends State<EmployeesScreen> {
  final TextEditingController _searchController = TextEditingController();
  EmployeeDepartment? _selectedDepartment;
  bool _showFavoritesOnly = false;
  String _sortOption = 'name';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearFilters() {
    setState(() {
      _searchController.clear();
      _selectedDepartment = null;
      _showFavoritesOnly = false;
    });
  }

  void _showSortBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.grey.shade500,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              ListTile(
                leading: const CircleAvatar(
                  child: Icon(Icons.sort_by_alpha, color: Color(0xFF0D7A81)),
                ),
                title: const Text('Sort by Name'),
                onTap: () {
                  setState(() => _sortOption = 'name');
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const CircleAvatar(
                  child: Icon(Icons.payments, color: Color(0xFF0D7A81)),
                ),
                title: const Text('Sort by Salary'),
                onTap: () {
                  setState(() => _sortOption = 'salary');
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const CircleAvatar(
                  child: Icon(Icons.business_center, color: Color(0xFF0D7A81)),
                ),
                title: const Text('Sort by Job Title'),
                onTap: () {
                  setState(() => _sortOption = 'jobTitle');
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showDeleteDialog(Employee employee) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete ${employee.fullName}?'),
        content: const Text("This action can't be undone."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              context.read<EmployeeCubit>().deleteEmployee(employee.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${employee.fullName} deleted'),
                  backgroundColor: Colors.red,
                ),
              );
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryTextColor = isDark ? Colors.white : const Color(0xFF2B475E);
    final secondaryTextColor = isDark ? Colors.white70 : Colors.grey;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Employees'),
        actions: [
          const ThemeToggleButton(),
          IconButton(
            icon: const Icon(Icons.sort),
            onPressed: _showSortBottomSheet,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF0D7A81),
        foregroundColor: Colors.white,
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const EmployeeFormScreen()),
          );

          if (result != null && result is Employee) {
            if (context.mounted) {
              context.read<EmployeeCubit>().addEmployee(result);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${result.fullName} added'),
                  backgroundColor: Colors.green,
                ),
              );
            }
          }
        },
        child: const Icon(Icons.add),
      ),
      body: BlocBuilder<EmployeeCubit, EmployeeState>(
        builder: (context, state) {
          if (state is EmployeeLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is EmployeeError) {
            return Center(child: Text(state.message));
          } else if (state is EmployeeLoaded) {
            final allEmployees = state.employees;

            List<Employee> filteredList = allEmployees.where((emp) {
              final matchesSearch =
                  emp.fullName.toLowerCase().contains(
                    _searchController.text.toLowerCase(),
                  ) ||
                  emp.jobTitle.toLowerCase().contains(
                    _searchController.text.toLowerCase(),
                  ) ||
                  emp.department.label.toLowerCase().contains(
                    _searchController.text.toLowerCase(),
                  );

              final matchesDept =
                  _selectedDepartment == null ||
                  emp.department == _selectedDepartment;
              final matchesFav = !_showFavoritesOnly || emp.isFavourite;

              return matchesSearch && matchesDept && matchesFav;
            }).toList();

            if (_sortOption == 'name') {
              filteredList.sort((a, b) => a.fullName.compareTo(b.fullName));
            } else if (_sortOption == 'salary') {
              filteredList.sort((a, b) => b.salary.compareTo(a.salary));
            } else if (_sortOption == 'jobTitle') {
              filteredList.sort((a, b) => a.jobTitle.compareTo(b.jobTitle));
            }

            return Column(
              children: [
                _buildHeaderCard(
                  allEmployees,
                  primaryTextColor,
                  secondaryTextColor,
                ),
                _buildFilterPanel(),
                Expanded(
                  child: filteredList.isEmpty
                      ? _buildEmptyState(primaryTextColor)
                      : ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: filteredList.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            return _buildEmployeeCard(
                              filteredList[index],
                              primaryTextColor,
                              secondaryTextColor,
                            );
                          },
                        ),
                ),
              ],
            );
          }
          return const SizedBox();
        },
      ),
    );
  }

  Widget _buildHeaderCard(
    List<Employee> allEmployees,
    Color primaryText,
    Color secondaryText,
  ) {
    final favCount = allEmployees.where((e) => e.isFavourite).length;
    return Card(
      elevation: 0,
      margin: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF0D7A81).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.groups_outlined,
                color: Color(0xFF0D7A81),
                size: 32,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Technology Company Employees',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: primaryText,
                    ),
                  ),
                  Text(
                    '${allEmployees.length} employees available • $favCount favorites',
                    style: TextStyle(color: secondaryText, fontSize: 13),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterPanel() {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              onChanged: (value) => setState(() {}),
              decoration: InputDecoration(
                labelText: 'Search employees',
                hintText: 'Search by name, job title, or department',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: -8,
              children: EmployeeDepartment.values.map((dept) {
                return FilterChip(
                  label: Text(dept.label),
                  selected: _selectedDepartment == dept,
                  onSelected: (selected) {
                    setState(() {
                      _selectedDepartment = selected ? dept : null;
                    });
                  },
                  selectedColor: const Color(0xFF0D7A81).withOpacity(0.2),
                  checkmarkColor: const Color(0xFF0D7A81),
                );
              }).toList(),
            ),
            SwitchListTile(
              title: const Text(
                'Show favorites only',
                style: TextStyle(fontSize: 14),
              ),
              value: _showFavoritesOnly,
              onChanged: (value) => setState(() => _showFavoritesOnly = value),
              contentPadding: EdgeInsets.zero,
              activeColor: const Color(0xFF0D7A81),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: _clearFilters,
                icon: const Icon(Icons.clear, size: 18),
                label: const Text('Clear filters'),
                style: TextButton.styleFrom(foregroundColor: Colors.red),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmployeeCard(
    Employee employee,
    Color primaryText,
    Color secondaryText,
  ) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => EmployeeFormScreen(employee: employee),
            ),
          );

          if (result != null && result is Employee) {
            if (context.mounted) {
              context.read<EmployeeCubit>().updateEmployee(result);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${result.fullName} updated'),
                  backgroundColor: Colors.blue,
                ),
              );
            }
          }
        },
        onLongPress: () => _showDeleteDialog(employee),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(
              backgroundColor: const Color(0xFF0D7A81).withOpacity(0.1),
              foregroundColor: const Color(0xFF0D7A81),
              radius: 24,
              child: Text(
                employee.fullName.isNotEmpty
                    ? employee.fullName[0].toUpperCase()
                    : '?',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
            title: Text(
              employee.fullName,
              style: TextStyle(fontWeight: FontWeight.bold, color: primaryText),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(
                  '${employee.jobTitle} • ${employee.department.label}',
                  style: TextStyle(color: secondaryText),
                ),
                const SizedBox(height: 4),
                Text(
                  'Salary: ${employee.salary} EGP',
                  style: const TextStyle(
                    color: Color(0xFF0D7A81),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            trailing: IconButton(
              icon: Icon(
                employee.isFavourite ? Icons.favorite : Icons.favorite_border,
                color: employee.isFavourite ? Colors.red : Colors.grey,
              ),
              onPressed: () {
                context.read<EmployeeCubit>().toggleFavorite(employee);
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(Color primaryText) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.person_search, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          Text(
            'No Employees Found',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: primaryText,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Try changing your search text or selected filters.',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: _clearFilters,
            icon: const Icon(Icons.clear),
            label: const Text('Clear Filters'),
          ),
        ],
      ),
    );
  }
}
