enum EmployeeDepartment {
  engineering('Engineering'),
  design('Design'),
  hr('HR'),
  marketing('Marketing'),
  sales('Sales');

  final String label;

  const EmployeeDepartment(this.label);

  factory EmployeeDepartment.fromString(String value) {
    return EmployeeDepartment.values.firstWhere(
      (e) => e.name.toLowerCase() == value.toLowerCase() || 
             e.label.toLowerCase() == value.toLowerCase(),
      orElse: () => EmployeeDepartment.engineering,
    );
  }
}