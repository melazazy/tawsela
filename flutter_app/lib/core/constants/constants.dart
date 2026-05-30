import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

class AppConstants {
  static String get baseUrl {
    if (kIsWeb || !Platform.isAndroid) {
      return 'http://localhost:8000/api';
    }
    return 'http://10.0.2.2:8000/api';
  }

  static const Duration requestTimeout = Duration(seconds: 30);

  static const String customerRole = 'customer';
  static const String vendorRole = 'vendor';
  static const String adminRole = 'admin';

  static const String pendingStatus = 'pending';
  static const String paidStatus = 'paid';
  static const String deliveredStatus = 'delivered';
  static const String cancelledStatus = 'cancelled';

  static const double platformCommissionRate = 0.10;

  static const int itemsPerPage = 20;

  static const Duration pollingInterval = Duration(seconds: 10);
}
