import '../models/branch.dart';
import '../models/user.dart';

class MockData {
  static final List<Branch> branches = [
    const Branch(id: '1', name: 'Bhilwara', location: 'Bhilwara, Rajasthan', contact: '+91 9876543210', totalChildren: 45, activeTherapists: 4),
    const Branch(id: '2', name: 'Pali', location: 'Pali, Rajasthan', contact: '+91 9876543211', totalChildren: 32, activeTherapists: 3),
    const Branch(id: '3', name: 'Ajmer', location: 'Ajmer, Rajasthan', contact: '+91 9876543212', totalChildren: 28, activeTherapists: 3),
  ];

  static final List<User> mockUsers = [
    const User(id: '1', name: 'Admin User', email: 'admin@brightsteps.com', phone: '9876543210', role: UserRole.superAdmin),
    const User(id: '2', name: 'Clinic Manager', email: 'manager@brightsteps.com', phone: '9876543211', role: UserRole.clinicManager, branchId: '1', branchName: 'Bhilwara'),
    const User(id: '3', name: 'Reception Staff', email: 'reception@brightsteps.com', phone: '9876543212', role: UserRole.receptionist, branchId: '1', branchName: 'Bhilwara'),
    const User(id: '4', name: 'Therapist One', email: 'therapist@brightsteps.com', phone: '9876543213', role: UserRole.therapist, branchId: '1', branchName: 'Bhilwara'),
    const User(id: '5', name: 'Parent User', email: 'parent@brightsteps.com', phone: '9876543214', role: UserRole.parent),
  ];
}
