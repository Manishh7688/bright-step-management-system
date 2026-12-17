import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/mock/mock_data.dart';
import '../../data/models/user.dart';

class AuthNotifier extends StateNotifier<User?> {
  AuthNotifier() : super(null);

  bool rememberMe = true;

  Future<String?> login({
    required String identifier,
    required String password,
    bool remember = true,
  }) async {
    rememberMe = remember;
    final trimmed = identifier.trim().toLowerCase();
    if (trimmed.isEmpty) {
      return 'Please enter your email or mobile number.';
    }
    if (password.trim().length < 4) {
      return 'Password must be at least 4 characters.';
    }

    // Simulated network latency
    await Future<void>.delayed(const Duration(milliseconds: 300));

    final matched = MockData.mockUsers.where((u) {
      final cleanPhone = u.phone.replaceAll(RegExp(r'[^0-9]'), '');
      final cleanInput = trimmed.replaceAll(RegExp(r'[^0-9]'), '');
      return u.email.toLowerCase() == trimmed ||
          (cleanInput.isNotEmpty && cleanPhone.endsWith(cleanInput));
    }).toList();

    if (matched.isEmpty) {
      return 'Account not found. Try one of the demo role accounts below.';
    }

    state = matched.first;
    return null;
  }

  void loginAsRole(UserRole role) {
    final user = MockData.mockUsers.firstWhere(
      (u) => u.role == role,
      orElse: () => MockData.mockUsers.first,
    );
    state = user;
  }

  void switchActiveRole(UserRole newRole) {
    final current = state;
    if (current == null) return;
    if (current.effectiveRoles.contains(newRole)) {
      state = current.copyWith(
        role: newRole,
        branchId: newRole == UserRole.clinicManager ? (current.branchId ?? 'br_1') : current.branchId,
        branchName: newRole == UserRole.clinicManager ? (current.branchName ?? 'Bhilwara') : current.branchName,
      );
    }
  }

  void updateProfile({required String name, required String phone}) {
    final current = state;
    if (current == null) return;
    state = current.copyWith(name: name, phone: phone);
  }

  void logout() {
    state = null;
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, User?>((ref) {
  return AuthNotifier();
});
