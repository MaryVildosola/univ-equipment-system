import '../config/api_config.dart';
import '../models/reservation_model.dart';
import 'api_client.dart';

class ReservationService {
  final ApiClient _client = ApiClient();

  /// Fetches reservations. For borrowers, DRF filters automatically to own.
  /// For custodians/admins, returns all reservations.
  Future<List<ReservationModel>> getReservations({
    String? status,
    int? equipmentId,
    String? searchQuery,
  }) async {
    final queryParams = <String, String>{};
    if (status != null && status.isNotEmpty) queryParams['status'] = status;
    if (equipmentId != null) queryParams['equipment'] = equipmentId.toString();
    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      queryParams['search'] = searchQuery.trim();
    }

    final uri = Uri.parse(ApiConfig.reservationsUrl).replace(queryParameters: queryParams.isEmpty ? null : queryParams);
    final response = await _client.get(uri.toString());

    List<dynamic> items = [];
    if (response is Map<String, dynamic> && response.containsKey('results')) {
      items = response['results'] as List<dynamic>;
    } else if (response is List) {
      items = response;
    }

    return items.map((e) => ReservationModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// Creates a new reservation request with conflict check.
  Future<ReservationModel> createReservation({
    required int equipmentId,
    required DateTime requestedStartDate,
    required DateTime requestedEndDate,
    required String purpose,
  }) async {
    final body = {
      'equipment_id': equipmentId,
      'requested_start_date': requestedStartDate.toIso8601String(),
      'requested_end_date': requestedEndDate.toIso8601String(),
      'purpose': purpose.trim(),
    };

    final response = await _client.post(ApiConfig.reservationsUrl, body: body);
    return ReservationModel.fromJson(response as Map<String, dynamic>);
  }

  /// Custodian reviews (approve/reject) a reservation with mandatory review notes.
  Future<ReservationModel> reviewReservation({
    required int reservationId,
    required String action, // 'approve' or 'reject'
    required String reviewNotes,
  }) async {
    final body = {
      'action': action.toLowerCase(),
      'review_notes': reviewNotes.trim(),
    };

    final response = await _client.post(
      ApiConfig.reviewReservationUrl(reservationId),
      body: body,
    );
    return ReservationModel.fromJson(response as Map<String, dynamic>);
  }

  /// Borrower or staff cancels a pending reservation.
  Future<void> cancelReservation(int reservationId) async {
    await _client.post(ApiConfig.cancelReservationUrl(reservationId));
  }
}
