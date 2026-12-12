import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';

/// حوار مراجعة قبل إرسال الطلبية من السلة.
///
/// يحوي ملاحظة عامة اختيارية تُشارك مع جميع الموردين المستلمين،
/// بحد أقصى 2000 حرف وفق عقد إنشاء الطلب في الخادم.
class OrderSubmissionReviewDialog extends StatefulWidget {
  /// النص المحفوظ سابقًا (إن وجد) لاستعادته عند إعادة الفتح.
  const OrderSubmissionReviewDialog({super.key, this.initialNotes});

  /// الملاحظة السابقة المحفوظة بعد فشل إرسال سابق.
  final String? initialNotes;

  @override
  State<OrderSubmissionReviewDialog> createState() =>
      _OrderSubmissionReviewDialogState();
}

class _OrderSubmissionReviewDialogState
    extends State<OrderSubmissionReviewDialog> {
  static const int _maxNotesLength = 2000;

  late final TextEditingController _notesController;
  String _notes = '';
  int _notesLength = 0;

  @override
  void initState() {
    super.initState();
    _notes = (widget.initialNotes ?? '').trim();
    _notesLength = _notes.runes.length;
    _notesController = TextEditingController(text: _notes);
  }

  @override
  void didUpdateWidget(OrderSubmissionReviewDialog oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialNotes != oldWidget.initialNotes &&
        widget.initialNotes != null) {
      _notes = widget.initialNotes!.trim();
      _notesLength = _notes.runes.length;
      _notesController.text = _notes;
      _notesController.selection = TextSelection.collapsed(
        offset: _notesController.text.length,
      );
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _onNotesChanged(String value) {
    final trimmed = value.trim();
    setState(() {
      _notes = trimmed;
      _notesLength = trimmed.runes.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    final overLimit = _notesLength > _maxNotesLength;
    return AlertDialog(
      backgroundColor: Theme.of(context).colorScheme.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.dialog),
      ),
      titlePadding: EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.xl,
        AppSpacing.xl,
        0,
      ),
      contentPadding: EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.lgPlus,
        AppSpacing.xl,
        AppSpacing.sm,
      ),
      actionsPadding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      title: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: AppColors.primaryLight,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.edit_note_rounded,
              color: AppColors.primary,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'مراجعة قبل الإرسال',
              style: TextStyle(
                fontSize: AppFontSizes.title,
                fontWeight: AppFontWeights.extraBold,
                letterSpacing: -0.3,
              ),
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'ملاحظات الطلبية العامة (اختيارية)',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: AppFontWeights.semiBold,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _notesController,
                maxLines: 4,
                keyboardType: TextInputType.multiline,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: 'اكتب ملاحظاتك التي ستصل لكل الموردين.',
                  hintText: 'مثال: يرجى توفير الكمية حسب الوحدة المبينة.',
                  counterText: '$_notesLength / $_maxNotesLength',
                  errorText: overLimit ? 'الحد الأقصى 2000 حرف' : null,
                  isDense: true,
                  filled: true,
                  fillColor: AppColors.inputBackground,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.input),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.input),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.input),
                    borderSide: const BorderSide(
                      color: AppColors.primary,
                      width: 1.2,
                    ),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.input),
                    borderSide: const BorderSide(color: AppColors.error),
                  ),
                  focusedErrorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.input),
                    borderSide: const BorderSide(
                      color: AppColors.error,
                      width: 1.2,
                    ),
                  ),
                ),
                onChanged: _onNotesChanged,
                onEditingComplete: () {},
                textAlignVertical: TextAlignVertical.center,
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      color: AppColors.textSecondary,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'الملاحظات العامة تظهر لجميع الموردين المستلمين '
                        'في هذه الطلبية. لا تكتب بيانات تواصل خاصة.',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: AppFontSizes.small,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, null),
          child: const Text('إلغاء'),
        ),
        const SizedBox(width: 8),
        FilledButton(
          onPressed: overLimit ? null : () => Navigator.pop(context, _notes),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(
              horizontal: 22,
              vertical: AppSpacing.md,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.input),
            ),
          ),
          child: const Text('إرسال الطلبية'),
        ),
      ],
    );
  }
}
