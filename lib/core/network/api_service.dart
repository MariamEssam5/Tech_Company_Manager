import 'package:dio/dio.dart';
import '../../features/employees/data/models/employee.dart';

class ApiService {
  final Dio _dio;

  final String baseUrl = 'https://api.techcompany.com/v1/employees';

  ApiService({Dio? dio}) : _dio = dio ?? Dio() {
    _dio.options.baseUrl = baseUrl;
    _dio.options.connectTimeout = const Duration(seconds: 10);
    _dio.options.receiveTimeout = const Duration(seconds: 10);
  }

  Future<List<Employee>> fetchEmployees() async {
    try {
      final response = await _dio.get('/');

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((map) => Employee.fromMap(map)).toList();
      } else {
        throw Exception('Failed to load employees');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<void> postEmployee(Employee employee) async {
    try {
      await _dio.post('/', data: employee.toMap());
    } catch (e) {
      throw Exception('Failed to add employee: $e');
    }
  }

  Future<void> updateEmployee(Employee employee) async {
    try {
      await _dio.put('/${employee.id}', data: employee.toMap());
    } catch (e) {
      throw Exception('Failed to update employee: $e');
    }
  }

  Future<void> deleteEmployee(int id) async {
    try {
      await _dio.delete('/$id');
    } catch (e) {
      throw Exception('Failed to delete employee: $e');
    }
  }
}
