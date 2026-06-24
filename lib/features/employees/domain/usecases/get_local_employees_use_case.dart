import '../repositories/employee_repository.dart';
import '../../data/models/employee.dart';

class GetLocalEmployeesUseCase {
  final EmployeeRepository repository;

  GetLocalEmployeesUseCase(this.repository);

  Future<List<Employee>> call() async {
    return await repository.getLocalEmployees();
  }
}