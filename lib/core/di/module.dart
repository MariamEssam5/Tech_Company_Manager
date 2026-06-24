import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import 'package:tech_company_manager/core/theme/theme_cubit.dart';
import 'package:tech_company_manager/features/employees/presentation/bloc/employee_cubit.dart';

import '../database/database_helper.dart';
import '../network/api_service.dart';
import '../../features/employees/domain/repositories/employee_repository.dart';
import '../../features/employees/data/repositories/employee_repository_impl.dart';
import '../../features/employees/domain/usecases/add_employee_use_case.dart';
import '../../features/employees/domain/usecases/delete_employee_use_case.dart';
import '../../features/employees/domain/usecases/get_local_employees_use_case.dart';
import '../../features/employees/domain/usecases/sync_employees_use_case.dart';
import '../../features/employees/domain/usecases/update_employee_use_case.dart';

final GetIt getIt = GetIt.instance;

void setupDependencies() {
  getIt.registerLazySingleton<Dio>(() => Dio());

  getIt.registerLazySingleton<DatabaseHelper>(() => DatabaseHelper.instance);

  getIt.registerLazySingleton<ApiService>(() => ApiService(dio: getIt()));

  getIt.registerLazySingleton<EmployeeRepository>(
    () => EmployeeRepositoryImpl(apiService: getIt(), databaseHelper: getIt()),
  );

  getIt.registerLazySingleton<GetLocalEmployeesUseCase>(
    () => GetLocalEmployeesUseCase(getIt()),
  );
  getIt.registerLazySingleton<SyncEmployeesUseCase>(
    () => SyncEmployeesUseCase(getIt()),
  );
  getIt.registerLazySingleton<AddEmployeeUseCase>(
    () => AddEmployeeUseCase(getIt()),
  );
  getIt.registerLazySingleton<UpdateEmployeeUseCase>(
    () => UpdateEmployeeUseCase(getIt()),
  );
  getIt.registerLazySingleton<DeleteEmployeeUseCase>(
    () => DeleteEmployeeUseCase(getIt()),
  );
  getIt.registerFactory<EmployeeCubit>(
    () => EmployeeCubit(getIt(), getIt(), getIt(), getIt(), getIt()),
  );
  getIt.registerLazySingleton<ThemeCubit>(() => ThemeCubit());
}
