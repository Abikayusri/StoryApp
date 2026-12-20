import 'package:material_ui/material_ui.dart';
import 'package:story_app/l10n/app_localizations.dart';

class LogoutDialogPage extends Page<void> {
  final VoidCallback onCancel;
  final VoidCallback onConfirm;

  const LogoutDialogPage({
    super.key,
    required this.onCancel,
    required this.onConfirm,
  });

  @override
  Route<void> createRoute(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return DialogRoute<void>(
      context: context,
      settings: this,
      builder: (_) => AlertDialog(
        content: Text(l10n.logoutConfirm),
        actions: [
          TextButton(onPressed: onCancel, child: Text(l10n.cancel)),
          FilledButton(onPressed: onConfirm, child: Text(l10n.logout)),
        ],
      ),
    );
  }
}
