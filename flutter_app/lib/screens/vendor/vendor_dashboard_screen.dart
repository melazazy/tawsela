import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';
import '../../widgets/order_card.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/empty_state.dart';
import 'add_item_screen.dart';

class VendorDashboard extends StatefulWidget {
  const VendorDashboard({super.key});

  @override
  State<VendorDashboard> createState() => _VendorDashboardState();
}

class _VendorDashboardState extends State<VendorDashboard> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final orders = context.read<OrderProvider>();
      orders.fetchOrders();
      orders.fetchWallet();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('لوحة التحكم'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddItemScreen()),
            ),
            tooltip: 'إضافة منتج',
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'logout') {
                context.read<AuthProvider>().logout();
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, size: 20),
                    SizedBox(width: 8),
                    Text('تسجيل الخروج'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _buildOrdersTab(),
          _buildWalletTab(),
          _buildProfileTab(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (i) => setState(() => _selectedIndex = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.receipt), label: 'الطلبات'),
          NavigationDestination(icon: Icon(Icons.wallet), label: 'المحفظة'),
          NavigationDestination(icon: Icon(Icons.person), label: 'الملف'),
        ],
      ),
    );
  }

  Widget _buildOrdersTab() {
    final orders = context.watch<OrderProvider>();

    if (orders.isLoading && orders.orders.isEmpty) {
      return const LoadingWidget();
    }

    if (orders.orders.isEmpty) {
      return const EmptyState(
        icon: Icons.receipt_long_outlined,
        message: 'لا توجد طلبات حتى الآن',
        subtitle: 'عندما يطلب أحد العملاء منتجاً، ستظهر الطلبات هنا',
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        await orders.fetchOrders();
        await orders.fetchWallet();
      },
      child: ListView.builder(
        padding: const EdgeInsets.only(top: 8),
        itemCount: orders.orders.length,
        itemBuilder: (_, i) => OrderCard(order: orders.orders[i]),
      ),
    );
  }

  Widget _buildWalletTab() {
    final orders = context.watch<OrderProvider>();
    final wallet = orders.wallet;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Icon(Icons.account_balance_wallet,
                      size: 64, color: Color(0xFF1A73E8)),
                  const SizedBox(height: 16),
                  Text(
                    'محفظتي',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 24),
                  _walletRow(
                    'الرصيد المتاح للسحب',
                    wallet?.balance ?? 0,
                    Colors.green,
                  ),
                  const SizedBox(height: 12),
                  _walletRow(
                    'الرصيد المعلق',
                    wallet?.pendingBalance ?? 0,
                    Colors.orange,
                  ),
                  const SizedBox(height: 12),
                  const Divider(),
                  const SizedBox(height: 12),
                  _walletRow(
                    'إجمالي الأرباح',
                    wallet?.totalEarned ?? 0,
                    const Color(0xFF1A73E8),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ملاحظة:',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'يتم تحويل الرصيد المعلق إلى الرصيد القابل للسحب بعد تأكيد العميل استلام الطلب. نسبة المنصة 10% من قيمة كل طلب.',
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _walletRow(String label, double amount, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label),
        Text(
          '${amount.toStringAsFixed(2)} ج.م',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: color,
            fontSize: 18,
          ),
        ),
      ],
    );
  }

  Widget _buildProfileTab() {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const CircleAvatar(
                radius: 40,
                backgroundColor: Color(0xFF1A73E8),
                child: Icon(Icons.store, size: 40, color: Colors.white),
              ),
              const SizedBox(height: 16),
              Text(user?.name ?? '',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(user?.email ?? '',
                  style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 24),
              _infoRow('الهاتف', user?.phone ?? ''),
              _infoRow('نوع الحساب', 'تاجر'),
              _infoRow('الحالة', user?.isActive ?? false ? 'نشط' : 'قيد المراجعة'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
