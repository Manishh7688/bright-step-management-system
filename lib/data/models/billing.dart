import 'package:equatable/equatable.dart';

class FeePlan extends Equatable {
  final String id;
  final String name;
  final String therapyCategory;
  final int sessionsIncluded;
  final double amount;
  final String billingCycle;

  const FeePlan({
    required this.id,
    required this.name,
    required this.therapyCategory,
    required this.sessionsIncluded,
    required this.amount,
    required this.billingCycle,
  });

  @override
  List<Object?> get props => [id, name, amount];
}

class InvoiceRecord extends Equatable {
  final String id;
  final String invoiceNumber;
  final String childId;
  final String childName;
  final String parentName;
  final String branchId;
  final String branchName;
  final String description;
  final double totalAmount;
  final double paidAmount;
  final DateTime issueDate;
  final DateTime dueDate;
  final String status; // Paid, Pending, Partial, Overdue

  const InvoiceRecord({
    required this.id,
    required this.invoiceNumber,
    required this.childId,
    required this.childName,
    required this.parentName,
    required this.branchId,
    required this.branchName,
    required this.description,
    required this.totalAmount,
    required this.paidAmount,
    required this.issueDate,
    required this.dueDate,
    required this.status,
  });

  double get balanceDue => (totalAmount - paidAmount).clamp(0, double.infinity);

  InvoiceRecord copyWith({
    double? paidAmount,
    String? status,
  }) {
    return InvoiceRecord(
      id: id,
      invoiceNumber: invoiceNumber,
      childId: childId,
      childName: childName,
      parentName: parentName,
      branchId: branchId,
      branchName: branchName,
      description: description,
      totalAmount: totalAmount,
      paidAmount: paidAmount ?? this.paidAmount,
      issueDate: issueDate,
      dueDate: dueDate,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => [id, invoiceNumber, childId, totalAmount, paidAmount, status];
}

class PaymentRecord extends Equatable {
  final String id;
  final String receiptNumber;
  final String invoiceId;
  final String childId;
  final String childName;
  final String branchId;
  final String branchName;
  final double amount;
  final String method; // UPI, Cash, Card, Bank Transfer
  final DateTime paidAt;
  final String collectedBy;

  const PaymentRecord({
    required this.id,
    required this.receiptNumber,
    required this.invoiceId,
    required this.childId,
    required this.childName,
    required this.branchId,
    required this.branchName,
    required this.amount,
    required this.method,
    required this.paidAt,
    required this.collectedBy,
  });

  @override
  List<Object?> get props => [id, receiptNumber, amount, paidAt];
}

class ExpenseRecord extends Equatable {
  final String id;
  final String branchId;
  final String branchName;
  final String category;
  final String description;
  final double amount;
  final DateTime date;
  final String recordedBy;

  const ExpenseRecord({
    required this.id,
    required this.branchId,
    required this.branchName,
    required this.category,
    required this.description,
    required this.amount,
    required this.date,
    required this.recordedBy,
  });

  @override
  List<Object?> get props => [id, branchId, category, amount, date];
}
