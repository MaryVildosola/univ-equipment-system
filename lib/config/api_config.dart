/// Central API configuration for University Equipment Management System
/// DRF Backend connection configuration.
class ApiConfig {
  /// Base URL of the Django backend.
  ///
  /// - Android Emulator default: 'http://10.0.2.2:8000'
  ///   (10.0.2.2 is the special alias to your host loopback interface 127.0.0.1)
  /// - Physical Android Phone on local Wi-Fi: Replace with your PC's LAN IPv4 address,
  ///   e.g. 'http://192.168.1.15:8000' or 'http://192.168.0.100:8000'.
  ///   Make sure Django is running with: python manage.py runserver 0.0.0.0:8000
  /// - iOS Simulator: 'http://127.0.0.1:8000'
  /// - Production/Staging server: 'https://equipment.university.edu'
  static String baseUrl = 'http://127.0.0.1:8000';

  /// API base path
  static String get apiBaseUrl => '$baseUrl/api';

  // --- Auth Endpoints ---
  static String get loginUrl => '$apiBaseUrl/auth/login/';
  static String get logoutUrl => '$apiBaseUrl/auth/logout/';
  static String get profileUrl => '$apiBaseUrl/auth/profile/';
  static String get jwtRefreshUrl => '$apiBaseUrl/auth/jwt/refresh/';

  // --- Equipment Endpoints ---
  static String get equipmentUrl => '$apiBaseUrl/equipment/';
  static String get categoriesUrl => '$apiBaseUrl/categories/';
  static String equipmentDetailUrl(int id) => '$apiBaseUrl/equipment/$id/';
  static String get lookupQrUrl => '$apiBaseUrl/equipment/lookup-qr/';
  static String toggleActiveUrl(int id) => '$apiBaseUrl/equipment/$id/toggle-active/';

  // --- Reservation Endpoints ---
  static String get reservationsUrl => '$apiBaseUrl/reservations/';
  static String reservationDetailUrl(int id) => '$apiBaseUrl/reservations/$id/';
  static String reviewReservationUrl(int id) => '$apiBaseUrl/reservations/$id/review/';
  static String cancelReservationUrl(int id) => '$apiBaseUrl/reservations/$id/cancel/';

  // --- Borrowing & Issuance Endpoints ---
  static String get borrowingsUrl => '$apiBaseUrl/borrowings/';
  static String borrowingDetailUrl(int id) => '$apiBaseUrl/borrowings/$id/';
  static String get issueEquipmentUrl => '$apiBaseUrl/borrowings/issue/';
  static String returnEquipmentUrl(int id) => '$apiBaseUrl/borrowings/$id/return/';
  static String get overdueBorrowingsUrl => '$apiBaseUrl/borrowings/overdue/';

  // --- Dashboard & Analytics Endpoints ---
  static String get dashboardStatsUrl => '$apiBaseUrl/dashboard/stats/';
  static String get borrowerHistoryUrl => '$apiBaseUrl/borrower/history/';
  static String get notificationsUrl => '$apiBaseUrl/notifications/';
  static String get markAllNotificationsReadUrl => '$apiBaseUrl/notifications/read-all/';

  /// Resolves relative media or image URLs returned by Django to full absolute URLs.
  static String resolveMediaUrl(String? path) {
    if (path == null || path.isEmpty) return '';
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }
    if (path.startsWith('/')) {
      return '$baseUrl$path';
    }
    return '$baseUrl/$path';
  }
}
