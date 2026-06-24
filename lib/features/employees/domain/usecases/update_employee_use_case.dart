import '../repositories/employee_repository.dart';
import '../../data/models/employee.dart';

class UpdateEmployeeUseCase {
  final EmployeeRepository repository;

  UpdateEmployeeUseCase(this.repository);

  Future<void> call(Employee employee) async {
    return await repository.updateEmployee(employee);
  }
}