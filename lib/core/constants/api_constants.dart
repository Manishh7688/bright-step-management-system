class ApiConstants {
  ApiConstants._();

  /// Toggle to false when connecting to the live Laravel REST API.
  static const bool useMockRepositories = true;

  /// Base URL for the future Laravel backend API (v1).
  static const String baseUrl = 'https://api.brightstepschilddevelopmentcentre.com/api/v1';

  static const Duration connectTimeout = Duration(seconds: 20);
  static const Duration receiveTimeout = Duration(seconds: 20);

  // Storage Keys
  static const String accessTokenKey = 'brightsteps_access_token';
  static const String refreshTokenKey = 'brightsteps_refresh_token';
  static const String activeUserKey = 'brightsteps_active_user';

  // Endpoints
  static const String login = '/auth/login';
  static const String logout = '/auth/logout';
  static const String me = '/auth/me';
  static const String forgotPassword = '/auth/forgot-password';
  static const String resetPassword = '/auth/reset-password';
  static const String verifyOtp = '/auth/verify-otp';

  static const String branches = '/branches';
  static const String children = '/children';
  static const String staff = '/staff';
  static const String appointments = '/appointments';
  static const String therapyCategories = '/therapy/categories';
  static const String therapySessions = '/therapy/sessions';
  static const String therapyGoals = '/therapy/goals';
  static const String assessments = '/assessments';
  static const String invoices = '/billing/invoices';
  static const String payments = '/billing/payments';
  static const String expenses = '/billing/expenses';
  static const String notifications = '/notifications';
  static const String reports = '/reports';
}
