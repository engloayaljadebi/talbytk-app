import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/core/database/app_database.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_management_local_datasource.dart';
import 'package:talbytk/features/auth/domain/entities/auth_entity.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';

import 'attendance_local_datasource_test.dart' show makeSession;

String _uuid(int n) =>
    '00000000-0000-4000-8000-${n.toString().padLeft(12, '0')}';

void main() {
  final ownerId = _uuid(1);
  final staffUserId = _uuid(2);
  final businessId = _uuid(10);
  final managerMembershipId = _uuid(20);
  final staffMembershipId = _uuid(21);
  final locationId = _uuid(30);

  late AppDatabase db;
  late AttendanceManagementLocalDataSource local;
  late AuthSessionEntity? session;
  late AccountSessionFence fence;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    local = AttendanceManagementLocalDataSource(
      db,
      clock: () => DateTime.utc(2026, 12, 8, 8, 0),
    );
    session = makeSession(ownerId);
    fence = AccountSessionFence(() => session);

    final now = DateTime.utc(2026, 12, 8, 5, 0);
    final expires = now.add(const Duration(hours: 24));
    await db.into(db.businessLocationCacheRecords).insert(
      BusinessLocationCacheRecordsCompanion.insert(
        ownerUserId: ownerId,
        businessId: businessId,
        locationId: locationId,
        timezone: 'Asia/Aden',
        name: 'الفرع الرئيسي',
        cacheExpiresAt: expires,
        lastSyncedAt: now,
      ),
    );
    await db.into(db.businessMembershipCacheRecords).insert(
      BusinessMembershipCacheRecordsCompanion.insert(
        ownerUserId: ownerId,
        businessMembershipId: managerMembershipId,
        userId: ownerId,
        businessId: businessId,
        status: 'active',
        roleCodesJson: jsonEncode(['manager']),
        joinedAt: now,
        cacheExpiresAt: expires,
        lastSyncedAt: now,
      ),
    );
    await db.into(db.businessMembershipCacheRecords).insert(
      BusinessMembershipCacheRecordsCompanion.insert(
        ownerUserId: ownerId,
        businessMembershipId: staffMembershipId,
        userId: staffUserId,
        businessId: businessId,
        status: 'active',
        roleCodesJson: jsonEncode(['staff']),
        joinedAt: now,
        cacheExpiresAt: expires,
        lastSyncedAt: now,
      ),
    );
  });

  tearDown(() async => db.close());

  test('cached role lookup grants manager and hides staff', () async {
    expect(
      await local.findCachedManagerBusinessId(ownerUserId: ownerId),
      businessId,
    );
    expect(
      await local.isCachedStaffOnly(
        ownerUserId: ownerId,
        businessId: businessId,
      ),
      isFalse,
    );

    final staffOnlyUser = _uuid(99);
    await db.into(db.businessMembershipCacheRecords).insert(
      BusinessMembershipCacheRecordsCompanion.insert(
        ownerUserId: staffOnlyUser,
        businessMembershipId: _uuid(29),
        userId: staffOnlyUser,
        businessId: businessId,
        status: 'active',
        roleCodesJson: jsonEncode(['staff']),
        joinedAt: DateTime.utc(2026, 12, 8),
        cacheExpiresAt: DateTime.utc(2026, 12, 9),
        lastSyncedAt: DateTime.utc(2026, 12, 8),
      ),
    );

    expect(
      await local.findCachedManagerBusinessId(ownerUserId: staffOnlyUser),
      isNull,
    );
    expect(
      await local.isCachedStaffOnly(
        ownerUserId: staffOnlyUser,
        businessId: businessId,
      ),
      isTrue,
    );
  });

  test('loadHistoryRecords enforces 31-day cap and flags pending outbox rows', () async {
    final lease = fence.capture();

    await expectLater(
      local.loadHistoryRecords(
        lease: lease,
        businessId: businessId,
        fromWorkDate: '2026-11-01',
        toWorkDate: '2026-12-03',
      ),
      throwsArgumentError,
    );

    final pendingId = _uuid(100);
    final syncedId = _uuid(101);
    final ts = DateTime.utc(2026, 12, 8, 5, 0);

    await db.into(db.attendanceRecords).insert(
      AttendanceRecordsCompanion.insert(
        id: pendingId,
        ownerUserId: ownerId,
        serverAttendanceId: const Value(null),
        businessMembershipId: staffMembershipId,
        businessLocationId: locationId,
        timezoneAtEvent: 'Asia/Aden',
        workDate: '2026-12-08',
        checkInReportedAt: Value(ts),
        checkInSource: 'kiosk',
        requiresReview: const Value(true),
        createdAt: ts,
        updatedAt: ts,
      ),
    );
    await db.into(db.syncOperations).insert(
      SyncOperationsCompanion.insert(
        id: 'attendance:check_in:$pendingId',
        ownerUserId: Value(ownerId),
        entityType: 'attendance',
        entityId: pendingId,
        operation: 'check_in',
        payloadJson: '{}',
        createdAt: ts,
      ),
    );
    await db.into(db.attendanceRecords).insert(
      AttendanceRecordsCompanion.insert(
        id: syncedId,
        ownerUserId: ownerId,
        serverAttendanceId: Value(syncedId),
        businessMembershipId: managerMembershipId,
        businessLocationId: locationId,
        timezoneAtEvent: 'Asia/Aden',
        workDate: '2026-12-07',
        checkInAt: Value(ts),
        checkInSource: 'kiosk',
        requiresReview: const Value(true),
        createdAt: ts,
        updatedAt: ts,
      ),
    );

    final items = await local.loadHistoryRecords(
      lease: lease,
      businessId: businessId,
      fromWorkDate: '2026-12-01',
      toWorkDate: '2026-12-08',
    );
    expect(items, hasLength(2));
    expect(items[0].record.id, pendingId);
    expect(items[0].syncState, AttendanceRecordSyncState.pendingSync);
    expect(items[0].canReview, isFalse);

    expect(items[1].record.id, syncedId);
    expect(items[1].syncState, AttendanceRecordSyncState.synced);
    expect(items[1].canReview, isTrue);
  });

  test('localWallTimeToUtcIso converts Asia/Aden UTC+3 to UTC accurately', () {
    final utcIso = local.localWallTimeToUtcIso(
      workDate: '2026-12-08',
      hour: 8,
      minute: 30,
      timezone: 'Asia/Aden',
    );
    expect(utcIso, '2026-12-08T05:30:00Z');
  });
}
