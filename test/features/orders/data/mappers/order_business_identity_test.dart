import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/features/orders/data/dto/orders_dto.dart';
import 'package:talbytk/features/orders/data/mappers/orders_mapper.dart';

const buyerId = '88888888-8888-4888-8888-888888888888';
const orderId = '33333333-3333-4333-8333-333333333333';
const buyerName = 'مؤسسة الأمل التجارية';

Map<String, dynamic> payload() => {
  'id': orderId,
  'order_number': 'TK-000000000125',
  'buyer_business_id': buyerId,
  'buyer_business_name': buyerName,
  'status': 'pending',
  'notes': 'Delivery before noon',
  'created_at': '2026-12-15T00:00:00Z',
  'items': <dynamic>[],
};

void main() {
  group('Sent order business identity', () {
    test('reads buyer identity from JSON', () {
      final dto = OrderDto.fromJson(payload());

      expect(dto.buyerBusinessId, buyerId);
      expect(dto.buyerBusinessName, buyerName);
      expect(dto.id, orderId);
    });

    test('preserves buyer identity in model', () {
      final dto = OrderDto.fromJson(payload());
      final model = OrdersMapper.toModel(dto);

      expect(model.buyerBusinessId, buyerId);
      expect(model.buyerBusinessName, buyerName);
    });

    test('preserves buyer identity in domain entity', () {
      final dto = OrderDto.fromJson(payload());
      final model = OrdersMapper.toModel(dto);
      final entity = OrdersMapper.toEntity(model);

      expect(entity.buyerBusinessId, buyerId);
      expect(entity.buyerBusinessName, buyerName);
      expect(entity.orderNumber, 'TK-000000000125');
      expect(entity.id, orderId);
    });

    test('preserves identity after model copy', () {
      final model = OrdersMapper.toModel(OrderDto.fromJson(payload()));

      final updated = model.copyWith(notes: 'Updated');

      expect(updated.buyerBusinessId, buyerId);
      expect(updated.buyerBusinessName, buyerName);
      expect(updated.notes, 'Updated');
    });

    test('preserves identity after entity copy', () {
      final model = OrdersMapper.toModel(OrderDto.fromJson(payload()));

      final entity = OrdersMapper.toEntity(model);
      final updated = entity.copyWith(notes: 'Updated');

      expect(updated.buyerBusinessId, buyerId);
      expect(updated.buyerBusinessName, buyerName);
      expect(updated.orderNumber, entity.orderNumber);
    });

    test('DTO supports legacy orders', () {
      final json = payload()
        ..remove('buyer_business_id')
        ..remove('buyer_business_name');

      final entity = OrdersMapper.toEntity(
        OrdersMapper.toModel(OrderDto.fromJson(json)),
      );

      expect(entity.buyerBusinessId, isNull);
      expect(entity.buyerBusinessName, isNull);
      expect(entity.orderNumber, 'TK-000000000125');
    });

    test('DTO supports null business fields', () {
      final json = payload()
        ..['buyer_business_id'] = null
        ..['buyer_business_name'] = null;

      final dto = OrderDto.fromJson(json);

      expect(dto.buyerBusinessId, isNull);
      expect(dto.buyerBusinessName, isNull);
    });

    test('keeps order ID and business ID distinct', () {
      final entity = OrdersMapper.toEntity(
        OrdersMapper.toModel(OrderDto.fromJson(payload())),
      );

      expect(entity.id, isNot(entity.buyerBusinessId));
      expect(entity.orderNumber, isNot(entity.buyerBusinessId));
      expect(entity.notes, 'Delivery before noon');
    });
  });
}
