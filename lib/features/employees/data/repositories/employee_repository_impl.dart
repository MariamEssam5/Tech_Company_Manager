import 'package:tech_company_manager/core/network/api_service.dart';
import 'package:tech_company_manager/core/database/database_helper.dart';
import 'package:tech_company_manager/features/employees/data/models/employee.dart';
import 'package:tech_company_manager/features/employees/domain/repositories/employee_repository.dart';

class EmployeeRepositoryImpl implements EmployeeRepository {
  final ApiService apiService;
  final DatabaseHelper databaseHelper;

  EmployeeRepositoryImpl({
    required this.apiService,
    required this.databaseHelper,
  });
  @override
  Future<void> addEmployee(Employee employee) async {
    try {
      await apiService.postEmployee(employee);
    } catch (e) {
      print('API Error ignored: $e');
    }
    await databaseHelper.insertEmployee(employee);
  }

  @override
  Future<void> updateEmployee(Employee employee) async {
    try {
      await apiService.updateEmployee(employee);
    } catch (e) {
      print('API Error ignored: $e');
    }
    await databaseHelper.updateEmployee(employee);
  }

  @override
  Future<void> deleteEmployee(int id) async {
    try {
      await apiService.deleteEmployee(id);
    } catch (e) {
      print('API Error ignored: $e');
    }
    await databaseHelper.deleteEmployee(id);
  }

  @override
  Future<List<Employee>> getLocalEmployees() async {
    return await databaseHelper.getEmployees();
  }

  @override
  Future<List<Employee>> syncWithRemote() async {
    final remoteEmployees = await apiService.fetchEmployees();
    for (var employee in remoteEmployees) {
      await databaseHelper.insertEmployee(employee);
    }
    return await databaseHelper.getEmployees();
  }
}
