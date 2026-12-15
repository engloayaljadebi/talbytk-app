import 'package:flutter/material.dart';
import 'package:talbytk/core/widgets/order_reference_number.dart';
import 'package:talbytk/features/orders/presentation/widgets/order_business_identity_section.dart';
import 'package:talbytk/core/theme/app_text_styles.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:talbytk/core/theme/app_radius.dart';
import 'package:talbytk/core/theme/app_shadows.dart';
import 'package:talbytk/core/theme/app_spacing.dart';
import 'package:talbytk/core/widgets/app_card.dart';
import 'package:talbytk/core/widgets/app_empty_state.dart';
import 'package:talbytk/core/widgets/app_loading_state.dart';
import 'package:talbytk/core/widgets/app_status_badge.dart';

import '../../../business/presentation/providers/business_provider.dart';
import '../../../received_orders/presentation/pages/received_orders_page.dart';

import '../../domain/entities/orders_entity.dart';
import '../extensions/order_status_presentation.dart';
import '../providers/orders_provider.dart';
import '../providers/order_delivery_status_provider.dart';
import '../widgets/order_delivery_badge.dart';
import '../widgets/order_card_surface.dart';
import 'order_details_page.dart';

class OrdersPage extends ConsumerStatefulWidget {
  const OrdersPage({super.key});

  @override
  ConsumerState<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends ConsumerState<OrdersPage> {
  late final ScrollController _sentOrdersScrollController;

  @override
  void initState() {
    super.initState();
    _sentOrdersScrollController = ScrollController()
      ..addListener(_onSentScroll);
  }

  void _onSentScroll() {
    if (!_sentOrdersScrollController.hasClients) return;
    if (_sentOrdersScrollController.position.extentAfter < 360) {
      ref.read(ordersProvider).loadMoreOrders();
    }
  }

  @override
  void dispose() {
    _sentOrdersScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(ordersProvider);
    final state = controller.state;
    final deliveryOperations = ref.watch(orderDeliveryOperationsProvider);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final Widget body;

    if (state.isLoading && state.orders.isEmpty) {
      body = const _OrdersLoading();
    } else if (state.errorMessage != null && state.orders.isEmpty) {
      body = _OrdersMessage(
        icon: Icons.cloud_off_rounded,
        title: 'تعذر تحميل الطلبيات',
        subtitle: state.errorMessage!,
        buttonText: 'إعادة المحاولة',
        onPressed: controller.loadOrders,
      );
    } else if (state.orders.isEmpty) {
      body = const _OrdersMessage(
        icon: Icons.receipt_long_rounded,
        title: 'لا توجد طلبيات بعد',
        subtitle: 'عندما ترسل طلبية جديدة ستظهر هنا ويمكنك متابعة حالتها.',
      );
    } else {
      body = RefreshIndicator(
        onRefresh: controller.loadOrders,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final horizontalPadding = constraints.maxWidth >= 700 ? 24.0 : 16.0;

            final showFooter =
                state.hasMoreOrders ||
                state.isLoadingMore ||
                state.loadMoreErrorMessage != null;
            return ListView.separated(
              controller: _sentOrdersScrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                AppSpacing.lg,
                horizontalPadding,
                108,
              ),
              itemCount: state.orders.length + (showFooter ? 1 : 0),
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
              itemBuilder: (context, index) {
                if (index == state.orders.length) {
                  if (state.isLoadingMore) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(AppSpacing.lgPlus),
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }
                  return Center(
                    child: TextButton.icon(
                      key: const ValueKey<String>('orders-load-more'),
                      onPressed: state.isLoading
                          ? null
                          : controller.loadMoreOrders,
                      icon: const Icon(Icons.expand_more_rounded),
                      label: Text(
                        state.loadMoreErrorMessage ?? 'عرض المزيد من الطلبات',
                      ),
                    ),
                  );
                }
                final order = state.orders[index];

                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 680),
                    child: _OrderCard(
                      order: order,
                      deliveryStatus: resolveOrderDeliveryStatus(
                        order.id,
                        deliveryOperations,
                      ),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => OrderDetailsPage(order: order),
                          ),
                        );
                      },
                    ),
                  ),
                );
              },
            );
          },
        ),
      );
    }

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: ordersCanvasColor(colors),
        appBar: AppBar(
          backgroundColor: ordersCanvasColor(colors),
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          toolbarHeight: 58,
          titleSpacing: 20,
          title: const Text(
            'الطلبات',
            style: TextStyle(fontWeight: AppFontWeights.extraBold),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(64),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: AppCard(
                key: const ValueKey<String>('orders-tabs-segment'),
                padding: const EdgeInsets.all(AppSpacing.xs),
                color: colors.surface,
                radius: AppRadius.card,
                shadows: AppShadows.card,
                child: TabBar(
                  dividerColor: Colors.transparent,
                  indicatorSize: TabBarIndicatorSize.tab,
                  indicatorPadding: EdgeInsets.zero,
                  indicator: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(AppRadius.tab),
                  ),
                  labelColor: colors.onPrimaryContainer,
                  unselectedLabelColor: colors.onSurfaceVariant,
                  labelStyle: const TextStyle(
                    fontWeight: AppFontWeights.extraBold,
                  ),
                  unselectedLabelStyle: const TextStyle(
                    fontWeight: AppFontWeights.semiBold,
                  ),
                  tabs: const [
                    Tab(
                      key: ValueKey<String>('orders-sent-tab'),
                      height: 48,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.outbox_outlined, size: 18),
                          SizedBox(width: 7),
                          Flexible(child: Text('المرسلة')),
                        ],
                      ),
                    ),
                    Tab(
                      key: ValueKey<String>('orders-received-tab'),
                      height: 48,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.move_to_inbox_outlined, size: 18),
                          SizedBox(width: 7),
                          Flexible(child: Text('المستلمة')),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            IconButton(
              tooltip: 'تحديث طلباتي',
              onPressed: state.isLoading ? null : controller.loadOrders,
              icon: const Icon(Icons.refresh_rounded),
            ),
            const SizedBox(width: 6),
          ],
        ),
        body: TabBarView(children: [body, const _ReceivedOrdersCenterTab()]),
      ),
    );
  }
}

class _ReceivedOrdersCenterTab extends ConsumerStatefulWidget {
  const _ReceivedOrdersCenterTab();

  @override
  ConsumerState<_ReceivedOrdersCenterTab> createState() =>
      _ReceivedOrdersCenterTabState();
}

class _ReceivedOrdersCenterTabState
    extends ConsumerState<_ReceivedOrdersCenterTab> {
  String? _selectedBusinessId;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }

      final controller = ref.read(businessControllerProvider);

      if (controller.state.businesses.isEmpty) {
        controller.loadBusinesses();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final businessController = ref.watch(businessControllerProvider);

    final businessState = businessController.state;
    final businesses = businessState.businesses;

    final colors = Theme.of(context).colorScheme;

    if (businesses.isEmpty) {
      return _OrdersMessage(
        icon: Icons.storefront_outlined,
        title: 'لا يوجد نشاط تجاري',
        subtitle: 'الطلبات المستلمة تظهر هنا عندما يكون لديك نشاط تجاري.',
        buttonText: 'تحديث الأنشطة',
        onPressed: businessController.loadBusinesses,
      );
    }

    final selectedBusinessId =
        _selectedBusinessId != null &&
            businesses.any((business) => business.id == _selectedBusinessId)
        ? _selectedBusinessId!
        : businesses.first.id;

    final selectedBusiness = businesses.firstWhere(
      (business) => business.id == selectedBusinessId,
    );

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.smPlus,
            AppSpacing.lg,
            AppSpacing.smPlus,
          ),
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border(
              bottom: BorderSide(
                color: colors.outlineVariant.withValues(alpha: 0.45),
              ),
            ),
          ),
          child: businesses.length > 1
              ? DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    key: const ValueKey<String>(
                      'received-orders-business-selector',
                    ),
                    value: selectedBusinessId,
                    isExpanded: true,
                    icon: const Icon(Icons.keyboard_arrow_down_rounded),
                    items: businesses
                        .map(
                          (business) => DropdownMenuItem<String>(
                            value: business.id,
                            child: Row(
                              children: [
                                const Icon(Icons.storefront_outlined, size: 19),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    business.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value == null || value == selectedBusinessId) {
                        return;
                      }

                      setState(() {
                        _selectedBusinessId = value;
                      });
                    },
                  ),
                )
              : Row(
                  children: [
                    const Icon(Icons.storefront_outlined, size: 19),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        selectedBusiness.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: AppFontWeights.bold,
                        ),
                      ),
                    ),
                  ],
                ),
        ),
        Expanded(
          child: ReceivedOrdersPage(
            key: ValueKey<String>(
              'embedded-received-orders-$selectedBusinessId',
            ),
            businessId: selectedBusinessId,
            embedded: true,
          ),
        ),
      ],
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({
    required this.order,
    required this.deliveryStatus,
    required this.onTap,
  });

  final OrderEntity order;
  final OrderDeliveryStatus deliveryStatus;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final OrderAggregateStatus status = order.aggregateStatus;

    return OrderCardSurface(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: [
              Expanded(
                child: _OrderTopSection(
                  order: order,
                  status: status,
                  deliveryStatus: deliveryStatus,
                ),
              ),
              const SizedBox(width: 12),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(7),
                  child: Icon(
                    Icons.chevron_right_rounded,
                    textDirection: Directionality.of(context),
                    color: colors.onPrimaryContainer,
                    semanticLabel: 'عرض التفاصيل',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrderTopSection extends StatelessWidget {
  const _OrderTopSection({
    required this.order,
    required this.status,
    required this.deliveryStatus,
  });

  final OrderEntity order;
  final OrderAggregateStatus status;
  final OrderDeliveryStatus deliveryStatus;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        OrderReferenceNumber(
          orderNumber: order.orderNumber,
          awaitingSync: deliveryStatus != OrderDeliveryStatus.sent,
        ),
        const SizedBox(height: 8),
        OrderBusinessIdentitySection(order: order, compact: true),
        const SizedBox(height: 8),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.sm,
          children: [
            if (deliveryStatus == OrderDeliveryStatus.sent)
              _OrderStatusBadge(status: status),
            OrderDeliveryBadge(status: deliveryStatus),
            Text(
              _formatDate(order.createdAt),
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.xs,
          children: [
            Text(
              '${order.items.length} صنف',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            Text(
              '${_formatPrice(order.totalPrice)} ر.ي',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: AppFontWeights.bold,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _OrderStatusBadge extends StatelessWidget {
  const _OrderStatusBadge({required this.status});

  final OrderAggregateStatus status;

  @override
  Widget build(BuildContext context) {
    return AppStatusBadge(
      label: status.label,
      icon: Icons.circle,
      foregroundColor: status.color,
      backgroundColor: status.color.withValues(alpha: 0.09),
      compact: true,
    );
  }
}

class _OrdersLoading extends StatelessWidget {
  const _OrdersLoading();

  @override
  Widget build(BuildContext context) {
    return const AppLoadingState(compact: false);
  }
}

class _OrdersMessage extends StatelessWidget {
  const _OrdersMessage({
    required this.icon,
    required this.title,
    this.subtitle,
    this.buttonText,
    this.onPressed,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? buttonText;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return AppEmptyState(
      icon: icon,
      title: title,
      message: subtitle,
      actionLabel: buttonText,
      onAction: onPressed,
      maxWidth: 360,
    );
  }
}

String _formatDate(DateTime date) {
  final localDate = date.toLocal();

  return '${localDate.day}/${localDate.month}/${localDate.year}';
}

String _formatPrice(double price) {
  if (price == price.truncateToDouble()) {
    return price.toStringAsFixed(0);
  }

  return price.toStringAsFixed(2);
}
