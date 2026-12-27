import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('cart surfaces use shared borderless design components', () {
    final cart = File(
      'lib/features/cart/presentation/pages/cart_page.dart',
    ).readAsStringSync();
    final management = File(
      'lib/features/cart/presentation/widgets/cart_management_bar.dart',
    ).readAsStringSync();

    expect(cart, contains('AppCard('));
    expect(cart, contains('AppButton('));
    expect(cart, contains('AppShadows.card'));
    expect(cart, contains('AppColors.background'));
    expect(cart, contains('BorderSide.none'));
    expect(cart, contains('AppColors.primary, width: 1.2'));
    expect(cart, isNot(contains('border: Border.all(')));
    expect(cart, contains('_submitOrder(context, ref, cart)'));
    expect(cart, contains("ValueKey('checkout-bar')"));

    expect(management, contains('AppCard('));
    expect(management, contains('switchToCart('));
    expect(management, contains('createCartAndActivate('));
    expect(management, isNot(contains('side: const BorderSide')));
  });

  test('orders use shared cards, skeleton, empty and status components', () {
    final orders = File(
      'lib/features/orders/presentation/pages/orders_page.dart',
    ).readAsStringSync();
    final receivedOrders = File(
      'lib/features/received_orders/presentation/pages/received_orders_page.dart',
    ).readAsStringSync();
    final skeleton = File(
      'lib/features/orders/presentation/widgets/order_card_skeleton.dart',
    ).readAsStringSync();
    final card = File(
      'lib/features/orders/presentation/widgets/order_card_surface.dart',
    ).readAsStringSync();

    expect(orders, contains('OrderCardSurface('));
    expect(orders, contains('OrderCardsSkeleton.sent()'));
    expect(receivedOrders, contains('OrderCardsSkeleton.received()'));
    expect(skeleton, contains('SkeletonShimmer('));
    expect(orders, contains('AppEmptyState('));
    expect(orders, contains('AppStatusBadge('));
    expect(orders, contains('orders-tabs-segment'));
    expect(orders, contains('ordersCanvasColor(colors)'));
    expect(orders, contains('loadMoreOrders'));
    expect(orders, contains('OrderDetailsPage(order: order)'));
    expect(orders, contains('embedded: true'));

    expect(card, contains('AppShadows.card'));
    expect(card, contains('AppRadius.card'));
    expect(card, isNot(contains('BoxShadow(')));
  });
}
