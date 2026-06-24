import 'package:tech_company_manager/features/employees/data/models/employee.dart';

abstract class EmployeeRepository {
  Future<List<Employee>> getLocalEmployees();
  Future<List<Employee>> syncWithRemote();
  Future<void> addEmployee(Employee employee);
  Future<void> updateEmployee(Employee employee);
  Future<void> deleteEmployee(int id);
}