import 'package:equatable/equatable.dart';

enum ChildStatus { active, assessmentPending, onHold, discharged }

extension ChildStatusX on ChildStatus {
  String get label {
    switch (this) {
      case ChildStatus.active:
        return 'Active';
      case ChildStatus.assessmentPending:
        return 'Assessment Pending';
      case ChildStatus.onHold:
        return 'On Hold';
      case ChildStatus.discharged:
        return 'Discharged';
    }
  }
}

class ChildDocument extends Equatable {
  final String id;
  final String title;
  final String category;
  final String fileType;
  final DateTime uploadedAt;
  final String uploadedBy;

  const ChildDocument({
    required this.id,
    required this.title,
    required this.category,
    required this.fileType,
    required this.uploadedAt,
    required this.uploadedBy,
  });

  @override
  List<Object?> get props => [id, title, category, fileType, uploadedAt];
}

class ChildRecord extends Equatable {
  final String id;
  final String childCode;
  final String fullName;
  final DateTime dateOfBirth;
  final String gender;
  final String? photoUrl;
  final String parentName;
  final String secondaryGuardian;
  final String contactNumber;
  final String email;
  final String address;
  final String branchId;
  final String branchName;
  final String referralSource;
  final String assignedTherapistId;
  final String assignedTherapistName;
  final List<String> therapyCategories;
  final DateTime registrationDate;
  final ChildStatus status;
  final String medicalHistory;
  final String developmentHistory;
  final double attendanceRate;
  final List<ChildDocument> documents;

  const ChildRecord({
    required this.id,
    required this.childCode,
    required this.fullName,
    required this.dateOfBirth,
    required this.gender,
    this.photoUrl,
    required this.parentName,
    this.secondaryGuardian = '',
    required this.contactNumber,
    required this.email,
    required this.address,
    required this.branchId,
    required this.branchName,
    required this.referralSource,
    required this.assignedTherapistId,
    required this.assignedTherapistName,
    required this.therapyCategories,
    required this.registrationDate,
    this.status = ChildStatus.active,
    this.medicalHistory = '',
    this.developmentHistory = '',
    this.attendanceRate = 92.0,
    this.documents = const [],
  });

  ChildRecord copyWith({
    String? fullName,
    DateTime? dateOfBirth,
    String? gender,
    String? parentName,
    String? secondaryGuardian,
    String? contactNumber,
    String? email,
    String? address,
    String? branchId,
    String? branchName,
    String? referralSource,
    String? assignedTherapistId,
    String? assignedTherapistName,
    List<String>? therapyCategories,
    ChildStatus? status,
    String? medicalHistory,
    String? developmentHistory,
    double? attendanceRate,
    List<ChildDocument>? documents,
  }) {
    return ChildRecord(
      id: id,
      childCode: childCode,
      fullName: fullName ?? this.fullName,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      photoUrl: photoUrl,
      parentName: parentName ?? this.parentName,
      secondaryGuardian: secondaryGuardian ?? this.secondaryGuardian,
      contactNumber: contactNumber ?? this.contactNumber,
      email: email ?? this.email,
      address: address ?? this.address,
      branchId: branchId ?? this.branchId,
      branchName: branchName ?? this.branchName,
      referralSource: referralSource ?? this.referralSource,
      assignedTherapistId: assignedTherapistId ?? this.assignedTherapistId,
      assignedTherapistName: assignedTherapistName ?? this.assignedTherapistName,
      therapyCategories: therapyCategories ?? this.therapyCategories,
      registrationDate: registrationDate,
      status: status ?? this.status,
      medicalHistory: medicalHistory ?? this.medicalHistory,
      developmentHistory: developmentHistory ?? this.developmentHistory,
      attendanceRate: attendanceRate ?? this.attendanceRate,
      documents: documents ?? this.documents,
    );
  }

  @override
  List<Object?> get props => [
        id,
        childCode,
        fullName,
        parentName,
        branchId,
        assignedTherapistId,
        status,
        therapyCategories,
      ];
}
