/// Category classification corresponding to inventory.Category
class CategoryModel {
  final int id;
  final String name;
  final String code;
  final String icon;
  final String description;

  CategoryModel({
    required this.id,
    required this.name,
    required this.code,
    required this.icon,
    required this.description,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      name: json['name'] ?? '',
      code: json['code'] ?? '',
      icon: json['icon'] ?? 'bi-box-seam',
      description: json['description'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'code': code,
      'icon': icon,
      'description': description,
    };
  }
}
