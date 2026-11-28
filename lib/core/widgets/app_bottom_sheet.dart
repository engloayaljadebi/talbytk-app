import 'package:flutter/material.dart';

import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';

/// Shared bottom-sheet frame and presentation helper.
class AppBottomSheet extends StatelessWidget {
  const AppBottomSheet({
    required this.child,
    super.key,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.useSafeArea = true,
    this.resizeForKeyboard = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool useSafeArea;
  final bool resizeForKeyboard;

  static Future<T?> show<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    bool isScrollControlled = false,
    bool isDismissible = true,
    bool enableDrag = true,
    bool useSafeArea = true,
    bool resizeForKeyboard = false,
    EdgeInsetsGeometry contentPadding = const EdgeInsets.all(AppSpacing.lg),
    BoxConstraints? constraints,
  }) {
    final colors = Theme.of(context).colorScheme;
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: isScrollControlled,
      isDismissible: isDismissible,
      enableDrag: enableDrag,
      useSafeArea: useSafeArea,
      backgroundColor: colors.surface,
      constraints: constraints,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.bottomSheet),
        ),
      ),
      builder: (sheetContext) => AppBottomSheet(
        padding: contentPadding,
        useSafeArea: true,
        resizeForKeyboard: resizeForKeyboard,
        child: builder(sheetContext),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final content = Padding(padding: padding, child: child);
    final frame = useSafeArea ? SafeArea(top: false, child: content) : content;
    if (!resizeForKeyboard) return frame;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: MediaQuery.removeViewInsets(
        context: context,
        removeBottom: true,
        child: frame,
      ),
    );
  }
}
