class ItemModel {
  final int id;
  final int vendorId;
  final String? vendorName;
  final int? categoryId;
  final String? categoryName;
  final String title;
  final String? description;
  final double price;
  final String currency;
  final String itemType;
  final String? imageUrl;
  final bool isAvailable;
  final DateTime? createdAt;

  ItemModel({
    required this.id,
    required this.vendorId,
    this.vendorName,
    this.categoryId,
    this.categoryName,
    required this.title,
    this.description,
    required this.price,
    this.currency = 'EGP',
    required this.itemType,
    this.imageUrl,
    this.isAvailable = true,
    this.createdAt,
  });

  factory ItemModel.fromJson(Map<String, dynamic> json) {
    return ItemModel(
      id: json['id'] as int,
      vendorId: json['vendor_id'] as int,
      vendorName: json['vendor_name'] as String?,
      categoryId: json['category_id'] as int?,
      categoryName: json['category_name'] as String?,
      title: json['title'] as String,
      description: json['description'] as String?,
      price: (json['price'] as num).toDouble(),
      currency: json['currency'] as String? ?? 'EGP',
      itemType: json['item_type'] as String,
      imageUrl: json['image_url'] as String?,
      isAvailable: json['is_available'] as bool? ?? true,
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at']) : null,
    );
  }

  bool get isProduct => itemType == 'product';
  bool get isService => itemType == 'service';
}
