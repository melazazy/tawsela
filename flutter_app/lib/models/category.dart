class CategoryModel {
  final int id;
  final String name;
  final String slug;
  final String? description;
  final int? itemsCount;

  CategoryModel({
    required this.id,
    required this.name,
    required this.slug,
    this.description,
    this.itemsCount,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] as int,
      name: json['name'] as String,
      slug: json['slug'] as String,
      description: json['description'] as String?,
      itemsCount: json['items_count'] as int?,
    );
  }
}
