import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:talbytk/core/widgets/order_reference_number.dart';
import 'package:talbytk/core/theme/app_spacing.dart';
import 'package:talbytk/core/theme/app_text_styles.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:talbytk/core/router/route_names.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';
import 'package:talbytk/features/auth/presentation/providers/account_session_fence_provider.dart';
import 'package:talbytk/features/cart/domain/entities/cart_item_entity.dart';
import 'package:talbytk/features/cart/presentation/controllers/cart_controller.dart';
import 'package:talbytk/features/cart/presentation/providers/cart_provider.dart';
import 'package:talbytk/features/business/domain/entities/business_entity.dart';
import 'package:talbytk/features/business/presentation/providers/business_provider.dart';
import 'package:talbytk/features/orders/domain/entities/orders_entity.dart';
import 'package:talbytk/features/orders/data/sync/order_submission_attempt_store.dart';
import 'package:talbytk/features/orders/presentation/providers/orders_provider.dart';
import 'package:talbytk/features/products/presentation/widgets/product_image.dart';
import 'package:talbytk/features/supplier_discovery/domain/entities/supplier_candidate_entity.dart';
import 'package:talbytk/features/supplier_discovery/presentation/providers/supplier_discovery_provider.dart';
import 'package:talbytk/features/cart/presentation/widgets/cart_management_bar.dart';
import 'package:talbytk/features/cart/presentation/widgets/cart_share_button.dart';
import 'package:talbytk/features/cart/presentation/widgets/order_submission_review_dialog.dart';
import 'package:talbytk/core/theme/app_colors.dart';
import 'package:talbytk/core/theme/app_radius.dart';
import 'package:talbytk/core/theme/app_shadows.dart';
import 'package:talbytk/core/widgets/app_button.dart';
import 'package:talbytk/core/widgets/app_card.dart';

/// ملاحظات الطلبية العامة المحفوظة مؤقتًا عند فشل الإرسال،
/// لاستعادتها في حوار المراجعة التالي دون فقدان نص المستخدم.
final _pendingSubmissionNotesProvider =
    Provider<Map<(String, String?), String>>((ref) {
      ref.watch(cartLocalDataSourceProvider);
      return <(String, String?), String>{};
    });

/// صفحة سلة المشتريات.
///
/// التصميم:
/// - تنظيم المنتجات حسب المورد.
/// - Checkout bar ثابتة أسفل الشاشة.
/// - Micro-interactions وحركات دخول وانتقال.
/// - حالات Empty / Loading واضحة.
/// - دعم عدة موردين داخل الطلبية.
/// - المحافظة على Cart persistence وOrders logic كما هما.
class CartPage extends ConsumerWidget {
  const CartPage({super.key});

  static const Color _primary = AppColors.primary;
  static const Color _background = AppColors.background;
  static const Color _textPrimary = AppColors.textPrimary;
  static const Color _textSecondary = AppColors.textSecondary;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final CartController cart = ref.watch(cartProvider);
    final ordersController = ref.watch(ordersProvider);
    final supplierDiscoveryController = ref.watch(
      supplierDiscoveryControllerProvider,
    );

    return Scaffold(
      backgroundColor: _background,
      appBar: _buildAppBar(context, ref, cart),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const CartManagementBar(),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.smPlus,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: SizedBox(
                width: double.infinity,
                child: AppButton(
                  label: 'إضافة صنف يدوي',
                  onPressed: cart.isSwitching
                      ? null
                      : () => _showManualItemDialog(context, ref),
                  leadingIcon: Icons.edit_note_rounded,
                  variant: AppButtonVariant.secondary,
                  isExpanded: true,
                ),
              ),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 320),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) {
                  final slideAnimation = Tween<Offset>(
                    begin: const Offset(0, 0.025),
                    end: Offset.zero,
                  ).animate(animation);

                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: slideAnimation,
                      child: child,
                    ),
                  );
                },
                child: cart.isEmpty
                    ? const _EmptyCart(key: ValueKey('empty-cart'))
                    : _CartContent(
                        key: const ValueKey('cart-content'),
                        items: cart.items,
                      ),
              ),
            ),
            if (cart.isNotEmpty)
              _CheckoutBar(
                // مفتاح ثابت يستخدمه Regression Test لإثبات ظهور Checkout bar.
                key: const ValueKey('checkout-bar'),
                totalQuantity: cart.totalQuantity,
                totalPrice: cart.totalPrice,
                isSubmitting:
                    ordersController.state.isSubmitting ||
                    supplierDiscoveryController.state.isLoading,
                onSubmit: () {
                  _submitOrder(context, ref, cart);
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _showManualItemDialog(
    BuildContext context,
    WidgetRef ref,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (_) => _ManualCartItemDialog(
        onSaveNewItem: (draft) {
          return ref
              .read(cartProvider)
              .addManualItem(
                name: draft.name,
                unitPrice: draft.unitPrice,
                quantity: draft.quantity,
                unit: draft.unit,
                note: draft.note,
              );
        },
        onSavedAndClosed: (draft, itemId) {
          if (!context.mounted) return;
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(
                  itemId == null
                      ? 'تعذر إضافة الصنف أثناء تبديل السلة.'
                      : 'تمت إضافة ${draft.name} إلى السلة.',
                ),
              ),
            );
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(
    BuildContext context,
    WidgetRef ref,
    CartController cart,
  ) {
    return AppBar(
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: Theme.of(context).colorScheme.surface,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
      titleSpacing: 20,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'السلة',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: _textPrimary,
              fontWeight: AppFontWeights.extraBold,
              letterSpacing: -0.3,
            ),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: cart.isEmpty
                ? const SizedBox.shrink()
                : Text(
                    '${cart.totalQuantity} ${_itemsLabel(cart.totalQuantity)}',
                    key: ValueKey(cart.totalQuantity),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: _textSecondary,
                      fontWeight: AppFontWeights.medium,
                    ),
                  ),
          ),
        ],
      ),
      actions: [
        const CartShareButton(),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          transitionBuilder: (child, animation) {
            return ScaleTransition(
              scale: animation,
              child: FadeTransition(opacity: animation, child: child),
            );
          },
          child: cart.isEmpty
              ? const SizedBox(key: ValueKey('clear-hidden'), width: 16)
              : Padding(
                  key: const ValueKey('clear-visible'),
                  padding: const EdgeInsetsDirectional.only(end: 10),
                  child: IconButton(
                    tooltip: 'تفريغ السلة',
                    onPressed: () {
                      _confirmClearCart(context, ref);
                    },
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.primaryLight,
                      foregroundColor: _primary,
                    ),
                    icon: const Icon(Icons.delete_outline_rounded, size: 21),
                  ),
                ),
        ),
      ],
    );
  }

  Future<void> _confirmClearCart(BuildContext context, WidgetRef ref) async {
    final bool shouldClear =
        await showDialog<bool>(
          context: context,
          barrierColor: Colors.black.withValues(alpha: 0.35),
          builder: (dialogContext) {
            return AlertDialog(
              backgroundColor: Theme.of(dialogContext).colorScheme.surface,
              surfaceTintColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.dialog),
              ),
              titlePadding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.xl,
                AppSpacing.xl,
                0,
              ),
              contentPadding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.lgPlus,
                AppSpacing.xl,
                AppSpacing.sm,
              ),
              actionsPadding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              title: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      color: AppColors.primaryLight,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.delete_outline_rounded,
                      color: _primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'تفريغ السلة',
                      style: TextStyle(
                        fontSize: AppFontSizes.titleLarge,
                        fontWeight: AppFontWeights.extraBold,
                      ),
                    ),
                  ),
                ],
              ),
              content: const Text(
                'سيتم حذف جميع المنتجات الموجودة في السلة. '
                'لا يمكن التراجع عن هذه العملية.',
                style: TextStyle(
                  color: _textSecondary,
                  height: 1.6,
                  fontSize: AppFontSizes.body,
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext, false);
                  },
                  child: const Text('إلغاء'),
                ),
                FilledButton(
                  onPressed: () {
                    Navigator.pop(dialogContext, true);
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: _primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: AppSpacing.md,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.input),
                    ),
                  ),
                  child: const Text('حذف الكل'),
                ),
              ],
            );
          },
        ) ??
        false;

    if (shouldClear) {
      ref.read(cartProvider).clear();
    }
  }

  Future<void> _submitOrder(
    BuildContext context,
    WidgetRef ref,
    CartController cart,
  ) async {
    final sessionFence = ref.read(accountSessionFenceProvider);
    late final AccountSessionLease sessionLease;
    try {
      sessionLease = sessionFence.capture();
    } on StateError {
      return;
    }

    await cart.ready;
    if (!context.mounted || cart.isEmpty || cart.isSwitching) {
      return;
    }
    final submittingCartId = cart.activeCartId;

    final supplierDiscoveryController = ref.read(
      supplierDiscoveryControllerProvider,
    );

    final loaded = await supplierDiscoveryController.loadSuppliers();

    if (!context.mounted) {
      return;
    }

    if (!loaded) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              supplierDiscoveryController.state.errorMessage ??
                  'تعذر تحميل الموردين المتاحين.',
            ),
            backgroundColor: AppColors.errorStrong,
          ),
        );

      return;
    }

    final suppliers = supplierDiscoveryController.state.suppliers;

    if (suppliers.isEmpty) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: const Text('لا يوجد موردون مؤهلون لاستقبال الطلب حاليًا.'),
            backgroundColor: AppColors.errorStrong,
          ),
        );

      return;
    }

    final selectedSuppliers = await _selectSuppliers(context, suppliers);

    if (!context.mounted ||
        selectedSuppliers == null ||
        selectedSuppliers.isEmpty ||
        !identical(ref.read(cartProvider), cart) ||
        !identical(
          ref.read(supplierDiscoveryControllerProvider),
          supplierDiscoveryController,
        ) ||
        cart.isSwitching ||
        cart.activeCartId != submittingCartId) {
      return;
    }

    // Capture the latest cart state after supplier selection.
    final currentItems = cart.items;

    if (currentItems.isEmpty) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('السلة فارغة، أضف منتجات قبل إرسال الطلبية.'),
          ),
        );

      return;
    }

    final submittedItems = List<CartItemEntity>.unmodifiable(currentItems);

    // حوار المراجعة قبل الإرسال: ملاحظة عامة اختيارية تُشارك مع جميع الموردين.
    // عند الإلغاء لا تُرسل الطلبية ولا تُمسح السلة.
    final drafts = ref.read(_pendingSubmissionNotesProvider);
    final draftKey = (sessionLease.ownerUserId, submittingCartId);
    final pendingNotes = sessionLease.isCurrent ? drafts[draftKey] : null;
    final reviewResult = await showDialog<String?>(
      context: context,
      builder: (dialogContext) =>
          OrderSubmissionReviewDialog(initialNotes: pendingNotes),
    );

    if (!context.mounted) {
      return;
    }

    if (reviewResult == null) {
      // المستخدم ألغى المراجعة: لا إرسال، ولا حذف للسلة، ولا تغيير في المحتوى.
      return;
    }

    // التحقق من أن السلة لم تتغير أثناء عرض الحوار (تبديل حساب أو سلة).
    if (!sessionLease.isCurrent ||
        !identical(ref.read(cartProvider), cart) ||
        cart.isSwitching ||
        cart.activeCartId != submittingCartId) {
      return;
    }

    final businessController = ref.read(businessControllerProvider);
    if (businessController.state.businesses.isEmpty) {
      await businessController.loadBusinesses();
      if (!context.mounted) {
        return;
      }
    }

    final activeBusinesses = businessController.state.businesses
        .where(
          (b) =>
              b.roleCodes.contains('owner') || b.roleCodes.contains('manager'),
        )
        .toList(growable: false);

    if (activeBusinesses.isEmpty) {
      final shouldComplete = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('أكمل نشاطك التجاري'),
          content: const Text(
            'لإرسال الطلبية، يجب إضافة بيانات نشاطك التجاري أولًا.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              key: const ValueKey<String>('cart-complete-business-action'),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('أكمل نشاطك'),
            ),
          ],
        ),
      );
      if (shouldComplete == true && context.mounted) {
        final router = GoRouter.maybeOf(context);
        if (router != null) {
          router.push<void>(RouteNames.completeBusiness);
        }
      }
      return;
    }

    final BusinessEntity? selectedBusiness = activeBusinesses.length == 1
        ? activeBusinesses.first
        : await showDialog<BusinessEntity>(
            context: context,
            builder: (dialogContext) => AlertDialog(
              title: const Text('اختر النشاط التجاري مقدم الطلب'),
              content: SizedBox(
                width: double.maxFinite,
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: activeBusinesses.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (_, index) {
                    final business = activeBusinesses[index];
                    return ListTile(
                      title: Text(business.name),
                      onTap: () => Navigator.of(dialogContext).pop(business),
                    );
                  },
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('إلغاء'),
                ),
              ],
            ),
          );

    if (selectedBusiness == null || !context.mounted) {
      return;
    }

    final request = CreateOrderRequest(
      buyerBusinessId: selectedBusiness.id,
      supplierIds: selectedSuppliers.toList()..sort(),
      notes: reviewResult,
      items: submittedItems
          .map((item) {
            if (item.isManual) {
              return OrderItemEntity(
                itemType: 'manual',
                productId: null,
                productName: item.product.name,
                unitPrice: item.unitPrice,
                quantity: item.quantity,
                supplierId: null,
                supplierName: '',
                unit: item.unit,
                note: item.note,
              );
            }

            return OrderItemEntity(
              productId: item.product.id,
              productName: item.product.name,
              unitPrice: item.product.price,
              quantity: item.quantity,
              supplierId: item.product.supplierId,
              supplierName: item.product.supplierName,
              imageUrl: item.product.imageUrl,
            );
          })
          .toList(growable: false),
    );

    if (submittingCartId == null || submittingCartId.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تعذر تحديد السلة لحفظ محاولة الطلب بأمان.'),
          backgroundColor: AppColors.errorStrong,
        ),
      );
      return;
    }

    final canonicalPayload = jsonEncode(<String, Object?>{
      'buyerBusinessId': selectedBusiness.id,
      'supplierIds': selectedSuppliers.toList()..sort(),
      'notes': reviewResult,
      'items': request.items
          .map(
            (item) => <String, Object?>{
              'itemType': item.itemType,
              'productId': item.productId,
              'productName': item.productName,
              'unitPrice': item.unitPrice,
              'quantity': item.quantity,
              'supplierId': item.supplierId,
              'supplierName': item.supplierName,
              'imageUrl': item.imageUrl,
              'unit': item.unit,
              'note': item.note,
            },
          )
          .toList(growable: false),
    });
    final attemptStore = ref.read(orderSubmissionAttemptStoreProvider);
    late final String attemptKey;
    try {
      attemptKey = await attemptStore.getOrCreateKey(
        userId: sessionLease.ownerUserId,
        buyerBusinessId: selectedBusiness.id,
        cartId: submittingCartId,
        payloadHash: canonicalPayload,
      );
    } on StateError catch (error, stackTrace) {
      debugPrint('Order attempt requires reconciliation: $error\n$stackTrace');
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'تعذر التحقق بأمان من محاولة طلب سابقة. لم يتم إرسال طلب جديد؛ راجع الطلبات أولاً.',
            ),
            backgroundColor: AppColors.errorStrong,
          ),
        );
      return;
    } on OrderAttemptPersistenceException catch (error, stackTrace) {
      debugPrint('Could not persist order attempt: $error\n$stackTrace');
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'تعذر حفظ مفتاح الطلب بأمان. لم يتم إرسال الطلب، وحُفظت محتويات السلة.',
            ),
            backgroundColor: AppColors.errorStrong,
          ),
        );
      return;
    }
    if (!context.mounted || !sessionLease.isCurrent) return;

    final ordersController = ref.read(ordersProvider);
    final currentRequest = CreateOrderRequest(
      buyerBusinessId: selectedBusiness.id,
      supplierIds: selectedSuppliers.toList()..sort(),
      notes: reviewResult,
      idempotencyKey: attemptKey,
      items: request.items,
    );

    var createdOrder = await ordersController.createOrder(currentRequest);

    if (createdOrder == null) {
      if (reviewResult.isEmpty) {
        drafts.remove(draftKey);
      } else {
        drafts[draftKey] = reviewResult;
      }

      final isAmbiguous =
          ordersController.state.submissionFailureKind ==
          OrderSubmissionFailureKind.ambiguous;
      final isReconciliationRequired =
          ordersController.state.submissionFailureKind ==
          OrderSubmissionFailureKind.conflict;

      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              isReconciliationRequired
                  ? 'توقفت إعادة الإرسال لحماية طلب سابق غير محسوم. راجع الطلبات قبل تغيير محتوى السلة أو إعادة الإرسال.'
                  : isAmbiguous
                  ? 'تعذر تأكيد حالة الطلب: ربما تم استلام طلبك. تحقق من حالة الطلب قبل إعادة الإرسال.'
                  : 'تعذر الاتصال بالإنترنت: لم يتم إرسال طلبك. تم الاحتفاظ بجميع المنتجات في السلة.',
            ),
            backgroundColor: AppColors.errorStrong,
            duration: const Duration(seconds: 3),
          ),
        );

      return;
    }

    cart.removeSubmittedItems(submittingCartId, submittedItems);
    await cart.flushPersistence();

    if (sessionLease.isCurrent) {
      try {
        await attemptStore.clearAttempt(
          userId: sessionLease.ownerUserId,
          buyerBusinessId: selectedBusiness.id,
          cartId: submittingCartId,
        );
      } catch (error, stackTrace) {
        debugPrint(
          'Could not clear the resolved order attempt key: $error\n$stackTrace',
        );
      }
    }

    // مسح الملاحظات المعلقة بعد الإرسال الناجح.
    drafts.remove(draftKey);

    final isLocallyQueued = createdOrder.id.startsWith('local-order-');
    final refNumber = OrderReferenceNumber.validNumber(
      createdOrder.orderNumber,
    );
    final recipientCount = createdOrder.recipients.isNotEmpty
        ? createdOrder.recipients.length
        : selectedSuppliers.length;

    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            isLocallyQueued
                ? 'تم حفظ الطلب على هذا الجهاز، وبانتظار المزامنة عند توفر الاتصال.'
                : refNumber != null
                ? 'تم إرسال طلبك بنجاح ($refNumber) باسم ${selectedBusiness.name} إلى $recipientCount جهات.'
                : 'تم إرسال طلبك بنجاح باسم ${selectedBusiness.name} إلى $recipientCount جهات.',
          ),
          backgroundColor: isLocallyQueued
              ? AppColors.warningStrong
              : AppColors.successStrong,
        ),
      );
  }

  Future<Set<String>?> _selectSuppliers(
    BuildContext context,
    List<SupplierCandidateEntity> suppliers,
  ) async {
    final selected = <String>{};

    return showDialog<Set<String>>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('اختر الموردين'),
              content: SizedBox(
                width: double.maxFinite,
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    if (suppliers.first.isFromCache)
                      const Text(
                        'هذه قائمة محفوظة. ستُرسل الطلبية عند عودة الاتصال، وقد تتغير أهلية الموردين.',
                      ),
                    ...suppliers.map((supplier) {
                      return CheckboxListTile(
                        value: selected.contains(supplier.id),
                        contentPadding: EdgeInsets.zero,
                        title: Text(supplier.name),
                        onChanged: (value) {
                          setState(() {
                            if (value == true) {
                              selected.add(supplier.id);
                            } else {
                              selected.remove(supplier.id);
                            }
                          });
                        },
                      );
                    }),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('إلغاء'),
                ),
                FilledButton(
                  onPressed: selected.isEmpty
                      ? null
                      : () {
                          Navigator.pop(
                            dialogContext,
                            Set<String>.unmodifiable(selected),
                          );
                        },
                  child: Text(
                    selected.length > 1
                        ? 'إرسال للموردين المحددين'
                        : 'إرسال للمورد المحدد',
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _ManualCartItemDraft {
  const _ManualCartItemDraft({
    required this.name,
    required this.quantity,
    required this.unitPrice,
    this.unit,
    this.note,
  });

  final String name;
  final int quantity;
  final double unitPrice;
  final String? unit;
  final String? note;
}

class _ManualCartItemDialog extends StatefulWidget {
  const _ManualCartItemDialog({
    this.initialItem,
    this.onSaveNewItem,
    this.onSavedAndClosed,
  });

  final CartItemEntity? initialItem;
  final String? Function(_ManualCartItemDraft draft)? onSaveNewItem;
  final void Function(_ManualCartItemDraft draft, String? itemId)?
  onSavedAndClosed;

  bool get isEditing => initialItem != null;

  @override
  State<_ManualCartItemDialog> createState() => _ManualCartItemDialogState();
}

class _ManualCartItemDialogState extends State<_ManualCartItemDialog> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _nameFocusNode = FocusNode();
  final _priceController = TextEditingController();
  final _unitController = TextEditingController();
  final _noteController = TextEditingController();

  int _quantity = 1;
  bool _showDetails = false;
  bool _closeAfterSave = true;
  String? _inlineFeedback;
  bool _inlineFeedbackIsError = false;

  double? get _parsedUnitPrice {
    return double.tryParse(_priceController.text.trim());
  }

  @override
  void initState() {
    super.initState();
    final initial = widget.initialItem;
    if (initial != null) {
      _nameController.text = initial.product.name;
      _priceController.text = _formatPrice(initial.unitPrice);
      _quantity = initial.quantity;
      if (initial.unit != null) {
        _unitController.text = initial.unit!;
        _showDetails = true;
      }
      if (initial.note != null) {
        _noteController.text = initial.note!;
        _showDetails = true;
      }
    }
    _priceController.addListener(_onPriceChanged);
  }

  void _onPriceChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _priceController.removeListener(_onPriceChanged);
    _nameController.dispose();
    _nameFocusNode.dispose();
    _priceController.dispose();
    _unitController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'اسم الصنف مطلوب.';
    }

    return null;
  }

  String? _validatePrice(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'سعر الوحدة مطلوب.';
    }

    final price = _parsedUnitPrice;

    if (price == null || !price.isFinite || price < 0) {
      return 'أدخل سعرًا صحيحًا.';
    }

    return null;
  }

  InputDecoration _decoration(String label) {
    final radius = BorderRadius.circular(AppRadius.input);
    return InputDecoration(
      labelText: label,
      isDense: true,
      filled: true,
      fillColor: AppColors.inputBackground,
      border: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: const BorderSide(color: AppColors.primary, width: 1.2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: const BorderSide(color: AppColors.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: const BorderSide(color: AppColors.error, width: 1.2),
      ),
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final price = _parsedUnitPrice!;
    final draft = _ManualCartItemDraft(
      name: _nameController.text.trim(),
      quantity: _quantity,
      unitPrice: price,
      unit: _unitController.text.trim().isEmpty
          ? null
          : _unitController.text.trim(),
      note: _noteController.text.trim().isEmpty
          ? null
          : _noteController.text.trim(),
    );

    if (widget.isEditing || widget.onSaveNewItem == null) {
      Navigator.of(context).pop(draft);
      return;
    }

    final itemId = widget.onSaveNewItem!(draft);

    if (_closeAfterSave) {
      Navigator.of(context).pop();
      widget.onSavedAndClosed?.call(draft, itemId);
      return;
    }

    if (itemId == null) {
      setState(() {
        _inlineFeedback = 'تعذر إضافة الصنف أثناء تبديل السلة.';
        _inlineFeedbackIsError = true;
      });
      return;
    }

    setState(() {
      _inlineFeedback = 'تمت إضافة ${draft.name} إلى السلة.';
      _inlineFeedbackIsError = false;
      _nameController.clear();
      _priceController.clear();
      _unitController.clear();
      _noteController.clear();
      _quantity = 1;
    });
    _formKey.currentState?.reset();
    _nameFocusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final unitPrice = _parsedUnitPrice;
    final totalPrice = unitPrice == null ? null : unitPrice * _quantity;

    return AlertDialog(
      title: Row(
        children: [
          Expanded(
            child: Text(
              widget.isEditing ? 'تعديل الصنف اليدوي' : 'إضافة صنف يدوي',
              style: const TextStyle(fontWeight: AppFontWeights.extraBold),
            ),
          ),
          if (!widget.isEditing)
            IconButton(
              key: const ValueKey('manual-item-close-after-save'),
              tooltip: _closeAfterSave
                  ? 'تثبيت النافذة لإضافة عدة أصناف'
                  : 'إلغاء تثبيت النافذة (إغلاق بعد الإضافة)',
              onPressed: () {
                setState(() {
                  _closeAfterSave = !_closeAfterSave;
                });
              },
              visualDensity: VisualDensity.compact,
              style: IconButton.styleFrom(
                backgroundColor: _closeAfterSave
                    ? AppColors.surfaceMuted
                    : AppColors.primaryLight,
                foregroundColor: _closeAfterSave
                    ? AppColors.textSecondary
                    : CartPage._primary,
                minimumSize: const Size(36, 36),
              ),
              icon: Icon(
                _closeAfterSave
                    ? Icons.push_pin_outlined
                    : Icons.push_pin_rounded,
                size: 19,
              ),
            ),
        ],
      ),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_inlineFeedback != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    decoration: BoxDecoration(
                      color: _inlineFeedbackIsError
                          ? AppColors.error.withValues(alpha: 0.1)
                          : AppColors.successStrong.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(AppRadius.input),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _inlineFeedbackIsError
                              ? Icons.error_outline_rounded
                              : Icons.check_circle_outline_rounded,
                          size: 18,
                          color: _inlineFeedbackIsError
                              ? AppColors.errorStrong
                              : AppColors.successStrong,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            _inlineFeedback!,
                            style: TextStyle(
                              fontSize: AppFontSizes.caption,
                              fontWeight: AppFontWeights.semiBold,
                              color: _inlineFeedbackIsError
                                  ? AppColors.errorStrong
                                  : AppColors.successStrong,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                TextFormField(
                  controller: _nameController,
                  focusNode: _nameFocusNode,
                  textInputAction: TextInputAction.next,
                  decoration: _decoration('اسم الصنف *'),
                  validator: _validateName,
                ),
                const SizedBox(height: 16),

                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'الكمية *',
                        style: TextStyle(fontWeight: AppFontWeights.semiBold),
                      ),
                    ),
                    IconButton(
                      tooltip: 'تقليل الكمية',
                      onPressed: _quantity <= 1
                          ? null
                          : () {
                              setState(() => _quantity--);
                            },
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                    SizedBox(
                      width: 30,
                      child: Center(
                        child: Text(
                          '$_quantity',
                          style: const TextStyle(
                            fontWeight: AppFontWeights.extraBold,
                            fontSize: AppFontSizes.bodyLarge,
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'زيادة الكمية',
                      onPressed: () {
                        setState(() => _quantity++);
                      },
                      icon: const Icon(Icons.add_circle_outline),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                TextFormField(
                  controller: _priceController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: _decoration('سعر الوحدة *'),
                  validator: _validatePrice,
                ),
                const SizedBox(height: 14),

                Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceSubtle,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    children: [
                      const Text(
                        'إجمالي الصنف',
                        style: TextStyle(fontWeight: AppFontWeights.semiBold),
                      ),
                      Text(
                        totalPrice == null
                            ? '—'
                            : '${_formatPrice(totalPrice)} ر.ي',
                        style: const TextStyle(
                          color: CartPage._primary,
                          fontSize: AppFontSizes.bodyLarge,
                          fontWeight: AppFontWeights.black,
                        ),
                      ),
                    ],
                  ),
                ),

                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    onPressed: () {
                      setState(() {
                        _showDetails = !_showDetails;
                      });
                    },
                    icon: Icon(
                      _showDetails
                          ? Icons.expand_less_rounded
                          : Icons.expand_more_rounded,
                    ),
                    label: Text(
                      _showDetails ? 'إخفاء التفاصيل' : 'تفاصيل إضافية',
                    ),
                  ),
                ),

                if (_showDetails) ...[
                  TextFormField(
                    controller: _unitController,
                    textInputAction: TextInputAction.next,
                    decoration: _decoration('الوحدة (اختياري)'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _noteController,
                    maxLines: 2,
                    decoration: _decoration('ملاحظة (اختيارية)'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(_closeAfterSave || widget.isEditing ? 'إلغاء' : 'إغلاق'),
        ),
        FilledButton.icon(
          onPressed: _submit,
          icon: Icon(
            widget.isEditing ? Icons.check_rounded : Icons.add_rounded,
          ),
          label: Text(widget.isEditing ? 'حفظ التعديلات' : 'إضافة إلى السلة'),
        ),
      ],
    );
  }
}

/// محتوى السلة.
///
/// يتم تنظيم المنتجات حسب المورد بدل عرض جميع المنتجات
/// كقائمة مسطحة.
class _CartContent extends StatelessWidget {
  const _CartContent({super.key, required this.items});

  final List<CartItemEntity> items;

  @override
  Widget build(BuildContext context) {
    final groups = _groupBySupplier(items);

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.mdPlus,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      itemCount: groups.length,
      itemBuilder: (context, index) {
        return _AppearAnimation(
          index: index,
          child: _SupplierSection(group: groups[index]),
        );
      },
    );
  }
}

/// قسم مورد كامل.
class _SupplierSection extends StatelessWidget {
  const _SupplierSection({required this.group});

  final _SupplierGroup group;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SupplierHeader(group: group),
          const SizedBox(height: 10),
          ...List.generate(group.items.length, (index) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: index == group.items.length - 1 ? 0 : AppSpacing.smPlus,
              ),
              child: _AppearAnimation(
                index: index,
                baseDelay: 50,
                child: _CartItemCard(item: group.items[index]),
              ),
            );
          }),
        ],
      ),
    );
  }
}

/// عنوان المورد.
class _SupplierHeader extends StatelessWidget {
  const _SupplierHeader({required this.group});

  final _SupplierGroup group;

  @override
  Widget build(BuildContext context) {
    final quantity = group.items.fold<int>(
      0,
      (sum, item) => sum + item.quantity,
    );

    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: const BoxDecoration(
            color: AppColors.primaryLight,
            shape: BoxShape.circle,
          ),
          child: Icon(
            group.key == 'manual-items'
                ? Icons.edit_note_rounded
                : Icons.storefront_outlined,
            color: CartPage._primary,
            size: 20,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                group.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: CartPage._textPrimary,
                  fontSize: AppFontSizes.bodyMedium,
                  fontWeight: AppFontWeights.extraBold,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '$quantity ${_itemsLabel(quantity)}',
                style: const TextStyle(
                  color: CartPage._textSecondary,
                  fontSize: AppFontSizes.caption,
                  fontWeight: AppFontWeights.medium,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// بطاقة المنتج داخل السلة.
class _CartItemCard extends ConsumerWidget {
  const _CartItemCard({required this.item});

  final CartItemEntity item;

  Future<void> _editManualItem(BuildContext context, WidgetRef ref) async {
    final draft = await showDialog<_ManualCartItemDraft>(
      context: context,
      builder: (_) => _ManualCartItemDialog(initialItem: item),
    );

    if (draft == null || !context.mounted) {
      return;
    }

    final updated = await ref
        .read(cartProvider)
        .updateManualItem(
          id: item.id,
          name: draft.name,
          unitPrice: draft.unitPrice,
          quantity: draft.quantity,
          unit: draft.unit,
          note: draft.note,
        );

    if (!context.mounted) {
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            updated
                ? 'تم تعديل ${draft.name} بنجاح.'
                : 'تعذر تعديل الصنف أثناء تبديل السلة.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final product = item.product;

    Widget buildImage(double size) {
      if (item.isManual) {
        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: const Icon(
            Icons.edit_note_rounded,
            color: CartPage._primary,
            size: 34,
          ),
        );
      }

      return Hero(
        tag: 'cart-product-${product.id}',
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Container(
            width: size,
            height: size,
            color: AppColors.surfaceSubtle,
            child: ProductImage(imageUrl: product.displayImagePath),
          ),
        ),
      );
    }

    Widget buildDetails(double minHeight) {
      final lineTotal = item.totalPrice;

      return ConstrainedBox(
        constraints: BoxConstraints(minHeight: minHeight),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              product.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: CartPage._textPrimary,
                fontSize: AppFontSizes.bodyCompact,
                height: 1.25,
                fontWeight: AppFontWeights.extraBold,
              ),
            ),
            if (item.isManual && item.unit != null) ...[
              const SizedBox(height: 3),
              Text(
                'الوحدة: ${item.unit}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: CartPage._textSecondary,
                  fontSize: AppFontSizes.captionCompact,
                ),
              ),
            ],
            if (item.isManual && item.note != null) ...[
              const SizedBox(height: 3),
              Text(
                item.note!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: CartPage._textSecondary,
                  fontSize: AppFontSizes.captionCompact,
                ),
              ),
            ],
            if (!item.isManual && product.brand.trim().isNotEmpty) ...[
              const SizedBox(height: 3),
              Text(
                product.brand,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: CartPage._textSecondary,
                  fontSize: AppFontSizes.captionCompact,
                ),
              ),
            ],
            const SizedBox(height: 6),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              transitionBuilder: (child, animation) {
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.3),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                );
              },
              child: Text(
                '${_formatPrice(lineTotal)} ر.ي',
                key: ValueKey(lineTotal),
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: CartPage._primary,
                  fontSize: AppFontSizes.bodyMedium,
                  fontWeight: AppFontWeights.black,
                ),
              ),
            ),
          ],
        ),
      );
    }

    Widget buildRemoveButton() {
      return _RemoveButton(
        onPressed: () {
          final controller = ref.read(cartProvider);

          if (item.isManual) {
            controller.removeManualItem(item.id);
          } else {
            controller.removeProduct(product.id);
          }
        },
      );
    }

    Widget buildQuantityControl({required bool compact}) {
      return _QuantityControl(
        quantity: item.quantity,
        compact: compact,
        onDecrease: () {
          final controller = ref.read(cartProvider);

          if (item.isManual) {
            controller.decreaseManualItem(item.id);
          } else {
            controller.decreaseProduct(product.id);
          }
        },
        onIncrease: () {
          final controller = ref.read(cartProvider);

          if (item.isManual) {
            controller.increaseManualItem(item.id);
          } else {
            controller.addProduct(product);
          }
        },
      );
    }

    Widget buildEditButton() {
      return IconButton(
        key: ValueKey('edit-manual-item-button-${item.id}'),
        tooltip: 'تعديل الصنف',
        onPressed: () => _editManualItem(context, ref),
        visualDensity: VisualDensity.compact,
        style: IconButton.styleFrom(
          backgroundColor: AppColors.primaryLight,
          foregroundColor: CartPage._primary,
          minimumSize: const Size(34, 34),
        ),
        icon: const Icon(Icons.edit_outlined, size: 17),
      );
    }

    return AppCard(
      padding: const EdgeInsets.all(11),
      radius: AppRadius.card,
      shadows: AppShadows.card,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // At phone widths, put controls on a second row so the product
          // details keep enough horizontal space and the card cannot overflow.
          final compact = constraints.maxWidth < 340;

          if (compact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    buildImage(72),
                    const SizedBox(width: 10),
                    Expanded(child: buildDetails(72)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (item.isManual) ...[
                      buildEditButton(),
                      const SizedBox(width: 6),
                    ],
                    buildRemoveButton(),
                    const SizedBox(width: 8),
                    buildQuantityControl(compact: true),
                  ],
                ),
              ],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              buildImage(90),
              const SizedBox(width: 13),
              Expanded(child: buildDetails(90)),
              const SizedBox(width: 8),
              Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (item.isManual) ...[
                        buildEditButton(),
                        const SizedBox(width: 6),
                      ],
                      buildRemoveButton(),
                    ],
                  ),
                  const SizedBox(height: 8),
                  buildQuantityControl(compact: false),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

/// زر حذف المنتج.
class _RemoveButton extends StatelessWidget {
  const _RemoveButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'حذف المنتج',
      onPressed: onPressed,
      visualDensity: VisualDensity.compact,
      style: IconButton.styleFrom(
        backgroundColor: AppColors.surfaceMuted,
        foregroundColor: AppColors.textSecondary,
        minimumSize: const Size(34, 34),
      ),
      icon: const Icon(Icons.close_rounded, size: 18),
    );
  }
}

/// التحكم بالكمية.
class _QuantityControl extends StatelessWidget {
  const _QuantityControl({
    required this.quantity,
    required this.onDecrease,
    required this.onIncrease,
    this.compact = false,
  });

  final int quantity;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final buttonSize = compact ? 28.0 : 30.0;
    final valueWidth = compact ? 24.0 : 30.0;

    return Container(
      height: compact ? 34 : 36,
      padding: EdgeInsets.symmetric(horizontal: compact ? AppSpacing.micro : 3),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _QuantityButton(
            icon: Icons.remove_rounded,
            onPressed: onDecrease,
            size: buttonSize,
          ),
          SizedBox(
            width: valueWidth,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              transitionBuilder: (child, animation) {
                return ScaleTransition(
                  scale: Tween<double>(begin: 0.7, end: 1).animate(
                    CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeOutBack,
                    ),
                  ),
                  child: FadeTransition(opacity: animation, child: child),
                );
              },
              child: Text(
                '$quantity',
                key: ValueKey(quantity),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: CartPage._textPrimary,
                  fontSize: AppFontSizes.smallPlus,
                  fontWeight: AppFontWeights.extraBold,
                ),
              ),
            ),
          ),
          _QuantityButton(
            icon: Icons.add_rounded,
            primary: true,
            onPressed: onIncrease,
            size: buttonSize,
          ),
        ],
      ),
    );
  }
}

class _QuantityButton extends StatelessWidget {
  const _QuantityButton({
    required this.icon,
    required this.onPressed,
    this.primary = false,
    this.size = 30,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final bool primary;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: primary ? CartPage._primary : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(
            icon,
            size: size < 30 ? 16 : 17,
            color: primary ? Colors.white : CartPage._textPrimary,
          ),
        ),
      ),
    );
  }
}

/// Checkout bar ثابتة.
class _CheckoutBar extends StatelessWidget {
  const _CheckoutBar({
    super.key,
    required this.totalQuantity,
    required this.totalPrice,
    required this.isSubmitting,
    required this.onSubmit,
  });
  final int totalQuantity;
  final double totalPrice;
  final bool isSubmitting;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: AppShadows.navigation,
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.mdPlus,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: AppSpacing.compact,
                      runSpacing: AppSpacing.micro,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          'الإجمالي',
                          style: const TextStyle(
                            color: CartPage._textSecondary,
                            fontSize: AppFontSizes.small,
                            fontWeight: AppFontWeights.medium,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceMuted,
                            borderRadius: BorderRadius.circular(
                              AppRadius.dialog,
                            ),
                          ),
                          child: Text(
                            '$totalQuantity',
                            style: const TextStyle(
                              fontSize: AppFontSizes.tiny,
                              fontWeight: AppFontWeights.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      transitionBuilder: (child, animation) {
                        return FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0, 0.3),
                              end: Offset.zero,
                            ).animate(animation),
                            child: child,
                          ),
                        );
                      },
                      child: Text(
                        '${_formatPrice(totalPrice)} ر.ي',
                        key: ValueKey(totalPrice),
                        style: const TextStyle(
                          color: CartPage._textPrimary,
                          fontSize: AppFontSizes.heading,
                          fontWeight: AppFontWeights.black,
                          letterSpacing: -0.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              SizedBox(
                height: 44,
                child: FilledButton(
                  onPressed: isSubmitting ? null : onSubmit,
                  style: FilledButton.styleFrom(
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xl,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.button),
                    ),
                  ),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    transitionBuilder: (child, animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: ScaleTransition(scale: animation, child: child),
                      );
                    },
                    child: isSubmitting
                        ? const Row(
                            key: ValueKey('sending'),
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(width: 10),
                              Text(
                                'جاري الإرسال',
                                style: TextStyle(
                                  fontWeight: AppFontWeights.bold,
                                ),
                              ),
                            ],
                          )
                        : const Row(
                            key: ValueKey('submit'),
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'إرسال الطلبية',
                                style: TextStyle(
                                  fontWeight: AppFontWeights.extraBold,
                                ),
                              ),
                              SizedBox(width: 8),
                              Icon(Icons.arrow_forward_rounded, size: 19),
                            ],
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
}

/// Empty state احترافية.
class _EmptyCart extends StatelessWidget {
  const _EmptyCart({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.section,
          AppSpacing.xl,
          100,
        ),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 550),
          curve: Curves.easeOutCubic,
          builder: (context, value, child) {
            return Opacity(
              opacity: value,
              child: Transform.translate(
                offset: Offset(0, 20 * (1 - value)),
                child: child,
              ),
            );
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 132,
                height: 132,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  shape: BoxShape.circle,
                  boxShadow: AppShadows.emptyStateAccent(CartPage._primary),
                ),
                child: const Center(
                  child: Icon(
                    Icons.shopping_bag_outlined,
                    size: 58,
                    color: CartPage._primary,
                  ),
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                'سلتك فارغة',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: CartPage._textPrimary,
                  fontSize: AppFontSizes.displaySmall,
                  fontWeight: AppFontWeights.black,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 10),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 300),
                child: Text(
                  'ابدأ بإضافة المنتجات التي تحتاجها، '
                  'وستظهر هنا جاهزة لإرسال طلبيتك.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: CartPage._textSecondary,
                    fontSize: AppFontSizes.body,
                    height: 1.6,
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

/// حركة دخول موحدة للعناصر.
class _AppearAnimation extends StatelessWidget {
  const _AppearAnimation({
    required this.child,
    required this.index,
    this.baseDelay = 0,
  });

  final Widget child;
  final int index;
  final int baseDelay;

  @override
  Widget build(BuildContext context) {
    final milliseconds = 320 + baseDelay + ((index * 35).clamp(0, 180));

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: milliseconds),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 14 * (1 - value)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

class _SupplierGroup {
  const _SupplierGroup({
    required this.key,
    required this.name,
    required this.items,
  });

  final String key;
  final String name;
  final List<CartItemEntity> items;
}

List<_SupplierGroup> _groupBySupplier(List<CartItemEntity> items) {
  final groups = <String, List<CartItemEntity>>{};
  final names = <String, String>{};

  for (final item in items) {
    final key = _supplierKey(item);
    final supplierName = item.isManual
        ? 'الأصناف اليدوية'
        : item.product.supplierName.trim();

    groups.putIfAbsent(key, () => <CartItemEntity>[]);

    groups[key]!.add(item);

    names[key] = supplierName.isNotEmpty ? supplierName : 'مورد غير محدد';
  }

  return groups.entries
      .map((entry) {
        return _SupplierGroup(
          key: entry.key,
          name: names[entry.key] ?? 'مورد غير محدد',
          items: List<CartItemEntity>.unmodifiable(entry.value),
        );
      })
      .toList(growable: false);
}

String _supplierKey(CartItemEntity item) {
  if (item.isManual) {
    return 'manual-items';
  }

  final supplierId = item.product.supplierId.trim();

  if (supplierId.isNotEmpty) {
    return 'id:$supplierId';
  }

  final supplierName = item.product.supplierName.trim().toLowerCase();

  if (supplierName.isNotEmpty) {
    return 'name:$supplierName';
  }

  return 'unknown:${item.product.id}';
}

String _formatPrice(double price) {
  if (price == price.truncateToDouble()) {
    return price.toStringAsFixed(0);
  }

  return price.toStringAsFixed(2);
}

String _itemsLabel(int quantity) {
  if (quantity == 1) {
    return 'منتج';
  }

  if (quantity >= 3 && quantity <= 10) {
    return 'منتجات';
  }

  return 'منتج';
}
