import 'package:flutter/material.dart';
import 'package:talbytk/core/theme/app_spacing.dart';
import 'package:talbytk/core/widgets/order_reference_number.dart';
import 'package:talbytk/features/received_orders/domain/entities/received_order_entity.dart';
import 'package:talbytk/features/received_orders/presentation/controllers/received_orders_controller.dart';

class ReceivedOrderDetailSheet extends StatefulWidget {
  const ReceivedOrderDetailSheet({
    super.key,
    required this.controller,
    required this.businessId,
    required this.recipientId,
  });

  final ReceivedOrdersController controller;
  final String businessId;
  final String recipientId;

  @override
  State<ReceivedOrderDetailSheet> createState() =>
      _ReceivedOrderDetailSheetState();
}

class _ReceivedOrderDetailSheetState extends State<ReceivedOrderDetailSheet> {
  late Future<ReceivedOrderEntity> _detailFuture;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _detailFuture = widget.controller.loadOrderDetail(
      businessId: widget.businessId,
      recipientId: widget.recipientId,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: FutureBuilder<ReceivedOrderEntity>(
          future: _detailFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox(
                height: 180,
                child: Center(child: CircularProgressIndicator()),
              );
            }

            if (snapshot.hasError) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'تعذر تحميل تفاصيل الطلب. تحقق من الاتصال أو الصلاحية.',
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  FilledButton(
                    onPressed: () => setState(_load),
                    child: const Text('إعادة المحاولة'),
                  ),
                ],
              );
            }

            final detail = snapshot.data;
            if (detail == null) {
              return const SizedBox(
                height: 120,
                child: Center(child: Text('لا توجد تفاصيل متاحة لهذا الطلب.')),
              );
            }

            final buyerName = detail.buyerBusinessName?.trim();
            final governorate = detail.buyerBusinessGovernorate?.trim();
            final district = detail.buyerBusinessDistrict?.trim();
            final street = detail.buyerBusinessStreetAddress?.trim();
            final phone = detail.buyerBusinessContactPhone?.trim();

            return SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'تفاصيل الطلب الوارد',
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  OrderReferenceNumber(orderNumber: detail.orderNumber),
                  const SizedBox(height: AppSpacing.md),
                  _InfoRow(
                    label: 'الاسم التجاري',
                    value: (buyerName != null && buyerName.isNotEmpty)
                        ? buyerName
                        : 'بيانات النشاط غير متوفرة',
                  ),
                  if (governorate != null && governorate.isNotEmpty)
                    _InfoRow(label: 'المحافظة', value: governorate),
                  if (district != null && district.isNotEmpty)
                    _InfoRow(label: 'المديرية', value: district),
                  if (street != null && street.isNotEmpty)
                    _InfoRow(label: 'العنوان التفصيلي', value: street),
                  if (phone != null && phone.isNotEmpty)
                    _InfoRow(label: 'رقم التواصل التجاري', value: phone),
                  if ((street == null || street.isEmpty) &&
                      (phone == null || phone.isEmpty)) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'تظهر بيانات العنوان التفصيلي ورقم التواصل بعد اختيار عرضك من قبل مقدم الطلب.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label: ',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          Expanded(child: Text(value, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}
