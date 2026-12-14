import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/features/orders/data/dto/orders_dto.dart';
import 'package:talbytk/features/orders/data/mappers/orders_mapper.dart';
import 'package:talbytk/features/orders/data/models/orders_model.dart';

const _orderId = '550e8400-e29b-41d4-a716-446655440001';
const _orderNumber = 'TK-000000000125';

Map<String, dynamic> _payload() => {
  'id': _orderId,
  'order_number': _orderNumber,
  'status': 'pending',
  'notes': 'Delivery before noon',
  'created_at': '2026-12-15T00:00:00Z',
  'items': <dynamic>[],
};

void main() {
  group('Order reference number mapping', () {
    test('reads the official reference number from JSON', () {
      final dto = OrderDto.fromJson(_payload());

      expect(dto.orderNumber, _orderNumber);
      expect(dto.id, _orderId);
      expect(dto.notes, 'Delivery before noon');
    });

    test('maps the reference number from DTO to model', () {
      final dto = OrderDto.fromJson(_payload());
      final model = OrdersMapper.toModel(dto);

      expect(model.orderNumber, _orderNumber);
      expect(model.id, _orderId);
      expect(model.notes, dto.notes);
      expect(model.createdAt, dto.createdAt);
    });

    test('maps the reference number from model to entity', () {
      final dto = OrderDto.fromJson(_payload());
      final model = OrdersMapper.toModel(dto);
      final entity = OrdersMapper.toEntity(model);

      expect(entity.orderNumber, _orderNumber);
      expect(entity.id, _orderId);
      expect(entity.notes, model.notes);
      expect(entity.createdAt, model.createdAt);
    });

    test('keeps the UUID separate from the reference number', () {
      final dto = OrderDto.fromJson(_payload());
      final model = OrdersMapper.toModel(dto);
      final entity = OrdersMapper.toEntity(model);

      expect(entity.id, isNot(entity.orderNumber));
      expect(entity.id, _orderId);
      expect(entity.orderNumber, _orderNumber);
    });

    test('supports a legacy response without order_number', () {
      final json = _payload()..remove('order_number');

      final dto = OrderDto.fromJson(json);
      final model = OrdersMapper.toModel(dto);
      final entity = OrdersMapper.toEntity(model);

      expect(dto.orderNumber, isNull);
      expect(model.orderNumber, isNull);
      expect(entity.orderNumber, isNull);
      expect(entity.id, _orderId);
    });

    test('supports an explicit null reference number', () {
      final json = _payload()..['order_number'] = null;

      final dto = OrderDto.fromJson(json);
      final model = OrdersMapper.toModel(dto);
      final entity = OrdersMapper.toEntity(model);

      expect(dto.orderNumber, isNull);
      expect(model.orderNumber, isNull);
      expect(entity.orderNumber, isNull);
    });

    test('preserves the reference number when copying a model', () {
      final model = OrdersMapper.toModel(OrderDto.fromJson(_payload()));

      final updated = model.copyWith(notes: 'Updated notes');

      expect(updated.orderNumber, _orderNumber);
      expect(updated.id, _orderId);
      expect(updated.notes, 'Updated notes');
      expect(model.notes, 'Delivery before noon');
    });

    test('preserves the reference number when copying an entity', () {
      final entity = OrdersMapper.toEntity(
        OrdersMapper.toModel(OrderDto.fromJson(_payload())),
      );

      final updated = entity.copyWith(notes: 'Updated notes');

      expect(updated.orderNumber, _orderNumber);
      expect(updated.id, _orderId);
      expect(updated.notes, 'Updated notes');
      expect(entity.notes, 'Delivery before noon');
    });

    test('allows a missing model reference to be populated', () {
      final json = _payload()..remove('order_number');

      final model = OrdersMapper.toModel(OrderDto.fromJson(json));

      final synchronized = model.copyWith(orderNumber: _orderNumber);

      expect(model.orderNumber, isNull);
      expect(synchronized.orderNumber, _orderNumber);
      expect(synchronized.id, _orderId);
    });

    test('allows a missing entity reference to be populated', () {
      final json = _payload()..remove('order_number');

      final entity = OrdersMapper.toEntity(
        OrdersMapper.toModel(OrderDto.fromJson(json)),
      );

      final synchronized = entity.copyWith(orderNumber: _orderNumber);

      expect(entity.orderNumber, isNull);
      expect(synchronized.orderNumber, _orderNumber);
      expect(synchronized.id, _orderId);
    });

    test('preserves leading zeroes and large reference numbers', () {
      const values = [
        'TK-000000000001',
        'TK-000000000010',
        'TK-000000000100',
        'TK-123456789012',
        'TK-999999999999',
      ];

      for (final value in values) {
        final json = _payload()..['order_number'] = value;

        final dto = OrderDto.fromJson(json);
        final model = OrdersMapper.toModel(dto);
        final entity = OrdersMapper.toEntity(model);

        expect(dto.orderNumber, value);
        expect(model.orderNumber, value);
        expect(entity.orderNumber, value);
        expect(entity.id, _orderId);
      }
    });

    test('rejects a numeric reference instead of converting it', () {
      final json = _payload()..['order_number'] = 125;

      expect(() => OrderDto.fromJson(json), throwsA(isA<TypeError>()));
    });

    test('does not generate a reference for a local order', () {
      final model = OrderModel(
        id: 'local-order-1',
        status: 'pending',
        items: const [],
        createdAt: DateTime.utc(2026, 12, 15),
      );

      final entity = OrdersMapper.toEntity(model);

      expect(model.orderNumber, isNull);
      expect(entity.orderNumber, isNull);
      expect(entity.id, 'local-order-1');
    });
  });
}
