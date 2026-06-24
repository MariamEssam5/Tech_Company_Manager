import '../repositories/employee_repository.dart';
import '../../data/models/employee.dart';

class SyncEmployeesUseCase {
  final EmployeeRepository repository;

  SyncEmployeesUseCase(this.repository);

  Future<List<Employee>> call() async {
    return await repository.syncWithRemote();
  }
}