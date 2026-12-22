import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:talbytk/core/theme/app_spacing.dart';
import 'package:talbytk/core/widgets/app_card.dart';
import 'package:talbytk/core/widgets/app_text_field.dart';

import '../../domain/entities/business_location_entity.dart';
import '../../domain/entities/selected_location.dart';
import '../../domain/entities/yemen_governorates.dart';
import '../providers/business_location_providers.dart';
import 'map_location_picker_page.dart';

/// Displays, updates, shares, and launches directions for a business's
/// primary location (WhatsApp Business-style location card).
final class BusinessLocationPage extends ConsumerStatefulWidget {
  const BusinessLocationPage({
    required this.businessId,
    required this.businessName,
    super.key,
  });

  final String businessId;
  final String businessName;

  @override
  ConsumerState<BusinessLocationPage> createState() =>
      _BusinessLocationPageState();
}

final class _BusinessLocationPageState
    extends ConsumerState<BusinessLocationPage> {
  final _notesController = TextEditingController();
  final _manualLocalityController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  BusinessLocationEntity? _location;
  SelectedLocation? _pendingSelection;
  String? _manualGovernorate;

  bool _loading = true;
  bool _saving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    Future.microtask(_loadLocation);
  }

  @override
  void dispose() {
    _notesController.dispose();
    _manualLocalityController.dispose();
    super.dispose();
  }

  Future<void> _loadLocation() async {
    setState(() {
      _loading = true;
      _errorMessage = null;
    });

    try {
      final location = await ref
          .read(businessLocationRepositoryProvider)
          .fetchPrimaryLocation(widget.businessId);
      if (!mounted) {
        return;
      }
      setState(() {
        _location = location;
        _notesController.text = location?.addressNotes ?? '';
        _loading = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _loading = false;
        _errorMessage = 'تعذر جلب موقع النشاط. تحقق من الاتصال وحاول مرة أخرى.';
      });
    }
  }

  Future<void> _pickOnMap() async {
    final initial =
        _pendingSelection ?? _location?.toSelectedLocation();
    final result = await Navigator.of(context).push<SelectedLocation>(
      MaterialPageRoute<SelectedLocation>(
        builder: (_) => MapLocationPickerPage(initialLocation: initial),
      ),
    );
    if (!mounted || result == null) {
      return;
    }
    setState(() {
      _pendingSelection = result;
      _manualGovernorate = null;
      _manualLocalityController.clear();
      _errorMessage = null;
    });
  }

  bool get _needsManualGovernorate =>
      _pendingSelection != null &&
      (_pendingSelection!.administrativeArea?.trim().isEmpty ?? true);

  bool get _needsManualLocality =>
      _pendingSelection != null &&
      ((_pendingSelection!.locality ?? _pendingSelection!.district)?.trim() ??
              '')
          .isEmpty;

  Future<void> _saveLocation() async {
    final pending = _pendingSelection;
    if (pending == null || _saving) {
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final resolvedGov =
        (pending.administrativeArea?.trim().isNotEmpty ?? false)
        ? pending.administrativeArea!.trim()
        : _manualGovernorate?.trim();
    final resolvedLocality =
        ((pending.locality ?? pending.district)?.trim().isNotEmpty ?? false)
        ? (pending.locality ?? pending.district)!.trim()
        : _manualLocalityController.text.trim();

    setState(() {
      _saving = true;
      _errorMessage = null;
    });

    try {
      final saved = await ref
          .read(businessLocationRepositoryProvider)
          .savePrimaryLocation(
            businessId: widget.businessId,
            existingLocation: _location,
            input: SaveBusinessLocationInput(
              latitude: pending.latitude,
              longitude: pending.longitude,
              countryCode: 'YE',
              administrativeArea: resolvedGov,
              locality: resolvedLocality,
              district: pending.district,
              streetAddress: pending.streetAddress,
              addressNotes: _notesController.text.trim().isEmpty
                  ? null
                  : _notesController.text.trim(),
            ),
          );
      if (!mounted) {
        return;
      }
      setState(() {
        _location = saved;
        _pendingSelection = null;
        _manualGovernorate = null;
        _manualLocalityController.clear();
        _notesController.text = saved.addressNotes ?? '';
        _saving = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم حفظ موقع النشاط بنجاح.')),
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _saving = false;
        _errorMessage = 'تعذر حفظ الموقع. حاول مرة أخرى.';
      });
    }
  }

  Future<void> _openInGoogleMaps() async {
    final url = _location?.googleMapsDirectionsUrl;
    if (url == null) {
      return;
    }
    final opened = await ref.read(openExternalMapUrlProvider)(Uri.parse(url));
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذر فتح تطبيق الخرائط على هذا الجهاز.')),
      );
    }
  }

  Future<void> _shareLocation() async {
    final location = _location;
    if (location == null || !location.hasCoordinates) {
      return;
    }
    await ref.read(shareLocationTextProvider)(
      location.buildShareMessage(widget.businessName),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final location = _location;
    final pending = _pendingSelection;

    return Scaffold(
      appBar: AppBar(title: const Text('موقع النشاط'), centerTitle: true),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_errorMessage != null) ...[
                      AppCard(
                        color: colors.errorContainer.withValues(alpha: 0.4),
                        shadows: const [],
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              _errorMessage!,
                              key: const ValueKey('business-location-error'),
                              style: TextStyle(color: colors.error),
                            ),
                            if (location == null && pending == null)
                              Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: TextButton.icon(
                                  onPressed: _loadLocation,
                                  icon: const Icon(Icons.refresh),
                                  label: const Text('إعادة المحاولة'),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],
                    AppCard(
                      key: const ValueKey('business-location-card'),
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.location_on_outlined,
                                color: colors.primary,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Text(
                                  widget.businessName,
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          if (pending != null) ...[
                            Text(
                              'الموقع الجديد المحدد (غير محفوظ بعد):',
                              style: Theme.of(context).textTheme.labelMedium
                                  ?.copyWith(color: colors.primary),
                            ),
                            const SizedBox(height: 4),
                            Text(pending.formattedSummary),
                            const SizedBox(height: 4),
                            Text(
                              '${pending.latitude.toStringAsFixed(5)}, ${pending.longitude.toStringAsFixed(5)}',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: colors.onSurfaceVariant),
                            ),
                          ] else if (location != null) ...[
                            Text(
                              location.formattedAddress,
                              key: const ValueKey('business-location-address'),
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                            if ((location.addressNotes?.trim() ?? '')
                                .isNotEmpty) ...[
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                'علامة مميزة: ${location.addressNotes!.trim()}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                            if (location.hasCoordinates) ...[
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                '${location.latitude!.toStringAsFixed(5)}, ${location.longitude!.toStringAsFixed(5)}',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: colors.onSurfaceVariant),
                              ),
                            ] else ...[
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                'لم تُحدد إحداثيات هذا النشاط على الخريطة بعد.',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: colors.error),
                              ),
                            ],
                          ] else
                            const Text('لا يوجد موقع مسجل لهذا النشاط بعد.'),
                          const SizedBox(height: AppSpacing.lg),
                          OutlinedButton.icon(
                            key: const ValueKey('business-location-pick'),
                            onPressed: _saving ? null : _pickOnMap,
                            icon: const Icon(Icons.edit_location_alt_outlined),
                            label: Text(
                              pending != null || location != null
                                  ? 'تعديل الموقع على الخريطة'
                                  : 'تحديد الموقع على الخريطة',
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (pending != null) ...[
                      const SizedBox(height: AppSpacing.md),
                      AppCard(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (_needsManualGovernorate) ...[
                              DropdownButtonFormField<String>(
                                key: ValueKey(
                                  'business-location-gov-${_manualGovernorate ?? 'empty'}',
                                ),
                                initialValue: _manualGovernorate,
                                isExpanded: true,
                                decoration: const InputDecoration(
                                  labelText: 'المحافظة (مطلوب)',
                                ),
                                items: [
                                  for (final gov in kYemenGovernorates)
                                    DropdownMenuItem(
                                      value: gov,
                                      child: Text(gov),
                                    ),
                                ],
                                onChanged: _saving
                                    ? null
                                    : (v) => setState(
                                        () => _manualGovernorate = v,
                                      ),
                                validator: (v) =>
                                    (v == null || v.trim().isEmpty)
                                    ? 'اختر المحافظة'
                                    : null,
                              ),
                              const SizedBox(height: AppSpacing.md),
                            ],
                            if (_needsManualLocality) ...[
                              AppTextField(
                                key: const ValueKey(
                                  'business-location-locality',
                                ),
                                controller: _manualLocalityController,
                                enabled: !_saving,
                                labelText: 'المدينة / المديرية (مطلوب)',
                                inputFormatters: [
                                  LengthLimitingTextInputFormatter(160),
                                ],
                                validator: (v) {
                                  final text = v?.trim() ?? '';
                                  if (text.length < 2) {
                                    return 'هذا الحقل مطلوب';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: AppSpacing.md),
                            ],
                            AppTextField(
                              key: const ValueKey('business-location-notes'),
                              controller: _notesController,
                              enabled: !_saving,
                              maxLines: 2,
                              labelText: 'علامة مميزة (اختياري)',
                              hintText: 'مثال: بجانب جامع الصالح',
                              inputFormatters: [
                                LengthLimitingTextInputFormatter(500),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.md),
                            FilledButton(
                              key: const ValueKey('business-location-save'),
                              onPressed: _saving ? null : _saveLocation,
                              child: _saving
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Text('حفظ الموقع'),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.tonalIcon(
                            key: const ValueKey('business-location-directions'),
                            onPressed: (location?.hasCoordinates ?? false)
                                ? _openInGoogleMaps
                                : null,
                            icon: const Icon(Icons.directions_outlined),
                            label: const Text('الاتجاهات'),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: FilledButton.tonalIcon(
                            key: const ValueKey('business-location-share'),
                            onPressed: (location?.hasCoordinates ?? false)
                                ? _shareLocation
                                : null,
                            icon: const Icon(Icons.share_outlined),
                            label: const Text('مشاركة الموقع'),
                          ),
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
