import 'package:bunpod/common/l10n/localization.dart';
import 'package:expressive_snack/expressive_snack.dart';
import 'package:material_ui/material_ui.dart';

/// Standard "not built yet" feedback for stubbed actions.
abstract final class ComingSoon {
  static void show(BuildContext context) {
    showExpressiveSnack(
      context: context,
      message: context.l10n.comingSoon,
      icon: Icons.rocket_launch_rounded,
    );
  }
}
