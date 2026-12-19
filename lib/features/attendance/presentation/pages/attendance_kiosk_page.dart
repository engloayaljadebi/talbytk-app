import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
        appBar: widget.showAppBar
            ? AppBar(title: const Text('الحضور والانصراف'))
            : null,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(Icons.badge_outlined, size: 52, color: colors.primary),
                    const SizedBox(height: 12),
                    Text(
                      widget.businessName,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.employeeName,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 20),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Icon(Icons.schedule, color: colors.primary),
                            const SizedBox(width: 12),
                            Expanded(child: Text(status)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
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
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(8),
                      ],
                      decoration: const InputDecoration(
                        labelText: 'الرقم السري PIN',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.lock_outline),
                      ),
                    ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      key: const ValueKey('attendance-check-in'),
                      onPressed:
                          !_busy &&
                              (_status == AttendanceKioskStatus.notStarted ||
                                  _status == AttendanceKioskStatus.checkedOut)
                          ? () => _submit(checkout: false)
                          : null,
                      icon: const Icon(Icons.login),
                      label: const Text('تسجيل الحضور'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 52),
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      key: const ValueKey('attendance-check-out'),
                      onPressed:
                          !_busy && _status == AttendanceKioskStatus.checkedIn
                          ? () => _submit(checkout: true)
                          : null,
                      icon: const Icon(Icons.logout),
                      label: const Text('تسجيل الانصراف'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 52),
                      ),
                    ),
                    if (_busy) ...[
                      const SizedBox(height: 20),
                      const LinearProgressIndicator(),
                      const SizedBox(height: 8),
                      const Text(
                        'جاري التحقق والحفظ...',
                        textAlign: TextAlign.center,
                      ),
                    ],
                    if (_message.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          _message,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: _error ? colors.error : colors.primary,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    const Text(
                      'الحفظ المحلي لا يعني اعتماد السجل من الخادم.',
                      textAlign: TextAlign.center,
                    ),
                    if (widget.onFinish != null)
                      TextButton(
                        onPressed: _busy ? null : _finish,
                        child: const Text('إنهاء التجربة وحذف بياناتها فقط'),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
