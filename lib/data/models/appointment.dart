import 'package:equatable/equatable.dart';

enum AppointmentStatus {
  scheduled,
  checkedIn,
  inProgress,
  completed,
  cancelled,
  noShow,
}

extension AppointmentStatusX on AppointmentStatus {
  String get label {
    switch (this) {
      case AppointmentStatus.scheduled:
        return 'Scheduled';
      case AppointmentStatus.checkedIn:
        return 'Checked In';
      case AppointmentStatus.inProgress:
        return 'In Progress';
      case AppointmentStatus.completed:
        return 'Completed';
      case AppointmentStatus.cancelled:
        return 'Cancelled';
      case AppointmentStatus.noShow:
        return 'No Show';
    }
  }
}

enum PaymentStatus { paid, pending, partial }

extension PaymentStatusX on PaymentStatus {
  String get label {
    switch (this) {
      case PaymentStatus.paid:
        return 'Paid';
      case PaymentStatus.pending:
        return 'Pending';
      case PaymentStatus.partial:
        return 'Partial';
    }
  }
}

class Appointment extends Equatable {
  final String id;
  final String childId;
  final String childName;
  final String parentName;
  final String therapistId;
  final String therapistName;
  final String branchId;
  final String branchName;
  final String therapyType;
  final DateTime dateTime;
  final int durationMinutes;
  final AppointmentStatus status;
  final PaymentStatus paymentStatus;
  final double feeAmount;
  final String notes;

  const Appointment({
    required this.id,
    required this.childId,
    required this.childName,
    required this.parentName,
    required this.therapistId,
    required this.therapistName,
    required this.branchId,
    required this.branchName,
    required this.therapyType,
    required this.dateTime,
    this.durationMinutes = 45,
    this.status = AppointmentStatus.scheduled,
    this.paymentStatus = PaymentStatus.pending,
    this.feeAmount = 800,
    this.notes = '',
  });

  Appointment copyWith({
    String? therapistId,
    String? therapistName,
    String? therapyType,
    DateTime? dateTime,
    int? durationMinutes,
    AppointmentStatus? status,
    PaymentStatus? paymentStatus,
    double? feeAmount,
    String? notes,
  }) {
    return Appointment(
      id: id,
      childId: childId,
      childName: childName,
      parentName: parentName,
      therapistId: therapistId ?? this.therapistId,
      therapistName: therapistName ?? this.therapistName,
      branchId: branchId,
      branchName: branchName,
      therapyType: therapyType ?? this.therapyType,
      dateTime: dateTime ?? this.dateTime,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      status: status ?? this.status,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      feeAmount: feeAmount ?? this.feeAmount,
      notes: notes ?? this.notes,
    );
  }

  @override
  List<Object?> get props => [
        id,
        childId,
        therapistId,
        branchId,
        dateTime,
        status,
        paymentStatus,
      ];
}
