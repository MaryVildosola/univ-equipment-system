import 'category_model.dart';

/// User model corresponding to accounts.models.User and UserSerializer
class UserModel {
  final int id;
  final String username;
  final String firstName;
  final String lastName;
  final String email;
  final String role; // 'ADMIN', 'CUSTODIAN', 'STUDENT', 'FACULTY', 'BORROWER'
  final String roleDisplay;
  final String department;
  final String contactNumber;
  final String? studentOrEmployeeId;
  final bool isActive;
  final String? dateJoined;
  final List<CategoryModel> assignedCategories;

  UserModel({
    required this.id,
    required this.username,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.role,
    required this.roleDisplay,
    required this.department,
    required this.contactNumber,
    this.studentOrEmployeeId,
    required this.isActive,
    this.dateJoined,
    this.assignedCategories = const [],
  });

  String get fullName {
    final full = '$firstName $lastName'.trim();
    return full.isNotEmpty ? full : username;
  }

  bool get isStudent => role.toUpperCase() == 'STUDENT';
  bool get isFaculty => role.toUpperCase() == 'FACULTY';
  bool get isBorrower => role.toUpperCase() == 'BORROWER' || isStudent || isFaculty;
  bool get isCustodian => role.toUpperCase() == 'CUSTODIAN';
  bool get isAdmin => role.toUpperCase() == 'ADMIN';
  bool get isCustodianOrAdmin => isCustodian || isAdmin;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    List<CategoryModel> categories = [];
    if (json['assigned_categories'] is List) {
      categories = (json['assigned_categories'] as List)
          .map((c) => CategoryModel.fromJson(c as Map<String, dynamic>))
          .toList();
    }

    return UserModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      username: json['username'] ?? '',
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'STUDENT',
      roleDisplay: json['role_display'] ?? json['role'] ?? 'Student',
      department: json['department'] ?? '',
      contactNumber: json['contact_number'] ?? '',
      studentOrEmployeeId: json['student_or_employee_id']?.toString(),
      isActive: json['is_active'] ?? true,
      dateJoined: json['date_joined'],
      assignedCategories: categories,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
      'role': role,
      'role_display': roleDisplay,
      'department': department,
      'contact_number': contactNumber,
      'student_or_employee_id': studentOrEmployeeId,
      'is_active': isActive,
      'date_joined': dateJoined,
      'assigned_categories': assignedCategories.map((c) => c.toJson()).toList(),
    };
  }
}
