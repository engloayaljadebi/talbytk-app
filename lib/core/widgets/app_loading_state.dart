import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';

/// Consistent loading indicator for page-level and section-level loading.
class AppLoadingState extends StatelessWidget {
  const AppLoadingState({super.key, this.message, this.compact = false});

  final String? message;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final indicator = SizedBox.square(
      dimension: compact ? 22 : 30,
      child: CircularProgressIndicator(
        strokeWidth: compact ? 2 : 2.5,
        color: colors.primary,
        semanticsLabel: message ?? 'جارٍ التحميل',
      ),
    );

    if (message == null) {
      return Center(child: indicator);
    }

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          indicator,
          const SizedBox(height: AppSpacing.md),
          Text(message!, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}
