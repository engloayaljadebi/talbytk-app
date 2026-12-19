import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/core/database/app_database.dart';
import 'package:talbytk/features/attendance/data/repositories/attendance_repository.dart';
import 'package:talbytk/features/attendance/domain/services/attendance_pin_verifier.dart';
import 'package:talbytk/features/auth/data/datasources/local/auth_token_storage.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';
import 'package:uuid/uuid.dart';

import '../data/datasources/local/attendance_local_datasource_test.dart'
    show makeSession;

/// Test-only synthetic credentials and isolated database.
/// Never import this file from lib/ or use it for real employees.
Future<void> runRealPinAttendanceScenario({
  required Directory directory,
  required SecureKeyValueStore store,
}) async {
  const uuid = Uuid();
  final owner = uuid.v4();
  final business = uuid.v4();
  final membership = uuid.v4();
  final actor = uuid.v4();
  final location = uuid.v4();
  final employee = uuid.v4();
  final session = makeSession(owner);
  final fence = AccountSessionFence(() => session);
  final lease = fence.capture();
  final base = DateTime.utc(2026, 12, 4, 19);
  var now = base;
  final epoch = base.millisecondsSinceEpoch ~/ 1000;
  final key = AttendancePinVerifier.storageKey(
    ownerUserId: owner,
    businessId: business,
    membershipId: membership,
  );
  final file = File(
    '${directory.path}${Platform.pathSeparator}attendance.sqlite',
  );
  AppDatabase openDb() => AppDatabase.forTesting(NativeDatabase(file));
  var db = openDb();
  AttendanceRepository repository() {
    final verifier = AttendancePinVerifier(store, clock: () => now);
    return AttendanceRepository(
      database: db,
      clock: () => now,
      verifyPin: verifier.verify,
    );
  }

  Future<void> addMembership(String id, String user, String role) async {
    await db.customStatement(
      '''
      INSERT INTO business_membership_cache_records (
        owner_user_id, business_membership_id, user_id, business_id,
        status, role_codes_json, joined_at, cache_expires_at, last_synced_at
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?);
      ''',
      [
        owner,
        id,
        user,
        business,
        'active',
        jsonEncode([role]),
        epoch - 86400,
        epoch + 86400,
        epoch - 60,
      ],
    );
  }

  Future<Map<String, dynamic>> credential() async =>
      jsonDecode((await store.read(key: key))!) as Map<String, dynamic>;

  var ownsTestKey = false;
  try {
    // Known independent PBKDF2 vector from the previous security tests.
    // Its PIN (1234) and fixed salt are test data ONLY.
    expect(await store.containsKey(key: key), isFalse);
    ownsTestKey = true;
    await store.write(
      key: key,
      value: jsonEncode({
        'schema': 1,
        'owner_user_id': owner,
        'business_id': business,
        'membership_id': membership,
        'pin_version': 1,
        'iterations': attendancePinIterations,
        'salt': 'AAECAwQFBgcICQoLDA0ODw==',
        'verifier': 'nznZxxwixMRZvCy6zG104hhBhdZx2R8KNKaDRBOghJ0=',
        'expires_at_ms': base
            .add(const Duration(days: 1))
            .millisecondsSinceEpoch,
        'last_seen_ms': base.millisecondsSinceEpoch,
        'failed_attempts': 0,
        'locked_until_ms': 0,
      }),
    );

    await addMembership(actor, owner, 'manager');
    await addMembership(membership, employee, 'staff');
    await db.customStatement(
      '''
      INSERT INTO business_location_cache_records (
        owner_user_id, business_id, location_id, timezone, name,
        cache_expires_at, last_synced_at
      ) VALUES (?, ?, ?, ?, ?, ?, ?);
      ''',
      [
        owner,
        business,
        location,
        'Asia/Aden',
        'Synthetic test location',
        epoch + 86400,
        epoch - 60,
      ],
    );
    await db.customStatement(
      '''
      INSERT INTO employee_work_schedule_records (
        id, owner_user_id, business_membership_id, business_location_id,
        day_of_week, starts_at, ends_at, end_day_offset,
        effective_from, created_at, updated_at
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?);
      ''',
      [
        uuid.v4(),
        owner,
        membership,
        location,
        5,
        '22:00:00',
        '06:00:00',
        1,
        '2026-12-01',
        epoch,
        epoch,
      ],
    );

    // Real verifier, not a boolean stub.
    final repo = repository();
    await expectLater(
      repo.checkIn(
        lease: lease,
        businessId: business,
        membershipId: membership,
        pin: '1235',
      ),
      throwsA(
        isA<StateError>().having(
          (e) => e.toString(),
          'message',
          contains('PIN verification failed'),
        ),
      ),
    );
    expect((await credential())['failed_attempts'], 1);
    expect(await db.select(db.attendanceRecords).get(), isEmpty);
    expect(await db.select(db.syncOperations).get(), isEmpty);

    final first = await repo.checkIn(
      lease: lease,
      businessId: business,
      membershipId: membership,
      pin: '1234',
    );
    expect(first.ownerUserId, owner);
    expect(first.businessMembershipId, membership);
    expect(first.workDate, '2026-12-04');
    expect(first.checkInReportedAt?.toUtc(), base);
    expect(first.checkInAt?.toUtc(), base);
    expect(first.checkInTimeTrusted, isTrue);
    expect(first.checkInApprovalStatus, 'approved');
    expect(first.requiresReview, isFalse);
    expect((await credential())['failed_attempts'], 0);
    expect(await db.select(db.syncOperations).get(), hasLength(1));

    // Reopen the isolated on-disk database, not the user's real database.
    await db.close();
    db = openDb();
    final persisted = await db.select(db.attendanceRecords).getSingle();
    expect(persisted.id, first.id);
    expect(persisted.checkInReportedAt?.toUtc(), base);
    expect(await db.select(db.syncOperations).get(), hasLength(1));

    now = base.add(const Duration(hours: 8));
    final last = await repository().checkOut(
      lease: lease,
      businessId: business,
      membershipId: membership,
      attendanceRecordId: first.id,
      pin: '1234',
    );
    expect(last.id, first.id);
    expect(last.workDate, first.workDate);
    expect(last.checkOutReportedAt?.toUtc(), now);
    expect(last.checkOutAt?.toUtc(), now);
    expect(last.checkOutTimeTrusted, isTrue);
    expect(last.checkOutApprovalStatus, 'approved');
    expect(await db.select(db.attendanceRecords).get(), hasLength(1));

    final events = await db.select(db.syncOperations).get();
    expect(events, hasLength(2));
    expect(events.map((e) => e.operation).toSet(), {'check_in', 'check_out'});
    for (final event in events) {
      expect(event.ownerUserId, owner);
      expect(event.entityType, 'attendance');
      expect(event.entityId, first.id);
      expect(event.status, 'pending');
      final payload = jsonDecode(event.payloadJson) as Map<String, dynamic>;
      expect(payload['idempotency_key'], event.id);
      expect(payload['client_attendance_id'], first.id);
      expect(
        payload['reported_at'],
        (event.operation == 'check_in' ? base : now).toIso8601String(),
      );
      expect(payload.keys.any((k) => k.toLowerCase().contains('pin')), isFalse);
      expect(payload.containsKey('salt'), isFalse);
      expect(payload.containsKey('verifier'), isFalse);
    }
    expect((await credential())['failed_attempts'], 0);
    final integrity = await db
        .customSelect('PRAGMA integrity_check;')
        .getSingle();
    expect(integrity.read<String>('integrity_check'), 'ok');
  } finally {
    try {
      await db.close();
    } finally {
      // Only the randomly scoped test credential is removed.
      if (ownsTestKey) {
        await store.delete(key: key);
      }
    }
  }
}
