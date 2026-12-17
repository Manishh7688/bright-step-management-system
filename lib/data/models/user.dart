import 'package:equatable/equatable.dart';

enum UserRole {
  superAdmin,
  clinicManager,
  receptionist,
  therapist,
  parent,
}

extension UserRoleX on UserRole {
  String get label {
    switch (this) {
      case UserRole.superAdmin:
        return 'Company Super Admin';
      case UserRole.clinicManager:
        return 'Clinic Manager';
      case UserRole.receptionist:
        return 'Receptionist';
      case UserRole.therapist:
        return 'Therapist / Specialist';
      case UserRole.parent:
        return 'Parent';
    }
  }

  String get shortLabel {
    switch (this) {
      case UserRole.superAdmin:
        return 'Super Admin';
      case UserRole.clinicManager:
        return 'Manager';
      case UserRole.receptionist:
        return 'Reception';
      case UserRole.therapist:
        return 'Therapist';
      case UserRole.parent:
        return 'Parent';
    }
  }

  String get homeRoute {
    switch (this) {
      case UserRole.superAdmin:
        return '/super-admin';
      case UserRole.clinicManager:
        return '/clinic-manager';
      case UserRole.receptionist:
        return '/reception';
      case UserRole.therapist:
        return '/therapist';
      case UserRole.parent:
        return '/parent';
    }
  }
}

class User extends Equatable {
  final String id;
  final String name;
  final String email;
  final String phone;
  final UserRole role;
  final List<UserRole> assignedRoles;
  final String? branchId;
  final String? branchName;
  final String? therapistId;
  final List<String> linkedChildIds;
  final String? avatarUrl;
  final bool isActive;

  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    this.assignedRoles = const [],
    this.branchId,
    this.branchName,
    this.therapistId,
    this.linkedChildIds = const [],
    this.avatarUrl,
    this.isActive = true,
  });

  List<UserRole> get effectiveRoles =>
      assignedRoles.isEmpty ? [role] : assignedRoles;

  User copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    UserRole? role,
    List<UserRole>? assignedRoles,
    String? branchId,
    String? branchName,
    String? therapistId,
    List<String>? linkedChildIds,
    String? avatarUrl,
    bool? isActive,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      assignedRoles: assignedRoles ?? this.assignedRoles,
      branchId: branchId ?? this.branchId,
      branchName: branchName ?? this.branchName,
      therapistId: therapistId ?? this.therapistId,
      linkedChildIds: linkedChildIds ?? this.linkedChildIds,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'phone': phone,
        'role': role.name,
        'branch_id': branchId,
        'branch_name': branchName,
        'therapist_id': therapistId,
        'linked_child_ids': linkedChildIds,
        'is_active': isActive,
      };

  @override
  List<Object?> get props => [
        id,
        name,
        email,
        phone,
        role,
        assignedRoles,
        branchId,
        therapistId,
        linkedChildIds,
        isActive,
      ];
}
