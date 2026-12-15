import 'package:equatable/equatable.dart';

enum UserRole {
  superAdmin,
  clinicManager,
  receptionist,
  therapist,
  parent,
}

class User extends Equatable {
  final String id;
  final String name;
  final String email;
  final String phone;
  final UserRole role;
  final String? branchId;
  final String? branchName;

  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    this.branchId,
    this.branchName,
  });

  @override
  List<Object?> get props => [id, name, email, role, branchId];
}
