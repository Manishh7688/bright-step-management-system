import 'package:equatable/equatable.dart';

class Branch extends Equatable {
  final String id;
  final String name;
  final String location;
  final String contact;
  final int totalChildren;
  final int activeTherapists;

  const Branch({
    required this.id,
    required this.name,
    required this.location,
    required this.contact,
    this.totalChildren = 0,
    this.activeTherapists = 0,
  });

  @override
  List<Object?> get props => [id, name];
}
