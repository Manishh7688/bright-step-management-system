import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/user.dart';
import '../../data/mock/mock_data.dart';

final authProvider = StateNotifierProvider<AuthNotifier, User?>((ref) {
  return AuthNotifier();
});

class AuthNotifier extends StateNotifier<User?> {
  AuthNotifier() : super(null);

  void login(String email, String password) {
    // Mock login - any password works for demo
    final user = MockData.mockUsers.firstWhere(
      (u) => u.email.toLowerCase() == email.toLowerCase(),
      orElse: () => MockData.mockUsers.first,
    );
    state = user;
  }

  void logout() {
    state = null;
  }
}
