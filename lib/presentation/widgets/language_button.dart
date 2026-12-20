import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:story_app/l10n/app_localizations.dart';
import 'package:story_app/presentation/provider/locale_provider.dart';

class LanguageButton extends StatelessWidget {
  const LanguageButton({super.key});

  @override
  Widget build(BuildContext context) {
    final current = Localizations.localeOf(context);

    return PopupMenuButton<Locale>(
      tooltip: AppLocalizations.of(context).changeLanguage,
      icon: const Icon(Icons.language),
      onSelected: (locale) => context.read<LocaleProvider>().setLocale(locale),
      itemBuilder: (_) => [
        for (final locale in AppLocalizations.supportedLocales)
          CheckedPopupMenuItem(
            value: locale,
            checked: locale.languageCode == current.languageCode,
            child: Text(lookupAppLocalizations(locale).languageName),
          ),
      ],
    );
  }
}
