// Synthetic debug-only entrypoint. Never import from the production app.
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:talbytk/core/database/app_database.dart';
import 'package:talbytk/features/attendance/data/repositories/attendance_repository.dart';
import 'package:talbytk/features/attendance/domain/services/attendance_pin_verifier.dart';
import 'package:talbytk/features/attendance/presentation/pages/attendance_kiosk_page.dart';
import 'package:talbytk/features/auth/data/datasources/local/auth_token_storage.dart';
import 'package:talbytk/features/auth/domain/entities/auth_entity.dart';
import 'package:talbytk/features/auth/domain/services/account_session_fence.dart';
import 'package:uuid/uuid.dart';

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

AuthSessionEntity _demoSession(String userId) => _session(userId);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kDebugMode) throw StateError('Debug-only attendance demo.');
  try {
    final scenario = await _Demo.create();
    runApp(_DemoApp(scenario: scenario));
  } catch (_) {
    runApp(
      const MaterialApp(
        home: Scaffold(
          body: Center(child: Text('تعذر تهيئة التجربة المعزولة.')),
        ),
      ),
    );
  }
}

final class _Demo {
  _Demo(
    this.directory,
    this.db,
    this.store,
    this.key,
    this.fence,
    this.business,
    this.membership,
    this.repository,
  );

  final Directory directory;
  final AppDatabase db;
  final SecureKeyValueStore store;
  final String key;
  final AccountSessionFence fence;
  final String business;
  final String membership;
  final AttendanceRepository repository;
  String? activeAttendanceId;

  static Future<_Demo> create() async {
    const uuid = Uuid();
    final owner = uuid.v4();
    final business = uuid.v4();
    final membership = uuid.v4();
    final location = uuid.v4();
    final session = _demoSession(owner);
    final fence = AccountSessionFence(() => session);
    final store = FlutterSecureKeyValueStore();
    final key = AttendancePinVerifier.storageKey(
      ownerUserId: owner,
      businessId: business,
      membershipId: membership,
    );
    final directory = await (await getTemporaryDirectory()).createTemp(
      'talbytk-kiosk-demo-',
    );
    final db = AppDatabase.forTesting(
      NativeDatabase(
        File('${directory.path}${Platform.pathSeparator}demo.sqlite'),
      ),
    );
    var ownsKey = false;
    try {
      final now = DateTime.now().toUtc();
      final epoch = now.millisecondsSinceEpoch ~/ 1000;
      final expiry = epoch + 3600;
      if (await store.containsKey(key: key)) {
        throw StateError('Unexpected test key collision.');
      }
      ownsKey = true;
      // Test vector only: PIN 1234. Unique synthetic IDs and one-hour expiry.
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
          'expires_at_ms': expiry * 1000,
          'last_seen_ms': now.millisecondsSinceEpoch,
          'failed_attempts': 0,
          'locked_until_ms': 0,
        }),
      );
      Future<void> addMember(String id, String user, String role) async {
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
            expiry,
            epoch,
          ],
        );
      }

      await addMember(uuid.v4(), owner, 'manager');
      await addMember(membership, uuid.v4(), 'staff');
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
          'Demo location',
          expiry,
          epoch,
        ],
      );
      for (var day = 1; day <= 7; day++) {
        // 24-hour synthetic shifts permit a manual test at any local hour.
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
            day,
            '00:00:00',
            '00:00:00',
            1,
            '2020-01-01',
            epoch,
            epoch,
          ],
        );
      }
      final verifier = AttendancePinVerifier(store);
      final repository = AttendanceRepository(
        database: db,
        verifyPin: verifier.verify,
      );
      return _Demo(
        directory,
        db,
        store,
        key,
        fence,
        business,
        membership,
        repository,
      );
    } catch (_) {
      try {
        await db.close();
      } finally {
        try {
          if (ownsKey) await store.delete(key: key);
        } finally {
          await directory.delete(recursive: true);
        }
      }
      rethrow;
    }
  }

  Future<void> checkIn(String pin) async {
    final result = await repository.checkIn(
      lease: fence.capture(),
      businessId: business,
      membershipId: membership,
      pin: pin,
    );
    activeAttendanceId = result.id;
    debugPrint('KIOSK_DEMO_CHECK_IN_SAVED');
  }

  Future<void> checkOut(String pin) async {
    final attendanceRecordId = activeAttendanceId;
    if (attendanceRecordId == null) throw StateError('No demo check-in.');
    await repository.checkOut(
      lease: fence.capture(),
      businessId: business,
      membershipId: membership,
      attendanceRecordId: attendanceRecordId,
      pin: pin,
    );
    activeAttendanceId = null;
    debugPrint('KIOSK_DEMO_CHECK_OUT_SAVED');
  }

  Future<void> finish() async {
    final records = await db.select(db.attendanceRecords).get();
    final events = await db.select(db.syncOperations).get();
    debugPrint('KIOSK_DEMO_RECORDS: ${records.length}');
    debugPrint('KIOSK_DEMO_OUTBOX: ${events.length}');
    await db.close();
    try {
      await store.delete(key: key);
    } finally {
      await directory.delete(recursive: true);
    }
    debugPrint('KIOSK_DEMO_CLEANUP: OK');
  }
}

class _DemoApp extends StatefulWidget {
  const _DemoApp({required this.scenario});
  final _Demo scenario;
  @override
  State<_DemoApp> createState() => _DemoAppState();
}

class _DemoAppState extends State<_DemoApp> {
  bool _finished = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'IBMPlexSansArabic',
        colorSchemeSeed: const Color(0xFF166B67),
      ),
      home: _finished
          ? const Scaffold(body: Center(child: Text('انتهت التجربة.')))
          : AttendanceKioskPage(
              businessName: 'نشاط تجريبي معزول',
              employeeName: 'موظف تجريبي 01',
              checkIn: widget.scenario.checkIn,
              checkOut: widget.scenario.checkOut,
              onFinish: () async {
                await widget.scenario.finish();
                if (mounted) setState(() => _finished = true);
              },
            ),
    );
  }
}
