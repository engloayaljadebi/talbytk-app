import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:talbytk/core/theme/app_colors.dart';
import 'package:talbytk/core/theme/app_spacing.dart';
import 'package:talbytk/core/widgets/app_bottom_sheet.dart';
import 'package:talbytk/core/widgets/app_button.dart';
import 'package:talbytk/core/widgets/app_card.dart';
import 'package:talbytk/core/widgets/app_text_field.dart';

import '../../../../core/storage/product_image_storage.dart';
import '../../data/dto/catalog_schema_dto.dart';
import '../../domain/entities/products_entity.dart';
import '../providers/products_provider.dart';

/// شاشة واحدة تُستخدم لإضافة منتج جديد أو تعديل منتج موجود.
class AddProductPage extends ConsumerStatefulWidget {
  const AddProductPage({
    super.key,
    this.product,
    this.supplierId,
    this.supplierName,
  });

  /// إذا كانت القيمة null فالصفحة في وضع الإضافة.
  /// وإذا احتوت على منتج فالصفحة في وضع التعديل.
  final ProductEntity? product;

  /// مطلوبة عند إنشاء منتج جديد، وتأتي من BusinessWorkspacePage.
  ///
  /// في وضع التعديل تُستخدم هوية المنتج الموجودة أصلًا.
  final String? supplierId;
  final String? supplierName;

  /// يحدد هل الصفحة تعدّل منتجًا موجودًا.
  bool get isEditing => product != null;

  @override
  ConsumerState<AddProductPage> createState() => _AddProductPageState();
}

class _AddProductPageState extends ConsumerState<AddProductPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _brandController = TextEditingController();
  final _priceController = TextEditingController();
  final _quantityController = TextEditingController(text: '1');
  final _descriptionController = TextEditingController();

  String? _selectedProductCategoryId;
  String? _selectedProductCategoryName;

  /// الخدمة المسؤولة عن اختيار الصورة وحفظها داخل الجهاز.
  final _imageStorage = ProductImageStorage();

  String? _selectedImagePath;

  /// يحتفظ برابط الصورة السحابية القديمة عند تعديل المنتج.
  String _remoteImageUrl = '';

  bool _isAvailable = true;
  bool _isSaving = false;
  bool _closeAfterSave = true;

  /// Stable identity of this logical create attempt.
  ///
  /// A retry after timeout reuses the same identity; only after a successful
  /// save with "keep open" enabled do we rotate to a new UUID.
  late String _createProductId;
  @override
  void initState() {
    super.initState();

    final product = widget.product;

    _createProductId = product?.id ?? const Uuid().v4();

    // في وضع الإضافة تبقى الحقول فارغة بالقيم الافتراضية.
    if (product == null) {
      return;
    }

    // في وضع التعديل نملأ الحقول تلقائيًا ببيانات المنتج الحالية.
    _nameController.text = product.name;
    _selectedProductCategoryId = product.productCategoryId;
    _selectedProductCategoryName =
        product.productCategoryName ?? product.category;
    _brandController.text = product.brand;
    _priceController.text = product.price.toString();
    _quantityController.text = product.quantity.toString();
    _descriptionController.text = product.description;
    _selectedImagePath = product.localImagePath;
    _remoteImageUrl = product.imageUrl;
    _isAvailable = product.isAvailable;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _brandController.dispose();
    _priceController.dispose();
    _quantityController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  /// يفتح خيارات اختيار الصورة من المعرض أو الكاميرا.
  Future<void> _openImageOptions() async {
    await AppBottomSheet.show<void>(
      context: context,
      contentPadding: EdgeInsets.zero,
      isScrollControlled: true,
      resizeForKeyboard: true,
      builder: (sheetContext) {
        return SingleChildScrollView(
          child: SafeArea(
            child: Wrap(
              children: [
                ListTile(
                  leading: const Icon(Icons.photo_library_outlined),
                  title: const Text('اختيار صورة من المعرض'),
                  onTap: () async {
                    Navigator.of(sheetContext).pop();
                    await _pickImage(fromCamera: false);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.camera_alt_outlined),
                  title: const Text('التقاط صورة بالكاميرا'),
                  onTap: () async {
                    Navigator.of(sheetContext).pop();
                    await _pickImage(fromCamera: true);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// يختار الصورة ويحفظ مسار النسخة الدائمة داخل حالة الصفحة.
  Future<void> _pickImage({required bool fromCamera}) async {
    try {
      final imagePath = fromCamera
          ? await _imageStorage.takePhoto()
          : await _imageStorage.pickFromGallery();

      if (!mounted || imagePath == null) {
        return;
      }

      setState(() {
        _selectedImagePath = imagePath;

        // الصورة المحلية الجديدة ستحل محل رابط الصورة القديمة بعد المزامنة.
        _remoteImageUrl = '';
      });
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذر اختيار الصورة، حاول مرة أخرى.')),
      );
    }
  }

  /// يتحقق من الحقول ثم ينشئ المنتج أو يحفظ تعديلاته محليًا.
  Future<void> _saveProduct() async {
    final isValid = _formKey.currentState?.validate() ?? false;

    if (!isValid || _isSaving) {
      return;
    }

    final price = double.parse(
      _priceController.text.trim().replaceAll(',', '.'),
    );
    final quantity = int.parse(_quantityController.text.trim());
    final now = DateTime.now();
    final existingProduct = widget.product;

    final supplierId = (existingProduct?.supplierId ?? widget.supplierId ?? '')
        .trim();

    final supplierName =
        (existingProduct?.supplierName ?? widget.supplierName ?? '').trim();

    if (supplierId.isEmpty || supplierName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تعذر نشر المنتج: بيانات نشاط المورد غير مكتملة.'),
        ),
      );

      return;
    }

    final selectedCategoryId = _selectedProductCategoryId?.trim() ?? '';
    final selectedCategoryName = _selectedProductCategoryName?.trim() ?? '';

    if (selectedCategoryId.isEmpty || selectedCategoryName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('اختر فئة المنتج من القائمة الخاصة بنشاطك أولًا.'),
        ),
      );

      return;
    }

    final product = ProductEntity(
      // عند التعديل نحافظ على المعرف، وعند الإضافة ننشئ UUID جديدًا.
      id: existingProduct?.id ?? _createProductId,

      // نحافظ على صاحب المنتج الأصلي عند التعديل.
      supplierId: supplierId,
      supplierName: supplierName,
      name: _nameController.text.trim(),
      price: price,

      // نبقي الصورة الحالية ما لم يختر المورد صورة أخرى أو يحذفها.
      imageUrl: _remoteImageUrl,
      localImagePath: _selectedImagePath,
      category: selectedCategoryName,
      productCategoryId: selectedCategoryId,
      productCategoryName: selectedCategoryName,
      brand: _brandController.text.trim(),
      isAvailable: _isAvailable,
      description: _descriptionController.text.trim(),
      quantity: quantity,

      // نحافظ على الحقول التي لا يعدلها النموذج الحالي.
      colors: existingProduct?.colors ?? const [],
      discount: existingProduct?.discount ?? 0,
      rating: existingProduct?.rating ?? 0,

      // المنتج الجديد لا يُعتبر محفوظًا إلا بعد نجاح Laravel.
      syncStatus: existingProduct?.syncStatus ?? ProductSyncStatus.synced,
      syncError: null,
      createdAt: existingProduct?.createdAt ?? now,
      updatedAt: now,
    );

    setState(() {
      _isSaving = true;
    });

    String? postPublishWarning;

    try {
      final controller = widget.isEditing
          ? ref.read(productsProvider)
          : ref.read(productPublishingProvider);

      // التعديل يبقى على المسار الحالي.
      // الإنشاء الجديد يذهب مباشرة إلى Laravel عبر الإنترنت.
      final savedProduct = widget.isEditing
          ? await controller.updateProduct(product)
          : await controller.createProduct(product);

      if (!widget.isEditing) {
        /*
         * المنتج أصبح موجودًا فعليًا على Laravel.
         *
         * نحاول تحديث قائمة المورد وProduct Discovery، لكن فشل أي Refresh
         * لا يلغي نجاح عملية النشر التي أكدها الخادم.
         */
        final supplierProductsController = ref.read(productsProvider);
        final discoveryController = ref.read(productDiscoveryProvider);

        try {
          await Future.wait<void>([
            supplierProductsController.loadProducts(),
            discoveryController.loadProducts(),
          ]);

          final isVisibleInSupplierProducts = supplierProductsController
              .state
              .products
              .any((item) => item.id == savedProduct.id);

          if (!isVisibleInSupplierProducts) {
            postPublishWarning =
                'تم نشر المنتج بنجاح، لكن تعذر تحديث قائمة منتجاتك محليًا. '
                'حاول تحديث الصفحة.';
          } else if (discoveryController.state.errorMessage != null) {
            postPublishWarning =
                'تم نشر المنتج بنجاح، لكن تعذر تحديث قائمة المنتجات الآن.';
          }
        } catch (error, stackTrace) {
          debugPrint(
            'Post-publish product refresh failed: '
            '$error\n$stackTrace',
          );

          postPublishWarning =
              'تم نشر المنتج بنجاح، لكن تعذر تحديث القوائم الآن. '
              'حاول تحديث الصفحة.';
        }
      }

      if (!mounted) return;

      setState(() {
        _isSaving = false;
      });

      final message =
          postPublishWarning ??
          (widget.isEditing
              ? 'تم حفظ تعديلات المنتج وستُزامن عند توفر الإنترنت.'
              : 'تم نشر المنتج بنجاح.');

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));

      if (widget.isEditing || _closeAfterSave) {
        // نعيد النسخة المحفوظة إلى الصفحة السابقة.
        Navigator.of(context).pop(savedProduct);
        return;
      }

      _resetFormForNextProduct();
    } catch (error, stackTrace) {
      if (!mounted) return;

      setState(() {
        _isSaving = false;
      });

      final action = widget.isEditing ? 'تعديل' : 'نشر';

      /*
       * التفاصيل التقنية تبقى في سجل التطوير، بينما المستخدم يحصل على
       * رسالة مفهومة ولا نكشف له Exception داخلي أو Stack Trace.
       */
      debugPrint('Product $action failed: $error\n$stackTrace');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تعذر $action المنتج. تحقق من الاتصال وحاول مرة أخرى.'),
        ),
      );
    }
  }

  void _resetFormForNextProduct() {
    setState(() {
      _createProductId = const Uuid().v4();
      _nameController.clear();
      _brandController.clear();
      _priceController.clear();
      _quantityController.text = '1';
      _descriptionController.clear();
      _selectedImagePath = null;
      _remoteImageUrl = '';
      _isAvailable = true;
    });
    _formKey.currentState?.reset();
  }

  /// يتحقق من أن الحقل النصي غير فارغ.
  String? _requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'هذا الحقل مطلوب';
    }

    return null;
  }

  /// يتحقق من صحة السعر.
  String? _priceValidator(String? value) {
    final normalizedValue = value?.trim().replaceAll(',', '.') ?? '';
    final price = double.tryParse(normalizedValue);

    if (price == null || price <= 0) {
      return 'أدخل سعرًا صحيحًا أكبر من صفر';
    }

    return null;
  }

  /// يتحقق من أن الكمية رقم صحيح وليست سالبة.
  String? _quantityValidator(String? value) {
    final quantity = int.tryParse(value?.trim() ?? '');

    if (quantity == null || quantity < 0) {
      return 'أدخل كمية صحيحة';
    }

    return null;
  }

  /// يعرض الصورة المحلية أو السحابية الحالية للمنتج.
  Widget _buildImagePreview() {
    final localPath = _selectedImagePath;
    final remoteUrl = _remoteImageUrl.trim();

    if (localPath == null && remoteUrl.isEmpty) {
      return _buildImagePlaceholder();
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        if (localPath != null)
          Image.file(
            File(localPath),
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return _buildImagePlaceholder();
            },
          )
        else
          Image.network(
            remoteUrl,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return _buildImagePlaceholder();
            },
          ),
        PositionedDirectional(
          top: 8,
          end: 8,
          child: IconButton.filled(
            tooltip: 'حذف الصورة',
            onPressed: () {
              setState(() {
                // نحذف اختيار الصورة المحلية ورابط الصورة السحابية.
                _selectedImagePath = null;
                _remoteImageUrl = '';
              });
            },
            icon: const Icon(Icons.close),
          ),
        ),
      ],
    );
  }

  String get _effectiveBusinessId =>
      (widget.product?.supplierId ?? widget.supplierId ?? '').trim();

  Widget _buildProductCategoryField(BuildContext context) {
    final businessId = _effectiveBusinessId;
    if (businessId.isEmpty) {
      return const InputDecorator(
        decoration: InputDecoration(
          labelText: 'فئة المنتج',
          prefixIcon: Icon(Icons.category_outlined),
          border: OutlineInputBorder(),
        ),
        child: Text('بيانات النشاط التجاري غير مكتملة.'),
      );
    }

    final categoriesAsync = ref.watch(
      businessProductCategoriesProvider(businessId),
    );

    return categoriesAsync.when(
      loading: () => const InputDecorator(
        decoration: InputDecoration(
          labelText: 'فئة المنتج',
          prefixIcon: Icon(Icons.category_outlined),
          border: OutlineInputBorder(),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: AppSpacing.sm),
            Text('جارٍ تحميل فئات منتجات النشاط...'),
          ],
        ),
      ),
      error: (_, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'تعذر تحميل فئات منتجات هذا النشاط. تحقق من الاتصال وحاول مرة أخرى.',
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: () =>
                  ref.invalidate(businessProductCategoriesProvider(businessId)),
              icon: const Icon(Icons.refresh),
              label: const Text('إعادة تحميل الفئات'),
            ),
          ),
        ],
      ),
      data: (categories) {
        if (categories.isEmpty) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const InputDecorator(
                decoration: InputDecoration(
                  labelText: 'فئة المنتج',
                  prefixIcon: Icon(Icons.category_outlined),
                  border: OutlineInputBorder(),
                ),
                child: Text(
                  'لا توجد فئات منتجات مفعّلة لهذا النشاط حاليًا. '
                  'يجب إضافتها من لوحة الإدارة أولًا.',
                ),
              ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: () => ref.invalidate(
                    businessProductCategoriesProvider(businessId),
                  ),
                  icon: const Icon(Icons.refresh),
                  label: const Text('تحديث الفئات'),
                ),
              ),
            ],
          );
        }

        ProductCategoryDto? matched;
        final currentId = _selectedProductCategoryId?.trim();
        if (currentId != null && currentId.isNotEmpty) {
          for (final cat in categories) {
            if (cat.id == currentId) {
              matched = cat;
              break;
            }
          }
        }
        if (matched == null && widget.isEditing) {
          final currentName =
              (_selectedProductCategoryName ?? widget.product?.category ?? '')
                  .trim();
          if (currentName.isNotEmpty) {
            for (final cat in categories) {
              if (cat.nameAr.trim() == currentName) {
                matched = cat;
                break;
              }
            }
          }
        }

        final effectiveValue = matched?.id;
        final legacyCategoryHint = widget.isEditing && effectiveValue == null
            ? 'الفئة السابقة: ${widget.product!.category} — اختر فئة من القائمة.'
            : null;

        return DropdownButtonFormField<String>(
          key: ValueKey('product-category-${effectiveValue ?? 'empty'}'),
          initialValue: effectiveValue,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: 'فئة المنتج',
            hintText: 'اختر فئة المنتج',
            helperText: legacyCategoryHint,
            prefixIcon: const Icon(Icons.category_outlined),
            border: const OutlineInputBorder(),
          ),
          items: [
            for (final category in categories)
              DropdownMenuItem<String>(
                value: category.id,
                child: Text(
                  category.nameAr,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: _isSaving
              ? null
              : (selectedId) {
                  if (selectedId == null) {
                    return;
                  }
                  final selected = categories.firstWhere(
                    (cat) => cat.id == selectedId,
                  );
                  setState(() {
                    _selectedProductCategoryId = selected.id;
                    _selectedProductCategoryName = selected.nameAr;
                  });
                },
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'اختر فئة المنتج';
            }
            return null;
          },
        );
      },
    );
  }

  /// يظهر عندما لا توجد صورة للمنتج.
  Widget _buildImagePlaceholder() {
    final colors = Theme.of(context).colorScheme;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.add_photo_alternate_outlined,
          size: 54,
          color: colors.onSurfaceVariant,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'اضغط لإضافة صورة المنتج',
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(widget.isEditing ? 'تعديل المنتج' : 'إضافة منتج'),
        centerTitle: true,
        actions: [
          if (!widget.isEditing)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: AppSpacing.xs),
              child: IconButton(
                key: const ValueKey('add-product-close-after-save'),
                tooltip: _closeAfterSave
                    ? 'تثبيت الصفحة لإضافة عدة منتجات'
                    : 'إلغاء تثبيت الصفحة (إغلاق بعد الحفظ)',
                onPressed: _isSaving
                    ? null
                    : () {
                        setState(() {
                          _closeAfterSave = !_closeAfterSave;
                        });
                      },
                style: IconButton.styleFrom(
                  backgroundColor: _closeAfterSave
                      ? null
                      : AppColors.primaryLight,
                  foregroundColor: _closeAfterSave
                      ? AppColors.textSecondary
                      : AppColors.primary,
                ),
                icon: Icon(
                  _closeAfterSave
                      ? Icons.push_pin_outlined
                      : Icons.push_pin_rounded,
                  size: 20,
                ),
              ),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.xxxl,
          ),
          children: [
            // يعرض اسم المورد صاحب المنتج.
            AppCard(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              child: ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: Theme.of(
                    context,
                  ).colorScheme.primaryContainer,
                  foregroundColor: Theme.of(context).colorScheme.primary,
                  child: const Icon(Icons.storefront_outlined),
                ),
                title: const Text('صاحب المنتج'),
                subtitle: Text(
                  widget.product?.supplierName ??
                      widget.supplierName ??
                      'غير متوفر',
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // معاينة الصورة المحلية أو السحابية قبل الحفظ.
            AppCard(
              padding: EdgeInsets.zero,
              onTap: _openImageOptions,
              child: SizedBox(
                height: 210,
                width: double.infinity,
                child: _buildImagePreview(),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              controller: _nameController,
              validator: _requiredValidator,
              labelText: 'اسم المنتج',
              prefixIcon: const Icon(Icons.inventory_2_outlined),
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: AppSpacing.md),
            _buildProductCategoryField(context),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _brandController,
              labelText: 'الشركة أو العلامة التجارية',
              prefixIcon: const Icon(Icons.business_outlined),
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _priceController,
              validator: _priceValidator,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              labelText: 'السعر',
              prefixIcon: const Icon(Icons.payments_outlined),
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _quantityController,
              validator: _quantityValidator,
              keyboardType: TextInputType.number,
              labelText: 'الكمية المتوفرة',
              prefixIcon: const Icon(Icons.inventory_outlined),
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _descriptionController,
              maxLines: 4,
              minLines: 3,
              labelText: 'وصف المنتج',
              prefixIcon: const Icon(Icons.description_outlined),
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: AppSpacing.md),
            AppCard(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              shadows: null,
              child: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _isAvailable,
                onChanged: (value) {
                  setState(() {
                    _isAvailable = value;
                  });
                },
                title: const Text('المنتج متوفر حاليًا'),
                subtitle: const Text('يمكن تعديل حالة التوفر لاحقًا'),
                secondary: const Icon(Icons.check_circle_outline),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: AppButton(
            label: widget.isEditing ? 'حفظ التعديلات' : 'نشر المنتج',
            onPressed: _isSaving ? null : _saveProduct,
            leadingIcon: widget.isEditing
                ? Icons.edit_outlined
                : Icons.cloud_upload_outlined,
            isLoading: _isSaving,
            loadingLabel: _isSaving
                ? (widget.isEditing ? 'جارٍ الحفظ...' : 'جارٍ النشر...')
                : null,
            size: AppButtonSize.large,
            isExpanded: true,
          ),
        ),
      ),
    );
  }
}
