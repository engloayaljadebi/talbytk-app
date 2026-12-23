import 'package:flutter/material.dart';
import 'package:talbytk/core/theme/app_spacing.dart';

import '../../data/dto/catalog_schema_dto.dart';

/// Renders dynamic product attribute inputs for all 6 supported backend types:
/// `text`, `integer`, `decimal`, `boolean`, `select`, and `multi_select`.
///
/// Designed as a pure controlled widget so `AddProductPage` and filter sheets
/// can embed it without coupling to local storage or sync coordinators.
class DynamicAttributesFields extends StatelessWidget {
  const DynamicAttributesFields({
    super.key,
    required this.attributes,
    required this.values,
    required this.onChanged,
    this.filterMode = false,
  });

  final List<ProductAttributeDto> attributes;
  final Map<String, dynamic> values;
  final void Function(String attributeId, dynamic value) onChanged;
  final bool filterMode;

  @override
  Widget build(BuildContext context) {
    final visible = filterMode
        ? attributes.where((a) => a.isFilterable).toList(growable: false)
        : attributes;

    if (visible.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final attr in visible) ...[
          _buildField(context, attr),
          const SizedBox(height: AppSpacing.md),
        ],
      ],
    );
  }

  Widget _buildField(BuildContext context, ProductAttributeDto attr) {
    final label = _labelFor(attr);
    final current = values[attr.id];

    return switch (attr.dataType) {
      'boolean' => SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: Text(label, style: Theme.of(context).textTheme.bodyMedium),
          value: current == true,
          onChanged: (next) => onChanged(attr.id, next),
        ),
      'select' => DropdownButtonFormField<String>(
          initialValue: current is String &&
                  attr.options.any((opt) => opt.id == current)
              ? current
              : null,
          decoration: InputDecoration(
            labelText: label,
            border: const OutlineInputBorder(),
          ),
          items: [
            for (final opt in attr.options)
              DropdownMenuItem<String>(
                value: opt.id,
                child: Text(opt.labelAr),
              ),
          ],
          onChanged: (next) => onChanged(attr.id, next),
        ),
      'multi_select' => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                for (final opt in attr.options)
                  FilterChip(
                    label: Text(opt.labelAr),
                    selected: current is List && current.contains(opt.id),
                    onSelected: (selected) {
                      final next = <String>[
                        if (current is List)
                          ...current.whereType<String>(),
                      ];
                      if (selected) {
                        if (!next.contains(opt.id)) next.add(opt.id);
                      } else {
                        next.remove(opt.id);
                      }
                      onChanged(attr.id, next);
                    },
                  ),
              ],
            ),
          ],
        ),
      'integer' => TextFormField(
          initialValue: current?.toString() ?? '',
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: label,
            border: const OutlineInputBorder(),
          ),
          onChanged: (raw) {
            final parsed = int.tryParse(raw.trim());
            onChanged(attr.id, parsed);
          },
        ),
      'decimal' => TextFormField(
          initialValue: current?.toString() ?? '',
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: label,
            border: const OutlineInputBorder(),
          ),
          onChanged: (raw) {
            final parsed = double.tryParse(raw.trim());
            onChanged(attr.id, parsed);
          },
        ),
      _ => TextFormField(
          initialValue: current?.toString() ?? '',
          decoration: InputDecoration(
            labelText: label,
            border: const OutlineInputBorder(),
          ),
          onChanged: (raw) => onChanged(attr.id, raw.trim()),
        ),
    };
  }

  String _labelFor(ProductAttributeDto attr) {
    final unitSuffix =
        attr.unit != null && attr.unit!.isNotEmpty ? ' (${attr.unit})' : '';
    final requiredSuffix = !filterMode && attr.isRequired ? ' *' : '';
    return '${attr.nameAr}$unitSuffix$requiredSuffix';
  }
}
