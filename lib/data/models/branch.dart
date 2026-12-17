import 'package:equatable/equatable.dart';

class Branch extends Equatable {
  final String id;
  final String code;
  final String name;
  final String city;
  final String address;
  final String contact;
  final String email;
  final String managerName;
  final double monthlyTarget;
  final double monthlyRevenue;
  final int enquiriesCount;
  final bool isActive;
  final DateTime establishedDate;

  const Branch({
    required this.id,
    required this.code,
    required this.name,
    required this.city,
    required this.address,
    required this.contact,
    required this.email,
    required this.managerName,
    this.monthlyTarget = 400000,
    this.monthlyRevenue = 0,
    this.enquiriesCount = 0,
    this.isActive = true,
    required this.establishedDate,
  });

  Branch copyWith({
    String? id,
    String? code,
    String? name,
    String? city,
    String? address,
    String? contact,
    String? email,
    String? managerName,
    double? monthlyTarget,
    double? monthlyRevenue,
    int? enquiriesCount,
    bool? isActive,
    DateTime? establishedDate,
  }) {
    return Branch(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      city: city ?? this.city,
      address: address ?? this.address,
      contact: contact ?? this.contact,
      email: email ?? this.email,
      managerName: managerName ?? this.managerName,
      monthlyTarget: monthlyTarget ?? this.monthlyTarget,
      monthlyRevenue: monthlyRevenue ?? this.monthlyRevenue,
      enquiriesCount: enquiriesCount ?? this.enquiriesCount,
      isActive: isActive ?? this.isActive,
      establishedDate: establishedDate ?? this.establishedDate,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'name': name,
        'city': city,
        'address': address,
        'contact': contact,
        'email': email,
        'manager_name': managerName,
        'monthly_target': monthlyTarget,
        'monthly_revenue': monthlyRevenue,
        'enquiries_count': enquiriesCount,
        'is_active': isActive,
        'established_date': establishedDate.toIso8601String(),
      };

  @override
  List<Object?> get props => [
        id,
        code,
        name,
        city,
        address,
        contact,
        email,
        managerName,
        monthlyTarget,
        monthlyRevenue,
        enquiriesCount,
        isActive,
      ];
}
