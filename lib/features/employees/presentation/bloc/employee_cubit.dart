import 'package:flutter_bloc/flutter_bloc.dart';
import 'employee_state.dart';
import '../../data/models/employee.dart';
import '../../domain/usecases/add_employee_use_case.dart';
import '../../domain/usecases/delete_employee_use_case.dart';
import '../../domain/usecases/get_local_employees_use_case.dart';
import '../../domain/usecases/sync_employees_use_case.dart';
import '../../domain/usecases/update_employee_use_case.dart';

class EmployeeCubit extends Cubit<EmployeeState> {
  final GetLocalEmployeesUseCase _getLocalEmployees;
  final SyncEmployeesUseCase _syncEmployees;
  final AddEmployeeUseCase _addEmployee;
  final UpdateEmployeeUseCase _updateEmployee;
  final DeleteEmployeeUseCase _deleteEmployee;

  EmployeeCubit(
    this._getLocalEmployees,
    this._syncEmployees,
    this._addEmployee,
    this._updateEmployee,
    this._deleteEmployee,
  ) : super(EmployeeLoading());

  Future<void> loadEmployees() async {
    emit(EmployeeLoading());

    try {
      final localEmployees = await _getLocalEmployees();
      if (localEmployees.isNotEmpty) {
        emit(EmployeeLoaded(localEmployees));
      }

      final syncedEmployees = await _syncEmployees();
      emit(EmployeeLoaded(syncedEmployees));
    } catch (e) {
      final localEmployees = await _getLocalEmployees();
      if (localEmployees.isNotEmpty) {
        emit(EmployeeLoaded(localEmployees));
      } else {
        emit(EmployeeError('No Internet and no local employee data found'));
      }
    }
  }

  Future<void> addEmployee(Employee employee) async {
    try {
      await _addEmployee(employee);
      await loadEmployees();
    } catch (e) {
      emit(EmployeeError(e.toString()));
    }
  }

  Future<void> updateEmployee(Employee employee) async {
    try {
      await _updateEmployee(employee);
      await loadEmployees();
    } catch (e) {
      emit(EmployeeError(e.toString()));
    }
  }

  Future<void> deleteEmployee(int id) async {
    try {
      await _deleteEmployee(id);
      await loadEmployees();
    } catch (e) {
      emit(EmployeeError(e.toString()));
    }
  }

  Future<void> toggleFavorite(Employee employee) async {
    final updatedEmployee = employee.copyWith(isFavourite: !employee.isFavourite);
    await updateEmployee(updatedEmployee);
  }
}