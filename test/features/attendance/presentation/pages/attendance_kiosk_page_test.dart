import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/features/attendance/presentation/pages/attendance_kiosk_page.dart';

void main() {
  const pin = ValueKey('attendance-pin');
  const checkIn = ValueKey('attendance-check-in');
  const checkOut = ValueKey('attendance-check-out');

  Future<void> show(
    WidgetTester tester, {
    required Future<void> Function(String) onIn,
    required Future<void> Function(String) onOut,
    AttendanceKioskStatus initialStatus = AttendanceKioskStatus.notStarted,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AttendanceKioskPage(
          businessName: 'Test business',
          employeeName: 'Test worker',
          checkIn: onIn,
          checkOut: onOut,
          initialStatus: initialStatus,
        ),
      ),
    );
  }

  bool inEnabled(WidgetTester tester) =>
      tester.widget<FilledButton>(find.byKey(checkIn)).onPressed != null;
  bool outEnabled(WidgetTester tester) =>
      tester.widget<OutlinedButton>(find.byKey(checkOut)).onPressed != null;

  testWidgets('invalid PIN format never reaches callback', (tester) async {
    var calls = 0;
    await show(
      tester,
      onIn: (_) async {
        calls++;
      },
      onOut: (_) async {},
    );
    await tester.enterText(find.byKey(pin), '12');
    await tester.ensureVisible(find.byKey(checkIn));
    await tester.tap(find.byKey(checkIn));
    await tester.pumpAndSettle();
    expect(calls, 0);
    expect(tester.widget<TextField>(find.byKey(pin)).controller!.text, isEmpty);
    expect(outEnabled(tester), isFalse);
  });

  testWidgets('successful punches clear PIN and update actions', (
    tester,
  ) async {
    final calls = <String>[];
    await show(
      tester,
      onIn: (value) async {
        calls.add('in:$value');
      },
      onOut: (value) async {
        calls.add('out:$value');
      },
    );
    expect(inEnabled(tester), isTrue);
    expect(outEnabled(tester), isFalse);
    await tester.enterText(find.byKey(pin), '1234');
    await tester.ensureVisible(find.byKey(checkIn));
    await tester.tap(find.byKey(checkIn));
    await tester.pumpAndSettle();
    expect(inEnabled(tester), isFalse);
    expect(outEnabled(tester), isTrue);
    expect(tester.widget<TextField>(find.byKey(pin)).controller!.text, isEmpty);
    await tester.enterText(find.byKey(pin), '1234');
    await tester.ensureVisible(find.byKey(checkOut));
    await tester.tap(find.byKey(checkOut));
    await tester.pumpAndSettle();
    expect(calls, ['in:1234', 'out:1234']);
    expect(inEnabled(tester), isTrue);
    expect(outEnabled(tester), isFalse);
    await tester.enterText(find.byKey(pin), '1234');
    await tester.ensureVisible(find.byKey(checkIn));
    await tester.tap(find.byKey(checkIn));
    await tester.pumpAndSettle();
    expect(calls, ['in:1234', 'out:1234', 'in:1234']);
    expect(inEnabled(tester), isFalse);
    expect(outEnabled(tester), isTrue);
  });

  testWidgets('pending, rejected, and conflicting periods block new actions', (
    tester,
  ) async {
    for (final status in [
      AttendanceKioskStatus.checkoutPending,
      AttendanceKioskStatus.checkoutRejected,
      AttendanceKioskStatus.conflict,
    ]) {
      await show(
        tester,
        initialStatus: status,
        onIn: (_) async {},
        onOut: (_) async {},
      );
      expect(inEnabled(tester), isFalse);
      expect(outEnabled(tester), isFalse);
    }
  });

  testWidgets('failed verification permits retry but does not advance status', (
    tester,
  ) async {
    await show(
      tester,
      onIn: (_) async {
        throw StateError('test error');
      },
      onOut: (_) async {},
    );
    await tester.enterText(find.byKey(pin), '1235');
    await tester.ensureVisible(find.byKey(checkIn));
    await tester.tap(find.byKey(checkIn));
    await tester.pumpAndSettle();
    expect(inEnabled(tester), isTrue);
    expect(outEnabled(tester), isFalse);
    expect(tester.widget<TextField>(find.byKey(pin)).controller!.text, isEmpty);
    expect(find.textContaining('test error'), findsNothing);
  });

  testWidgets('pending verification disables both actions', (tester) async {
    final gate = Completer<void>();
    var calls = 0;
    await show(
      tester,
      onIn: (_) {
        calls++;
        return gate.future;
      },
      onOut: (_) async {},
    );
    await tester.enterText(find.byKey(pin), '1234');
    await tester.ensureVisible(find.byKey(checkIn));
    await tester.tap(find.byKey(checkIn));
    await tester.pump();
    expect(inEnabled(tester), isFalse);
    expect(outEnabled(tester), isFalse);
    expect(calls, 1);
    gate.complete();
    await tester.pumpAndSettle();
    expect(outEnabled(tester), isTrue);
  });
}
