import 'package:equatable/equatable.dart';
import 'user.dart';

class StaffMember extends Equatable {
  final String id;
  final String employeeCode;
  final String fullName;
  final String email;
  final String phone;
  final UserRole role;
  final String designation;
  final String branchId;
  final String branchName;
  final String? specialization;
  final bool isTherapist;
  final bool isAvailableToday;
  final String workingHours;
  final List<String> workingDays;
  final DateTime joiningDate;
  final double attendancePercent;
  final bool isActive;

  const StaffMember({
    required this.id,
    required this.employeeCode,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.role,
    required this.designation,
    required this.branchId,
    required this.branchName,
    this.specialization,
    this.isTherapist = false,
    this.isAvailableToday = true,
    this.workingHours = '09:30 AM - 06:30 PM',
    this.workingDays = const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'],
    required this.joiningDate,
    this.attendancePercent = 96.0,
    this.isActive = true,
  });

  StaffMember copyWith({
    String? fullName,
    String? email,
    String? phone,
    UserRole? role,
    String? designation,
    String? branchId,
    String? branchName,
    String? specialization,
    bool? isTherapist,
    bool? isAvailableToday,
    String? workingHours,
    List<String>? workingDays,
    double? attendancePercent,
    bool? isActive,
  }) {
    return StaffMember(
      id: id,
      employeeCode: employeeCode,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      designation: designation ?? this.designation,
      branchId: branchId ?? this.branchId,
      branchName: branchName ?? this.branchName,
      specialization: specialization ?? this.specialization,
      isTherapist: isTherapist ?? this.isTherapist,
      isAvailableToday: isAvailableToday ?? this.isAvailableToday,
      workingHours: workingHours ?? this.workingHours,
      workingDays: workingDays ?? this.workingDays,
      joiningDate: joiningDate,
      attendancePercent: attendancePercent ?? this.attendancePercent,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  List<Object?> get props => [
        id,
        employeeCode,
        fullName,
        role,
        branchId,
        isTherapist,
        isAvailableToday,
        isActive,
      ];
}
