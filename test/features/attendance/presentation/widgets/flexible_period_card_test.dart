import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/features/attendance/presentation/pages/attendance_kiosk_page.dart';
import 'package:talbytk/features/attendance/presentation/widgets/flexible_period_card.dart';

void main() {
  test(
    'FlexibleAttendanceTimeHelper rolls expected time past midnight in branch timezone',
    () {
      // 2026-12-26 23:30 Asia/Riyadh (UTC+3) = 2026-12-26 20:30 UTC.
      final nowUtc = DateTime.utc(2026, 12, 26, 20, 30);

      final expectedUtc = FlexibleAttendanceTimeHelper.computeExpectedCheckOutUtc(
        pickedTime: const TimeOfDay(hour: 2, minute: 0),
        timezone: 'Asia/Riyadh',
        nowUtc: nowUtc,
      );

      // 2026-12-27 02:00 Asia/Riyadh = 2026-12-26 23:00 UTC.
      expect(expectedUtc, DateTime.utc(2026, 12, 26, 23, 0));
    },
  );

  testWidgets('AttendanceKioskPage renders flexible mode and blocks on full-day leave', (
    tester,
  ) async {
    DateTime? capturedExpected;
    var checkInCalled = false;

    await tester.pumpWidget(
      MaterialApp(
        home: AttendanceKioskPage(
          businessName: 'متجر طلبيتك',
          employeeName: 'أحمد',
          isFlexibleMode: true,
          timezone: 'Asia/Riyadh',
          clock: () => DateTime.utc(2026, 12, 26, 8, 0),
          checkIn: (_) async {},
          checkInFlexible: (pin, expected) async {
            checkInCalled = true;
            capturedExpected = expected;
          },
          checkOut: (_) async {},
        ),
      ),
    );

    expect(find.text('بدء فترة مرنة'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('flexible-expected-4h')));
    await tester.pump();
    expect(find.byKey(const ValueKey('flexible-expected-preview')), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('attendance-pin')), '1234');
    await tester.ensureVisible(find.byKey(const ValueKey('attendance-check-in')));
    await tester.tap(find.byKey(const ValueKey('attendance-check-in')));
    await tester.pumpAndSettle();

    expect(checkInCalled, isTrue);
    expect(capturedExpected, DateTime.utc(2026, 12, 26, 12, 0));

    // Full-day leave disables flexible check-in.
    await tester.pumpWidget(
      MaterialApp(
        home: AttendanceKioskPage(
          key: const ValueKey('leave-page'),
          businessName: 'متجر طلبيتك',
          employeeName: 'أحمد',
          isFlexibleMode: true,
          hasFullDayLeave: true,
          checkIn: (_) async {},
          checkOut: (_) async {},
        ),
      ),
    );

    expect(find.text('الموظف لديه إجازة معتمدة لهذا اليوم.'), findsOneWidget);
    final button = tester.widget<FilledButton>(
      find.byKey(const ValueKey('attendance-check-in')),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('FlexiblePeriodCard triggers extend, skip, and checkOutNow actions', (
    tester,
  ) async {
    DateTime? extendedTo;
    var skipped = false;
    var focusedCheckout = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FlexiblePeriodCard(
            expectedCheckOutAt: DateTime.utc(2026, 12, 26, 14, 0),
            timezone: 'Asia/Riyadh',
            busy: false,
            clock: () => DateTime.utc(2026, 12, 26, 12, 0),
            onExtend: (next) async {
              extendedTo = next;
            },
            onSkip: () async {
              skipped = true;
            },
            onCheckOutNow: () {
              focusedCheckout = true;
            },
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('flexible-extend-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('+1 ساعة'));
    await tester.pumpAndSettle();
    expect(extendedTo, DateTime.utc(2026, 12, 26, 15, 0));

    await tester.tap(find.byKey(const ValueKey('flexible-skip-button')));
    await tester.pump();
    expect(skipped, isTrue);

    await tester.tap(find.byKey(const ValueKey('flexible-checkout-now-button')));
    await tester.pump();
    expect(focusedCheckout, isTrue);
  });
}
