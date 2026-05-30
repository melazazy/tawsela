import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'core/api/api_service.dart';
import 'core/theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/item_provider.dart';
import 'providers/order_provider.dart';
import 'screens/customer/customer_home_screen.dart';
import 'screens/vendor/vendor_dashboard_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  ApiService().loadToken();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ItemProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
      ],
      child: const TawselaApp(),
    ),
  );
}

class TawselaApp extends StatefulWidget {
  const TawselaApp({super.key});

  @override
  State<TawselaApp> createState() => _TawselaAppState();
}

class _TawselaAppState extends State<TawselaApp> {
  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final auth = context.read<AuthProvider>();
    await auth.initialize();

    if (!mounted) return;

    if (auth.isAuthenticated) {
      final items = context.read<ItemProvider>();
      final orders = context.read<OrderProvider>();

      await Future.wait([
        items.fetchCategories(),
        if (auth.isVendor) orders.fetchWallet(),
      ]);

      if (auth.isVendor) {
        orders.startPolling();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'توصيلة',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('ar')],
      locale: const Locale('ar'),
      home: _buildHome(),
    );
  }

  Widget _buildHome() {
    final auth = context.watch<AuthProvider>();

    if (auth.isVendor) {
      return const VendorDashboard();
    }

    return const CustomerHomeScreen();
  }
}
