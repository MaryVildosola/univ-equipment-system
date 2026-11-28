import 'category_model.dart';
import '../config/api_config.dart';

/// Equipment asset corresponding to inventory.Equipment & EquipmentSerializer
class EquipmentModel {
  final int id;
  final String assetCode;
  final String? serialNumber;
  final String name;
  final CategoryModel? category;
  final String itemType;
  final String location;
  final String condition; // 'Good', 'Fair', 'Damaged', 'Under Maintenance'
  final String conditionDisplay;
  final String status; // 'Available', 'Reserved', 'Borrowed', 'Deactivated'
  final String statusDisplay;
  final String accessLevel; // 'ALL' or 'FACULTY_ONLY'
  final String accessLevelDisplay;
  final bool isActive;
  final bool isAvailable;
  final String description;
  final String? qrCodeImage;
  final String? qrCodeUrl;
  final String? createdAt;
  final String? updatedAt;

  EquipmentModel({
    required this.id,
    required this.assetCode,
    this.serialNumber,
    required this.name,
    this.category,
    required this.itemType,
    required this.location,
    required this.condition,
    required this.conditionDisplay,
    required this.status,
    required this.statusDisplay,
    this.accessLevel = 'ALL',
    this.accessLevelDisplay = 'All (Student & Faculty)',
    required this.isActive,
    required this.isAvailable,
    required this.description,
    this.qrCodeImage,
    this.qrCodeUrl,
    this.createdAt,
    this.updatedAt,
  });

  String get fullQrCodeUrl {
    if (qrCodeUrl != null && qrCodeUrl!.isNotEmpty) {
      return ApiConfig.resolveMediaUrl(qrCodeUrl);
    }
    if (qrCodeImage != null && qrCodeImage!.isNotEmpty) {
      return ApiConfig.resolveMediaUrl(qrCodeImage);
    }
    return '';
  }

  bool get canBeReserved => isActive && status.toLowerCase() == 'available';
  bool get isFacultyOnly => accessLevel.toUpperCase() == 'FACULTY_ONLY';

  factory EquipmentModel.fromJson(Map<String, dynamic> json) {
    return EquipmentModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      assetCode: json['asset_code'] ?? '',
      serialNumber: json['serial_number'],
      name: json['name'] ?? '',
      category: json['category'] != null && json['category'] is Map<String, dynamic>
          ? CategoryModel.fromJson(json['category'])
          : null,
      itemType: json['item_type'] ?? '',
      location: json['location'] ?? '',
      condition: json['condition'] ?? 'Good',
      conditionDisplay: json['condition_display'] ?? json['condition'] ?? 'Good',
      status: json['status'] ?? 'Available',
      statusDisplay: json['status_display'] ?? json['status'] ?? 'Available',
      accessLevel: json['access_level'] ?? 'ALL',
      accessLevelDisplay: json['access_level_display'] ?? (json['access_level'] == 'FACULTY_ONLY' ? 'Faculty Only' : 'All (Student & Faculty)'),
      isActive: json['is_active'] ?? true,
      isAvailable: json['is_available'] ?? false,
      description: json['description'] ?? '',
      qrCodeImage: json['qr_code_image'],
      qrCodeUrl: json['qr_code_url'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'asset_code': assetCode,
      'serial_number': serialNumber,
      'name': name,
      'category': category?.toJson(),
      'item_type': itemType,
      'location': location,
      'condition': condition,
      'condition_display': conditionDisplay,
      'status': status,
      'status_display': statusDisplay,
      'access_level': accessLevel,
      'access_level_display': accessLevelDisplay,
      'is_active': isActive,
      'is_available': isAvailable,
      'description': description,
      'qr_code_image': qrCodeImage,
      'qr_code_url': qrCodeUrl,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}
