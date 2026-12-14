import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Displays the official server-issued order reference.
///
/// Internal identifiers must never be used as display fallbacks.
class OrderReferenceNumber extends StatelessWidget {
  const OrderReferenceNumber({
    super.key,
    required this.orderNumber,
    this.awaitingSync = false,
  });

  final String? orderNumber;
  final bool awaitingSync;

  static final RegExp _format = RegExp(r'^TK-[0-9]{12}$');

  static String? validNumber(String? value) {
    if (value == null ||
        value.length != 15 ||
        !_format.hasMatch(value) ||
        value == 'TK-000000000000') {
      return null;
    }

    return value;
  }

  Future<void> _copy(BuildContext context, String number) async {
    String message;

    try {
      await Clipboard.setData(ClipboardData(text: number));
      message = 'تم نسخ رقم الطلب';
    } on PlatformException {
      message = 'تعذر نسخ رقم الطلب';
    } on MissingPluginException {
      message = 'تعذر نسخ رقم الطلب';
    }

    if (!context.mounted) return;

    final messenger = ScaffoldMessenger.maybeOf(context);

    if (messenger == null) return;

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final number = validNumber(orderNumber);

    if (number == null) {
      return Text(
        awaitingSync ? 'رقم الطلب بانتظار المزامنة' : 'رقم الطلب غير متاح',
        style: theme.textTheme.bodySmall?.copyWith(
          color: colors.onSurfaceVariant,
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'رقم الطلب',
          style: theme.textTheme.labelMedium?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 4,
          children: [
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                number,
                textDirection: TextDirection.ltr,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: colors.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            IconButton(
              tooltip: 'نسخ رقم الطلب',
              icon: const Icon(Icons.copy_rounded),
              iconSize: 19,
              color: colors.primary,
              onPressed: () => _copy(context, number),
            ),
          ],
        ),
      ],
    );
  }
}
