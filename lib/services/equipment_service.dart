import '../config/api_config.dart';
import '../models/category_model.dart';
import '../models/equipment_model.dart';
import 'api_client.dart';

class EquipmentService {
  final ApiClient _client = ApiClient();

  /// Fetches equipment catalog with optional filters and search query.
  Future<List<EquipmentModel>> getEquipment({
    int? categoryId,
    String? condition,
    String? status,
    bool? isActive,
    String? searchQuery,
  }) async {
    final queryParams = <String, String>{};
    if (categoryId != null) queryParams['category'] = categoryId.toString();
    if (condition != null && condition.isNotEmpty) queryParams['condition'] = condition;
    if (status != null && status.isNotEmpty) queryParams['status'] = status;
    if (isActive != null) queryParams['is_active'] = isActive.toString();
    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      queryParams['search'] = searchQuery.trim();
    }

    final uri = Uri.parse(ApiConfig.equipmentUrl).replace(queryParameters: queryParams.isEmpty ? null : queryParams);
    final response = await _client.get(uri.toString());

    List<dynamic> items = [];
    if (response is Map<String, dynamic> && response.containsKey('results')) {
      items = response['results'] as List<dynamic>;
    } else if (response is List) {
      items = response;
    }

    return items.map((e) => EquipmentModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// Fetches all equipment categories.
  Future<List<CategoryModel>> getCategories() async {
    final response = await _client.get(ApiConfig.categoriesUrl);
    List<dynamic> items = [];
    if (response is Map<String, dynamic> && response.containsKey('results')) {
      items = response['results'] as List<dynamic>;
    } else if (response is List) {
      items = response;
    }
    return items.map((e) => CategoryModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// Fetches single equipment detail by ID.
  Future<EquipmentModel> getEquipmentDetail(int id) async {
    final response = await _client.get(ApiConfig.equipmentDetailUrl(id));
    return EquipmentModel.fromJson(response as Map<String, dynamic>);
  }

  /// Scans or searches equipment by asset QR code.
  Future<EquipmentModel> lookupByQrCode(String code) async {
    final uri = Uri.parse(ApiConfig.lookupQrUrl).replace(queryParameters: {'code': code.trim()});
    final response = await _client.get(uri.toString());
    return EquipmentModel.fromJson(response as Map<String, dynamic>);
  }

  /// Custodian/Admin toggles active/inactive soft deactivation.
  Future<Map<String, dynamic>> toggleActive(int id) async {
    final response = await _client.post(ApiConfig.toggleActiveUrl(id));
    return response as Map<String, dynamic>;
  }
}
