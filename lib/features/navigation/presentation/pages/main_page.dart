import 'dart:async';

import 'package:flutter/material.dart';
import 'package:talbytk/core/theme/app_spacing.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/route_names.dart';
import '../../../account/presentation/pages/account_page.dart';
import '../../../account/presentation/providers/account_business_approvals_provider.dart';
import '../../../attendance/presentation/providers/attendance_providers.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../business/presentation/providers/business_provider.dart';
import '../../../cart/presentation/pages/cart_page.dart';
import '../../../received_orders/presentation/providers/received_orders_provider.dart';
import '../../../home/presentation/pages/home_page.dart';
import '../../../orders/presentation/pages/orders_page.dart';
import '../../../orders/presentation/providers/orders_provider.dart';
import '../../../browse/presentation/pages/browse_page.dart';
import '../../../products/presentation/providers/products_provider.dart';
import '../widgets/home_bottom_navigation.dart';

/// الصفحة الأساسية التي تحتوي على أقسام التطبيق الخمسة.
class MainPage extends ConsumerStatefulWidget {
  const MainPage({super.key});

  @override
  ConsumerState<MainPage> createState() => _MainPageState();
}

class _MainPageState extends ConsumerState<MainPage>
    with WidgetsBindingObserver {
  /// Controls Home -> Browse/Products even if Stores was selected previously.
  final GlobalKey<BrowsePageState> _browsePageKey =
      GlobalKey<BrowsePageState>();

  /// رقم القسم المحدد حاليًا.
  int _currentIndex = 0;

  /// سجل الأقسام السابقة ليعيد زر الرجوع المستخدم إلى الشاشة السابقة قبل الخروج.
  final List<int> _tabHistory = <int>[];

  /// Poll attendance only while the authenticated shell is in the foreground.
  Timer? _attendanceSyncTimer;
  Timer? _ordersSyncTimer;
  Duration? _activeAttendanceSyncInterval;
  bool _isListeningToAttendanceSyncDriver = false;

  void _startAttendanceSyncTimer() {
    _attendanceSyncTimer?.cancel();
    final driver = ref.read(attendanceAutoSyncDriverProvider);
    if (!_isListeningToAttendanceSyncDriver) {
      driver.addListener(_handleAttendanceSyncDriverChanged);
      _isListeningToAttendanceSyncDriver = true;
    }
    _activeAttendanceSyncInterval = driver.syncInterval;
    if (driver.isDailyMidnightSchedule) {
      _attendanceSyncTimer = Timer(driver.nextScheduledDelay(), () {
        if (!mounted) return;
        unawaited(driver.onPeriodicTick());
        _startAttendanceSyncTimer();
      });
      return;
    }
    _attendanceSyncTimer = Timer.periodic(driver.syncInterval, (_) {
      if (mounted) {
        unawaited(driver.onPeriodicTick());
      }
    });
  }

  void _handleAttendanceSyncDriverChanged() {
    if (!mounted || _attendanceSyncTimer == null) return;
    final interval = ref.read(attendanceAutoSyncDriverProvider).syncInterval;
    if (_activeAttendanceSyncInterval != interval) {
      _startAttendanceSyncTimer();
    }
  }

  void _startOrdersSyncTimer() {
    _ordersSyncTimer?.cancel();
    _ordersSyncTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) {
        unawaited(_syncPendingOrders());
      }
    });
  }

  bool _isSyncingProducts = false;

  bool _isRefreshingReceivedOrders = false;
  bool _isSyncingOrders = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);
    _startAttendanceSyncTimer();
    _startOrdersSyncTimer();

    // نبدأ المزامنة بعد بناء الـ authenticated shell لأول مرة.
    final attendanceAutoSync = ref.read(attendanceAutoSyncDriverProvider);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_syncPendingProducts());
      unawaited(_syncPendingOrders());
      unawaited(_refreshReceivedOrders());
      attendanceAutoSync.onShellOpened();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _startAttendanceSyncTimer();
      _startOrdersSyncTimer();
      final userId = ref.read(authProvider).state.user?.id;

      if (userId != null) {
        ref.invalidate(accountBusinessApprovalsProvider(userId));
      }

      unawaited(_syncPendingProducts());
      unawaited(_syncPendingOrders());
      unawaited(_refreshReceivedOrders());
      ref.read(attendanceAutoSyncDriverProvider).onAppResumed();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      if (_attendanceSyncTimer != null) {
        ref.read(attendanceAutoSyncDriverProvider).onAppBackgrounded();
      }
      _attendanceSyncTimer?.cancel();
      _attendanceSyncTimer = null;
      _ordersSyncTimer?.cancel();
      _ordersSyncTimer = null;
    }
  }

  Future<void> _syncPendingProducts() async {
    if (_isSyncingProducts) {
      return;
    }

    _isSyncingProducts = true;

    final syncCoordinator = ref.read(productsSyncCoordinatorProvider);
    final productsController = ref.read(productsProvider);

    try {
      await syncCoordinator.syncPendingProducts();

      if (!mounted) {
        return;
      }

      await productsController.loadProducts();
    } catch (error, stackTrace) {
      debugPrint('Products background sync failed: $error\n$stackTrace');
    } finally {
      _isSyncingProducts = false;
    }
  }

  Future<void> _syncPendingOrders() async {
    if (_isSyncingOrders) return;
    _isSyncingOrders = true;
    try {
      final coordinator = ref.read(ordersSyncCoordinatorProvider);
      if (!await coordinator.hasDuePendingOrders()) return;
      final synchronized = await coordinator.syncPendingOrders();
      if (mounted && synchronized.isNotEmpty) {
        await ref.read(ordersProvider).loadOrders();
      }
    } catch (error, stackTrace) {
      debugPrint('Orders background sync failed: $error\n$stackTrace');
    } finally {
      _isSyncingOrders = false;
    }
  }

  Future<void> _refreshReceivedOrders() async {
    if (_isRefreshingReceivedOrders) {
      return;
    }

    _isRefreshingReceivedOrders = true;

    try {
      final businessController = ref.read(businessControllerProvider);

      if (businessController.state.businesses.isEmpty &&
          !businessController.state.isLoading) {
        await businessController.loadBusinesses();
      }

      if (!mounted) {
        return;
      }

      final businesses = businessController.state.businesses;

      await Future.wait(
        businesses.map(
          (business) => ref
              .read(receivedOrdersControllerProvider(business.id))
              .loadReceivedOrders(),
        ),
      );
    } catch (error, stackTrace) {
      debugPrint(
        'Received orders background refresh failed: '
        '$error\n$stackTrace',
      );
    } finally {
      _isRefreshingReceivedOrders = false;
    }
  }

  @override
  void dispose() {
    _attendanceSyncTimer?.cancel();
    _ordersSyncTimer?.cancel();
    if (_isListeningToAttendanceSyncDriver) {
      ref
          .read(attendanceAutoSyncDriverProvider)
          .removeListener(_handleAttendanceSyncDriverChanged);
    }
    WidgetsBinding.instance.removeObserver(this);

    super.dispose();
  }

  /// يفتح Route الإشعارات للمستخدم المصادق عليه.
  ///
  /// MainPage يملك قرار التنقل حتى تبقى Home مستقلة عن GoRouter.
  void _openNotifications() {
    unawaited(GoRouter.of(context).push<void>(RouteNames.notifications));
  }

  void _openCompleteBusiness() {
    unawaited(GoRouter.of(context).push<void>(RouteNames.completeBusiness));
  }

  /// صفحات التطبيق.  ///
  /// يجب أن يتطابق ترتيب الصفحات مع ترتيب عناصر
  /// شريط التنقل السفلي.
  late final List<Widget> _pages = [
    HomePage(
      // Home لا تعرف أرقام Tabs أو GoRouter؛ الـShell يمرر الإجراءات فقط.
      onViewProducts: () {
        _browsePageKey.currentState?.showProducts();
        _changePage(1);
      },
      onOpenCart: () => _changePage(2),
      onOpenAccount: () => _changePage(4),
      onOpenNotifications: _openNotifications,
      onCompleteBusiness: _openCompleteBusiness,
    ),
    BrowsePage(key: _browsePageKey),
    const CartPage(),
    const OrdersPage(),
    AccountPage(
      onOpenNotifications: _openNotifications,
      onLogout: () async {
        await ref.read(authProvider).logout();
      },
    ),
  ];

  /// ينتقل إلى القسم المطلوب.
  ///
  /// يمنع إعادة بناء الواجهة إذا ضغط المستخدم
  /// على القسم المفتوح حاليًا.
  void _changePage(int index, {bool addToHistory = true}) {
    if (_currentIndex == index) {
      if (index == 0) {
        _tabHistory.clear();
      } else if (index == 3) {
        unawaited(_refreshReceivedOrders());
      }

      return;
    }

    final previousIndex = _currentIndex;

    setState(() {
      if (addToHistory) {
        if (index == 0) {
          _tabHistory.clear();
        } else {
          _tabHistory.remove(previousIndex);
          _tabHistory.remove(index);
          _tabHistory.add(previousIndex);
        }
      }
      _currentIndex = index;
    });

    if (index == 3) {
      unawaited(_refreshReceivedOrders());
    }
  }

  @override
  Widget build(BuildContext context) {
    final businessController = ref.watch(businessControllerProvider);

    var ordersActionCount = 0;

    for (final business in businessController.state.businesses) {
      final receivedController = ref.watch(
        receivedOrdersControllerProvider(business.id),
      );

      ordersActionCount += receivedController.state.orders
          .where(
            (order) =>
                !order.hasResponse ||
                (order.hasSelection && order.nextFulfillmentStatus != null),
          )
          .length;
    }

    final canPopApp = _currentIndex == 0 && _tabHistory.isEmpty;

    return PopScope<Object?>(
      canPop: canPopApp,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          return;
        }

        if (_tabHistory.isNotEmpty) {
          final previousIndex = _tabHistory.removeLast();
          _changePage(previousIndex, addToHistory: false);
          return;
        }

        if (_currentIndex != 0) {
          _changePage(0, addToHistory: false);
        }
      },
      child: Scaffold(
        // يحتفظ IndexedStack بحالة كل قسم
        // عند التنقل بين صفحات التطبيق.
        body: IndexedStack(index: _currentIndex, children: _pages),

        // يملك الـShell الرئيسي شريط التنقل حتى يحجز Scaffold مساحته
        // ولا يُرسم فوق محتوى الصفحات مثل Checkout في CartPage.
        bottomNavigationBar: SafeArea(
          top: false,
          minimum: const EdgeInsets.fromLTRB(15, 0, 15, AppSpacing.sm),
          child: HomeBottomNavigation(
            currentIndex: _currentIndex,
            ordersBadgeCount: ordersActionCount,
            onDestinationSelected: _changePage,
          ),
        ),
      ),
    );
  }
}
