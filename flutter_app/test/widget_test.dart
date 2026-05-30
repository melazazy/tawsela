import 'package:flutter_test/flutter_test.dart';
import 'package:tawsela_app/models/item.dart';
import 'package:tawsela_app/models/order.dart';
import 'package:tawsela_app/models/user.dart';
import 'package:tawsela_app/providers/auth_provider.dart';
import 'package:tawsela_app/providers/item_provider.dart';
import 'package:tawsela_app/providers/order_provider.dart';
import 'package:tawsela_app/widgets/empty_state.dart';
import 'package:tawsela_app/widgets/error_display.dart';
import 'package:tawsela_app/widgets/loading_widget.dart';
import 'package:flutter/material.dart';

void main() {
  group('Models', () {
    test('UserModel fromJson', () {
      final json = {
        'id': 1,
        'name': 'عميل',
        'email': 'test@test.com',
        'phone': '01000000001',
        'role': 'customer',
        'status': 'active',
      };

      final user = UserModel.fromJson(json);
      expect(user.id, 1);
      expect(user.name, 'عميل');
      expect(user.isCustomer, true);
      expect(user.isVendor, false);
      expect(user.isActive, true);
    });

    test('ItemModel fromJson', () {
      final json = {
        'id': 1,
        'vendor_id': 1,
        'vendor_name': 'تاجر',
        'title': 'منتج',
        'price': 100.0,
        'currency': 'EGP',
        'item_type': 'product',
        'is_available': true,
      };

      final item = ItemModel.fromJson(json);
      expect(item.title, 'منتج');
      expect(item.price, 100.0);
      expect(item.isProduct, true);
      expect(item.isService, false);
    });

    test('OrderModel statusLabel', () {
      final order = OrderModel(
        id: 1,
        customerId: 1,
        vendorId: 2,
        totalPrice: 100,
        status: 'paid',
      );

      expect(order.statusLabel, 'تم الدفع');
      expect(order.isPaid, true);
    });
  });

  group('Widgets', () {
    testWidgets('LoadingWidget displays', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: LoadingWidget(message: 'جارٍ التحميل...')),
      );

      expect(find.text('جارٍ التحميل...'), findsOneWidget);
    });

    testWidgets('ErrorDisplay displays with retry', (tester) async {
      bool retried = false;

      await tester.pumpWidget(
        MaterialApp(
          home: ErrorDisplay(
            message: 'حدث خطأ',
            onRetry: () => retried = true,
          ),
        ),
      );

      expect(find.text('حدث خطأ'), findsOneWidget);
      expect(find.text('إعادة المحاولة'), findsOneWidget);

      await tester.tap(find.text('إعادة المحاولة'));
      expect(retried, true);
    });

    testWidgets('EmptyState displays', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: EmptyState(
            icon: Icons.info,
            message: 'لا توجد بيانات',
            subtitle: 'حاول مرة أخرى',
          ),
        ),
      );

      expect(find.text('لا توجد بيانات'), findsOneWidget);
      expect(find.text('حاول مرة أخرى'), findsOneWidget);
    });
  });

  group('Providers', () {
    test('AuthProvider initial state', () {
      final provider = AuthProvider();
      expect(provider.isAuthenticated, false);
      expect(provider.isLoading, false);
      expect(provider.user, null);
    });

    test('ItemProvider initial state', () {
      final provider = ItemProvider();
      expect(provider.items, isEmpty);
      expect(provider.categories, isEmpty);
      expect(provider.isLoading, false);
    });

    test('OrderProvider initial state', () {
      final provider = OrderProvider();
      expect(provider.orders, isEmpty);
      expect(provider.wallet, null);
    });
  });
}
