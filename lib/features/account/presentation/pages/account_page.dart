import 'package:flutter/material.dart';
import 'package:talbytk/core/widgets/order_reference_number.dart';
import 'package:talbytk/core/router/route_names.dart';
import 'package:talbytk/features/attendance/presentation/providers/attendance_providers.dart';
import 'package:talbytk/core/theme/app_spacing.dart';
import 'package:talbytk/core/theme/app_text_styles.dart';
import 'package:talbytk/core/theme/app_radius.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_shadows.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../business/domain/entities/business_entity.dart';
import '../../../business/presentation/pages/business_profile_edit_page.dart';
import '../../../business/presentation/providers/business_provider.dart';
import '../../../location/presentation/pages/business_location_page.dart';
import '../../../products/domain/entities/products_entity.dart';
import '../../../products/presentation/pages/add_product_page.dart';
import '../../../products/presentation/pages/product_details_page.dart';
import '../../../products/presentation/providers/products_provider.dart';
import '../../../products/presentation/widgets/product_image.dart';
import '../../../received_orders/domain/entities/received_order_entity.dart';
import '../../../received_orders/presentation/pages/received_orders_page.dart';
import '../../../received_orders/presentation/providers/received_orders_provider.dart';
import '../../../supplier_discovery/domain/entities/supplier_candidate_entity.dart';
import '../../../supplier_follow/presentation/providers/supplier_follow_provider.dart';
import '../../../products/presentation/widgets/product_grid.dart';
import '../providers/account_business_approvals_provider.dart';
import '../widgets/account_review_status.dart';

enum AccountType { supplier, shopOwner, unknown }

extension AccountTypePresentation on AccountType {
  String get label {
    return switch (this) {
      AccountType.supplier => 'عضو نشاط تجاري',
      AccountType.shopOwner => 'عميل',
      AccountType.unknown => 'جار التحقق من نوع الحساب',
    };
  }

  IconData get icon {
    return switch (this) {
      AccountType.supplier => Icons.storefront_outlined,
      AccountType.shopOwner => Icons.person_outline_rounded,
      AccountType.unknown => Icons.help_outline_rounded,
    };
  }
}

class AccountPage extends ConsumerStatefulWidget {
  const AccountPage({
    super.key,
    this.displayName = 'مستخدم طلبيتك',
    this.businessName = 'لم تتم إضافة اسم النشاط',
    this.phoneNumber = 'غير مضاف',
    this.viewedStore,
    this.accountType = AccountType.shopOwner,
    this.onEditProfile,
    this.onOpenSettings,
    this.onOpenNotifications,
    this.onLogout,
  });

  final String displayName;
  final String businessName;
  final String phoneNumber;
  final SupplierCandidateEntity? viewedStore;
  final AccountType accountType;
  final VoidCallback? onEditProfile;
  final VoidCallback? onOpenSettings;
  final VoidCallback? onOpenNotifications;
  final VoidCallback? onLogout;

  @override
  ConsumerState<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends ConsumerState<AccountPage> {
  String? _selectedBusinessId;

  BusinessEntity? _selectedBusiness(List<BusinessEntity> businesses) {
    if (businesses.isEmpty) {
      return null;
    }

    if (_selectedBusinessId == null ||
        businesses.every((business) => business.id != _selectedBusinessId)) {
      _selectedBusinessId = businesses.first.id;
    }

    return businesses.firstWhere(
      (business) => business.id == _selectedBusinessId,
      orElse: () => businesses.first,
    );
  }

  Future<void> _openBusinessProfileSettings(BusinessEntity business) async {
    await Navigator.of(context).push<BusinessEntity>(
      MaterialPageRoute<BusinessEntity>(
        builder: (_) => BusinessProfileEditPage(business: business),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.viewedStore != null) {
      return _PublicStoreAccountView(store: widget.viewedStore!);
    }
    final businessController = ref.watch(businessControllerProvider);
    final businessState = businessController.state;
    final businesses = businessState.businesses;
    final selectedBusiness = _selectedBusiness(businesses);
    final user = ref.watch(authProvider).state.user;
    final cachedKioskBusinessId = (selectedBusiness == null && user != null)
        ? ref.watch(cachedKioskBusinessIdProvider(user.id)).value
        : null;
    final effectiveKioskBusinessId =
        selectedBusiness?.id ?? cachedKioskBusinessId;
    final cachedManagerBusinessId = user == null
        ? null
        : ref
              .watch(
                cachedAttendanceManagerBusinessIdProvider((
                  ownerUserId: user.id,
                  businessId: selectedBusiness?.id,
                )),
              )
              .value;
    final cachedStaffOnly = (user != null && selectedBusiness != null)
        ? (ref
                  .watch(
                    cachedAttendanceIsStaffOnlyProvider((
                      ownerUserId: user.id,
                      businessId: selectedBusiness.id,
                    )),
                  )
                  .value ??
              false)
        : false;
    final effectiveManagerBusinessId = user == null
        ? null
        : selectedBusiness != null
        ? (selectedBusiness.roleCodes.isNotEmpty
              ? (selectedBusiness.isAttendanceManagerOrOwner
                    ? selectedBusiness.id
                    : null)
              : (!cachedStaffOnly && cachedManagerBusinessId != null
                    ? selectedBusiness.id
                    : null))
        : cachedManagerBusinessId;
    final approvalsAsync = user == null || selectedBusiness == null
        ? null
        : ref.watch(accountBusinessApprovalsProvider(user.id));
    final approval = selectedBusiness == null
        ? null
        : approvalsAsync?.value?[selectedBusiness.id];
    final canManageSupplier = approval?.mayUseSupplierTools == true;
    // Never invoke protected supplier screens/queries for pending shops/suppliers.
    final productsAsync = !canManageSupplier || selectedBusiness == null
        ? const AsyncValue<List<ProductEntity>>.data([])
        : ref.watch(supplierManagedProductsProvider(selectedBusiness.id));
    final productList = productsAsync.value ?? const <ProductEntity>[];
    final ordersState = !canManageSupplier || selectedBusiness == null
        ? null
        : ref
              .watch(receivedOrdersControllerProvider(selectedBusiness.id))
              .state;
    final orderList = ordersState?.orders ?? const <ReceivedOrderEntity>[];
    final displayName = user?.displayName.trim().isNotEmpty == true
        ? user!.displayName.trim()
        : widget.displayName;

    final phoneNumber =
        user?.contacts
            .where((contact) => contact.type.trim().toLowerCase() == 'phone')
            .firstOrNull
            ?.value
            .trim() ??
        widget.phoneNumber;

    final accountType = selectedBusiness == null
        ? widget.accountType
        : approval == null
        ? AccountType.unknown
        : approval.requestedSupplier
        ? AccountType.supplier
        : approval.requestedShop
        ? AccountType.shopOwner
        : AccountType.unknown;
    final headerBusinessName = selectedBusiness?.name ?? widget.businessName;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.section,
            AppSpacing.md,
            AppSpacing.section,
            AppSpacing.xxl,
          ),
          children: [
            _AccountTopHeader(
              onNotifications: () => _executeOrNotify(
                context,
                widget.onOpenNotifications,
                'الإشعارات',
              ),
              menuItems: [
                if (selectedBusiness != null)
                  const PopupMenuItem(
                    value: 'edit',
                    child: Text('تعديل بيانات النشاط'),
                  ),
                if (selectedBusiness != null)
                  const PopupMenuItem(
                    value: 'location',
                    child: Text('موقع النشاط'),
                  ),
                const PopupMenuItem(
                  value: 'settings',
                  child: Text('إعدادات التطبيق'),
                ),
                const PopupMenuItem(
                  value: 'logout',
                  child: Text('تسجيل الخروج'),
                ),
              ],
              onMenuSelected: (value) {
                if (value == 'settings') {
                  _executeOrNotify(
                    context,
                    widget.onOpenSettings,
                    'إعدادات التطبيق',
                  );
                } else if (value == 'edit' && selectedBusiness != null) {
                  _openBusinessProfileSettings(selectedBusiness);
                } else if (value == 'location' && selectedBusiness != null) {
                  Navigator.of(context).push<Object?>(
                    MaterialPageRoute<Object?>(
                      builder: (_) => BusinessLocationPage(
                        businessId: selectedBusiness.id,
                        businessName: selectedBusiness.name,
                      ),
                    ),
                  );
                } else if (value == 'logout') {
                  _executeOrNotify(context, widget.onLogout, 'تسجيل الخروج');
                }
              },
            ),
            const SizedBox(height: AppSpacing.md),
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.lg),
              color: AppColors.surfaceElevated,
              radius: AppRadius.card,
              shadows: AppShadows.card,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (businesses.length > 1) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceSubtle,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedBusinessId,
                          isExpanded: true,
                          isDense: true,
                          icon: const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: AppColors.textPrimary,
                          ),
                          hint: const Text('اختر النشاط'),
                          items: businesses
                              .map(
                                (business) => DropdownMenuItem<String>(
                                  value: business.id,
                                  child: Text(
                                    business.name,
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
                                    style: AppTextStyles.titleSmall.copyWith(
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _selectedBusinessId = value);
                            }
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  if (selectedBusiness != null && canManageSupplier)
                    _SupplierProfileHeader(
                      business: selectedBusiness,
                      productCount: productList.length,
                      availableCount: productList
                          .where((product) => product.isAvailable)
                          .length,
                      orderCount: orderList.length,
                      accountDisplayName: displayName,
                      accountUsername: user?.username.trim(),
                      onEdit: () =>
                          _openBusinessProfileSettings(selectedBusiness),
                    )
                  else
                    _ProfileCard(
                      displayName: displayName,
                      username: user?.username.trim(),
                      businessName: headerBusinessName,
                      onEdit: () => selectedBusiness != null
                          ? _openBusinessProfileSettings(selectedBusiness)
                          : _executeOrNotify(
                              context,
                              widget.onEditProfile,
                              'تعديل البيانات',
                            ),
                    ),
                  if (selectedBusiness != null) ...[
                    const SizedBox(height: AppSpacing.md),
                    const Divider(height: 1, color: AppColors.divider),
                    const SizedBox(height: AppSpacing.xs),
                    ReviewStatusBar(
                      embedded: true,
                      approval: approval,
                      isLoading: approvalsAsync?.isLoading == true,
                      hasError: approvalsAsync?.hasError == true,
                      // Same behavior as before: re-query the server only.
                      onRefresh: user == null
                          ? null
                          : () {
                              final provider = accountBusinessApprovalsProvider(
                                user.id,
                              );
                              if (!ref.read(provider).isLoading) {
                                ref.invalidate(provider);
                              }
                            },
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.section),
            if (selectedBusiness != null && canManageSupplier)
              _SupplierProfileActions(
                onOrders: () => _openReceivedOrders(selectedBusiness),
                onAddProduct: () async => _openAddProduct(selectedBusiness),
              )
            else
              _AccountSection(
                title: 'بيانات الحساب',
                children: [
                  if (user != null && user.username.trim().isNotEmpty)
                    _AccountOptionTile(
                      icon: Icons.alternate_email_rounded,
                      title: 'اسم المستخدم',
                      subtitle: '@${user.username.trim()}',
                      showArrow: false,
                    ),
                  _AccountOptionTile(
                    icon: Icons.phone_outlined,
                    title: 'رقم الهاتف',
                    subtitle: phoneNumber,
                    showArrow: false,
                  ),
                  _AccountOptionTile(
                    icon: accountType.icon,
                    title: 'نوع الحساب',
                    subtitle: accountType.label,
                    showArrow: false,
                  ),
                  _AccountOptionTile(
                    icon: Icons.person_outline_rounded,
                    title: 'البيانات الشخصية',
                    subtitle: 'الاسم ومعلومات النشاط',
                    onTap: () => _executeOrNotify(
                      context,
                      widget.onEditProfile,
                      'تعديل البيانات',
                    ),
                  ),
                ],
              ),
            if (selectedBusiness != null ||
                effectiveKioskBusinessId != null ||
                effectiveManagerBusinessId != null) ...[
              const SizedBox(height: AppSpacing.section),
              _AccountQuickShortcuts(
                items: [
                  if (selectedBusiness != null)
                    _AccountShortcutItem(
                      icon: Icons.location_on_outlined,
                      label: 'موقع النشاط',
                      onTap: () {
                        Navigator.of(context).push<Object?>(
                          MaterialPageRoute<Object?>(
                            builder: (_) => BusinessLocationPage(
                              businessId: selectedBusiness.id,
                              businessName: selectedBusiness.name,
                            ),
                          ),
                        );
                      },
                    ),
                  if (effectiveKioskBusinessId != null)
                    _AccountShortcutItem(
                      icon: Icons.badge_outlined,
                      label: 'جهاز الحضور (Kiosk)',
                      onTap: () =>
                          _openAttendanceKioskById(effectiveKioskBusinessId),
                    ),
                  if (effectiveManagerBusinessId != null)
                    _AccountShortcutItem(
                      icon: Icons.fact_check_outlined,
                      label: 'إدارة الحضور والسجلات',
                      onTap: () => _openAttendanceManagementById(
                        effectiveManagerBusinessId,
                      ),
                    ),
                ],
              ),
            ],
            const SizedBox(height: AppSpacing.section),
            if (selectedBusiness != null && canManageSupplier)
              _SupplierContentTabs(
                products: productList,
                orders: orderList,
                onOpenProduct: (product) =>
                    _openProduct(product, selectedBusiness),
                onOpenOrder: () => _openReceivedOrders(selectedBusiness),
                onAddProduct: () => _openAddProduct(selectedBusiness),
                onRefreshProducts: () async {
                  ref.invalidate(
                    supplierManagedProductsProvider(selectedBusiness.id),
                  );

                  await ref.read(
                    supplierManagedProductsProvider(selectedBusiness.id).future,
                  );
                },
                onRefreshOrders: () async {
                  await ref
                      .read(
                        receivedOrdersControllerProvider(selectedBusiness.id),
                      )
                      .loadReceivedOrders();
                },
                onAdvanceOrder: (order) async {
                  await ref
                      .read(
                        receivedOrdersControllerProvider(selectedBusiness.id),
                      )
                      .updateFulfillment(order: order);
                },
              )
            else if (businessState.hasFailure)
              _AccountSection(
                title: 'مساحة الأعمال',
                children: [
                  _AccountOptionTile(
                    icon: Icons.refresh_rounded,
                    title: 'تعذر تحميل الأنشطة',
                    subtitle:
                        businessState.errorMessage ?? 'اضغط لإعادة المحاولة',
                    onTap: () =>
                        ref.read(businessControllerProvider).loadBusinesses(),
                  ),
                ],
              )
            else if (selectedBusiness == null && !businessState.isLoading)
              _AccountSection(
                title: 'مساحة الأعمال',
                children: [
                  _AccountOptionTile(
                    key: const ValueKey<String>(
                      'account-complete-business-tile',
                    ),
                    icon: Icons.storefront_outlined,
                    title: 'أكمل نشاطك التجاري',
                    subtitle: 'أضف متجرك أو نشاط التوريد للبدء بالطلبات',
                    onTap: () {
                      final router = GoRouter.maybeOf(context);
                      if (router != null) {
                        router.push<void>(RouteNames.completeBusiness);
                      }
                    },
                  ),
                ],
              ),
            const SizedBox(height: AppSpacing.section),
            _AccountSection(
              key: const PageStorageKey('account-settings'),
              title: 'الإعدادات',
              children: [
                _AccountOptionTile(
                  icon: Icons.notifications_none_rounded,
                  title: 'الإشعارات',
                  subtitle: 'إدارة تنبيهات المنتجات والطلبات',
                  onTap: () => _executeOrNotify(
                    context,
                    widget.onOpenNotifications,
                    'الإشعارات',
                  ),
                ),
                _AccountOptionTile(
                  icon: Icons.settings_outlined,
                  title: 'إعدادات التطبيق',
                  subtitle: 'إدارة تفضيلات الحساب والتطبيق',
                  onTap: () => _executeOrNotify(
                    context,
                    widget.onOpenSettings,
                    'إعدادات التطبيق',
                  ),
                ),
                _AccountOptionTile(
                  icon: Icons.security_outlined,
                  title: 'الأمان والحماية',
                  subtitle: 'إدارة كلمة المرور والخصوصية',
                  onTap: () => _showComingSoon(context, 'الأمان والحماية'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            _LogoutButton(
              onPressed: () =>
                  _executeOrNotify(context, widget.onLogout, 'تسجيل الخروج'),
            ),
          ],
        ),
      ),
    );
  }

  // Keep the original orders route and refresh behavior in one place.
  void _openAttendanceKioskById(String businessId) {
    final uri = Uri(
      path: RouteNames.attendanceKiosk,
      queryParameters: {'businessId': businessId},
    );
    GoRouter.of(context).push<void>(uri.toString());
  }

  void _openAttendanceManagementById(
    String businessId, {
    String tab = 'history',
  }) {
    final uri = Uri(
      path: RouteNames.attendanceManagement,
      queryParameters: {'businessId': businessId, 'tab': tab},
    );
    GoRouter.of(context).push<void>(uri.toString());
  }

  Future<void> _openReceivedOrders(BusinessEntity business) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ReceivedOrdersPage(businessId: business.id),
      ),
    );

    if (!mounted) return;

    await ref
        .read(receivedOrdersControllerProvider(business.id))
        .loadReceivedOrders();
  }

  Future<void> _openAddProduct(BusinessEntity business) async {
    await Navigator.of(context).push<Object?>(
      MaterialPageRoute<Object?>(
        builder: (_) => AddProductPage(
          supplierId: business.id,
          supplierName: business.name,
        ),
      ),
    );

    if (!mounted) {
      return;
    }

    ref.invalidate(supplierManagedProductsProvider(business.id));
  }

  Future<void> _openProduct(
    ProductEntity product,
    BusinessEntity business,
  ) async {
    await Navigator.of(context).push<Object?>(
      MaterialPageRoute<Object?>(
        builder: (_) => ProductDetailsPage(
          product: product,
          managedBusinessId: business.id,
        ),
      ),
    );

    if (!mounted) {
      return;
    }

    ref.invalidate(supplierManagedProductsProvider(business.id));
  }

  void _executeOrNotify(
    BuildContext context,
    VoidCallback? action,
    String featureName,
  ) {
    if (action != null) {
      action();
      return;
    }

    _showComingSoon(context, featureName);
  }

  void _showComingSoon(BuildContext context, String featureName) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('$featureName ستتوفر قريبًا.'),
        ),
      );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.displayName,
    this.username,
    required this.businessName,
    required this.onEdit,
  });

  final String displayName;
  final String? username;
  final String businessName;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final initial = displayName.trim().isEmpty
        ? 'ط'
        : displayName.trim().characters.first;
    final cleanUsername = username?.trim();

    return Row(
      children: [
        _ProfileAvatar(initial: initial, diameter: 56),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                displayName,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.titleLarge.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: AppFontWeights.bold,
                ),
              ),
              const SizedBox(height: AppSpacing.micro),
              Text(
                businessName,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
              if (cleanUsername != null && cleanUsername.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.micro),
                Text(
                  '@$cleanUsername',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ],
          ),
        ),
        ProfileEditIconButton(onPressed: onEdit),
      ],
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({required this.initial, this.diameter = 56});

  final String initial;
  final double diameter;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: diameter,
      height: diameter,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.secondary,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Text(
        initial,
        style: AppTextStyles.headlineMedium.copyWith(
          color: AppColors.onSecondary,
          fontWeight: AppFontWeights.bold,
        ),
      ),
    );
  }
}

class _SupplierProfileHeader extends StatelessWidget {
  const _SupplierProfileHeader({
    required this.business,
    required this.productCount,
    required this.availableCount,
    required this.orderCount,
    this.accountDisplayName,
    this.accountUsername,
    this.onEdit,
  });

  final BusinessEntity business;
  final int productCount;
  final int availableCount;
  final int? orderCount;
  final String? accountDisplayName;
  final String? accountUsername;

  /// Shown as an icon-only edit action; null for the public store view.
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final description = business.description?.trim();
    final location = business.location?.trim();
    final normalized = business.name.trim();
    final initial = normalized.isEmpty ? 'م' : normalized.characters.first;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _ProfileAvatar(initial: initial, diameter: 56),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    business.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.titleLarge.copyWith(
                      fontWeight: AppFontWeights.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if ((accountUsername?.trim().isNotEmpty ?? false) ||
                      (accountDisplayName?.trim().isNotEmpty ?? false)) ...[
                    const SizedBox(height: AppSpacing.micro),
                    Text(
                      [
                        if (accountDisplayName?.trim().isNotEmpty ?? false)
                          accountDisplayName!.trim(),
                        if (accountUsername?.trim().isNotEmpty ?? false)
                          '@${accountUsername!.trim()}',
                      ].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (onEdit != null) ProfileEditIconButton(onPressed: onEdit!),
          ],
        ),
        if (description != null && description.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          Text(
            description,
            style: AppTextStyles.bodyMedium.copyWith(
              height: 1.5,
              color: AppColors.textPrimary,
            ),
          ),
        ],
        if (location != null && location.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              const Icon(
                Icons.place_outlined,
                size: 16,
                color: AppColors.textMuted,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  location,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        if (business.hasBusinessHours && business.isOpen != null) ...[
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: _BusinessOpenStatusBadge(isOpen: business.isOpen!),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        Row(
          children: [
            Expanded(
              child: _ProfileStatTile(
                label: 'المتابعين',
                value: '${business.followersCount ?? 0}',
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _ProfileStatTile(label: 'المنتجات', value: '$productCount'),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _ProfileStatTile(
                label: 'المتاحة',
                value: '$availableCount',
              ),
            ),
            if (orderCount != null) ...[
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _ProfileStatTile(label: 'الطلبات', value: '$orderCount'),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _BusinessOpenStatusBadge extends StatelessWidget {
  const _BusinessOpenStatusBadge({required this.isOpen});

  final bool isOpen;

  @override
  Widget build(BuildContext context) {
    final color = isOpen ? AppColors.successStrong : AppColors.errorStrong;
    final label = isOpen ? 'مفتوح الآن' : 'مغلق الآن';

    return Container(
      key: const ValueKey<String>('account-business-open-status'),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.smPlus,
        vertical: AppSpacing.micro,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 8, color: color),
          const SizedBox(width: AppSpacing.xs),
          Text(
            label,
            style: AppTextStyles.labelSmall.copyWith(
              color: color,
              fontWeight: AppFontWeights.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileStatTile extends StatelessWidget {
  const _ProfileStatTile({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.smPlus,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            maxLines: 1,
            style: AppTextStyles.titleMedium.copyWith(
              fontWeight: AppFontWeights.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.micro),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.labelSmall.copyWith(
              color: AppColors.textMuted,
              fontWeight: AppFontWeights.semiBold,
            ),
          ),
        ],
      ),
    );
  }
}

class _SupplierProfileActions extends StatelessWidget {
  const _SupplierProfileActions({
    required this.onAddProduct,
    required this.onOrders,
  });
  final VoidCallback onAddProduct;
  final VoidCallback onOrders;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: FilledButton.icon(
            onPressed: onAddProduct,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.onPrimary,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.button),
              ),
            ),
            icon: const Icon(Icons.add_rounded, size: 20),
            label: Text(
              'إضافة منتج',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.button.copyWith(color: AppColors.onPrimary),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.smPlus),
        Expanded(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.surfaceElevated,
              borderRadius: BorderRadius.circular(AppRadius.button),
              boxShadow: AppShadows.card,
            ),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(AppRadius.button),
              child: InkWell(
                onTap: onOrders,
                borderRadius: BorderRadius.circular(AppRadius.button),
                child: SizedBox(
                  height: 48,
                  child: Center(
                    child: Text(
                      'الطلبات المستلمة',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.button.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SupplierContentTabs extends StatelessWidget {
  const _SupplierContentTabs({
    required this.products,
    required this.orders,
    required this.onOpenProduct,
    required this.onOpenOrder,
    required this.onAddProduct,
    required this.onRefreshProducts,
    required this.onRefreshOrders,
    required this.onAdvanceOrder,
  });

  final List<ProductEntity> products;
  final List<ReceivedOrderEntity> orders;
  final Future<void> Function(ProductEntity) onOpenProduct;
  final Future<void> Function() onOpenOrder;
  final VoidCallback onAddProduct;
  final Future<void> Function() onRefreshProducts;
  final Future<void> Function() onRefreshOrders;
  final Future<void> Function(ReceivedOrderEntity) onAdvanceOrder;

  @override
  Widget build(BuildContext context) {
    final productHeight = products.isEmpty
        ? 300.0
        : ((products.length / 3).ceil() * 160.0) + 24.0;

    final orderHeight = orders.isEmpty ? 260.0 : (orders.length * 170.0) + 24.0;

    final tabHeight = productHeight > orderHeight ? productHeight : orderHeight;

    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          Container(
            height: 48,
            padding: const EdgeInsets.all(AppSpacing.xs),
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted,
              borderRadius: BorderRadius.circular(AppRadius.tab),
            ),
            child: TabBar(
              tabs: const [
                Tab(text: 'المنتجات'),
                Tab(text: 'العرض'),
                Tab(text: 'الطلبات'),
              ],
              indicatorSize: TabBarIndicatorSize.tab,
              indicator: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(AppRadius.md),
                boxShadow: AppShadows.button,
              ),
              labelColor: AppColors.textPrimary,
              labelStyle: AppTextStyles.labelLarge,
              unselectedLabelColor: AppColors.textMuted,
              unselectedLabelStyle: AppTextStyles.labelLarge.copyWith(
                fontWeight: AppFontWeights.medium,
              ),
              dividerColor: Colors.transparent,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            height: tabHeight,
            child: TabBarView(
              children: [
                _ManagedGrid(
                  products: products,
                  onOpenProduct: onOpenProduct,
                  onAddProduct: onAddProduct,
                  onRefresh: onRefreshProducts,
                ),
                _ProductShowcase(
                  products: products,
                  onOpenProduct: onOpenProduct,
                  onAddProduct: onAddProduct,
                  onRefresh: onRefreshProducts,
                ),
                _OrdersTab(
                  orders: orders,
                  onOpenOrder: onOpenOrder,
                  onAdvanceOrder: onAdvanceOrder,
                  onRefresh: onRefreshOrders,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OrdersTab extends StatelessWidget {
  const _OrdersTab({
    required this.orders,
    required this.onOpenOrder,
    required this.onAdvanceOrder,
    required this.onRefresh,
  });

  final List<ReceivedOrderEntity> orders;
  final Future<void> Function() onOpenOrder;
  final Future<void> Function(ReceivedOrderEntity) onAdvanceOrder;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty) {
      return RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.xl),
          children: const [
            SizedBox(height: 24),
            Icon(
              Icons.receipt_long_outlined,
              size: 56,
              color: AppColors.textHint,
            ),
            SizedBox(height: 14),
            Text('لا توجد طلبات مستلمة حاليًا', textAlign: TextAlign.center),
            SizedBox(height: 6),
            Text(
              'ستظهر طلبات هذا النشاط هنا فور وصولها.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.md),
        itemCount: orders.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final order = orders[index];

          return _OrderSummaryCard(
            order: order,
            onAdvance: () => onAdvanceOrder(order),
            onOpen: onOpenOrder,
          );
        },
      ),
    );
  }
}

class _OrderSummaryCard extends StatelessWidget {
  const _OrderSummaryCard({
    required this.order,
    required this.onAdvance,
    required this.onOpen,
  });

  final ReceivedOrderEntity order;
  final Future<void> Function() onAdvance;
  final Future<void> Function() onOpen;

  @override
  Widget build(BuildContext context) {
    final statusLabel = _orderFulfillmentLabel(order);
    final nextStatusLabel = _nextFulfillmentLabel(order);

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.mdPlus),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: OrderReferenceNumber(orderNumber: order.orderNumber),
              ),
              AppStatusBadge(label: statusLabel, tone: AppStatusTone.primary),
            ],
          ),
          if (order.createdAt != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 16,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 6),
                Text(
                  _formatOrderDate(order.createdAt!),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(
                Icons.shopping_bag_outlined,
                size: 16,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 6),
              Text(
                '${order.items.length} عنصر',
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: AppColors.textPrimary),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onOpen,
                  icon: const Icon(Icons.visibility_outlined),
                  label: const Text('عرض الطلب'),
                ),
              ),
              if (nextStatusLabel != null) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: onAdvance,
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: Text(nextStatusLabel),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

String _orderFulfillmentLabel(ReceivedOrderEntity order) {
  final status = order.fulfillmentStatus;

  if (status == null) {
    return 'بانتظار الرد';
  }

  return switch (status) {
    ReceivedOrderFulfillmentStatus.confirmed => 'مؤكد',
    ReceivedOrderFulfillmentStatus.preparing => 'قيد التجهيز',
    ReceivedOrderFulfillmentStatus.readyForDelivery => 'جاهز للتسليم',
    ReceivedOrderFulfillmentStatus.outForDelivery => 'خارج للتوصيل',
    ReceivedOrderFulfillmentStatus.delivered => 'مكتمل',
  };
}

String? _nextFulfillmentLabel(ReceivedOrderEntity order) {
  final next = order.nextFulfillmentStatus;

  if (next == null) {
    return null;
  }

  return switch (next) {
    ReceivedOrderFulfillmentStatus.confirmed => 'قبول الطلب',
    ReceivedOrderFulfillmentStatus.preparing => 'بدء التجهيز',
    ReceivedOrderFulfillmentStatus.readyForDelivery => 'تجهيز الطلب',
    ReceivedOrderFulfillmentStatus.outForDelivery => 'تسليم الطلب',
    ReceivedOrderFulfillmentStatus.delivered => 'تم التسليم',
  };
}

String _formatOrderDate(DateTime value) {
  final day = value.day.toString().padLeft(2, '0');
  final month = value.month.toString().padLeft(2, '0');
  final year = value.year;
  final hour = value.hour.toString().padLeft(2, '0');
  final minute = value.minute.toString().padLeft(2, '0');

  return '$day/$month/$year - $hour:$minute';
}

class _ManagedGrid extends StatelessWidget {
  const _ManagedGrid({
    required this.products,
    required this.onOpenProduct,
    required this.onAddProduct,
    required this.onRefresh,
  });

  final List<ProductEntity> products;
  final Future<void> Function(ProductEntity) onOpenProduct;
  final Future<void> Function() onRefresh;
  final VoidCallback onAddProduct;

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => onRefresh(),
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          children: [
            const Icon(
              Icons.inventory_2_outlined,
              size: 64,
              color: AppColors.textHint,
            ),
            const SizedBox(height: 16),
            const Text(
              'لا توجد منتجات في هذا النشاط',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'ابدأ بإضافة أول منتج لعرضه في ملفك التجاري.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: onAddProduct,
              icon: const Icon(Icons.add_rounded),
              label: const Text('إضافة منتج'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => onRefresh(),
      child: GridView.builder(
        padding: const EdgeInsets.fromLTRB(
          0,
          AppSpacing.smPlus,
          0,
          AppSpacing.md,
        ),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: AppSpacing.xs,
          mainAxisSpacing: AppSpacing.xs,
          childAspectRatio: 0.9,
        ),
        itemCount: products.length,
        itemBuilder: (context, index) {
          final product = products[index];
          return _ProductGridTile(
            product: product,
            onTap: () => onOpenProduct(product),
          );
        },
      ),
    );
  }
}

class _ProductShowcase extends StatelessWidget {
  const _ProductShowcase({
    required this.products,
    required this.onOpenProduct,
    required this.onAddProduct,
    required this.onRefresh,
  });

  final List<ProductEntity> products;
  final Future<void> Function(ProductEntity) onOpenProduct;
  final Future<void> Function() onRefresh;
  final VoidCallback onAddProduct;

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => onRefresh(),
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          children: [
            const Icon(
              Icons.view_agenda_rounded,
              size: 64,
              color: AppColors.textHint,
            ),
            const SizedBox(height: 16),
            const Text('لا توجد عناصر للعرض بعد', textAlign: TextAlign.center),
            const SizedBox(height: 8),
            const Text(
              'أضف منتجًا ليظهر في هذا العرض.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: onAddProduct,
              icon: const Icon(Icons.add_rounded),
              label: const Text('إضافة منتج'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => onRefresh(),
      child: ListView.separated(
        padding: const EdgeInsets.all(AppSpacing.md),
        itemCount: products.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final product = products[index];
          return _ShowcaseCard(
            product: product,
            onTap: () => onOpenProduct(product),
          );
        },
      ),
    );
  }
}

class _ProductGridTile extends StatelessWidget {
  const _ProductGridTile({required this.product, required this.onTap});

  final ProductEntity product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: '${product.name}، ${product.price.toStringAsFixed(0)} ريال يمني',
      child: Material(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ProductImage(imageUrl: product.displayImagePath),
              // Keep name and price readable over diverse product images.
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: const [0.35, 1],
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.72),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              PositionedDirectional(
                start: 7,
                end: 7,
                bottom: 7,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: AppFontWeights.extraBold,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${product.price.toStringAsFixed(0)} ر.ي',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: AppFontWeights.bold,
                      ),
                    ),
                  ],
                ),
              ),
              if (!product.isAvailable)
                PositionedDirectional(
                  start: 5,
                  top: 5,
                  child: _StatusBadge(
                    label: 'غير متاح',
                    color: colors.surface,
                    textColor: colors.onSurface,
                  ),
                ),
              if (product.needsSync)
                PositionedDirectional(
                  end: 5,
                  top: 5,
                  child: _StatusBadge(
                    label: _syncLabel(product),
                    color: product.syncStatus == ProductSyncStatus.failed
                        ? colors.error
                        : AppColors.warning,
                    textColor: Colors.white,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShowcaseCard extends StatelessWidget {
  const _ShowcaseCard({required this.product, required this.onTap});

  final ProductEntity product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hasDiscount = product.discount > 0;

    return AppCard(
      onTap: onTap,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 200,
            width: double.infinity,
            child: Stack(
              children: [
                Positioned.fill(
                  child: ProductImage(imageUrl: product.displayImagePath),
                ),
                if (!product.isAvailable)
                  PositionedDirectional(
                    start: 12,
                    top: 12,
                    child: _StatusBadge(
                      label: 'غير متاح',
                      color: AppColors.background,
                      textColor: AppColors.textPrimary,
                    ),
                  ),
                if (product.needsSync)
                  PositionedDirectional(
                    end: 12,
                    top: 12,
                    child: _StatusBadge(
                      label: _syncLabel(product),
                      color: product.syncStatus == ProductSyncStatus.failed
                          ? AppColors.error
                          : AppColors.warning,
                      textColor: Colors.white,
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: AppFontWeights.extraBold,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      '${product.price.toStringAsFixed(0)} ر.ي',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.primary,
                        fontWeight: AppFontWeights.extraBold,
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (hasDiscount)
                      Text(
                        '${product.discount.toStringAsFixed(0)}٪ خصم',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: AppColors.primary,
                          fontWeight: AppFontWeights.bold,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  product.isAvailable ? 'متاح الآن' : 'غير متاح حاليًا',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: product.isAvailable
                        ? AppColors.primary
                        : AppColors.textSecondary,
                    fontWeight: AppFontWeights.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({
    required this.label,
    required this.color,
    required this.textColor,
  });

  final String label;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return AppStatusBadge(
      label: label,
      foregroundColor: textColor,
      backgroundColor: color,
      compact: true,
    );
  }
}

String _syncLabel(ProductEntity product) {
  switch (product.syncStatus) {
    case ProductSyncStatus.pendingCreate:
    case ProductSyncStatus.pendingUpdate:
      return 'بانتظار المزامنة';
    case ProductSyncStatus.pendingDelete:
      return 'بانتظار الحذف';
    case ProductSyncStatus.failed:
      return 'تعذر التحديث';
    case ProductSyncStatus.synced:
      return 'مزامنة';
  }
}

class _AccountSection extends StatelessWidget {
  const _AccountSection({
    super.key,
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(start: AppSpacing.xs),
          child: Text(
            title,
            style: AppTextStyles.titleLarge.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.smPlus),
        AppCard(
          padding: EdgeInsets.zero,
          color: AppColors.surfaceElevated,
          radius: AppRadius.card,
          shadows: AppShadows.card,
          child: Column(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0)
                  const Divider(
                    height: 1,
                    thickness: 0.8,
                    indent: 60,
                    color: AppColors.divider,
                  ),
                children[i],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _AccountOptionTile extends StatelessWidget {
  const _AccountOptionTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.showArrow = true,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final bool showArrow;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.mdPlus,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.surfaceSubtle,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Icon(icon, size: 20, color: AppColors.textPrimary),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.titleSmall.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: AppFontWeights.bold,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.micro),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            if (showArrow)
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: AppColors.textMuted,
              ),
          ],
        ),
      ),
    );
  }
}

class _LogoutButton extends StatelessWidget {
  const _LogoutButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.errorStrong,
        minimumSize: const Size.fromHeight(48),
      ),
      onPressed: onPressed,
      icon: const Icon(Icons.logout_rounded),
      label: Text(
        'تسجيل الخروج',
        style: AppTextStyles.button.copyWith(color: AppColors.errorStrong),
      ),
    );
  }
}

class _AccountTopHeader extends StatelessWidget {
  const _AccountTopHeader({
    required this.onNotifications,
    required this.menuItems,
    required this.onMenuSelected,
  });

  final VoidCallback onNotifications;
  final List<PopupMenuEntry<String>> menuItems;
  final ValueChanged<String> onMenuSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            'حسابي',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.headlineLarge.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
        ),
        _HeaderCircleButton(
          child: IconButton(
            tooltip: 'الإشعارات',
            onPressed: onNotifications,
            constraints: const BoxConstraints.tightFor(width: 44, height: 44),
            padding: EdgeInsets.zero,
            icon: const Icon(
              Icons.notifications_none_rounded,
              color: AppColors.textPrimary,
              size: 22,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        _HeaderCircleButton(
          child: PopupMenuButton<String>(
            tooltip: 'خيارات الحساب',
            padding: EdgeInsets.zero,
            icon: const Icon(
              Icons.more_horiz_rounded,
              color: AppColors.textPrimary,
              size: 22,
            ),
            onSelected: onMenuSelected,
            itemBuilder: (context) => menuItems,
          ),
        ),
      ],
    );
  }
}

class _HeaderCircleButton extends StatelessWidget {
  const _HeaderCircleButton({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: const BoxDecoration(
        color: AppColors.surfaceElevated,
        shape: BoxShape.circle,
        boxShadow: AppShadows.iconBadge,
      ),
      alignment: Alignment.center,
      child: child,
    );
  }
}

class _AccountShortcutItem {
  const _AccountShortcutItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
}

class _AccountQuickShortcuts extends StatelessWidget {
  const _AccountQuickShortcuts({required this.items});

  final List<_AccountShortcutItem> items;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(width: AppSpacing.smPlus),
          Expanded(
            child: AppCard(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.md,
              ),
              color: AppColors.surfaceElevated,
              radius: AppRadius.card,
              shadows: AppShadows.card,
              onTap: items[i].onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 72),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceSubtle,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: Icon(
                        items[i].icon,
                        size: 20,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      items[i].label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.labelMedium.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: AppFontWeights.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Customer-facing presentation of another business account.
/// Never loads owner-only profile, settings or received orders.
class _PublicStoreAccountView extends ConsumerWidget {
  const _PublicStoreAccountView({required this.store});

  final SupplierCandidateEntity store;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final discovery = ref.watch(productDiscoveryProvider);
    final follow = ref.watch(supplierFollowProvider(store.id));
    final allProducts = discovery.loadedDiscoveryProducts;

    final products = allProducts
        .where((product) => product.supplierId == store.id)
        .toList(growable: false);

    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      key: const ValueKey<String>('public-store-account-page'),
      backgroundColor: colors.surface,
      appBar: AppBar(
        title: Text(store.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
        surfaceTintColor: Colors.transparent,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _SupplierProfileHeader(
                    business: BusinessEntity(id: store.id, name: store.name),
                    productCount: products.length,
                    availableCount: products
                        .where((product) => product.isAvailable)
                        .length,
                    orderCount: null,
                  ),
                  const SizedBox(height: 12),
                  FilledButton.tonalIcon(
                    key: const ValueKey<String>('public-store-follow'),
                    onPressed: follow.canToggle
                        ? () async {
                            await follow.toggle();
                            if (!context.mounted) return;

                            final error = follow.errorMessage;
                            if (error != null) {
                              ScaffoldMessenger.of(
                                context,
                              ).showSnackBar(SnackBar(content: Text(error)));
                            }
                          }
                        : null,
                    icon: follow.isLoading || follow.isUpdating
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(
                            follow.isFollowing == true
                                ? Icons.check_circle_outline
                                : Icons.person_add_alt_1_outlined,
                          ),
                    label: Text(
                      follow.isFollowing == true
                          ? 'تتم المتابعة'
                          : 'متابعة المتجر',
                    ),
                  ),
                  if (follow.errorMessage != null)
                    TextButton(
                      onPressed: follow.loadStatus,
                      child: const Text('إعادة التحقق من المتابعة'),
                    ),
                  const SizedBox(height: 18),
                  Text(
                    'منتجات المتجر',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: AppFontWeights.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'المعروض حاليًا من الكتالوج المحمل، وليس بالضرورة جميع المنتجات.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: discovery.state.isLoading && allProducts.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : products.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.xl),
                        child: Text(
                          discovery.state.errorMessage != null
                              ? 'تعذر تحميل منتجات الكتالوج.'
                              : 'لا توجد منتجات لهذا المتجر ضمن الكتالوج المحمل.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  : ProductGrid(products: products),
            ),
          ],
        ),
      ),
    );
  }
}
