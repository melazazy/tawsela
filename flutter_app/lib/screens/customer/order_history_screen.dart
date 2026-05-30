import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/order.dart';
import '../../providers/order_provider.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/error_display.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/order_card.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OrderProvider>().fetchOrders();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<OrderProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('طلباتي'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'الكل'),
            Tab(text: 'قيد الانتظار'),
            Tab(text: 'تم الدفع'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildOrderList(orders, orders.orders),
          _buildOrderList(orders, orders.pendingOrders),
          _buildOrderList(orders, orders.paidOrders),
        ],
      ),
    );
  }

  Widget _buildOrderList(OrderProvider orders, List<OrderModel> orderList) {
    if (orders.isLoading && orderList.isEmpty) {
      return const LoadingWidget();
    }

    if (orders.error != null && orderList.isEmpty) {
      return ErrorDisplay(
        message: orders.error!,
        onRetry: orders.fetchOrders,
      );
    }

    if (orderList.isEmpty) {
      return const EmptyState(
        icon: Icons.receipt_long_outlined,
        message: 'لا توجد طلبات',
        subtitle: 'قم بشراء منتج أو حجز خدمة',
      );
    }

    return RefreshIndicator(
      onRefresh: orders.fetchOrders,
      child: ListView.builder(
        padding: const EdgeInsets.only(top: 8),
        itemCount: orderList.length,
        itemBuilder: (_, i) => OrderCard(
          order: orderList[i],
          onComplete: orderList[i].isPaid
              ? () => _completeOrder(context, orderList[i])
              : null,
        ),
      ),
    );
  }

  Future<void> _completeOrder(BuildContext context, OrderModel order) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('تأكيد الاستلام'),
        content: const Text('هل أنت متأكد من استلام هذا الطلب؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('تأكيد'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final success = await context.read<OrderProvider>().completeOrder(order.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              success ? 'تم تأكيد استلام الطلب' : 'حدث خطأ أثناء تأكيد الاستلام',
            ),
            backgroundColor: success ? Colors.green : Colors.red,
          ),
        );
      }
    }
  }
}
