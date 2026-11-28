import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../domain/entities/business_entity.dart';
import '../../domain/entities/business_profile_update.dart';
import '../providers/business_profile_provider.dart';
import '../providers/business_provider.dart';

final class BusinessProfileEditPage extends ConsumerStatefulWidget {
  const BusinessProfileEditPage({required this.business, super.key});

  final BusinessEntity business;

  @override
  ConsumerState<BusinessProfileEditPage> createState() =>
      _BusinessProfileEditPageState();
}

final class _BusinessProfileEditPageState
    extends ConsumerState<BusinessProfileEditPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _legalNameController;
  late final TextEditingController _descriptionController;

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(text: widget.business.name);

    _legalNameController = TextEditingController(
      text: widget.business.legalName ?? '',
    );

    _descriptionController = TextEditingController(
      text: widget.business.description ?? '',
    );

    _nameController.addListener(_onChanged);
    _legalNameController.addListener(_onChanged);
    _descriptionController.addListener(_onChanged);
  }

  @override
  void dispose() {
    _nameController
      ..removeListener(_onChanged)
      ..dispose();

    _legalNameController
      ..removeListener(_onChanged)
      ..dispose();

    _descriptionController
      ..removeListener(_onChanged)
      ..dispose();

    super.dispose();
  }

  void _onChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  String? _nullableTrimmed(String value) {
    final normalized = value.trim();

    return normalized.isEmpty ? null : normalized;
  }

  BusinessProfileUpdate _buildUpdate() {
    final current = widget.business;

    final name = _nameController.text.trim();

    final legalName = _nullableTrimmed(_legalNameController.text);

    final description = _nullableTrimmed(_descriptionController.text);

    return BusinessProfileUpdate(
      name: name == current.name ? null : name,
      legalName: legalName == current.legalName
          ? const PatchField<String>.absent()
          : PatchField<String>.present(legalName),
      description: description == current.description
          ? const PatchField<String>.absent()
          : PatchField<String>.present(description),
    );
  }

  bool get _hasChanges => !_buildUpdate().isEmpty;

  String? _validateName(String? value) {
    final normalized = value?.trim() ?? '';

    if (normalized.length < 2) {
      return 'اسم النشاط يجب أن يكون حرفين على الأقل';
    }

    if (normalized.length > 200) {
      return 'اسم النشاط يجب ألا يتجاوز 200 حرف';
    }

    return null;
  }

  String? _validateLegalName(String? value) {
    if ((value?.trim().length ?? 0) > 250) {
      return 'الاسم القانوني يجب ألا يتجاوز 250 حرفًا';
    }

    return null;
  }

  String? _validateDescription(String? value) {
    if ((value?.trim().length ?? 0) > 5000) {
      return 'الوصف يجب ألا يتجاوز 5000 حرف';
    }

    return null;
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final update = _buildUpdate();

    if (update.isEmpty) {
      return;
    }

    final controller = ref.read(
      businessProfileControllerProvider(widget.business),
    );

    final updated = await controller.save(update);

    if (!mounted || updated == null) {
      return;
    }

    ref.read(businessControllerProvider).replaceBusiness(updated);

    Navigator.of(context).pop<BusinessEntity>(updated);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final profileController = ref.watch(
      businessProfileControllerProvider(widget.business),
    );

    final state = profileController.state;

    return PopScope(
      canPop: !state.isSaving,
      child: Scaffold(
        appBar: AppBar(title: const Text('بيانات النشاط'), centerTitle: true),
        body: SafeArea(
          top: false,
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.xl,
              ),
              children: [
                AppCard(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          Icons.storefront_outlined,
                          color: colors.primary,
                        ),
                        title: const Text('الهوية الأساسية'),
                        subtitle: const Text(
                          'هذه البيانات تعرّف نشاطك داخل طلبيتك.',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      AppTextField(
                        key: const ValueKey<String>('business-profile-name'),
                        controller: _nameController,
                        enabled: !state.isSaving,
                        maxLength: 200,
                        textInputAction: TextInputAction.next,
                        validator: _validateName,
                        labelText: 'اسم النشاط',
                        hintText: 'مثال: مؤسسة طلبيتك التجارية',
                        prefixIcon: const Icon(Icons.store_outlined),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppTextField(
                        key: const ValueKey<String>(
                          'business-profile-legal-name',
                        ),
                        controller: _legalNameController,
                        enabled: !state.isSaving,
                        maxLength: 250,
                        textInputAction: TextInputAction.next,
                        validator: _validateLegalName,
                        labelText: 'الاسم القانوني',
                        hintText: 'اختياري — كما يظهر في السجل التجاري',
                        prefixIcon: const Icon(Icons.badge_outlined),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppTextField(
                        key: const ValueKey<String>(
                          'business-profile-description',
                        ),
                        controller: _descriptionController,
                        enabled: !state.isSaving,
                        maxLength: 5000,
                        minLines: 2,
                        maxLines: 8,
                        validator: _validateDescription,
                        labelText: 'وصف النشاط',
                        hintText: 'عرّف العملاء بنشاطك ومنتجاتك وخدماتك',
                        alignLabelWithHint: true,
                        prefixIcon: const Icon(Icons.notes_rounded),
                      ),
                    ],
                  ),
                ),
                if (state.errorMessage != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  AppCard(
                    color: colors.errorContainer,
                    shadows: null,
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Row(
                      children: [
                        Icon(
                          Icons.error_outline_rounded,
                          color: colors.onErrorContainer,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            state.errorMessage!,
                            style: TextStyle(color: colors.onErrorContainer),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          minimum: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.md,
          ),
          child: AppButton(
            key: const ValueKey<String>('business-profile-save'),
            label: 'حفظ التغييرات',
            onPressed: state.isSaving || !_hasChanges ? null : _save,
            leadingIcon: Icons.check_rounded,
            isLoading: state.isSaving,
            loadingLabel: 'جارٍ الحفظ...',
            isExpanded: true,
          ),
        ),
      ),
    );
  }
}
