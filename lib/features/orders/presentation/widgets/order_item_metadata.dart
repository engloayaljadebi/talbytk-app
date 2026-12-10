import 'package:flutter/material.dart';

class OrderItemMetadata extends StatelessWidget {
  const OrderItemMetadata({
    super.key,
    required this.itemType,
    this.unit,
    this.note,
    this.compact = false,
  });

  final String itemType;
  final String? unit;
  final String? note;
  final bool compact;

  static bool hasMetadata(String itemType, String? unit, String? note) {
    return itemType == 'manual' ||
        (unit?.trim().isNotEmpty ?? false) ||
        (note?.trim().isNotEmpty ?? false);
  }

  static double cardHeight(
    BuildContext context, {
    required double baseHeight,
    required bool hasMetadata,
  }) {
    final scaled = MediaQuery.textScalerOf(context).scale(14);
    final growth = scaled > 14 ? (scaled - 14) * 8 : 0.0;

    return baseHeight + growth + (hasMetadata ? scaled * 6 + 16 : 0.0);
  }

  @override
  Widget build(BuildContext context) {
    if (!hasMetadata(itemType, unit, note)) {
      return const SizedBox.shrink();
    }

    final normalizedUnit = unit?.trim() ?? '';
    final normalizedNote = note?.trim() ?? '';
    final theme = Theme.of(context);

    final style = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
      height: 1.35,
    );

    final metadata = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (itemType == 'manual') Text('صنف يدوي', style: style),
        if (normalizedUnit.isNotEmpty)
          Text(
            'الوحدة: $normalizedUnit',
            style: style,
            maxLines: compact ? 1 : null,
            overflow: compact ? TextOverflow.ellipsis : null,
          ),
        if (normalizedNote.isNotEmpty)
          Text(
            'ملاحظة الصنف: $normalizedNote',
            style: style,
            maxLines: compact ? 2 : null,
            overflow: compact ? TextOverflow.ellipsis : null,
          ),
      ],
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: compact && (normalizedUnit.isNotEmpty || normalizedNote.isNotEmpty)
          ? InkWell(
              onTap: () {
                showDialog<void>(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    title: const Text('بيانات الصنف'),
                    content: SingleChildScrollView(
                      child: OrderItemMetadata(
                        itemType: itemType,
                        unit: unit,
                        note: note,
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(dialogContext).pop(),
                        child: const Text('إغلاق'),
                      ),
                    ],
                  ),
                );
              },
              child: metadata,
            )
          : metadata,
    );
  }
}
