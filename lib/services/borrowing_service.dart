import '../config/api_config.dart';
import '../models/borrowing_model.dart';
import 'api_client.dart';

class BorrowingService {
  final ApiClient _client = ApiClient();

  /// Fetches borrowing records. For borrowers, DRF filters to own borrowings.
  /// For custodians/admins, returns all borrowing logs.
  Future<List<BorrowingRecordModel>> getBorrowings({
    String? status, // 'Active', 'Returned', 'Overdue'
    String? searchQuery,
  }) async {
    final queryParams = <String, String>{};
    if (status != null && status.isNotEmpty) queryParams['status'] = status;
    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      queryParams['search'] = searchQuery.trim();
    }

    final uri = Uri.parse(ApiConfig.borrowingsUrl).replace(queryParameters: queryParams.isEmpty ? null : queryParams);
    final response = await _client.get(uri.toString());

    List<dynamic> items = [];
    if (response is Map<String, dynamic> && response.containsKey('results')) {
      items = response['results'] as List<dynamic>;
    } else if (response is List) {
      items = response;
    }

    return items.map((e) => BorrowingRecordModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// Fetches strictly overdue borrowings
  Future<List<BorrowingRecordModel>> getOverdueBorrowings() async {
    final response = await _client.get(ApiConfig.overdueBorrowingsUrl);
    List<dynamic> items = [];
    if (response is Map<String, dynamic> && response.containsKey('results')) {
      items = response['results'] as List<dynamic>;
    } else if (response is List) {
      items = response;
    }
    return items.map((e) => BorrowingRecordModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// Custodian issues approved equipment
  Future<BorrowingRecordModel> issueEquipment({
    required int equipmentId,
    required int borrowerId,
    required DateTime expectedReturnDate,
    String conditionOnRelease = 'Good',
    String? releaseNotes,
    int? reservationId,
  }) async {
    final body = {
      'equipment_id': equipmentId,
      'borrower_id': borrowerId,
      'expected_return_date': expectedReturnDate.toIso8601String(),
      'condition_on_release': conditionOnRelease,
      'release_notes': releaseNotes ?? '',
      if (reservationId != null) 'reservation_id': reservationId,
    };

    final response = await _client.post(ApiConfig.issueEquipmentUrl, body: body);
    return BorrowingRecordModel.fromJson(response as Map<String, dynamic>);
  }

  /// Custodian processes equipment return with condition inspection and notes
  Future<BorrowingRecordModel> processReturn({
    required int borrowingId,
    required String conditionOnReturn, // 'Good', 'Fair', 'Damaged', 'Under Maintenance'
    String? returnNotes,
  }) async {
    final body = {
      'condition_on_return': conditionOnReturn,
      'return_notes': returnNotes ?? '',
    };

    final response = await _client.post(
      ApiConfig.returnEquipmentUrl(borrowingId),
      body: body,
    );
    return BorrowingRecordModel.fromJson(response as Map<String, dynamic>);
  }
}
