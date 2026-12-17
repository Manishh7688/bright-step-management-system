import 'package:equatable/equatable.dart';

class AssessmentRecord extends Equatable {
  final String id;
  final String childId;
  final String childName;
  final String branchId;
  final String therapistId;
  final String therapistName;
  final String templateName;
  final String developmentArea;
  final DateTime assessmentDate;
  final String observations;
  final String strengths;
  final String areasNeedingSupport;
  final String recommendations;
  final DateTime followUpDate;
  final String status; // Completed, Pending Review, Scheduled

  const AssessmentRecord({
    required this.id,
    required this.childId,
    required this.childName,
    required this.branchId,
    required this.therapistId,
    required this.therapistName,
    required this.templateName,
    required this.developmentArea,
    required this.assessmentDate,
    required this.observations,
    required this.strengths,
    required this.areasNeedingSupport,
    required this.recommendations,
    required this.followUpDate,
    this.status = 'Completed',
  });

  @override
  List<Object?> get props => [
        id,
        childId,
        therapistId,
        developmentArea,
        assessmentDate,
        status,
      ];
}
