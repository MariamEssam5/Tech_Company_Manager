import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tech_company_manager/core/common_widgets/theme_toggle_button.dart';
import '../../../employees/presentation/bloc/employee_cubit.dart';
import '../../../employees/presentation/bloc/employee_state.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryTextColor = isDark ? Colors.white : const Color(0xFF2B475E);

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        title: Text(
          'Dashboard',
          style: TextStyle(
            color: primaryTextColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          const ThemeToggleButton(),
          IconButton(
            icon: Icon(Icons.notifications_outlined, color: primaryTextColor),
            onPressed: () {},
          ),
        ],
      ),
      body: BlocBuilder<EmployeeCubit, EmployeeState>(
        builder: (context, state) {
          if (state is EmployeeLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is EmployeeError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    state.message,
                    style: TextStyle(color: primaryTextColor),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () =>
                        context.read<EmployeeCubit>().loadEmployees(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          } else if (state is EmployeeLoaded) {
            final employees = state.employees;

            final totalEmployees = employees.length;
            final favoriteEmployees = employees
                .where((e) => e.isFavourite)
                .length;
            final departmentsCount = employees
                .map((e) => e.department)
                .toSet()
                .length;

            double avgSalary = 0;
            if (totalEmployees > 0) {
              final totalSalary = employees.fold<int>(
                0,
                (sum, item) => sum + item.salary,
              );
              avgSalary = totalSalary / totalEmployees;
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildOverviewCard(
                    totalEmployees,
                    favoriteEmployees,
                    departmentsCount,
                    avgSalary,
                  ),
                  const SizedBox(height: 24),
                  _buildStatsGrid(
                    totalEmployees,
                    favoriteEmployees,
                    departmentsCount,
                    avgSalary,
                    primaryTextColor,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Recent Activity',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: primaryTextColor,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildRecentActivity(primaryTextColor),
                ],
              ),
            );
          }
          return const SizedBox();
        },
      ),
    );
  }

  Widget _buildOverviewCard(int total, int favs, int depts, double avgSalary) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF0D7A81),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const Icon(Icons.corporate_fare, size: 80, color: Colors.white70),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Company Overview',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text(
                  'HR summary and employee insights',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
                const SizedBox(height: 12),
                _buildOverviewRow(Icons.groups, 'Total Employees: $total'),
                _buildOverviewRow(Icons.favorite, 'Favorite Employees: $favs'),
                _buildOverviewRow(Icons.account_tree, 'Departments: $depts'),
                _buildOverviewRow(
                  Icons.payments,
                  'Average Salary: ${avgSalary.toStringAsFixed(0)} EGP',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.white),
          const SizedBox(width: 8),
          Text(text, style: const TextStyle(color: Colors.white, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(
    int total,
    int favs,
    int depts,
    double avgSalary,
    Color primaryText,
  ) {
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.5,
      children: [
        _buildStatCard(
          Icons.groups,
          'Employees',
          total.toString(),
          Colors.blue,
          primaryText,
        ),
        _buildStatCard(
          Icons.favorite,
          'Favorites',
          favs.toString(),
          Colors.red,
          primaryText,
        ),
        _buildStatCard(
          Icons.account_tree,
          'Departments',
          depts.toString(),
          Colors.teal,
          primaryText,
        ),
        _buildStatCard(
          Icons.payments,
          'Avg Salary',
          avgSalary.toStringAsFixed(0),
          Colors.green,
          primaryText,
        ),
      ],
    );
  }

  Widget _buildStatCard(
    IconData icon,
    String label,
    String value,
    Color iconColor,
    Color primaryText,
  ) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: iconColor.withOpacity(0.1),
                  radius: 16,
                  child: Icon(icon, size: 18, color: iconColor),
                ),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
            const Spacer(),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: primaryText,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentActivity(Color primaryText) {
    return Column(
      children: [
        _buildActivityTile(
          Icons.person_add,
          'New employee added',
          Colors.blue,
          primaryText,
        ),
        _buildActivityTile(
          Icons.edit,
          'Employee profile updated',
          Colors.green,
          primaryText,
        ),
        _buildActivityTile(
          Icons.person_remove,
          'Employee removed from list',
          Colors.red,
          primaryText,
        ),
      ],
    );
  }

  Widget _buildActivityTile(
    IconData icon,
    String title,
    Color color,
    Color primaryText,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 0,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          child: Icon(icon, color: color),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: primaryText,
          ),
        ),
        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      ),
    );
  }
}
