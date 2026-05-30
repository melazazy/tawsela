import 'dart:io';
import 'package:flutter/foundation.dart';
import '../core/api/api_service.dart';
import '../models/item.dart';
import '../models/category.dart';

class ItemProvider extends ChangeNotifier {
  final ApiService _api = ApiService();

  List<ItemModel> _items = [];
  List<CategoryModel> _categories = [];
  bool _isLoading = false;
  String? _error;
  String _searchQuery = '';
  int? _selectedCategoryId;
  String? _selectedType;

  List<ItemModel> get items => _items;
  List<CategoryModel> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get searchQuery => _searchQuery;
  int? get selectedCategoryId => _selectedCategoryId;

  Future<void> fetchItems() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final params = <String, String>{};

      if (_searchQuery.isNotEmpty) {
        params['search'] = _searchQuery;
      }
      if (_selectedCategoryId != null) {
        params['category_id'] = _selectedCategoryId.toString();
      }
      if (_selectedType != null) {
        params['item_type'] = _selectedType!;
      }

      final response = await _api.get('/items', queryParams: params);
      final dataList = response['data'] as List<dynamic>;

      _items = dataList
          .map((e) => ItemModel.fromJson(e as Map<String, dynamic>))
          .toList();

      _isLoading = false;
      notifyListeners();
    } on ApiException catch (e) {
      _error = e.message;
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchCategories() async {
    try {
      final response = await _api.get('/categories');
      final dataList = response['data'] as List<dynamic>;

      _categories = dataList
          .map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
          .toList();

      notifyListeners();
    } catch (_) {}
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    fetchItems();
  }

  void setCategoryFilter(int? categoryId) {
    _selectedCategoryId = categoryId;
    fetchItems();
  }

  void setTypeFilter(String? type) {
    _selectedType = type;
    fetchItems();
  }

  Future<bool> createItem({
    required String title,
    String? description,
    required double price,
    required String itemType,
    int? categoryId,
    bool isAvailable = true,
    File? imageFile,
  }) async {
    try {
      await _api.postMultipart(
        '/items',
        fields: {
          'title': title,
          if (description != null) 'description': description,
          'price': price.toString(),
          'item_type': itemType,
          if (categoryId != null) 'category_id': categoryId.toString(),
          'is_available': isAvailable.toString(),
        },
        imageFile: imageFile,
      );

      return true;
    } on ApiException catch (e) {
      _error = e.message;
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
