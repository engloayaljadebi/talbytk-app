import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:talbytk/core/theme/app_radius.dart';
import 'package:talbytk/core/theme/app_spacing.dart';
import 'package:talbytk/core/widgets/app_card.dart';
import 'package:talbytk/core/widgets/app_text_field.dart';
import 'package:talbytk/features/account/presentation/providers/account_business_approvals_provider.dart';
import 'package:talbytk/features/auth/presentation/providers/auth_providers.dart';
import 'package:talbytk/features/auth/presentation/widgets/auth_surface.dart';
import 'package:talbytk/features/location/domain/entities/selected_location.dart';
import 'package:talbytk/features/location/domain/entities/yemen_governorates.dart';
import 'package:talbytk/features/location/presentation/pages/map_location_picker_page.dart';

import '../../domain/entities/business_entity.dart';
import '../../domain/entities/create_business_params.dart';
import '../providers/business_provider.dart';

/// شاشة "أكمل نشاطك" — تعيد استخدام خطوات نوع النشاط، الفئة، والموقع
/// التي كانت سابقًا في شاشة التسجيل.
final class CompleteBusinessPage extends ConsumerStatefulWidget {
  const CompleteBusinessPage({super.key});

  @override
  ConsumerState<CompleteBusinessPage> createState() =>
      _CompleteBusinessPageState();
}

enum _AccountKind { shop, supplier }

enum _Step { kind, business, location, review }

final class _CompleteBusinessPageState
    extends ConsumerState<CompleteBusinessPage> {
  final Map<_Step, GlobalKey<FormState>> _forms = {
    for (final step in _Step.values) step: GlobalKey<FormState>(),
  };

  final _businessName = TextEditingController();
  final _locality = TextEditingController();
  final _addressNotes = TextEditingController();
  final _scrollController = ScrollController();

  SelectedLocation? _selectedLocation;
  String? _manualAdministrativeArea;
  bool _locationSelectionError = false;

  _AccountKind _kind = _AccountKind.shop;
  String? _categoryId;
  List<({String id, String name})> _categories = [];
  bool _loadingCategories = false;
  bool _categoriesLoaded = false;
  String? _categoriesError;
  int _index = 0;
  bool _createdSuccessfully = false;

  /// Server errors are hidden for a field as soon as that field is edited.
  final Set<String> _editedServerFields = <String>{};

  static const List<_Step> _steps = [
    _Step.kind,
    _Step.business,
    _Step.location,
    _Step.review,
  ];

  _Step get _step => _steps[_index];

  @override
  void initState() {
    super.initState();
    Future.microtask(_loadCategories);
  }

  @override
  void dispose() {
    _businessName.dispose();
    _locality.dispose();
    _addressNotes.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  String? _required(String? value, {int min = 2, int max = 160}) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'هذا الحقل مطلوب';
    }
    if (text.length < min || text.length > max) {
      return 'يجب أن يكون بين $min و$max حرفًا';
    }
    return null;
  }

  String? _serverError(String field) {
    if (_editedServerFields.contains(field)) {
      return null;
    }
    final errors = ref.read(businessControllerProvider).state.creationFieldErrors;
    return errors[field] ?? errors['location.$field'];
  }

  void _markServerFieldEdited(String field) {
    if (_serverError(field) != null) {
      setState(() => _editedServerFields.add(field));
    }
  }

  int _firstErrorStep(Map<String, String> errors) {
    const business = <String>{'name', 'category_ids', 'category_ids.0'};
    const location = <String>{
      'location',
      'location.name',
      'location.administrative_area',
      'location.locality',
      'location.latitude',
      'location.longitude',
      'location.district',
      'location.street_address',
      'location.address_notes',
      'administrative_area',
      'locality',
    };
    final keys = errors.keys.toSet();
    if (keys.contains('capabilities') || keys.contains('capabilities.0')) {
      return _steps.indexOf(_Step.kind);
    }
    if (keys.intersection(business).isNotEmpty) {
      return _steps.indexOf(_Step.business);
    }
    if (keys.intersection(location).isNotEmpty) {
      return _steps.indexOf(_Step.location);
    }
    return _steps.indexOf(_Step.review);
  }

  Widget _field({
    required String keyName,
    required String label,
    required TextEditingController controller,
    String? Function(String?)? validator,
    bool enabled = true,
    List<TextInputFormatter>? formatters,
    int maxLines = 1,
    String? hint,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.mdPlus),
      child: AppTextField(
        key: ValueKey('complete-business-$keyName'),
        controller: controller,
        enabled: enabled,
        onChanged: (_) => _markServerFieldEdited(keyName),
        inputFormatters: formatters,
        maxLines: maxLines,
        labelText: label,
        errorText: _serverError(keyName),
        hintText: hint,
        helperText: hint == null ? null : ' ',
        validator: (value) {
          final localError = validator == null
              ? _required(value)
              : validator(value);
          return localError ?? _serverError(keyName);
        },
      ),
    );
  }

  Widget _heading(String title, {String? note}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lgPlus),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          if (note != null) ...[
            const SizedBox(height: 6),
            Text(note, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ],
      ),
    );
  }

  Widget _typeTile(
    _AccountKind kind,
    String title,
    String subtitle,
    IconData icon,
  ) {
    final selected = _kind == kind;
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: AppCard(
        key: ValueKey('complete-business-type-${kind.name}'),
        color: selected
            ? colors.primaryContainer.withValues(alpha: 0.55)
            : colors.surface,
        shadows: const [],
        padding: const EdgeInsets.all(AppSpacing.mdPlus),
        onTap: () {
          setState(() {
            _editedServerFields.addAll(const ['capabilities', 'capabilities.0']);
            _kind = kind;
          });
          if (!_categoriesLoaded && !_loadingCategories) {
            _loadCategories();
          }
        },
        child: Row(
          children: [
            Icon(
              icon,
              size: 28,
              color: selected ? colors.primary : colors.onSurfaceVariant,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 3),
                  Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            Icon(
              selected ? Icons.check_circle : Icons.circle_outlined,
              color: selected ? colors.primary : colors.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }

  Widget _kindFields() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _heading(
        'نوع النشاط التجاري',
        note:
            'اختر متجرًا أو موردًا؛ تبقى صلاحيات النشاط بانتظار موافقة الإدارة.',
      ),
      if (_serverError('capabilities') != null ||
          _serverError('capabilities.0') != null)
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: Text(
            _serverError('capabilities') ?? _serverError('capabilities.0')!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
      _typeTile(
        _AccountKind.shop,
        'متجر',
        'تسجيل نشاط للبيع والشراء بعد الموافقة',
        Icons.storefront_outlined,
      ),
      _typeTile(
        _AccountKind.supplier,
        'مورد',
        'تسجيل نشاط لتوريد المنتجات بعد الموافقة',
        Icons.local_shipping_outlined,
      ),
    ],
  );

  Future<void> _loadCategories() async {
    if (_loadingCategories) {
      return;
    }
    setState(() {
      _loadingCategories = true;
      _categoriesError = null;
    });
    try {
      final categories = await ref
          .read(authProvider)
          .fetchRegistrationCategories();
      if (!mounted) {
        return;
      }
      setState(() {
        _categories = categories;
        _categoriesLoaded = true;
        _categoryId = categories.any((c) => c.id == _categoryId)
            ? _categoryId
            : null;
        _loadingCategories = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _loadingCategories = false;
        _categoriesError =
            'تعذر جلب فئات النشاط. تحقق من الاتصال وحاول مرة أخرى.';
      });
    }
  }

  Widget _businessFields(bool busy) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _heading(
        'بيانات النشاط التجاري',
        note: 'أدخل اسم نشاطك واختر الفئة المناسبة.',
      ),
      _field(
        keyName: 'name',
        label: 'اسم النشاط',
        controller: _businessName,
        enabled: !busy,
        validator: (v) => _required(v, min: 2, max: 200),
      ),
      if (_loadingCategories)
        const Center(child: CircularProgressIndicator())
      else if (_categoriesError != null) ...[
        Text(
          _categoriesError!,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
        TextButton.icon(
          onPressed: busy ? null : _loadCategories,
          icon: const Icon(Icons.refresh),
          label: const Text('إعادة محاولة جلب الفئات'),
        ),
      ] else if (_categories.isEmpty) ...[
        const Text('لا توجد فئات نشطة متاحة حاليًا.'),
        TextButton(
          onPressed: busy ? null : _loadCategories,
          child: const Text('تحديث الفئات'),
        ),
      ] else ...[
        DropdownButtonFormField<String>(
          key: ValueKey('complete-business-category-${_categoryId ?? 'empty'}'),
          initialValue: _categoryId,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: 'فئة النشاط (مطلوب)',
            errorText:
                _serverError('category_ids') ?? _serverError('category_ids.0'),
          ),
          items: [
            for (final category in _categories)
              DropdownMenuItem(
                value: category.id,
                child: Text(category.name, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: busy
              ? null
              : (v) => setState(() {
                  _categoryId = v;
                  _editedServerFields.addAll(
                    const ['category_ids', 'category_ids.0'],
                  );
                }),
          validator: (v) => v == null
              ? 'اختر فئة النشاط'
              : (_serverError('category_ids') ??
                    _serverError('category_ids.0')),
        ),
      ],
    ],
  );

  String? _trimmedOrNull(String? value, {required int maxLength}) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return null;
    }
    return trimmed.length <= maxLength
        ? trimmed
        : trimmed.substring(0, maxLength);
  }

  String? get _resolvedAdministrativeArea {
    final manual = _manualAdministrativeArea?.trim() ?? '';
    if (manual.isNotEmpty) {
      return manual;
    }
    final fromMap = _selectedLocation?.administrativeArea?.trim() ?? '';
    return fromMap.isNotEmpty ? fromMap : null;
  }

  String? get _resolvedLocality {
    final fromMap = _trimmedOrNull(
      _selectedLocation?.locality ?? _selectedLocation?.district,
      maxLength: 160,
    );
    if (fromMap != null) {
      return fromMap;
    }
    return _trimmedOrNull(_locality.text, maxLength: 160);
  }

  bool get _needsManualLocality =>
      _selectedLocation != null &&
      _trimmedOrNull(
            _selectedLocation!.locality ?? _selectedLocation!.district,
            maxLength: 160,
          ) ==
          null;

  Future<void> _openLocationPicker() async {
    final result = await Navigator.of(context).push<SelectedLocation>(
      MaterialPageRoute(
        builder: (_) =>
            MapLocationPickerPage(initialLocation: _selectedLocation),
      ),
    );
    if (!mounted || result == null) {
      return;
    }
    setState(() {
      _selectedLocation = result;
      _locationSelectionError = false;
      _locality.clear();
      _editedServerFields.addAll(const <String>[
        'latitude',
        'longitude',
        'country_code',
        'locality',
        'district',
        'street_address',
      ]);
    });
  }

  Widget _locationFields(bool busy) {
    final selected = _selectedLocation;
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _heading(
          'الموقع الرئيسي للنشاط',
          note: 'اختر المحافظة أولًا، ثم حدد موقع نشاطك على الخريطة وأكمل العنوان.',
        ),
        DropdownButtonFormField<String>(
          key: ValueKey(
            'complete-business-administrative_area-${_manualAdministrativeArea ?? 'empty'}',
          ),
          initialValue: kYemenGovernorates.contains(_manualAdministrativeArea)
              ? _manualAdministrativeArea
              : null,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: 'المحافظة (مطلوب)',
            prefixIcon: const Icon(Icons.location_on_outlined),
            errorText: _serverError('administrative_area'),
          ),
          items: [
            for (final governorate in kYemenGovernorates)
              DropdownMenuItem(
                value: governorate,
                child: Text(governorate, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: busy
              ? null
              : (v) => setState(() {
                  _manualAdministrativeArea = v;
                  _editedServerFields.add('administrative_area');
                }),
          validator: (v) => (v == null || v.trim().isEmpty)
              ? 'اختر المحافظة'
              : _serverError('administrative_area'),
        ),
        const SizedBox(height: AppSpacing.mdPlus),
        if (selected == null) ...[
          OutlinedButton.icon(
            key: const ValueKey('complete-business-pick-location'),
            onPressed: busy ? null : _openLocationPicker,
            icon: const Icon(Icons.map_outlined),
            label: const Text('حدد موقع نشاطك على الخريطة'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
          ),
          if (_locationSelectionError) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              'يجب تحديد موقع النشاط على الخريطة قبل المتابعة.',
              style: TextStyle(color: colors.error),
            ),
          ],
        ] else ...[
          AppCard(
            color: colors.primaryContainer.withValues(alpha: 0.35),
            shadows: const [],
            padding: const EdgeInsets.all(AppSpacing.mdPlus),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.location_on_outlined, color: colors.primary),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _resolvedAdministrativeArea != null ||
                                    _resolvedLocality != null
                                ? [
                                    ?_resolvedAdministrativeArea,
                                    if (_resolvedLocality != null &&
                                        _resolvedLocality !=
                                            _resolvedAdministrativeArea)
                                      _resolvedLocality!,
                                    if (_trimmedOrNull(
                                              selected.district,
                                              maxLength: 160,
                                            ) !=
                                            null &&
                                        selected.district!.trim() !=
                                            _resolvedLocality)
                                      selected.district!.trim(),
                                    if (_trimmedOrNull(
                                          selected.streetAddress,
                                          maxLength: 300,
                                        ) !=
                                        null)
                                      selected.streetAddress!.trim(),
                                  ].join(' - ')
                                : selected.formattedSummary,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${selected.latitude.toStringAsFixed(5)}, ${selected.longitude.toStringAsFixed(5)}',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: colors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton.icon(
                    onPressed: busy ? null : _openLocationPicker,
                    icon: const Icon(Icons.edit_location_alt_outlined),
                    label: const Text('تغيير'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.mdPlus),
          if (_needsManualLocality)
            _field(
              keyName: 'locality',
              label: 'المدينة / المديرية (مطلوب)',
              controller: _locality,
              enabled: !busy,
              formatters: [LengthLimitingTextInputFormatter(160)],
              validator: (v) => _required(v, min: 2, max: 160),
            ),
        ],
        const SizedBox(height: AppSpacing.md),
        _field(
          keyName: 'address_notes',
          label: 'علامة مميزة (اختياري)',
          controller: _addressNotes,
          enabled: !busy,
          maxLines: 2,
          hint: 'مثال: بجانب جامع الصالح أو مقابل الصيدلية',
          formatters: [LengthLimitingTextInputFormatter(500)],
          validator: (v) {
            final text = (v ?? '').trim();
            if (text.length > 500) {
              return 'العلامة المميزة لا تزيد عن 500 حرف';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _reviewItem(String title, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.compact),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 118,
          child: Text(title, style: Theme.of(context).textTheme.bodySmall),
        ),
        Expanded(child: Text(value.isEmpty ? '—' : value)),
      ],
    ),
  );

  String _categoryName() {
    for (final category in _categories) {
      if (category.id == _categoryId) {
        return category.name;
      }
    }
    return 'لم تُحدد';
  }

  Widget _reviewFields(bool busy) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _heading(
        'مراجعة بيانات النشاط',
        note: 'راجع البيانات قبل إرسال طلب اعتماد النشاط.',
      ),
      _reviewItem(
        'نوع النشاط',
        _kind == _AccountKind.shop ? 'متجر' : 'مورد',
      ),
      _reviewItem('اسم النشاط', _businessName.text.trim()),
      _reviewItem('الفئة', _categoryName()),
      _reviewItem('المحافظة', _resolvedAdministrativeArea ?? ''),
      _reviewItem('المدينة', _resolvedLocality ?? ''),
      if (_trimmedOrNull(_selectedLocation?.district, maxLength: 160) != null)
        _reviewItem('المديرية', _selectedLocation!.district!.trim()),
      _reviewItem(
        'الشارع',
        _trimmedOrNull(_selectedLocation?.streetAddress, maxLength: 300) ?? '',
      ),
      _reviewItem(
        'علامة مميزة',
        _trimmedOrNull(_addressNotes.text, maxLength: 500) ?? '',
      ),
      const SizedBox(height: 12),
      const Text(
        'سيُنشأ طلب اعتماد للنشاط، وتبقى صلاحياته التجارية بانتظار موافقة الإدارة.',
      ),
      if (busy)
        const Padding(
          padding: EdgeInsets.only(top: AppSpacing.md),
          child: LinearProgressIndicator(),
        ),
    ],
  );

  Widget _buildStep(bool busy) => switch (_step) {
    _Step.kind => _kindFields(),
    _Step.business => _businessFields(busy),
    _Step.location => _locationFields(busy),
    _Step.review => _reviewFields(busy),
  };

  void _goToStep(int nextIndex) {
    if (nextIndex < 0 || nextIndex >= _steps.length) {
      return;
    }
    setState(() => _index = nextIndex);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }
    });
  }

  Future<void> _next() async {
    if (ref.read(businessControllerProvider).state.isCreating ||
        _createdSuccessfully) {
      return;
    }
    final valid = _forms[_step]!.currentState?.validate() ?? true;
    if (!valid) {
      return;
    }
    if (_step == _Step.business &&
        (_loadingCategories ||
            _categoriesError != null ||
            _categoryId == null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اختر فئة نشاط متاحة قبل المتابعة.')),
      );
      return;
    }
    if (_step == _Step.location && _selectedLocation == null) {
      setState(() => _locationSelectionError = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('حدد موقع نشاطك على الخريطة قبل المتابعة.'),
        ),
      );
      return;
    }
    if (_index + 1 < _steps.length) {
      _goToStep(_index + 1);
    }
  }

  Future<void> _submit() async {
    final controller = ref.read(businessControllerProvider);
    if (controller.state.isCreating || _createdSuccessfully) {
      return;
    }
    if (_categoryId == null || !_categories.any((c) => c.id == _categoryId)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اختر فئة نشاط صحيحة أولًا.')),
      );
      return;
    }

    final selected = _selectedLocation;
    final params = CreateBusinessParams(
      name: _businessName.text.trim(),
      categoryId: _categoryId!,
      accountType: _kind == _AccountKind.shop ? 'shop' : 'supplier',
      locationName: 'الفرع الرئيسي',
      locationType: _kind == _AccountKind.supplier ? 'warehouse' : 'store',
      countryCode: 'YE',
      timezone: 'Asia/Aden',
      administrativeArea: _resolvedAdministrativeArea ?? '',
      locality: _resolvedLocality ?? '',
      district: _trimmedOrNull(selected?.district, maxLength: 160),
      streetAddress: _trimmedOrNull(selected?.streetAddress, maxLength: 300),
      addressNotes: _trimmedOrNull(_addressNotes.text, maxLength: 500),
      latitude: selected?.latitude,
      longitude: selected?.longitude,
    );

    FocusScope.of(context).unfocus();
    final created = await controller.createBusiness(params);
    if (!mounted) {
      return;
    }

    if (created != null) {
      _createdSuccessfully = true;
      final userId = ref.read(authProvider).state.user?.id;
      if (userId != null) {
        ref.invalidate(accountBusinessApprovalsProvider(userId));
      }
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'تم إنشاء نشاطك التجاري وإرسال طلب الاعتماد بنجاح.',
            ),
          ),
        );
      Navigator.of(context).pop<BusinessEntity>(created);
      return;
    }

    final fieldErrors = controller.state.creationFieldErrors;
    if (fieldErrors.isNotEmpty) {
      _editedServerFields.clear();
      _goToStep(_firstErrorStep(fieldErrors));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(businessControllerProvider).state;
    final busy = state.isCreating;
    final isLast = _index == _steps.length - 1;
    const titles = <_Step, String>{
      _Step.kind: 'النوع',
      _Step.business: 'النشاط',
      _Step.location: 'الموقع',
      _Step.review: 'المراجعة',
    };

    return AuthSurface(
      appBar: AppBar(title: const Text('أكمل نشاطك')),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.section,
                  AppSpacing.lg,
                  AppSpacing.section,
                  AppSpacing.sm,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'المرحلة ${_index + 1} من ${_steps.length} — ${titles[_step]}',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    const SizedBox(height: 9),
                    LinearProgressIndicator(
                      value: (_index + 1) / _steps.length,
                      borderRadius: BorderRadius.circular(AppRadius.xs),
                      minHeight: 5,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  key: const ValueKey('complete-business-scroll'),
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.section,
                    AppSpacing.mdPlus,
                    AppSpacing.section,
                    AppSpacing.section,
                  ),
                  child: Form(
                    key: _forms[_step],
                    child: AppCard(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildStep(busy),
                          if (state.creationErrorMessage != null) ...[
                            const SizedBox(height: 16),
                            AuthErrorMessage(state.creationErrorMessage!),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Row(
                  children: [
                    if (_index > 0) ...[
                      TextButton.icon(
                        onPressed: busy ? null : () => _goToStep(_index - 1),
                        icon: const Icon(Icons.arrow_forward),
                        label: const Text('السابق'),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: AuthPrimaryButton(
                        key: const ValueKey('complete-business-continue'),
                        busy: busy,
                        onPressed: isLast ? _submit : _next,
                        label: isLast ? 'إرسال طلب النشاط' : 'التالي',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
