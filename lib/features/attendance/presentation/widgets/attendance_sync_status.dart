import 'package:talbytk/features/attendance/data/sync/attendance_auto_sync_driver.dart';

String attendanceLastSyncText(DateTime? timestamp) {
  if (timestamp == null) {
    return 'آخر مزامنة ناجحة: لم تتم بعد';
  }

  final local = timestamp.toLocal();
  final day = local.day.toString().padLeft(2, '0');
  final month = local.month.toString().padLeft(2, '0');
  final hour = local.hour.toString().padLeft(2, '0');
  final minute = local.minute.toString().padLeft(2, '0');
  return 'آخر مزامنة ناجحة: $day/$month/${local.year} $hour:$minute';
}

String attendanceSyncIntervalText(Duration interval) {
  return switch (interval.inMinutes) {
    15 => '15 دقيقة',
    30 => '30 دقيقة',
    60 => 'ساعة',
    1440 => 'يوميًا الساعة 12:00 ص',
    _ => 'غير معروف',
  };
}

String attendanceSyncIntervalLabel(Duration interval) {
  return switch (interval.inMinutes) {
    1440 => 'يوميًا الساعة 12:00 ص',
    _ => 'كل ${attendanceSyncIntervalText(interval)}',
  };
}

String attendanceAutoCheckOutGracePeriodLabel(Duration gracePeriod) {
  return switch (gracePeriod.inMinutes) {
    15 => '15 دقيقة',
    30 => '30 دقيقة',
    60 => 'ساعة',
    120 => 'ساعتين',
    _ => '${gracePeriod.inMinutes} دقيقة',
  };
}

String attendanceSyncStatusText(AttendanceAutoSyncState state) {
  if (state.isSyncing) return 'جارٍ مزامنة بصمات الحضور.';

  return switch (state.status) {
    AttendanceAutoSyncStatus.idle => 'المزامنة التلقائية جاهزة.',
    AttendanceAutoSyncStatus.syncing => 'جارٍ مزامنة بصمات الحضور.',
    AttendanceAutoSyncStatus.succeeded => 'اكتملت آخر دورة مزامنة بنجاح.',
    AttendanceAutoSyncStatus.retryScheduled =>
      'تأجلت المزامنة؛ ستُعاد المحاولة عند توفر الاتصال.',
    AttendanceAutoSyncStatus.authenticationRequired =>
      'يلزم تسجيل الدخول مجددًا لمزامنة الحضور.',
    AttendanceAutoSyncStatus.conflictNeedsReview =>
      'توجد إيصالات مزامنة تحتاج إلى مراجعة.',
    AttendanceAutoSyncStatus.failed => 'تعذرت مزامنة الحضور.',
  };
}
