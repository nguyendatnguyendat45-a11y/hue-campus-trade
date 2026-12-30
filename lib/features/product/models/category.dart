class CategoryModel {
  final int id;
  final String name;
  final String? iconName;

  CategoryModel({
    required this.id,
    required this.name,
    this.iconName,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] as int,
      name: json['name'] as String,
      iconName: json['icon_name'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'icon_name': iconName,
    };
  }
}
