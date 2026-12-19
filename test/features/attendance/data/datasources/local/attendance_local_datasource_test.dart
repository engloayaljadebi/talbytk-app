import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;
import 'package:talbytk/core/database/app_database.dart';
import 'package:talbytk/features/auth/domain/entities/auth_entity.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_local_datasource.dart';

AuthSessionEntity _session(String userId) {
  return AuthSessionEntity(
    user: AuthUserEntity(
      id: userId,
      username: 'test-user',
      displayName: 'Test User',
      status: 'active',
      lastLoginAt: null,
      contacts: const <AuthContactEntity>[],
    ),
  );
}

AuthSessionEntity makeSession(String userId) {
  return _session(userId);
}

void main() {
  late AppDatabase db;
  late AttendanceLocalDataSource local;
  late AuthSessionEntity? session;
  late AccountSessionFence fence;

  final checkIn = DateTime.utc(2026, 12, 4, 5);
  final checkOut = DateTime.utc(2026, 12, 4, 13);

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    local = AttendanceLocalDataSource(db);
    session = makeSession('account-A');
    fence = AccountSessionFence(() => session);
  });

  tearDown(() async {
    await db.close();
  });

  Future<AttendanceRecord> saveCheckIn(
    AccountSessionLease lease, {
    String id = 'attendance-1',
    DateTime? reportedAt,
  }) {
    return local.persistValidatedCheckIn(
      lease: lease,
      id: id,
      membershipId: 'employee-1',
      locationId: 'location-1',
      timezone: 'Asia/Aden',
      workDate: '2026-12-04',
      reportedAt: reportedAt ?? checkIn,
    );
  }

  Future<int> countRows(String table) async {
    final row = await db
        .customSelect('SELECT COUNT(*) AS total FROM "$table";')
        .getSingle();

    return row.read<int>('total');
  }

  test('check-in and outbox event are saved together', () async {
    final saved = await saveCheckIn(fence.capture());

    expect(saved.ownerUserId, 'account-A');
    expect(saved.checkInReportedAt?.toUtc(), checkIn);
    expect(saved.checkInAt?.toUtc(), checkIn);
    expect(saved.checkInReceivedAt, isNull);
    expect(saved.checkInTimeTrusted, isTrue);
    expect(saved.checkInApprovalStatus, 'approved');
    expect(saved.checkInApprovedByUserId, 'account-A');
    expect(saved.checkInApprovedAt?.toUtc(), checkIn);
    expect(saved.requiresReview, isFalse);

    final event = await db.select(db.syncOperations).getSingle();

    expect(event.ownerUserId, 'account-A');
    expect(event.entityType, 'attendance');
    expect(event.operation, 'check_in');
    expect(event.status, 'pending');

    final payload = jsonDecode(event.payloadJson) as Map<String, dynamic>;

    expect(payload['idempotency_key'], event.id);
    expect(payload['client_attendance_id'], saved.id);
    expect(payload['reported_at'], checkIn.toIso8601String());
    expect(payload.containsKey('requires_review'), isFalse);
    expect(payload.containsKey('pin'), isFalse);

    expect(await countRows('attendance_records'), 1);
    expect(await countRows('sync_operations'), 1);
  });

  test('checkout updates the same record and queues another event', () async {
    final lease = fence.capture();
    final original = await saveCheckIn(lease);

    final saved = await local.persistValidatedCheckOut(
      lease: lease,
      id: original.id,
      reportedAt: checkOut,
    );

    expect(saved.id, original.id);
    expect(saved.checkInReportedAt?.toUtc(), checkIn);
    expect(saved.checkOutReportedAt?.toUtc(), checkOut);
    expect(saved.checkOutAt?.toUtc(), checkOut);
    expect(saved.checkOutReceivedAt, isNull);
    expect(saved.checkOutTimeTrusted, isTrue);
    expect(saved.checkOutApprovalStatus, 'approved');
    expect(saved.checkOutApprovedByUserId, 'account-A');
    expect(saved.checkOutApprovedAt?.toUtc(), checkOut);
    expect(saved.requiresReview, isFalse);

    expect(await countRows('attendance_records'), 1);
    expect(await countRows('sync_operations'), 2);
  });

  test(
    'open periods block check-in but later periods keep separate ids',
    () async {
      final lease = fence.capture();

      final first = await saveCheckIn(lease);

      await expectLater(
        saveCheckIn(lease, id: 'attendance-2'),
        throwsStateError,
      );

      final firstClosed = await local.persistValidatedCheckOut(
        lease: lease,
        id: first.id,
        reportedAt: checkOut,
      );
      expect(firstClosed.id, first.id);

      final second = await saveCheckIn(
        lease,
        id: 'attendance-2',
        reportedAt: checkOut.add(const Duration(minutes: 30)),
      );
      expect(second.id, isNot(first.id));
      expect(second.workDate, first.workDate);

      final secondClosed = await local.persistValidatedCheckOut(
        lease: lease,
        id: second.id,
        reportedAt: checkOut.add(const Duration(hours: 1)),
      );
      expect(secondClosed.id, second.id);
      await expectLater(
        local.persistValidatedCheckOut(
          lease: lease,
          id: second.id,
          reportedAt: checkOut.add(const Duration(hours: 2)),
        ),
        throwsStateError,
      );

      final records = await db.select(db.attendanceRecords).get();
      expect(records, hasLength(2));
      expect(
        records
            .firstWhere((record) => record.id == first.id)
            .checkOutAt
            ?.toUtc(),
        checkOut,
      );
      expect(
        records
            .firstWhere((record) => record.id == second.id)
            .checkOutAt
            ?.toUtc(),
        checkOut.add(const Duration(hours: 1)),
      );
      expect(await countRows('sync_operations'), 4);
    },
  );

  test('account switch isolates records and rejects stale leases', () async {
    final oldLease = fence.capture();

    await saveCheckIn(oldLease);

    session = makeSession('account-B');

    await expectLater(
      saveCheckIn(oldLease, id: 'attendance-stale'),
      throwsStateError,
    );

    final newLease = fence.capture();

    final foreign = await local.findForWorkDate(
      lease: newLease,
      membershipId: 'employee-1',
      workDate: '2026-12-04',
    );

    expect(foreign, isEmpty);

    await expectLater(
      local.persistValidatedCheckOut(
        lease: newLease,
        id: 'attendance-1',
        reportedAt: checkOut,
      ),
      throwsStateError,
    );

    expect(await countRows('attendance_records'), 1);
    expect(await countRows('sync_operations'), 1);
  });

  test('check-in is rolled back if outbox insertion fails', () async {
    await db.customStatement('''
      CREATE TRIGGER test_reject_attendance_outbox
      BEFORE INSERT ON sync_operations
      WHEN NEW.entity_type = 'attendance'
      BEGIN
        SELECT RAISE(ABORT, 'Forced outbox failure');
      END;
    ''');

    await expectLater(
      saveCheckIn(fence.capture()),
      throwsA(
        isA<sqlite.SqliteException>().having(
          (error) => error.toString(),
          'message',
          contains('Forced outbox failure'),
        ),
      ),
    );

    expect(await countRows('attendance_records'), 0);
    expect(await countRows('sync_operations'), 0);
  });

  test('checkout is rolled back if outbox insertion fails', () async {
    final lease = fence.capture();

    await saveCheckIn(lease);

    await db.customStatement('''
      CREATE TRIGGER test_reject_checkout_outbox
      BEFORE INSERT ON sync_operations
      WHEN NEW.entity_type = 'attendance'
        AND NEW.operation = 'check_out'
      BEGIN
        SELECT RAISE(ABORT, 'Forced checkout failure');
      END;
    ''');

    await expectLater(
      local.persistValidatedCheckOut(
        lease: lease,
        id: 'attendance-1',
        reportedAt: checkOut,
      ),
      throwsA(
        isA<sqlite.SqliteException>().having(
          (error) => error.toString(),
          'message',
          contains('Forced checkout failure'),
        ),
      ),
    );

    final saved = await local.findForWorkDate(
      lease: lease,
      membershipId: 'employee-1',
      workDate: '2026-12-04',
    );

    expect(saved, hasLength(1));
    expect(saved.single.checkOutReportedAt, isNull);
    expect(saved.single.checkOutSource, isNull);

    expect(await countRows('attendance_records'), 1);
    expect(await countRows('sync_operations'), 1);
  });

  test('checkout cannot precede or equal check-in', () async {
    final lease = fence.capture();

    await saveCheckIn(lease);

    for (final time in [
      checkIn,
      checkIn.subtract(const Duration(seconds: 1)),
    ]) {
      await expectLater(
        local.persistValidatedCheckOut(
          lease: lease,
          id: 'attendance-1',
          reportedAt: time,
        ),
        throwsStateError,
      );
    }

    expect(await countRows('sync_operations'), 1);
  });
}
