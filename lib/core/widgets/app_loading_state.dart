import 'package:flutter/material.dart';

import 'branding/talbytk_logo_loader.dart';

/// Consistent brand loading indicator for page-level and section-level loading.
class AppLoadingState extends StatelessWidget {
  const AppLoadingState({super.key, this.message, this.compact = false});

  final String? message;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return TalbytkLogoLoader.compact(message: message);
    }

    return TalbytkLogoLoader(message: message);
  }
}
