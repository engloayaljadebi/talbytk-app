import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:talbytk/core/theme/app_spacing.dart';
import 'package:talbytk/core/theme/app_radius.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:go_router/go_router.dart';
import 'package:talbytk/core/router/route_names.dart';
import 'package:talbytk/core/widgets/app_card.dart';
import 'package:talbytk/core/widgets/app_text_field.dart';
import 'package:talbytk/features/location/domain/entities/selected_location.dart';
import 'package:talbytk/features/location/domain/entities/yemen_governorates.dart';
import 'package:talbytk/features/location/presentation/pages/map_location_picker_page.dart';

import '../providers/auth_providers.dart';
import '../widgets/auth_surface.dart';

/// Registration follows RegisterRequest.php. It never handles access tokens.
/// Only shop and supplier accounts are supported by this mobile registration screen.
final class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

enum _AccountKind { shop, supplier }

enum _Step { kind, account, business, location, review }

final class _RegisterPageState extends ConsumerState<RegisterPage> {
  static const String _deviceName = 'talbytk-flutter-app';

  final Map<_Step, GlobalKey<FormState>> _forms = {
    for (final step in _Step.values) step: GlobalKey<FormState>(),
  };

  final _username = TextEditingController();
  final _displayName = TextEditingController();
  final _contact = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  final _businessName = TextEditingController();
  final _locality = TextEditingController();
  final _addressNotes = TextEditingController();
  final _scrollController = ScrollController();

  SelectedLocation? _selectedLocation;
  String? _manualAdministrativeArea;
  bool _locationSelectionError = false;

  _AccountKind _kind = _AccountKind.shop;
  String _contactType = 'phone';
  String? _categoryId;
  List<({String id, String name})> _categories = [];
  bool _loadingCategories = false;
  bool _categoriesLoaded = false;
  String? _categoriesError;
  bool _hidePassword = true;
  bool _hideConfirmation = true;
  int _index = 0;

  /// Server errors are hidden for a field as soon as that field is edited.
  final Set<String> _editedServerFields = <String>{};

  static const List<_Step> _steps = [
    _Step.kind,
    _Step.account,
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
    for (final controller in <TextEditingController>[
      _username,
      _displayName,
      _contact,
      _password,
      _confirmation,
      _businessName,
      _locality,
      _addressNotes,
    ]) {
      controller.dispose();
    }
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

  Widget _field({
    required String keyName,
    required String label,
    required TextEditingController controller,
    String? Function(String?)? validator,
    bool enabled = true,
    TextInputType? keyboard,
    List<TextInputFormatter>? formatters,
    int maxLines = 1,
    String? hint,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.mdPlus),
      child: AppTextField(
        key: ValueKey('register-$keyName'),
        controller: controller,
        enabled: enabled,
        onChanged: (_) => _markServerFieldEdited(keyName),
        keyboardType: keyboard,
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

  String? _serverError(String field) {
    if (_editedServerFields.contains(field)) {
      return null;
    }
    return ref.read(authProvider).state.registrationFieldErrors[field];
  }

  void _markServerFieldEdited(String field) {
    if (_serverError(field) != null) {
      setState(() => _editedServerFields.add(field));
    }
  }

  int _firstErrorStep(Map<String, String> errors) {
    const account = <String>{
      'username',
      'display_name',
      'contact_type',
      'contact_value',
      'password',
      'password_confirmation',
    };
    const business = <String>{'name', 'category_id'};
    const location = <String>{
      'location_name',
      'latitude',
      'longitude',
      'country_code',
      'administrative_area',
      'locality',
      'district',
      'street_address',
      'address_notes',
    };
    final keys = errors.keys.toSet();
    if (keys.contains('account_type')) {
      return _steps.indexOf(_Step.kind);
    }
    if (keys.intersection(account).isNotEmpty) {
      return _steps.indexOf(_Step.account);
    }
    if (keys.intersection(business).isNotEmpty) {
      return _steps.indexOf(_Step.business);
    }
    if (keys.intersection(location).isNotEmpty) {
      return _steps.indexOf(_Step.location);
    }
    return _steps.indexOf(_Step.review);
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
        color: selected
            ? colors.primaryContainer.withValues(alpha: 0.55)
            : colors.surface,
        shadows: const [],
        padding: const EdgeInsets.all(AppSpacing.mdPlus),
        onTap: () {
          setState(() {
            _editedServerFields.add('account_type');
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
        'نوع الحساب التجاري',
        note:
            'اختر متجرًا أو موردًا؛ كلا النوعين يتطلب فئة نشاط وموقعًا رئيسيًا.',
      ),
      if (_serverError('account_type') != null)
        Text(
          _serverError('account_type')!,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
      _typeTile(
        _AccountKind.shop,
        'متجر',
        'تسجيل نشاط للبيع بعد الموافقة',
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

  Widget _accountFields(bool busy) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _heading(
        'بيانات الحساب',
        note:
            'أكمل جميع حقول الحساب. استخدم الحروف الإنجليزية أو الأرقام لاسم المستخدم.',
      ),
      _field(
        keyName: 'username',
        label: 'اسم المستخدم',
        controller: _username,
        enabled: !busy,
        validator: (value) =>
            RegExp(r'^[A-Za-z0-9]{3,50}$').hasMatch((value ?? '').trim())
            ? null
            : '3–50 حرفًا إنجليزيًا أو رقمًا فقط',
      ),
      _field(
        keyName: 'display_name',
        label: 'الاسم الشخصي',
        controller: _displayName,
        enabled: !busy,
        validator: (v) => _required(v, min: 2, max: 160),
      ),
      DropdownButtonFormField<String>(
        key: const ValueKey('register-contact-type'),
        initialValue: _contactType,
        decoration: InputDecoration(
          labelText: 'وسيلة الدخول الأساسية',
          errorText: _serverError('contact_type'),
        ),
        items: const [
          DropdownMenuItem(value: 'phone', child: Text('رقم هاتف')),
          DropdownMenuItem(value: 'email', child: Text('بريد إلكتروني')),
        ],
        onChanged: busy
            ? null
            : (v) {
                if (v != null) {
                  setState(() {
                    _contactType = v;
                    _contact.clear();
                    _editedServerFields.add('contact_type');
                    _editedServerFields.add('contact_value');
                  });
                }
              },
      ),
      const SizedBox(height: 14),
      _field(
        keyName: 'contact_value',
        label: _contactType == 'phone'
            ? 'رقم الجوال — 9 أرقام'
            : 'البريد الإلكتروني',
        controller: _contact,
        enabled: !busy,
        keyboard: _contactType == 'phone'
            ? TextInputType.phone
            : TextInputType.emailAddress,
        formatters: _contactType == 'phone'
            ? [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(9),
              ]
            : null,
        validator: (v) {
          final value = (v ?? '').trim();
          if (_contactType == 'phone') {
            return RegExp(r'^[0-9]{9}$').hasMatch(value)
                ? null
                : 'يجب إدخال 9 أرقام بالضبط';
          }
          return RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value) &&
                  value.length <= 320
              ? null
              : 'أدخل بريدًا إلكترونيًا صحيحًا';
        },
      ),
      Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.mdPlus),
        child: AppTextField(
          key: const ValueKey('register-password'),
          controller: _password,
          onChanged: (_) => _markServerFieldEdited('password'),
          enabled: !busy,
          obscureText: _hidePassword,
          autofillHints: const [AutofillHints.newPassword],
          labelText: 'كلمة المرور',
          errorText: _serverError('password'),
          suffixIcon: IconButton(
            tooltip: _hidePassword ? 'إظهار كلمة المرور' : 'إخفاء كلمة المرور',
            onPressed: busy
                ? null
                : () => setState(() => _hidePassword = !_hidePassword),
            icon: Icon(
              _hidePassword
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
            ),
          ),
          validator: (v) {
            final value = v ?? '';
            if (value.length < 8) {
              return 'كلمة المرور لا تقل عن 8 أحرف';
            }
            if (utf8.encode(value).length > 72) {
              return 'كلمة المرور لا تزيد عن 72 بايت';
            }
            return _serverError('password');
          },
        ),
      ),
      Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.mdPlus),
        child: AppTextField(
          key: const ValueKey('register-password-confirmation'),
          controller: _confirmation,
          onChanged: (_) => _markServerFieldEdited('password_confirmation'),
          enabled: !busy,
          obscureText: _hideConfirmation,
          autofillHints: const [AutofillHints.newPassword],
          labelText: 'تأكيد كلمة المرور',
          errorText: _serverError('password_confirmation'),
          suffixIcon: IconButton(
            tooltip: _hideConfirmation ? 'إظهار التأكيد' : 'إخفاء التأكيد',
            onPressed: busy
                ? null
                : () => setState(() => _hideConfirmation = !_hideConfirmation),
            icon: Icon(
              _hideConfirmation
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
            ),
          ),
          validator: (v) => v == _password.text
              ? _serverError('password_confirmation')
              : 'كلمتا المرور غير متطابقتين',
        ),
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
        note: 'يُسمح بفئة نهائية واحدة فقط لكل نشاط.',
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
          key: ValueKey('register-category-${_categoryId ?? 'empty'}'),
          initialValue: _categoryId,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: 'فئة النشاط (مطلوب)',
            errorText: _serverError('category_id'),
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
                  _editedServerFields.add('category_id');
                }),
          validator: (v) =>
              v == null ? 'اختر فئة النشاط' : _serverError('category_id'),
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
    final fromMap = _selectedLocation?.administrativeArea?.trim() ?? '';
    if (fromMap.isNotEmpty) {
      return fromMap;
    }
    final manual = _manualAdministrativeArea?.trim() ?? '';
    return manual.isNotEmpty ? manual : null;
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

  bool get _needsManualGovernorate =>
      _selectedLocation != null &&
      (_selectedLocation!.administrativeArea?.trim().isEmpty ?? true);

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
      // Clear previous manual values whenever the user changes the location.
      _manualAdministrativeArea = null;
      _locality.clear();
      _editedServerFields.addAll(const <String>[
        'latitude',
        'longitude',
        'country_code',
        'administrative_area',
        'locality',
        'district',
        'street_address',
      ]);
    });
  }

  List<String> _locationSummaryErrors() {
    const fields = <String>[
      'location_name',
      'country_code',
      'latitude',
      'longitude',
      'district',
      'street_address',
    ];
    final messages = <String>[];
    for (final field in fields) {
      final err = _serverError(field);
      if (err != null && err.trim().isNotEmpty) {
        messages.add(err.trim());
      }
    }
    if (!_needsManualGovernorate) {
      final govErr = _serverError('administrative_area');
      if (govErr != null && govErr.trim().isNotEmpty) {
        messages.add(govErr.trim());
      }
    }
    if (!_needsManualLocality) {
      final locErr = _serverError('locality');
      if (locErr != null && locErr.trim().isNotEmpty) {
        messages.add(locErr.trim());
      }
    }
    return messages;
  }

  Widget _locationFields(bool busy) {
    final selected = _selectedLocation;
    final colors = Theme.of(context).colorScheme;
    final serverMessages = _locationSummaryErrors();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _heading(
          'الموقع الرئيسي للنشاط',
          note: 'حدد موقع نشاطك على الخريطة ليتم استخراج العنوان تلقائياً.',
        ),
        if (selected == null) ...[
          OutlinedButton.icon(
            key: const ValueKey('register-pick-location'),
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
              key: const ValueKey('register-location-required-error'),
              style: TextStyle(color: colors.error),
            ),
          ],
        ] else ...[
          AppCard(
            key: const ValueKey('register-location-card'),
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
                            key: const ValueKey('register-location-summary'),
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
                    key: const ValueKey('register-change-location'),
                    onPressed: busy ? null : _openLocationPicker,
                    icon: const Icon(Icons.edit_location_alt_outlined),
                    label: const Text('تغيير'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.mdPlus),
          if (_needsManualGovernorate) ...[
            DropdownButtonFormField<String>(
              key: ValueKey(
                'register-administrative_area-${_manualAdministrativeArea ?? 'empty'}',
              ),
              initialValue: _manualAdministrativeArea,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: 'المحافظة (مطلوب)',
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
          ],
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
        if (serverMessages.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          for (final message in serverMessages)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                message,
                key: const ValueKey('register-location-server-error'),
                style: TextStyle(color: colors.error),
              ),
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

  Widget _reviewFields(bool busy) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _heading(
          'مراجعة البيانات',
          note: 'راجع البيانات قبل إنشاء الحساب. لا تُعرض كلمة المرور.',
        ),
        _reviewItem('نوع الحساب', switch (_kind) {
          _AccountKind.shop => 'متجر',
          _AccountKind.supplier => 'مورد',
        }),
        _reviewItem('اسم المستخدم', _username.text.trim()),
        _reviewItem('الاسم الشخصي', _displayName.text.trim()),
        _reviewItem('وسيلة الاتصال', _contact.text.trim()),
        const SizedBox(height: 16),
        _reviewItem('النشاط', _businessName.text.trim()),
        _reviewItem('الفئة', _categoryName()),
        _reviewItem('المحافظة', _resolvedAdministrativeArea ?? ''),
        _reviewItem('المدينة', _resolvedLocality ?? ''),
        if (_trimmedOrNull(_selectedLocation?.district, maxLength: 160) != null)
          _reviewItem('المديرية', _selectedLocation!.district!.trim()),
        _reviewItem(
          'الشارع',
          _trimmedOrNull(_selectedLocation?.streetAddress, maxLength: 300) ??
              '',
        ),
        _reviewItem(
          'علامة مميزة',
          _trimmedOrNull(_addressNotes.text, maxLength: 500) ?? '',
        ),
        const SizedBox(height: 12),
        const Text(
          'سيُنشأ طلب اعتماد للنشاط، وتبقى صلاحياته التجارية بانتظار قرار الإدارة.',
        ),
        if (busy)
          const Padding(
            padding: EdgeInsets.only(top: AppSpacing.md),
            child: LinearProgressIndicator(),
          ),
      ],
    );
  }

  String _categoryName() {
    for (final category in _categories) {
      if (category.id == _categoryId) {
        return category.name;
      }
    }
    return 'لم تُحدد';
  }

  Widget _buildStep(bool busy) => switch (_step) {
    _Step.kind => _kindFields(),
    _Step.account => _accountFields(busy),
    _Step.business => _businessFields(busy),
    _Step.location => _locationFields(busy),
    _Step.review => _reviewFields(busy),
  };

  Future<void> _next() async {
    if (ref.read(authProvider).state.isRegistering) {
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

  Map<String, Object?> _payload() {
    final selected = _selectedLocation;
    final latitude = selected?.latitude;
    final longitude = selected?.longitude;
    final district = _trimmedOrNull(selected?.district, maxLength: 160);
    final streetAddress = _trimmedOrNull(
      selected?.streetAddress,
      maxLength: 300,
    );
    final addressNotes = _trimmedOrNull(_addressNotes.text, maxLength: 500);

    return {
      'username': _username.text.trim(),
      'display_name': _displayName.text.trim(),
      'contact_type': _contactType,
      'contact_value': _contact.text.trim(),
      'password': _password.text,
      'password_confirmation': _confirmation.text,
      'device_name': _deviceName,
      'account_type': _kind == _AccountKind.shop ? 'shop' : 'supplier',
      'name': _businessName.text.trim(),
      'category_id': _categoryId,
      'location_name': 'الفرع الرئيسي',
      'country_code': 'YE',
      'administrative_area': _resolvedAdministrativeArea ?? '',
      'locality': _resolvedLocality ?? '',
      'latitude': ?latitude,
      'longitude': ?longitude,
      'district': ?district,
      'street_address': ?streetAddress,
      'address_notes': ?addressNotes,
    };
  }

  Future<void> _submit() async {
    if (ref.read(authProvider).state.isRegistering) {
      return;
    }
    if (_categoryId == null || !_categories.any((c) => c.id == _categoryId)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اختر فئة نشاط صحيحة أولًا.')),
      );
      return;
    }
    FocusScope.of(context).unfocus();
    final success = await ref.read(authProvider).registerFromMobile(_payload());
    if (!mounted || success) {
      return;
    }

    final fieldErrors = ref.read(authProvider).state.registrationFieldErrors;
    if (fieldErrors.isNotEmpty) {
      _editedServerFields.clear();
      _goToStep(_firstErrorStep(fieldErrors));
    }
    // Authentication state drives GoRouter on success. Validation failures
    // navigate to the earliest step containing a server-rejected field.
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(authProvider).state;
    final busy = state.isRegistering;
    final steps = _steps;
    final step = _step;
    final isLast = _index == steps.length - 1;
    const titles = <_Step, String>{
      _Step.kind: 'النوع',
      _Step.account: 'الحساب',
      _Step.business: 'النشاط',
      _Step.location: 'الموقع',
      _Step.review: 'المراجعة',
    };

    return AuthSurface(
      appBar: AppBar(title: const Text('إنشاء حساب جديد')),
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
                      'المرحلة ${_index + 1} من ${steps.length} — ${titles[step]}',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    const SizedBox(height: 9),
                    LinearProgressIndicator(
                      value: (_index + 1) / steps.length,
                      borderRadius: BorderRadius.circular(AppRadius.xs),
                      minHeight: 5,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  key: const ValueKey('register-scroll'),
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.section,
                    AppSpacing.mdPlus,
                    AppSpacing.section,
                    AppSpacing.section,
                  ),
                  child: Form(
                    key: _forms[step],
                    child: AppCard(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildStep(busy),
                          if (_step == _Step.kind)
                            TextButton(
                              onPressed: busy
                                  ? null
                                  : () {
                                      if (context.canPop()) {
                                        context.pop();
                                      } else {
                                        context.go(RouteNames.login);
                                      }
                                    },
                              child: const Text('لديك حساب؟ تسجيل الدخول'),
                            ),
                          if (state.registrationErrorMessage != null) ...[
                            const SizedBox(height: 16),
                            AuthErrorMessage(state.registrationErrorMessage!),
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
                        key: const ValueKey('register-continue'),
                        busy: busy,
                        onPressed: isLast ? _submit : _next,
                        label: isLast ? 'إنشاء الحساب' : 'التالي',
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
