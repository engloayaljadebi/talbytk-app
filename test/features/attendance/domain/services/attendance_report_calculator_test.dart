import 'package:flutter_test/flutter_test.dart';
import 'package:talbytk/core/database/app_database.dart';
import 'package:talbytk/features/attendance/data/datasources/local/attendance_management_local_datasource.dart';
import 'package:talbytk/features/attendance/domain/services/attendance_report_calculator.dart';

AttendanceManagedRecordItem _makeItem({
  required String id,
  required String membershipId,
  required String workDate,
  DateTime? checkInReported,
  DateTime? checkInApproved,
  String checkInStatus = 'pending',
  DateTime? checkOutReported,
  DateTime? checkOutApproved,
  String checkOutStatus = 'pending',
}) {
  final ts = DateTime.utc(2026, 12, 1, 8, 0);
  final record = AttendanceRecord(
    id: id,
    ownerUserId: 'owner-1',
    serverAttendanceId: 'srv-$id',
    businessMembershipId: membershipId,
    businessLocationId: 'loc-1',
    timezoneAtEvent: 'Asia/Aden',
    workDate: workDate,
    checkInAt: checkInApproved,
    checkInReportedAt: checkInReported,
    checkInReceivedAt: checkInReported,
    checkInSource: 'kiosk',
    checkInTimeTrusted: checkInApproved != null,
    checkInApprovalStatus: checkInStatus,
    checkInApprovedByUserId: null,
    checkInApprovedAt: null,
    checkInApprovalReason: null,
    checkOutAt: checkOutApproved,
    checkOutReportedAt: checkOutReported,
    checkOutReceivedAt: checkOutReported,
    checkOutSource: checkOutReported != null ? 'kiosk' : null,
    checkOutTimeTrusted: checkOutApproved != null,
    checkOutApprovalStatus: checkOutStatus,
    checkOutApprovedByUserId: null,
    checkOutApprovedAt: null,
    checkOutApprovalReason: null,
    recordedByUserId: 'owner-1',
    notes: null,
    correctedByUserId: null,
    correctionReason: null,
    correctedAt: null,
    requiresReview: false,
    version: 1,
    createdAt: ts,
    updatedAt: ts,
  );
  return AttendanceManagedRecordItem(
    record: record,
    syncState: AttendanceRecordSyncState.synced,
    hasOutboxOperation: false,
  );
}

void main() {
  test(
    'merges overlapping shifts for business open hours and separates employee hours',
    () {
      final members = [
        const AttendanceMemberSummary(
          membershipId: 'm-1',
          userId: 'u-1',
          displayName: 'أحمد (@ahmed · موظف)',
          roleCodes: ['staff'],
          isManagerOrOwner: false,
        ),
        const AttendanceMemberSummary(
          membershipId: 'm-2',
          userId: 'u-2',
          displayName: 'سالم (@salem · موظف)',
          roleCodes: ['staff'],
          isManagerOrOwner: false,
        ),
      ];

      final records = [
        // Day 1: m-1 works 08:00-14:00 (6h, approved), m-2 works 12:00-20:00 (8h, pending).
        // Business open hours for Day 1 = 08:00-20:00 = 12h. Approved open = 6h.
        _makeItem(
          id: 'r-1',
          membershipId: 'm-1',
          workDate: '2026-12-01',
          checkInReported: DateTime.utc(2026, 12, 1, 8, 0),
          checkInApproved: DateTime.utc(2026, 12, 1, 8, 0),
          checkInStatus: 'approved',
          checkOutReported: DateTime.utc(2026, 12, 1, 14, 0),
          checkOutApproved: DateTime.utc(2026, 12, 1, 14, 0),
          checkOutStatus: 'approved',
        ),
        _makeItem(
          id: 'r-2',
          membershipId: 'm-2',
          workDate: '2026-12-01',
          checkInReported: DateTime.utc(2026, 12, 1, 12, 0),
          checkInStatus: 'pending',
          checkOutReported: DateTime.utc(2026, 12, 1, 20, 0),
          checkOutStatus: 'pending',
        ),
        // Day 2: m-1 works morning 08:00-12:00 (4h) + m-2 works evening 16:00-21:15 (5h 15m).
        // Disjoint shifts -> Business open for Day 2 = 9h 15m.
        _makeItem(
          id: 'r-3',
          membershipId: 'm-1',
          workDate: '2026-12-02',
          checkInReported: DateTime.utc(2026, 12, 2, 8, 0),
          checkInStatus: 'pending',
          checkOutReported: DateTime.utc(2026, 12, 2, 12, 0),
          checkOutStatus: 'pending',
        ),
        _makeItem(
          id: 'r-4',
          membershipId: 'm-2',
          workDate: '2026-12-02',
          checkInReported: DateTime.utc(2026, 12, 2, 16, 0),
          checkInStatus: 'pending',
          checkOutReported: DateTime.utc(2026, 12, 2, 21, 15),
          checkOutStatus: 'pending',
        ),
        // Day 3: open punch (no checkout yet), rejected punch on Day 4 ignored.
        _makeItem(
          id: 'r-5',
          membershipId: 'm-1',
          workDate: '2026-12-03',
          checkInReported: DateTime.utc(2026, 12, 3, 9, 0),
          checkInStatus: 'pending',
        ),
        _makeItem(
          id: 'r-6',
          membershipId: 'm-2',
          workDate: '2026-12-04',
          checkInReported: DateTime.utc(2026, 12, 4, 9, 0),
          checkInStatus: 'rejected',
          checkOutReported: DateTime.utc(2026, 12, 4, 17, 0),
          checkOutStatus: 'rejected',
        ),
      ];

      final report = AttendanceReportCalculator.buildReport(
        members: members,
        periodRecords: records,
      );

      expect(report.businessOpenDays, 3);
      expect(report.businessCompletedDays, 2);
      expect(report.openRecordsCount, 1);
      expect(
        report.businessOpenDuration,
        const Duration(hours: 21, minutes: 15),
      );
      expect(report.approvedBusinessOpenDuration, const Duration(hours: 6));
      expect(
        report.totalEmployeesWorkedDuration,
        const Duration(hours: 23, minutes: 15),
      );

      final ahmed = report.findEmployee('m-1')!;
      expect(ahmed.workedDays, 3);
      expect(ahmed.completedDays, 2);
      expect(ahmed.openDays, 1);
      expect(ahmed.totalDuration, const Duration(hours: 10));
      expect(ahmed.approvedDuration, const Duration(hours: 6));

      final salem = report.findEmployee('m-2')!;
      expect(salem.workedDays, 2);
      expect(salem.completedDays, 2);
      expect(salem.openDays, 0);
      expect(salem.totalDuration, const Duration(hours: 13, minutes: 15));
      expect(salem.approvedDuration, Duration.zero);
    },
  );

  test(
    'counts workdays once and sums all periods including overnight work',
    () {
      final members = [
        const AttendanceMemberSummary(
          membershipId: 'm-1',
          userId: 'u-1',
          displayName: 'أحمد',
          roleCodes: ['staff'],
          isManagerOrOwner: false,
        ),
        const AttendanceMemberSummary(
          membershipId: 'm-2',
          userId: 'u-2',
          displayName: 'سالم',
          roleCodes: ['staff'],
          isManagerOrOwner: false,
        ),
      ];
      final records = [
        _makeItem(
          id: 'm1-p1',
          membershipId: 'm-1',
          workDate: '2026-12-01',
          checkInReported: DateTime.utc(2026, 12, 1, 8),
          checkInApproved: DateTime.utc(2026, 12, 1, 8),
          checkInStatus: 'approved',
          checkOutReported: DateTime.utc(2026, 12, 1, 12),
          checkOutApproved: DateTime.utc(2026, 12, 1, 12),
          checkOutStatus: 'approved',
        ),
        _makeItem(
          id: 'm1-p2',
          membershipId: 'm-1',
          workDate: '2026-12-01',
          checkInReported: DateTime.utc(2026, 12, 1, 12, 30),
          checkInApproved: DateTime.utc(2026, 12, 1, 12, 30),
          checkInStatus: 'approved',
          checkOutReported: DateTime.utc(2026, 12, 1, 15),
          checkOutApproved: DateTime.utc(2026, 12, 1, 15),
          checkOutStatus: 'approved',
        ),
        _makeItem(
          id: 'm1-p3',
          membershipId: 'm-1',
          workDate: '2026-12-01',
          checkInReported: DateTime.utc(2026, 12, 1, 16),
          checkInApproved: DateTime.utc(2026, 12, 1, 16),
          checkInStatus: 'approved',
          checkOutReported: DateTime.utc(2026, 12, 1, 18),
          checkOutApproved: DateTime.utc(2026, 12, 1, 18),
          checkOutStatus: 'approved',
        ),
        _makeItem(
          id: 'm1-p4',
          membershipId: 'm-1',
          workDate: '2026-12-01',
          checkInReported: DateTime.utc(2026, 12, 1, 18, 30),
          checkInApproved: DateTime.utc(2026, 12, 1, 18, 30),
          checkInStatus: 'approved',
        ),
        _makeItem(
          id: 'm2-overnight',
          membershipId: 'm-2',
          workDate: '2026-12-01',
          checkInReported: DateTime.utc(2026, 12, 1, 22),
          checkInApproved: DateTime.utc(2026, 12, 1, 22),
          checkInStatus: 'approved',
          checkOutReported: DateTime.utc(2026, 12, 2, 2),
          checkOutApproved: DateTime.utc(2026, 12, 2, 2),
          checkOutStatus: 'approved',
        ),
      ];

      final report = AttendanceReportCalculator.buildReport(
        members: members,
        periodRecords: records,
      );

      expect(report.businessOpenDays, 1);
      expect(report.businessCompletedDays, 1);
      expect(report.businessCompletedPeriods, 4);
      expect(
        report.businessOpenDuration,
        const Duration(hours: 12, minutes: 30),
      );

      final ahmed = report.findEmployee('m-1')!;
      expect(ahmed.workedDays, 1);
      expect(ahmed.completedDays, 1);
      expect(ahmed.openDays, 1);
      expect(ahmed.totalPeriods, 4);
      expect(ahmed.completedPeriods, 3);
      expect(ahmed.openPeriods, 1);
      expect(ahmed.totalDuration, const Duration(hours: 8, minutes: 30));

      final salem = report.findEmployee('m-2')!;
      expect(salem.workedDays, 1);
      expect(salem.completedDays, 1);
      expect(salem.totalPeriods, 1);
      expect(salem.totalDuration, const Duration(hours: 4));
    },
  );

  test('formatDurationCompact formats hours and minutes concisely', () {
    expect(
      AttendanceReportCalculator.formatDurationCompact(Duration.zero),
      '0س',
    );
    expect(
      AttendanceReportCalculator.formatDurationCompact(
        const Duration(minutes: 45),
      ),
      '45د',
    );
    expect(
      AttendanceReportCalculator.formatDurationCompact(
        const Duration(hours: 8),
      ),
      '8س',
    );
    expect(
      AttendanceReportCalculator.formatDurationCompact(
        const Duration(hours: 164, minutes: 30),
      ),
      '164س 30د',
    );
  });
}
