import 'package:flutter/foundation.dart';
import '../core/api/api_service.dart';
import '../models/order.dart';
import '../models/wallet.dart';

class OrderProvider extends ChangeNotifier {
  final ApiService _api = ApiService();

  List<OrderModel> _orders = [];
  WalletModel? _wallet;
  bool _isLoading = false;
  String? _error;
  bool _isPolling = false;

  List<OrderModel> get orders => _orders;
  WalletModel? get wallet => _wallet;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<OrderModel> get pendingOrders =>
      _orders.where((o) => o.isPending).toList();

  List<OrderModel> get paidOrders =>
      _orders.where((o) => o.isPaid).toList();

  Future<void> fetchOrders() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _api.get('/orders');
      final dataList = response['data'] as List<dynamic>;

      _orders = dataList
          .map((e) => OrderModel.fromJson(e as Map<String, dynamic>))
          .toList();

      _isLoading = false;
      notifyListeners();
    } on ApiException catch (e) {
      _error = e.message;
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchWallet() async {
    try {
      final response = await _api.get('/wallet');
      _wallet = WalletModel.fromJson(response['data']);
      notifyListeners();
    } on ApiException catch (e) {
      _error = e.message;
      notifyListeners();
    }
  }

  Future<OrderModel?> createOrder({
    required int vendorId,
    required List<Map<String, dynamic>> items,
    int? shippingAddressId,
    DateTime? bookingDate,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final body = <String, dynamic>{
        'vendor_id': vendorId,
        'items': items,
      };

      if (shippingAddressId != null) {
        body['shipping_address_id'] = shippingAddressId;
      }
      if (bookingDate != null) {
        body['booking_date'] = bookingDate.toIso8601String();
      }

      final response = await _api.post('/orders', body: body);
      final order = OrderModel.fromJson(response['data']);

      _orders.insert(0, order);
      _isLoading = false;
      notifyListeners();

      return order;
    } on ApiException catch (e) {
      _error = e.message;
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  Future<bool> completeOrder(int orderId) async {
    try {
      await _api.post('/orders/$orderId/complete');
      await fetchOrders();
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      notifyListeners();
      return false;
    }
  }

  void startPolling() {
    _isPolling = true;
    _pollLoop();
  }

  void stopPolling() {
    _isPolling = false;
  }

  Future<void> _pollLoop() async {
    while (_isPolling) {
      await Future.delayed(const Duration(seconds: 10));
      if (_isPolling) {
        try {
          await fetchOrders();
        } catch (_) {}
      }
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
