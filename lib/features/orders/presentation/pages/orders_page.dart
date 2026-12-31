import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:talbytk/core/router/route_names.dart';
import 'package:talbytk/core/theme/app_colors.dart';
import 'package:talbytk/core/theme/app_radius.dart';
import 'package:talbytk/core/theme/app_shadows.dart';
import 'package:talbytk/core/theme/app_spacing.dart';
import 'package:talbytk/core/theme/app_text_styles.dart';
import 'package:talbytk/core/widgets/app_empty_state.dart';
import 'package:talbytk/core/widgets/app_status_badge.dart';
import 'package:talbytk/core/widgets/order_reference_number.dart';
import 'package:talbytk/features/orders/presentation/widgets/order_business_identity_section.dart';

import '../../../business/presentation/providers/business_provider.dart';
import '../../../received_orders/presentation/pages/received_orders_page.dart';
import '../../domain/entities/orders_entity.dart';
import '../extensions/order_status_presentation.dart';
import '../providers/order_delivery_status_provider.dart';
import '../providers/orders_provider.dart';
import '../widgets/order_card_skeleton.dart';
import '../widgets/order_card_surface.dart';
import '../widgets/order_delivery_badge.dart';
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
    final colors = Theme.of(context).colorScheme;

    final Widget body;

    if (state.isLoading && state.orders.isEmpty) {
      body = const OrderCardsSkeleton.sent();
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
            final horizontalPadding = constraints.maxWidth >= 700
                ? AppSpacing.xl
                : AppSpacing.section;

            final showFooter =
                state.hasMoreOrders ||
                state.isLoadingMore ||
                state.loadMoreErrorMessage != null;
            return ListView.separated(
              controller: _sentOrdersScrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                AppSpacing.md,
                horizontalPadding,
                108,
              ),
              itemCount: state.orders.length + (showFooter ? 1 : 0),
              separatorBuilder: (_, _) =>
                  const SizedBox(height: AppSpacing.mdPlus),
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
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.section,
                  AppSpacing.md,
                  AppSpacing.section,
                  AppSpacing.md,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'الطلبات',
                        style: AppTextStyles.headlineLarge.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    DecoratedBox(
                      decoration: const BoxDecoration(
                        color: AppColors.surfaceElevated,
                        shape: BoxShape.circle,
                        boxShadow: AppShadows.iconBadge,
                      ),
                      child: IconButton(
                        tooltip: 'تحديث طلباتي',
                        constraints: const BoxConstraints.tightFor(
                          width: 44,
                          height: 44,
                        ),
                        padding: EdgeInsets.zero,
                        onPressed:
                            state.isLoading ? null : controller.loadOrders,
                        icon: const Icon(
                          Icons.refresh_rounded,
                          color: AppColors.textPrimary,
                          size: 22,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.section,
                  0,
                  AppSpacing.section,
                  AppSpacing.sm,
                ),
                child: Container(
                  key: const ValueKey<String>('orders-tabs-segment'),
                  padding: const EdgeInsets.all(AppSpacing.xs),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceMuted,
                    borderRadius: BorderRadius.circular(AppRadius.tab),
                  ),
                  child: TabBar(
                    dividerColor: Colors.transparent,
                    indicatorSize: TabBarIndicatorSize.tab,
                    indicatorPadding: EdgeInsets.zero,
                    indicator: BoxDecoration(
                      color: AppColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      boxShadow: AppShadows.button,
                    ),
                    labelColor: AppColors.textPrimary,
                    unselectedLabelColor: AppColors.textMuted,
                    labelStyle: AppTextStyles.labelLarge,
                    unselectedLabelStyle: AppTextStyles.labelLarge.copyWith(
                      fontWeight: AppFontWeights.medium,
                    ),
                    tabs: const [
                      Tab(
                        key: ValueKey<String>('orders-sent-tab'),
                        height: 44,
                        child: Text('المرسلة'),
                      ),
                      Tab(
                        key: ValueKey<String>('orders-received-tab'),
                        height: 44,
                        child: Text('المستلمة'),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: TabBarView(
                  children: [body, const _ReceivedOrdersCenterTab()],
                ),
              ),
            ],
          ),
        ),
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

    if (businesses.isEmpty) {
      final router = GoRouter.maybeOf(context);
      return _OrdersMessage(
        icon: Icons.storefront_outlined,
        title: 'لا يوجد نشاط تجاري',
        subtitle: 'أكمل بيانات نشاطك التجاري لتتمكن من استقبال الطلبات.',
        buttonText: router != null ? 'أكمل نشاطك' : 'تحديث الأنشطة',
        onPressed: router != null
            ? () => router.push<void>(RouteNames.completeBusiness)
            : businessController.loadBusinesses,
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
          margin: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.section,
            AppSpacing.sm,
            AppSpacing.section,
            AppSpacing.xs,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(AppRadius.md),
            boxShadow: AppShadows.button,
          ),
          child: businesses.length > 1
              ? DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    key: const ValueKey<String>(
                      'received-orders-business-selector',
                    ),
                    value: selectedBusinessId,
                    isExpanded: true,
                    icon: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: AppColors.textPrimary,
                    ),
                    items: businesses
                        .map(
                          (business) => DropdownMenuItem<String>(
                            value: business.id,
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.storefront_outlined,
                                  size: 19,
                                  color: AppColors.textPrimary,
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: Text(
                                    business.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.titleSmall.copyWith(
                                      color: AppColors.textPrimary,
                                    ),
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
              : Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.xs,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.storefront_outlined,
                        size: 19,
                        color: AppColors.textPrimary,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          selectedBusiness.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.titleSmall.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: AppFontWeights.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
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
    final OrderAggregateStatus status = order.aggregateStatus;

    return OrderCardSurface(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _OrderTopSection(
                order: order,
                status: status,
                deliveryStatus: deliveryStatus,
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: OrderDeliveryBadge(status: deliveryStatus),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'عرض التفاصيل',
                        style: AppTextStyles.labelLarge.copyWith(
                          color: AppColors.primary,
                          fontWeight: AppFontWeights.bold,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.micro),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        textDirection: Directionality.of(context),
                        color: AppColors.primary,
                      ),
                    ],
                  ),
                ],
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
    final isSent = deliveryStatus == OrderDeliveryStatus.sent;
    final showProgress = isSent && !status.isTerminalWithoutCompletion;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (isSent)
              Flexible(child: _OrderStatusBadge(status: status))
            else
              const Spacer(),
            if (isSent) const SizedBox(width: AppSpacing.sm),
            Text(
              _formatDate(order.createdAt),
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.smPlus),
        OrderReferenceNumber(
          orderNumber: order.orderNumber,
          awaitingSync: !isSent,
        ),
        const SizedBox(height: AppSpacing.smPlus),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(
              child: Text(
                '${_formatPrice(order.totalPrice)} ر.ي',
                style: AppTextStyles.headlineSmall.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: AppFontWeights.bold,
                ),
              ),
            ),
            Text(
              '${order.items.length} صنف',
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
        if (showProgress) ...[
          const SizedBox(height: AppSpacing.md),
          _SentOrderProgressBar(status: status),
        ],
        const SizedBox(height: AppSpacing.md),
        OrderBusinessIdentitySection(order: order, compact: true),
      ],
    );
  }
}

class _SentOrderProgressBar extends StatelessWidget {
  const _SentOrderProgressBar({required this.status});

  final OrderAggregateStatus status;

  static const int _totalSteps = 5;

  int get _activeSteps {
    final index = status.progressIndex;
    if (index < 0) return 0;
    return (index + 1).clamp(1, _totalSteps);
  }

  @override
  Widget build(BuildContext context) {
    final active = _activeSteps;
    return Row(
      children: [
        for (var i = 0; i < _totalSteps; i++) ...[
          if (i > 0) const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Container(
              height: 4,
              decoration: BoxDecoration(
                color: i < active ? AppColors.primary : AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
            ),
          ),
        ],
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
      backgroundColor: status.color.withValues(alpha: 0.1),
      compact: true,
    );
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
  final hour = localDate.hour.toString().padLeft(2, '0');
  final minute = localDate.minute.toString().padLeft(2, '0');

  return '${localDate.day}/${localDate.month}/${localDate.year} - $hour:$minute';
}

String _formatPrice(double price) {
  if (price == price.truncateToDouble()) {
    return price.toStringAsFixed(0);
  }

  return price.toStringAsFixed(2);
}
