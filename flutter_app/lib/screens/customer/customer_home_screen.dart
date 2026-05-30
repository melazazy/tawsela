import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/item.dart';
import '../../providers/auth_provider.dart';
import '../../providers/item_provider.dart';
import '../../providers/order_provider.dart';
import '../../widgets/item_card.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/error_display.dart';
import '../../widgets/empty_state.dart';
import '../auth/login_screen.dart';
import 'order_history_screen.dart';

class CustomerHomeScreen extends StatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  final _searchCtrl = TextEditingController();
  int? _selectedCatId;
  String? _selectedType;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final items = context.read<ItemProvider>();
      items.fetchItems();
      items.fetchCategories();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<bool> _ensureAuthenticated() async {
    final auth = context.read<AuthProvider>();
    if (auth.isAuthenticated) return true;

    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );

    if (result == true && mounted) {
      final items = context.read<ItemProvider>();
      final orders = context.read<OrderProvider>();

      await Future.wait([
        items.fetchCategories(),
        if (auth.isVendor) orders.fetchWallet(),
      ]);

      if (auth.isVendor && mounted) {
        orders.startPolling();
      }
    }

    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final itemsProvider = context.watch<ItemProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('توصيلة'),
        actions: [
          if (auth.isAuthenticated) ...[
            IconButton(
              icon: const Icon(Icons.history),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const OrderHistoryScreen()),
              ),
              tooltip: 'طلباتي',
            ),
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'logout') {
                  auth.logout();
                } else if (value == 'profile') {
                  _showProfile(context, auth);
                }
              },
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'profile',
                  child: Row(
                    children: [
                      const Icon(Icons.person_outlined, size: 20),
                      const SizedBox(width: 8),
                      Text(auth.user?.name ?? ''),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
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
          ] else ...[
            IconButton(
              icon: const Icon(Icons.login),
              onPressed: () => _ensureAuthenticated(),
              tooltip: 'تسجيل الدخول',
            ),
          ],
        ],
      ),
      body: Column(
        children: [
          _buildSearchBar(itemsProvider),
          _buildFilterChips(itemsProvider),
          _buildTypeFilter(),
          Expanded(child: _buildItemsList(itemsProvider)),
        ],
      ),
    );
  }

  Widget _buildSearchBar(ItemProvider itemsProvider) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: TextField(
        controller: _searchCtrl,
        decoration: InputDecoration(
          hintText: 'ابحث عن منتج أو خدمة...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _searchCtrl.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchCtrl.clear();
                    itemsProvider.setSearchQuery('');
                  },
                )
              : null,
        ),
        onChanged: itemsProvider.setSearchQuery,
      ),
    );
  }

  Widget _buildFilterChips(ItemProvider itemsProvider) {
    final categories = itemsProvider.categories;
    if (categories.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: FilterChip(
              label: const Text('الكل'),
              selected: _selectedCatId == null,
              onSelected: (_) {
                setState(() => _selectedCatId = null);
                itemsProvider.setCategoryFilter(null);
              },
            ),
          ),
          ...categories.map((cat) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: FilterChip(
                  label: Text(cat.name),
                  selected: _selectedCatId == cat.id,
                  onSelected: (_) {
                    setState(() => _selectedCatId = cat.id);
                    itemsProvider.setCategoryFilter(cat.id);
                  },
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildTypeFilter() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          _TypeButton(
            label: 'الكل',
            isSelected: _selectedType == null,
            onTap: () {
              setState(() => _selectedType = null);
              context.read<ItemProvider>().setTypeFilter(null);
            },
          ),
          const SizedBox(width: 8),
          _TypeButton(
            label: 'منتجات',
            isSelected: _selectedType == 'product',
            onTap: () {
              setState(() => _selectedType = 'product');
              context.read<ItemProvider>().setTypeFilter('product');
            },
          ),
          const SizedBox(width: 8),
          _TypeButton(
            label: 'خدمات',
            isSelected: _selectedType == 'service',
            onTap: () {
              setState(() => _selectedType = 'service');
              context.read<ItemProvider>().setTypeFilter('service');
            },
          ),
        ],
      ),
    );
  }

  Widget _buildItemsList(ItemProvider itemsProvider) {
    if (itemsProvider.isLoading && itemsProvider.items.isEmpty) {
      return const LoadingWidget();
    }

    if (itemsProvider.error != null && itemsProvider.items.isEmpty) {
      return ErrorDisplay(
        message: itemsProvider.error!,
        onRetry: itemsProvider.fetchItems,
      );
    }

    if (itemsProvider.items.isEmpty) {
      return EmptyState(
        icon: Icons.shopping_bag_outlined,
        message: 'لا توجد منتجات متاحة',
        subtitle: 'حاول تغيير معايير البحث',
      );
    }

    return RefreshIndicator(
      onRefresh: itemsProvider.fetchItems,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: itemsProvider.items.length,
        itemBuilder: (_, i) => ItemCard(
          item: itemsProvider.items[i],
          onBuy: () => _onBuyAction(context, itemsProvider.items[i]),
        ),
      ),
    );
  }

  Future<void> _onBuyAction(BuildContext context, ItemModel item) async {
    final authed = await _ensureAuthenticated();
    if (!authed || !mounted) return;
    _showBuyDialog(context, item);
  }

  void _showBuyDialog(BuildContext context, ItemModel item) {
    DateTime? selectedDate;

    if (item.isService) {
      showDatePicker(
        context: context,
        initialDate: DateTime.now().add(const Duration(days: 1)),
        firstDate: DateTime.now(),
        lastDate: DateTime.now().add(const Duration(days: 365)),
        locale: const Locale('ar'),
      ).then((date) {
        if (date != null) {
          selectedDate = date;
          _placeOrder(context, item, selectedDate);
        }
      });
    } else {
      _placeOrder(context, item, null);
    }
  }

  Future<void> _placeOrder(
      BuildContext context, ItemModel item, DateTime? bookingDate) async {
    final orders = context.read<OrderProvider>();
    final order = await orders.createOrder(
      vendorId: item.vendorId,
      items: [
        {'item_id': item.id, 'quantity': 1},
      ],
      bookingDate: bookingDate,
    );

    if (order != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            item.isService
                ? 'تم حجز الخدمة بنجاح! سيتم تحويلك للدفع.'
                : 'تم إضافة الطلب بنجاح! سيتم تحويلك للدفع.',
          ),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  void _showProfile(BuildContext context, AuthProvider auth) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('الملف الشخصي'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _profileRow('الاسم', auth.user?.name ?? ''),
            const SizedBox(height: 8),
            _profileRow('البريد', auth.user?.email ?? ''),
            const SizedBox(height: 8),
            _profileRow('الهاتف', auth.user?.phone ?? ''),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إغلاق'),
          ),
        ],
      ),
    );
  }

  Widget _profileRow(String label, String value) {
    return Row(
      children: [
        Text('$label: ',
            style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(value),
      ],
    );
  }
}

class _TypeButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _TypeButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF1A73E8) : Colors.grey[200],
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black87,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}