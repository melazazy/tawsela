
class OrderItemModel {
  final int id;
  final int itemId;
  final String? itemTitle;
  final int quantity;
  final double unitPrice;
  final double subtotal;

  OrderItemModel({
    required this.id,
    required this.itemId,
    this.itemTitle,
    required this.quantity,
    required this.unitPrice,
    required this.subtotal,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      id: json['id'] as int,
      itemId: json['item_id'] as int,
      itemTitle: json['item_title'] as String?,
      quantity: json['quantity'] as int,
      unitPrice: (json['unit_price'] as num).toDouble(),
      subtotal: (json['subtotal'] as num).toDouble(),
    );
  }
}

class OrderModel {
  final int id;
  final int customerId;
  final String? customerName;
  final int vendorId;
  final String? vendorName;
  final double totalPrice;
  final String currency;
  final String status;
  final DateTime? bookingDate;
  final List<OrderItemModel> items;
  final DateTime? createdAt;

  OrderModel({
    required this.id,
    required this.customerId,
    this.customerName,
    required this.vendorId,
    this.vendorName,
    required this.totalPrice,
    this.currency = 'EGP',
    required this.status,
    this.bookingDate,
    this.items = const [],
    this.createdAt,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'] as int,
      customerId: json['customer_id'] as int,
      customerName: json['customer_name'] as String?,
      vendorId: json['vendor_id'] as int,
      vendorName: json['vendor_name'] as String?,
      totalPrice: (json['total_price'] as num).toDouble(),
      currency: json['currency'] as String? ?? 'EGP',
      status: json['status'] as String,
      bookingDate: json['booking_date'] != null ? DateTime.tryParse(json['booking_date']) : null,
      items: (json['items'] as List<dynamic>?)
              ?.map((e) => OrderItemModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at']) : null,
    );
  }

  String get statusLabel {
    switch (status) {
      case 'pending':
        return 'قيد الانتظار';
      case 'paid':
        return 'تم الدفع';
      case 'delivered':
        return 'تم التوصيل';
      case 'cancelled':
        return 'ملغي';
      default:
        return status;
    }
  }

  bool get isPending => status == 'pending';
  bool get isPaid => status == 'paid';
  bool get isDelivered => status == 'delivered';
}
