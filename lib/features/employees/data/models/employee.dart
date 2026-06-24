import 'package:tech_company_manager/features/employees/domain/entities/employee_department.dart';

class Employee{
  final int id;
  final String fullName;
  final String jobTitle;
  final EmployeeDepartment department;
  final int salary;
  final bool isFavourite;
  const Employee({
    required this.id,
    required this.fullName,
    required this.jobTitle,
    required this.department,
    required this.salary,
    required this.isFavourite,
  });

  Employee copyWith({
    int? id,
    String? fullName,
    String? jobTitle,
    EmployeeDepartment? department,
    int? salary,
    bool? isFavourite,
  }) {
    return Employee(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      jobTitle: jobTitle ?? this.jobTitle,
      department: department ?? this.department,
      salary: salary ?? this.salary,
      isFavourite: isFavourite ?? this.isFavourite,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'fullName': fullName,
      'jobTitle': jobTitle,
      'department': department.name,
      'salary': salary,
      'isFavourite': isFavourite ? 1 : 0,
    };
  }

  factory Employee.fromMap(Map<String, dynamic> map) {
    return Employee(
      id: int.tryParse(map['id']?.toString() ?? '0') ?? 0,
      fullName: map['fullName']?.toString() ?? '',
      jobTitle: map['jobTitle']?.toString() ?? '',
      department: EmployeeDepartment.fromString(map['department']?.toString() ?? ''),
      salary: int.tryParse(map['salary']?.toString() ?? '0') ?? 0,
      isFavourite: map['isFavourite'] == 1 || map['isFavourite'] == true || map['isFavourite'] == 'true',
    );
  }
  
}