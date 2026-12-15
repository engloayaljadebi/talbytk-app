import 'dart:convert';

import 'package:talbytk_api/talbytk_api.dart';
import 'package:test/test.dart';

void main() {
  group('OrderResource & OrderRecipientSummaryResource SDK runtime', () {
    test('round-trips Arabic buyer identity and multiple recipients', () {
      final jsonMap = <String, dynamic>{
        'id': '0195a000-0000-7000-8000-000000000001',
        'order_number': 'TK-000000000125',
        'buyer_business_id': '0195a000-0000-7000-8000-000000000010',
        'buyer_business_name': 'مؤسسة الأمل التجارية',
        'status': 'pending',
          'aggregate_status': OrderAggregateStatus.values.first.name,
        'notes': 'ملاحظة تجريبية',
        'recipients': [
          {
            'supplier_id': '0195a000-0000-7000-8000-000000000021',
            'supplier_name': 'مؤسسة النور للتجارة',
          },
          {
            'supplier_id': '0195a000-0000-7000-8000-000000000022',
            'supplier_name': 'شركة الوفاء للتوزيع',
          },
        ],
        'items': [
          {
            'id': '0195a000-0000-7000-8000-000000000031',
            'item_type': 'catalog',
            'product_id': '0195a000-0000-7000-8000-000000000041',
            'product_name': 'أرز بسمتي',
            'unit_price': '1500.00',
            'quantity': 2,
          },
        ],
        'created_at': '2026-12-15T10:00:00Z',
        'updated_at': '2026-12-15T10:00:00Z',
      };

      final order = standardSerializers.deserializeWith(
        OrderResource.serializer,
        jsonMap,
      )!;

      expect(order.id, '0195a000-0000-7000-8000-000000000001');
      expect(order.orderNumber, 'TK-000000000125');
      expect(order.buyerBusinessId, '0195a000-0000-7000-8000-000000000010');
      expect(order.buyerBusinessName, 'مؤسسة الأمل التجارية');
      expect(order.recipients, isNotNull);
      expect(order.recipients!.length, 2);
      expect(order.recipients![0].supplierName, 'مؤسسة النور للتجارة');
      expect(order.recipients![1].supplierName, 'شركة الوفاء للتوزيع');

      final serialized = standardSerializers.serializeWith(
        OrderResource.serializer,
        order,
      ) as Map<String, dynamic>;

      expect(serialized['order_number'], 'TK-000000000125');
      expect(serialized['buyer_business_id'], '0195a000-0000-7000-8000-000000000010');
      expect(serialized['buyer_business_name'], 'مؤسسة الأمل التجارية');
      expect((serialized['recipients'] as List).length, 2);
    });

    test('supports 10 recipients and empty recipients list', () {
      final tenRecipients = List.generate(
        10,
        (i) => {
          'supplier_id': '0195a000-0000-7000-8000-00000000010$i',
          'supplier_name': 'مورد رقم ${i + 1}',
        },
      );

      final order10 = standardSerializers.deserializeWith(
        OrderResource.serializer,
        {
          'id': '0195a000-0000-7000-8000-000000000002',
          'status': 'pending',
          'aggregate_status': OrderAggregateStatus.values.first.name,
          'recipients': tenRecipients,
          'items': <Map<String, dynamic>>[],
        },
      )!;
      expect(order10.recipients!.length, 10);

      final orderEmpty = standardSerializers.deserializeWith(
        OrderResource.serializer,
        {
          'id': '0195a000-0000-7000-8000-000000000003',
          'status': 'pending',
          'aggregate_status': OrderAggregateStatus.values.first.name,
          'recipients': <Map<String, dynamic>>[],
          'items': <Map<String, dynamic>>[],
        },
      )!;
      expect(orderEmpty.recipients, isEmpty);
    });

    test('tolerates legacy null buyer identity and missing recipients', () {
      final legacyOrder = standardSerializers.deserializeWith(
        OrderResource.serializer,
        {
          'id': '0195a000-0000-7000-8000-000000000004',
          'order_number': null,
          'buyer_business_id': null,
          'buyer_business_name': null,
          'status': 'pending',
          'aggregate_status': OrderAggregateStatus.values.first.name,
          'items': <Map<String, dynamic>>[],
        },
      )!;

      expect(legacyOrder.buyerBusinessId, isNull);
      expect(legacyOrder.buyerBusinessName, isNull);
      expect(legacyOrder.recipients, isNull);
    });

    test('CreateOrderRequest requires buyer_business_id', () {
      expect(
        () => CreateOrderRequest((b) => b..supplierIds.add('s-1')),
        throwsA(isA<Error>()),
      );

      final req = CreateOrderRequest(
        (b) => b
          ..buyerBusinessId = '0195a000-0000-7000-8000-000000000010'
          ..supplierIds.add('0195a000-0000-7000-8000-000000000021'),
      );
      final wire = jsonDecode(
        jsonEncode(standardSerializers.serializeWith(CreateOrderRequest.serializer, req)),
      ) as Map<String, dynamic>;
      expect(wire['buyer_business_id'], '0195a000-0000-7000-8000-000000000010');
    });
  });
}
