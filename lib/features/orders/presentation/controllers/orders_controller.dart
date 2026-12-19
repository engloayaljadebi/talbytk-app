import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../domain/entities/orders_entity.dart';
import '../../domain/services/order_id_transition_registry.dart';
import '../../domain/usecases/orders_usecase.dart';
import '../../data/sync/orders_sync_coordinator.dart';
import '../state/orders_state.dart';

/// ط§ظ„ظ…طھط­ظƒظ… ط§ظ„ظ…ط³ط¤ظˆظ„ ط¹ظ† ط¥ط¯ط§ط±ط© ط§ظ„ط·ظ„ط¨ظٹط§طھ ظˆط­ط§ظ„ط§طھ ظˆط§ط¬ظ‡طھظ‡ط§.
///
/// ط§ظ„ظ…ظ‡ط§ظ…:
/// - طھط­ظ…ظٹظ„ ط§ظ„ط·ظ„ط¨ظٹط§طھ.
/// - ط¥ظ†ط´ط§ط، ط·ظ„ط¨ظٹط© ط¬ط¯ظٹط¯ط©.
/// - ط§ظ„ط¨ط­ط« ط¹ظ† ط·ظ„ط¨ظٹط©.
/// - طھط­ط¯ظٹط« ط­ط§ظ„ط© ط§ظ„ط·ظ„ط¨ظٹط© ط¹ط¨ط± ط·ط¨ظ‚ط§طھ ط§ظ„ظ…ط´ط±ظˆط¹.
/// - ظ…ط¹ط§ظ„ط¬ط© ط­ط§ظ„ط§طھ ط§ظ„طھط­ظ…ظٹظ„ ظˆط§ظ„ط£ط®ط·ط§ط،.
class OrdersController extends ChangeNotifier {
  OrdersController(
    this._useCase, {
    this.transitionRegistry,
    this.syncCoordinator,
    bool autoLoad = true,
  }) {
    if (autoLoad) {
      loadOrders();
    }
  }

  final OrdersUseCase _useCase;
  final OrderIdTransitionRegistry? transitionRegistry;
  final OrdersSyncCoordinator? syncCoordinator;

  OrdersState state = const OrdersState();
  int _requestGeneration = 0;
  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    _requestGeneration++;
    super.dispose();
  }

  /// ط§ظ„ط¨ط­ط« ط¹ظ† ط·ظ„ط¨ظٹط© ط¨ظˆط§ط³ط·ط© ط§ظ„ظ…ط¹ط±ظ‘ظپ ظ…ط¹ ظ…ط±ط§ط¹ط§ط© ط§ظ†طھظ‚ط§ظ„ ط§ظ„ظ…ط¹ط±ظپ ط§ظ„ظ…ط¤ظ‚طھ ط¥ظ„ظ‰ ط§ظ„ظ…ط¹ط±ظپ ط§ظ„ظ†ظ‡ط§ط¦ظٹ.
  OrderEntity? findOrderById(String orderId) {
    final String effectiveId = transitionRegistry?.resolve(orderId) ?? orderId;

    for (final OrderEntity order in state.orders) {
      if (order.id == effectiveId || order.id == orderId) {
        return order;
      }
    }

    return null;
  }

  /// طھط­ط¯ظٹط« ط­ط§ظ„ط© ط§ظ„ط·ظ„ط¨ظٹط© ظ…ظ† ط®ظ„ط§ظ„:
  ///
  /// Controller â†’ UseCase â†’ Repository â†’ DataSource
  Future<void> loadOrders() async {
    if (_disposed) return;
    final generation = ++_requestGeneration;
    state = state.copyWith(
      isLoading: true,
      isLoadingMore: false,
      clearErrorMessage: true,
      clearLoadMoreErrorMessage: true,
    );
    notifyListeners();

    try {
      // Display existing Drift data immediately while page 1 is requested.
      try {
        final cached = await _useCase.getCachedOrdersPage(page: 1);
        if (_disposed || generation != _requestGeneration) return;
        if (cached != null && cached.items.isNotEmpty) {
          state = state.copyWith(
            orders: List<OrderEntity>.unmodifiable(cached.items),
            hasMoreOrders: false,
          );
          notifyListeners();
        }
      } catch (_) {
        if (_disposed || generation != _requestGeneration) return;
        // A cache-read failure must not prevent the remote refresh.
      }
      final page = await _useCase.getOrdersPage(page: 1);
      if (_disposed || generation != _requestGeneration) return;
      state = state.copyWith(
        orders: List<OrderEntity>.unmodifiable(page.items),
        isLoading: false,
        hasMoreOrders: page.hasMore,
        nextPage: 2,
        clearErrorMessage: true,
        clearLoadMoreErrorMessage: true,
      );
    } catch (_) {
      if (_disposed || generation != _requestGeneration) return;
      state = state.copyWith(
        isLoading: false,
        hasMoreOrders: false,
        nextPage: 1,
        errorMessage:
            'طھط¹ط°ط± طھط­ظ…ظٹظ„ ط§ظ„ط·ظ„ط¨ظٹط§طھطŒ ط­ط§ظˆظ„ ظ…ط±ط© ط£ط®ط±ظ‰',
      );
    }
    notifyListeners();
  }

  Future<void> loadMoreOrders() async {
    if (_disposed ||
        state.isLoading ||
        state.isLoadingMore ||
        !state.hasMoreOrders) {
      return;
    }
    final generation = _requestGeneration;
    final requestedPage = state.nextPage;
    state = state.copyWith(
      isLoadingMore: true,
      clearLoadMoreErrorMessage: true,
    );
    notifyListeners();

    try {
      final page = await _useCase.getOrdersPage(page: requestedPage);
      if (_disposed || generation != _requestGeneration) return;
      if (page.page != requestedPage) {
        throw const FormatException('Unexpected orders page.');
      }
      final ids = state.orders.map((order) => order.id).toSet();
      if (page.items.any((order) => !ids.add(order.id))) {
        throw const FormatException('Duplicate orders across pages.');
      }
      state = state.copyWith(
        orders: List<OrderEntity>.unmodifiable([
          ...state.orders,
          ...page.items,
        ]),
        isLoadingMore: false,
        hasMoreOrders: page.hasMore,
        nextPage: requestedPage + 1,
        clearLoadMoreErrorMessage: true,
      );
    } catch (_) {
      if (_disposed || generation != _requestGeneration) return;
      state = state.copyWith(
        isLoadingMore: false,
        loadMoreErrorMessage:
            'طھط¹ط°ط± طھط­ظ…ظٹظ„ ط§ظ„ظ…ط²ظٹط¯ ظ…ظ† ط§ظ„ط·ظ„ط¨ظٹط§طھ. ط­ط§ظˆظ„ ظ…ط±ط© ط£ط®ط±ظ‰.',
      );
    }
    notifyListeners();
  }

  /// ط¥ظ†ط´ط§ط، ط·ظ„ط¨ظٹط© ط¬ط¯ظٹط¯ط©.
  Future<OrderEntity?> createOrder(CreateOrderRequest request) async {
    if (state.isSubmitting) {
      return null;
    }

    // Invalidate any older orders read so it cannot replace this submission.
    _requestGeneration++;
    state = state.copyWith(
      isSubmitting: true,
      clearErrorMessage: true,
      clearLastCreatedOrder: true,
    );
    notifyListeners();

    try {
      final OrderEntity queuedOrder = await _useCase.createOrder(request);
      final coordinator = syncCoordinator;
      final Map<String, OrderEntity> synchronized;
      if (coordinator == null) {
        synchronized = const <String, OrderEntity>{};
      } else {
        synchronized = await coordinator.syncPendingOrders();
        if (await coordinator.hasPermanentFailure(queuedOrder.id)) {
          throw StateError('The server permanently rejected this order.');
        }
      }
      final OrderEntity order = synchronized[queuedOrder.id] ?? queuedOrder;

      final List<OrderEntity> orders = [
        order,
        ...state.orders.where((OrderEntity item) => item.id != order.id),
      ];

      state = state.copyWith(
        orders: List<OrderEntity>.unmodifiable(orders),
        isLoading: false,
        isLoadingMore: false,
        isSubmitting: false,
        lastCreatedOrder: order,
        clearErrorMessage: true,
      );

      notifyListeners();
      return order;
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        isLoadingMore: false,
        isSubmitting: false,
        submissionFailureKind: _classifySubmissionFailure(error),
        errorMessage:
            'طھط¹ط°ط± ط¥ط±ط³ط§ظ„ ط§ظ„ط·ظ„ط¨ظٹط©طŒ ط­ط§ظˆظ„ ظ…ط±ط© ط£ط®ط±ظ‰',
      );
      notifyListeners();
      return null;
    }
  }

  OrderSubmissionFailureKind _classifySubmissionFailure(Object error) {
    if (error is StateError || error is FormatException) {
      return OrderSubmissionFailureKind.conflict;
    }
    if (error is DioException) {
      if (error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.sendTimeout ||
          error.type == DioExceptionType.connectionTimeout) {
        return OrderSubmissionFailureKind.ambiguous;
      }
      if (error.type == DioExceptionType.connectionError) {
        return OrderSubmissionFailureKind.offline;
      }
      final status = error.response?.statusCode;
      if (status == 401) return OrderSubmissionFailureKind.unauthorized;
      if (status == 403) return OrderSubmissionFailureKind.forbidden;
      if (status == 422) return OrderSubmissionFailureKind.validation;
      if (status == 409) return OrderSubmissionFailureKind.conflict;
      if (status == 429 || status == 503) {
        return OrderSubmissionFailureKind.rateLimited;
      }
      if (status != null && status >= 500) {
        return OrderSubmissionFailureKind.ambiguous;
      }
    }
    return OrderSubmissionFailureKind.offline;
  }
}
