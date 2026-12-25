import 'package:flutter/material.dart';
import 'package:talbytk/core/theme/app_text_styles.dart';
import 'package:flutter/services.dart';
import 'package:talbytk/features/attendance/presentation/widgets/attendance_ui_style.dart';

enum AttendanceKioskStatus {
  notStarted,
  checkedIn,
  checkedOut,
  checkoutPending,
  checkoutRejected,
  conflict,
}

/// Presentation only. The callbacks must perform real repository validation.
/// Recreate with a new key when changing employee or session.
final class AttendanceKioskPage extends StatefulWidget {
  const AttendanceKioskPage({
    super.key,
    required this.businessName,
    required this.employeeName,
    required this.checkIn,
    required this.checkOut,
    this.initialStatus = AttendanceKioskStatus.notStarted,
    this.onFinish,
    this.showAppBar = true,
  });

  final String businessName;
  final String employeeName;
  final Future<void> Function(String pin) checkIn;
  final Future<void> Function(String pin) checkOut;
  final AttendanceKioskStatus initialStatus;
  final Future<void> Function()? onFinish;
  final bool showAppBar;

  @override
  State<AttendanceKioskPage> createState() => _AttendanceKioskPageState();
}

class _AttendanceKioskPageState extends State<AttendanceKioskPage> {
  final _pin = TextEditingController();
  late AttendanceKioskStatus _status;
  bool _busy = false;
  bool _error = false;
  String _message = '';

  @override
  void initState() {
    super.initState();
    _status = widget.initialStatus;
  }

  @override
  void didUpdateWidget(covariant AttendanceKioskPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialStatus != widget.initialStatus && !_busy) {
      _status = widget.initialStatus;
    }
  }

  @override
  void dispose() {
    _pin.dispose();
    super.dispose();
  }

  Future<void> _submit({required bool checkout}) async {
    if (_busy) return;
    if (checkout
        ? _status != AttendanceKioskStatus.checkedIn
        : _status != AttendanceKioskStatus.notStarted &&
              _status != AttendanceKioskStatus.checkedOut) {
      return;
    }
    final pin = _pin.text;
    _pin.clear();
    FocusScope.of(context).unfocus();
    if (!RegExp(r'^[0-9]{4,8}$').hasMatch(pin)) {
      setState(() {
        _error = true;
        _message = 'أدخل الرقم السري من 4 إلى 8 أرقام.';
      });
      return;
    }
    setState(() {
      _busy = true;
      _error = false;
      _message = '';
    });
    try {
      await (checkout ? widget.checkOut(pin) : widget.checkIn(pin));
      if (!mounted) return;
      setState(() {
        _status = checkout
            ? AttendanceKioskStatus.checkedOut
            : AttendanceKioskStatus.checkedIn;
        _message = checkout
            ? 'تم حفظ الانصراف محلياً.'
            : 'تم حفظ الحضور محلياً.';
      });
    } catch (error) {
      if (!mounted) return;
      final String message;
      final errorText = error.toString();
      if (errorText.contains('No matching work shift')) {
        message =
            'لا يوجد جدول دوام فعّال لهذا الموظف الآن — أضف جدول دوام أولاً.';
      } else if (errorText.contains('attendance period is already open')) {
        message = 'لدى الموظف فترة دوام مفتوحة؛ سجّل الانصراف أولاً.';
      } else if (errorText.contains('Multiple open attendance periods')) {
        message =
            'يوجد تعارض في فترات الدوام المفتوحة؛ راجع المدير قبل المتابعة.';
      } else if (errorText.contains('active full-day leave')) {
        message = 'الموظف لديه إجازة معتمدة لهذا اليوم.';
      } else if (errorText.contains('PIN verification failed')) {
        message =
            'الرقم السري (PIN) غير صحيح أو مقفل مؤقتاً بعد محاولات خاطئة.';
      } else if (errorText.contains('Attendance PIN operation failed')) {
        message =
            'تعذر التحقق من الرقم السري مع الخادم — تأكد من الاتصال بالإنترنت أو الرقم السري.';
      } else {
        message =
            'تعذر تسجيل العملية. تحقق من الرقم السري أو جدول الدوام والصلاحية.';
      }
      setState(() {
        _error = true;
        _message = message;
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _finish() async {
    if (_busy || widget.onFinish == null) return;
    _pin.clear();
    setState(() => _busy = true);
    try {
      await widget.onFinish!();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = true;
        _message = 'تعذر إنهاء الجلسة التجريبية.';
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final status = switch (_status) {
      AttendanceKioskStatus.notStarted => 'لم يسجل الحضور',
      AttendanceKioskStatus.checkedIn => 'الحضور مسجل محلياً',
      AttendanceKioskStatus.checkedOut =>
        'اكتملت الفترة الأخيرة؛ يمكن بدء فترة جديدة',
      AttendanceKioskStatus.checkoutPending =>
        'الانصراف قيد المراجعة؛ لا يمكن بدء فترة جديدة الآن',
      AttendanceKioskStatus.checkoutRejected =>
        'رُفض الانصراف؛ الفترة ما زالت مفتوحة وتحتاج مراجعة الإدارة',
      AttendanceKioskStatus.conflict =>
        'تعارض في فترات الحضور؛ راجع المدير قبل المتابعة',
    };
    final blocked =
        _status == AttendanceKioskStatus.checkoutPending ||
        _status == AttendanceKioskStatus.checkoutRejected ||
        _status == AttendanceKioskStatus.conflict;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AttendanceUi.canvas(context),
        appBar: widget.showAppBar
            ? AppBar(
                backgroundColor: AttendanceUi.canvas(context),
                surfaceTintColor: Colors.transparent,
                title: const Text('الحضور والانصراف'),
              )
            : null,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: AttendanceElevatedCard(
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
                  radius: 24,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: AttendanceIconBadge(
                          icon: Icons.badge_outlined,
                          size: 56,
                          iconSize: 26,
                          radius: 16,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        widget.businessName,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: AppFontSizes.bodyLarge,
                          fontWeight: AppFontWeights.bold,
                          color: AttendanceUi.textPrimary(context),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.employeeName,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: AppFontSizes.smallPlus,
                          fontWeight: AppFontWeights.medium,
                          color: AttendanceUi.textSecondary(context),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: AttendanceUi.fieldFill(context),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.schedule_outlined,
                              color: AttendanceUi.accentRed,
                              size: 19,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                status,
                                style: TextStyle(
                                  fontSize: AppFontSizes.smallPlus,
                                  fontWeight: AppFontWeights.medium,
                                  color: AttendanceUi.textPrimary(context),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        key: const ValueKey('attendance-pin'),
                        controller: _pin,
                        enabled: !_busy && !blocked,
                        obscureText: true,
                        enableSuggestions: false,
                        autocorrect: false,
                        enableIMEPersonalizedLearning: false,
                        keyboardType: TextInputType.number,
                        textDirection: TextDirection.ltr,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: AppFontSizes.bodyLarge,
                          fontWeight: AppFontWeights.semiBold,
                          color: AttendanceUi.textPrimary(context),
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(8),
                        ],
                        decoration: AttendanceUi.fieldDecoration(
                          context,
                          hintText: 'الرقم السري PIN',
                          prefixIcon: Icons.lock_outline_rounded,
                        ),
                      ),
                      const SizedBox(height: 16),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          boxShadow:
                              !_busy &&
                                  (_status ==
                                          AttendanceKioskStatus.notStarted ||
                                      _status ==
                                          AttendanceKioskStatus.checkedOut)
                              ? AttendanceUi.primaryGlow()
                              : const [],
                        ),
                        child: FilledButton.icon(
                          key: const ValueKey('attendance-check-in'),
                          onPressed:
                              !_busy &&
                                  (_status ==
                                          AttendanceKioskStatus.notStarted ||
                                      _status ==
                                          AttendanceKioskStatus.checkedOut)
                              ? () => _submit(checkout: false)
                              : null,
                          icon: const Icon(Icons.login_rounded, size: 19),
                          label: const Text('تسجيل الحضور'),
                          style: FilledButton.styleFrom(
                            backgroundColor: AttendanceUi.accentRed,
                            disabledBackgroundColor: AttendanceUi.fieldFill(
                              context,
                            ),
                            foregroundColor: Colors.white,
                            disabledForegroundColor: AttendanceUi.textSecondary(
                              context,
                            ),
                            minimumSize: const Size(double.infinity, 50),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            textStyle: const TextStyle(
                              fontSize: AppFontSizes.bodyMedium,
                              fontWeight: AppFontWeights.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          boxShadow:
                              !_busy &&
                                  _status == AttendanceKioskStatus.checkedIn
                              ? AttendanceUi.badgeShadow(context)
                              : const [],
                        ),
                        child: OutlinedButton.icon(
                          key: const ValueKey('attendance-check-out'),
                          onPressed:
                              !_busy &&
                                  _status == AttendanceKioskStatus.checkedIn
                              ? () => _submit(checkout: true)
                              : null,
                          icon: const Icon(Icons.logout_rounded, size: 18),
                          label: const Text('تسجيل الانصراف'),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: AttendanceUi.fieldFill(context),
                            foregroundColor: AttendanceUi.textPrimary(context),
                            disabledForegroundColor: AttendanceUi.textSecondary(
                              context,
                            ),
                            side: BorderSide.none,
                            minimumSize: const Size(double.infinity, 50),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            textStyle: const TextStyle(
                              fontSize: AppFontSizes.bodyCompact,
                              fontWeight: AppFontWeights.semiBold,
                            ),
                          ),
                        ),
                      ),
                      if (_busy) ...[
                        const SizedBox(height: 14),
                        const LinearProgressIndicator(
                          color: AttendanceUi.accentRed,
                          minHeight: 3,
                        ),
                      ],
                      if (_message.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        Semantics(
                          liveRegion: true,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: _error
                                  ? AttendanceUi.accentRedSoft
                                  : colors.primary.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              _message,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: AppFontSizes.small,
                                fontWeight: AppFontWeights.semiBold,
                                color: _error
                                    ? AttendanceUi.accentRed
                                    : AttendanceUi.textPrimary(context),
                              ),
                            ),
                          ),
                        ),
                      ],
                      if (widget.onFinish != null) ...[
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: _busy ? null : _finish,
                          child: const Text('إنهاء التجربة وحذف بياناتها فقط'),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
