import '../config/api_config.dart';
import '../models/borrowing_model.dart';
import '../models/dashboard_stats_model.dart';
import '../models/notification_model.dart';
import '../models/reservation_model.dart';
import 'api_client.dart';

class DashboardService {
  final ApiClient _client = ApiClient();

  /// Fetches system metrics for mobile dashboard cards
  Future<DashboardStatsModel> getStats() async {
    final response = await _client.get(ApiConfig.dashboardStatsUrl);
    return DashboardStatsModel.fromJson(response as Map<String, dynamic>);
  }

  /// Fetches complete borrower activity history (reservations + borrowings)
  Future<Map<String, dynamic>> getBorrowerHistory({int? userId}) async {
    final queryParams = <String, String>{};
    if (userId != null) queryParams['user_id'] = userId.toString();

    final uri = Uri.parse(ApiConfig.borrowerHistoryUrl).replace(
      queryParameters: queryParams.isEmpty ? null : queryParams,
    );

    final response = await _client.get(uri.toString());
    if (response is Map<String, dynamic>) {
      final reservationsList = (response['reservations'] as List? ?? [])
          .map((r) => ReservationModel.fromJson(r as Map<String, dynamic>))
          .toList();
      final borrowingsList = (response['borrowings'] as List? ?? [])
          .map((b) => BorrowingRecordModel.fromJson(b as Map<String, dynamic>))
          .toList();

      return {
        'borrower': response['borrower'],
        'reservations': reservationsList,
        'borrowings': borrowingsList,
      };
    }
    return {'reservations': <ReservationModel>[], 'borrowings': <BorrowingRecordModel>[]};
  }

  /// Fetches user notifications
  Future<List<NotificationModel>> getNotifications() async {
    final response = await _client.get(ApiConfig.notificationsUrl);
    List<dynamic> items = [];
    if (response is Map<String, dynamic> && response.containsKey('results')) {
      items = response['results'] as List<dynamic>;
    } else if (response is List) {
      items = response;
    }
    return items.map((n) => NotificationModel.fromJson(n as Map<String, dynamic>)).toList();
  }

  /// Marks all notifications as read
  Future<void> markAllNotificationsRead() async {
    await _client.post(ApiConfig.markAllNotificationsReadUrl);
  }
}
