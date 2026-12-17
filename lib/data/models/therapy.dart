import 'package:equatable/equatable.dart';

class TherapyServiceItem extends Equatable {
  final String id;
  final String category;
  final String name;
  final int defaultDurationMinutes;
  final double standardFee;
  final String description;

  const TherapyServiceItem({
    required this.id,
    required this.category,
    required this.name,
    required this.defaultDurationMinutes,
    required this.standardFee,
    required this.description,
  });

  @override
  List<Object?> get props => [id, category, name, standardFee];
}

class TherapyGoal extends Equatable {
  final String id;
  final String childId;
  final String childName;
  final String therapistId;
  final String category;
  final String title;
  final String targetCriteria;
  final double progressPercent;
  final String status; // In Progress, Achieved, Needs Review
  final DateTime targetDate;

  const TherapyGoal({
    required this.id,
    required this.childId,
    required this.childName,
    required this.therapistId,
    required this.category,
    required this.title,
    required this.targetCriteria,
    required this.progressPercent,
    required this.status,
    required this.targetDate,
  });

  TherapyGoal copyWith({
    double? progressPercent,
    String? status,
    String? title,
  }) {
    return TherapyGoal(
      id: id,
      childId: childId,
      childName: childName,
      therapistId: therapistId,
      category: category,
      title: title ?? this.title,
      targetCriteria: targetCriteria,
      progressPercent: progressPercent ?? this.progressPercent,
      status: status ?? this.status,
      targetDate: targetDate,
    );
  }

  @override
  List<Object?> get props => [id, childId, title, progressPercent, status];
}

class TherapySessionNote extends Equatable {
  final String id;
  final String childId;
  final String childName;
  final String therapistId;
  final String therapistName;
  final String branchId;
  final String therapyCategory;
  final DateTime sessionDateTime;
  final int durationMinutes;
  final List<String> goalsAddressed;
  final String activitiesPerformed;
  final String observations;
  final String childResponse;
  final int progressRating; // 1 to 5
  final String therapistRemarks;
  final String nextSessionPlan;

  const TherapySessionNote({
    required this.id,
    required this.childId,
    required this.childName,
    required this.therapistId,
    required this.therapistName,
    required this.branchId,
    required this.therapyCategory,
    required this.sessionDateTime,
    required this.durationMinutes,
    required this.goalsAddressed,
    required this.activitiesPerformed,
    required this.observations,
    required this.childResponse,
    required this.progressRating,
    required this.therapistRemarks,
    required this.nextSessionPlan,
  });

  @override
  List<Object?> get props => [
        id,
        childId,
        therapistId,
        therapyCategory,
        sessionDateTime,
        progressRating,
      ];
}
