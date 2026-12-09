import 'dart:math';
import 'package:flutter/material.dart';
import 'config/library_config.dart';
import 'models/app_models.dart';
import 'screens/auth_screen.dart';
import 'screens/cart_tab.dart';
import 'screens/orders_tab.dart';
import 'screens/store_tab.dart';
import 'screens/teachers_tab.dart';
import 'services/storage_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MetroStudentApp());
}

class MetroStudentApp extends StatelessWidget {
  const MetroStudentApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: LibraryConfig.libraryName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: LibraryConfig.olivePrimary,
          primary: LibraryConfig.olivePrimary,
          secondary: LibraryConfig.orangeAccent,
          surface: LibraryConfig.warmBeige,
        ),
        scaffoldBackgroundColor: LibraryConfig.olivePrimary,
        appBarTheme: const AppBarTheme(
          backgroundColor: LibraryConfig.oliveDark,
          foregroundColor: LibraryConfig.pureWhite,
          elevation: 0,
        ),
      ),
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const RootGate(),
    );
  }
}

class RootGate extends StatefulWidget {
  const RootGate({super.key});

  @override
  State<RootGate> createState() => _RootGateState();
}

class _RootGateState extends State<RootGate> {
  final _storage = StorageService();
  StudentAccount? _account;
  bool _checking = true;

  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    final acc = await _storage.getCurrentAccount();
    if (!mounted) return;
    setState(() {
      _account = acc;
      _checking = false;
    });
  }

  Future<void> _handleLogout() async {
    await _storage.logout();
    if (!mounted) return;
    setState(() => _account = null);
  }

  @override
  Widget build(BuildContext context) {
    if (_checking) {
      return const Scaffold(
        backgroundColor: LibraryConfig.olivePrimary,
        body: Center(
          child: CircularProgressIndicator(color: LibraryConfig.orangeAccent),
        ),
      );
    }

    if (_account == null) {
      return AuthScreen(
        onAuthenticated: (acc) => setState(() => _account = acc),
      );
    }

    return HomeShell(
      account: _account!,
      onLogout: _handleLogout,
    );
  }
}

class HomeShell extends StatefulWidget {
  final StudentAccount account;
  final VoidCallback onLogout;

  const HomeShell({
    super.key,
    required this.account,
    required this.onLogout,
  });

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  final _storage = StorageService();
  final _random = Random();

  int _currentIndex = 0;
  final List<CartItem> _cart = [];
  List<StudentOrder> _orders = [];
  late final List<AppNotification> _notifications;

  @override
  void initState() {
    super.initState();
    _notifications = [
      AppNotification(
        id: 'welcome',
        title: 'أهلًا بك يا ${widget.account.name}',
        body: 'يمكنك حجز مذكراتك، رفع إيصال فودافون كاش، ومتابعة كود الاستلام من هنا.',
        time: DateTime.now(),
      ),
    ];
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    final orders = await _storage.loadOrders();
    if (!mounted) return;
    setState(() => _orders = orders);
  }

  int get _cartBadgeCount =>
      _cart.fold(0, (sum, item) => sum + item.quantity);

  void _addToCart(StudyNote note) {
    setState(() {
      final existingIndex = _cart.indexWhere((i) => i.note.id == note.id);
      if (existingIndex >= 0) {
        _cart[existingIndex].quantity += 1;
      } else {
        _cart.add(CartItem(note: note));
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تمت إضافة "${note.title}" إلى سلة الحجز'),
        duration: const Duration(seconds: 2),
        backgroundColor: LibraryConfig.oliveDark,
        action: SnackBarAction(
          label: 'عرض السلة',
          textColor: LibraryConfig.orangeAccent,
          onPressed: () => setState(() => _currentIndex = 2),
        ),
      ),
    );
  }

  void _updateCartQty(String noteId, int delta) {
    setState(() {
      final index = _cart.indexWhere((i) => i.note.id == noteId);
      if (index < 0) return;
      _cart[index].quantity += delta;
      if (_cart[index].quantity <= 0) {
        _cart.removeAt(index);
      }
    });
  }

  Future<void> _submitOrder({
    required String studentName,
    required String studentPhone,
    required String transferPhone,
    required String? receiptPath,
  }) async {
    final orderNum = 1000 + _random.nextInt(8999);
    final pin = (1000 + _random.nextInt(8999)).toString();
    final total = _cart.fold<double>(0, (sum, i) => sum + i.subtotal);

    final newOrder = StudentOrder(
      orderCode: '#$orderNum',
      pickupPin: pin,
      studentName: studentName,
      studentPhone: studentPhone,
      totalAmount: total,
      receiptImagePath: receiptPath,
      transferPhone: transferPhone,
      createdAt: DateTime.now(),
      status: OrderStatus.pendingReview,
      items: _cart
          .map(
            (c) => OrderItemSummary(
              title: c.note.title,
              teacherName: c.note.teacherName,
              quantity: c.quantity,
              unitPrice: c.note.price,
            ),
          )
          .toList(),
    );

    final updatedOrders = [newOrder, ..._orders];
    await _storage.saveOrders(updatedOrders);

    if (!mounted) return;
    setState(() {
      _orders = updatedOrders;
      _cart.clear();
      _notifications.insert(
        0,
        AppNotification(
          id: newOrder.orderCode,
          title: 'تم استلام طلبك ${newOrder.orderCode}',
          body: 'كود الاستلام السري الخاص بك هو ${newOrder.pickupPin}. جاري مراجعة إيصال الدفع.',
          time: DateTime.now(),
        ),
      );
      _currentIndex = 3;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'تم تسجيل طلبك ${newOrder.orderCode} بنجاح! كود الاستلام: ${newOrder.pickupPin}',
        ),
        backgroundColor: LibraryConfig.orangeAccent,
      ),
    );
  }

  void _showNotificationsSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: LibraryConfig.warmBeige,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) => Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'الإشعارات',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: LibraryConfig.textDark,
                ),
              ),
              const SizedBox(height: 12),
              ..._notifications.take(6).map(
                    (n) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const CircleAvatar(
                        backgroundColor: LibraryConfig.olivePrimary,
                        child: Icon(
                          Icons.notifications_active_outlined,
                          color: LibraryConfig.warmBeige,
                        ),
                      ),
                      title: Text(
                        n.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: LibraryConfig.textDark,
                        ),
                      ),
                      subtitle: Text(
                        n.body,
                        style: const TextStyle(
                          fontSize: 13,
                          color: LibraryConfig.textMuted,
                        ),
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }

  void _showProfileSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: LibraryConfig.warmBeige,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 26),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const CircleAvatar(
                    radius: 26,
                    backgroundColor: LibraryConfig.olivePrimary,
                    child: Icon(
                      Icons.person_rounded,
                      color: LibraryConfig.warmBeige,
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.account.name,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: LibraryConfig.textDark,
                          ),
                        ),
                        Text(
                          '${widget.account.phone} • ${widget.account.grade}',
                          style: const TextStyle(
                            fontSize: 13,
                            color: LibraryConfig.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  widget.onLogout();
                },
                icon: const Icon(Icons.logout_rounded),
                label: const Text('تسجيل الخروج'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red.shade700,
                  side: BorderSide(color: Colors.red.shade700),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final titles = [
      'متجر المذكرات',
      'دليل المدرسين',
      'سلة الحجز والدفع',
      'متابعة الطلبات',
    ];

    final pages = [
      StoreTab(onAddToCart: _addToCart),
      const TeachersTab(),
      CartTab(
        cartItems: _cart,
        studentName: widget.account.name,
        studentPhone: widget.account.phone,
        onUpdateQty: _updateCartQty,
        onSubmitOrder: _submitOrder,
      ),
      OrdersTab(orders: _orders),
    ];

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 12,
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                'assets/images/metro_logo.png',
                width: 38,
                height: 38,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titles[_currentIndex],
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: LibraryConfig.pureWhite,
                  ),
                ),
                Text(
                  'مرحبًا، ${widget.account.name}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: LibraryConfig.warmBeige,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _showNotificationsSheet,
            icon: const Icon(Icons.notifications_outlined),
            tooltip: 'الإشعارات',
          ),
          IconButton(
            onPressed: _showProfileSheet,
            icon: const Icon(Icons.account_circle_outlined),
            tooltip: 'حسابي',
          ),
        ],
      ),
      body: pages[_currentIndex],
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>((states) {
            final selected = states.contains(WidgetState.selected);
            return TextStyle(
              fontSize: 12,
              fontWeight: selected ? FontWeight.bold : FontWeight.normal,
              color: selected
                  ? LibraryConfig.orangeAccent
                  : LibraryConfig.warmBeige,
            );
          }),
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (i) => setState(() => _currentIndex = i),
          backgroundColor: LibraryConfig.oliveDark,
          indicatorColor: LibraryConfig.orangeAccent.withAlpha(45),
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.menu_book_outlined, color: LibraryConfig.warmBeige),
              selectedIcon:
                  Icon(Icons.menu_book_rounded, color: LibraryConfig.orangeAccent),
              label: 'المذكرات',
            ),
            const NavigationDestination(
              icon: Icon(Icons.school_outlined, color: LibraryConfig.warmBeige),
              selectedIcon:
                  Icon(Icons.school_rounded, color: LibraryConfig.orangeAccent),
              label: 'المدرسين',
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: _cartBadgeCount > 0,
                backgroundColor: LibraryConfig.orangeAccent,
                label: Text('$_cartBadgeCount'),
                child: const Icon(
                  Icons.shopping_cart_outlined,
                  color: LibraryConfig.warmBeige,
                ),
              ),
              selectedIcon: Badge(
                isLabelVisible: _cartBadgeCount > 0,
                backgroundColor: LibraryConfig.orangeAccent,
                label: Text('$_cartBadgeCount'),
                child: const Icon(
                  Icons.shopping_cart_rounded,
                  color: LibraryConfig.orangeAccent,
                ),
              ),
              label: 'السلة',
            ),
            const NavigationDestination(
              icon:
                  Icon(Icons.receipt_long_outlined, color: LibraryConfig.warmBeige),
              selectedIcon: Icon(
                Icons.receipt_long_rounded,
                color: LibraryConfig.orangeAccent,
              ),
              label: 'طلباتي',
            ),
          ],
        ),
      ),
    );
  }
}
