import 'package:flutter/material.dart';
import 'package:talbytk/core/theme/app_spacing.dart';
import 'package:talbytk/core/theme/app_text_styles.dart';
import 'package:talbytk/core/theme/app_radius.dart';
import 'package:talbytk/core/theme/app_colors.dart';

import '../state/products_state.dart';

class ProductFilterResult {
  const ProductFilterResult({
    required this.category,
    required this.brand,
    this.governorate = '',
    required this.availability,
    required this.minPrice,
    required this.maxPrice,
  });

  final String category;
  final String brand;
  final String governorate;
  final ProductAvailabilityFilter availability;
  final double minPrice;
  final double maxPrice;
}

class ProductFilterSheet extends StatefulWidget {
  const ProductFilterSheet({
    super.key,
    required this.categories,
    required this.brands,
    this.governorates = const [],
    required this.selectedCategory,
    required this.selectedBrand,
    this.selectedGovernorate = '',
    required this.selectedAvailability,
    required this.minimumPrice,
    required this.maximumPrice,
    required this.selectedMinPrice,
    required this.selectedMaxPrice,
  });

  final List<String> categories;
  final List<String> brands;
  final List<String> governorates;

  final String selectedCategory;
  final String selectedBrand;
  final String selectedGovernorate;
  final ProductAvailabilityFilter selectedAvailability;

  final double minimumPrice;
  final double maximumPrice;
  final double? selectedMinPrice;
  final double? selectedMaxPrice;

  @override
  State<ProductFilterSheet> createState() => _ProductFilterSheetState();
}

class _ProductFilterSheetState extends State<ProductFilterSheet> {
  late String _category;
  late String _brand;
  late String _governorate;
  late ProductAvailabilityFilter _availability;
  late RangeValues _priceRange;

  @override
  void initState() {
    super.initState();

    _category = widget.categories.contains(widget.selectedCategory)
        ? widget.selectedCategory
        : '';
    _brand = widget.brands.contains(widget.selectedBrand)
        ? widget.selectedBrand
        : '';
    _governorate = widget.governorates.contains(widget.selectedGovernorate)
        ? widget.selectedGovernorate
        : '';
    _availability = widget.selectedAvailability;

    final start = widget.selectedMinPrice ?? widget.minimumPrice;
    final end = widget.selectedMaxPrice ?? widget.maximumPrice;

    _priceRange = RangeValues(
      start <= end ? start : widget.minimumPrice,
      start <= end ? end : widget.maximumPrice,
    );
  }

  @override
  Widget build(BuildContext context) {
    final canChangePrice = widget.maximumPrice > widget.minimumPrice;

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.section,
            AppSpacing.md,
            AppSpacing.section,
            AppSpacing.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: AppColors.sheetHandle,
                    borderRadius: BorderRadius.circular(AppRadius.dialog),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'فلترة المنتجات',
                style: TextStyle(
                  fontSize: AppFontSizes.headingPlus,
                  fontWeight: AppFontWeights.extraBold,
                ),
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                initialValue: _category,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'الفئة',
                  prefixIcon: Icon(Icons.category_outlined),
                  border: OutlineInputBorder(),
                ),
                items: [
                  const DropdownMenuItem(value: '', child: Text('كل الفئات')),
                  ...widget.categories.map(
                    (category) => DropdownMenuItem(
                      value: category,
                      child: Text(
                        category,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    _category = value ?? '';
                  });
                },
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: _brand,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'الشركة',
                  prefixIcon: Icon(Icons.business_outlined),
                  border: OutlineInputBorder(),
                ),
                items: [
                  const DropdownMenuItem(value: '', child: Text('كل الشركات')),
                  ...widget.brands.map(
                    (brand) => DropdownMenuItem(
                      value: brand,
                      child: Text(
                        brand,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    _brand = value ?? '';
                  });
                },
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: _governorate,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'المحافظة',
                  prefixIcon: Icon(Icons.location_on_outlined),
                  border: OutlineInputBorder(),
                ),
                items: [
                  const DropdownMenuItem(
                    value: '',
                    child: Text('كل المحافظات'),
                  ),
                  ...widget.governorates.map(
                    (governorate) => DropdownMenuItem(
                      value: governorate,
                      child: Text(
                        governorate,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    _governorate = value ?? '';
                  });
                },
              ),
              const SizedBox(height: 22),
              const Text(
                'حالة التوفر',
                style: TextStyle(
                  fontSize: AppFontSizes.bodyLarge,
                  fontWeight: AppFontWeights.bold,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  _availabilityChip(
                    label: 'الكل',
                    value: ProductAvailabilityFilter.all,
                  ),
                  _availabilityChip(
                    label: 'متوفر',
                    value: ProductAvailabilityFilter.available,
                  ),
                  _availabilityChip(
                    label: 'غير متوفر',
                    value: ProductAvailabilityFilter.unavailable,
                  ),
                ],
              ),
              const SizedBox(height: 22),
              const Text(
                'نطاق السعر',
                style: TextStyle(
                  fontSize: AppFontSizes.bodyLarge,
                  fontWeight: AppFontWeights.bold,
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  children: [
                    Text('${_formatPrice(_priceRange.start)} ر.ي'),
                    Text('${_formatPrice(_priceRange.end)} ر.ي'),
                  ],
                ),
              ),
              if (canChangePrice)
                RangeSlider(
                  values: _priceRange,
                  min: widget.minimumPrice,
                  max: widget.maximumPrice,
                  activeColor: AppColors.primary,
                  labels: RangeLabels(
                    _formatPrice(_priceRange.start),
                    _formatPrice(_priceRange.end),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _priceRange = value;
                    });
                  },
                ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _clearFilters,
                      child: const Text('مسح الفلاتر'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: _applyFilters,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('عرض النتائج'),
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

  Widget _availabilityChip({
    required String label,
    required ProductAvailabilityFilter value,
  }) {
    return ChoiceChip(
      label: Text(label),
      selected: _availability == value,
      selectedColor: AppColors.primaryLight,
      onSelected: (_) {
        setState(() {
          _availability = value;
        });
      },
    );
  }

  void _clearFilters() {
    Navigator.pop(
      context,
      ProductFilterResult(
        category: '',
        brand: '',
        governorate: '',
        availability: ProductAvailabilityFilter.all,
        minPrice: widget.minimumPrice,
        maxPrice: widget.maximumPrice,
      ),
    );
  }

  void _applyFilters() {
    Navigator.pop(
      context,
      ProductFilterResult(
        category: _category,
        brand: _brand,
        governorate: _governorate,
        availability: _availability,
        minPrice: _priceRange.start,
        maxPrice: _priceRange.end,
      ),
    );
  }

  String _formatPrice(double price) {
    return price.toStringAsFixed(0);
  }
}
