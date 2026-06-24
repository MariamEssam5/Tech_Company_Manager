import 'package:flutter/material.dart';
import 'package:tech_company_manager/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:tech_company_manager/features/employees/presentation/screens/employees_screen.dart';

class DummyDashboardScreen extends StatelessWidget {
  const DummyDashboardScreen({super.key});
  @override
  Widget build(BuildContext context) =>
      const Center(child: Text('Dashboard Screen'));
}

class DummyEmployeesScreen extends StatelessWidget {
  const DummyEmployeesScreen({super.key});
  @override
  Widget build(BuildContext context) =>
      const Center(child: Text('Employees Screen'));
}

class MainAppShell extends StatefulWidget {
  const MainAppShell({super.key});

  @override
  State<MainAppShell> createState() => _MainAppShellState();
}

class _MainAppShellState extends State<MainAppShell> {
  int _selectedIndex = 0;

  final List<Widget> _screens = const [DashboardScreen(), EmployeesScreen()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (int index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups),
            label: 'Employees',
          ),
        ],
      ),
    );
  }
}
