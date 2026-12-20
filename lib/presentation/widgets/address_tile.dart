import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:story_app/common/result_state.dart';
import 'package:story_app/l10n/app_localizations.dart';
import 'package:story_app/presentation/provider/address_provider.dart';

class AddressTile extends StatelessWidget {
  final String hint;

  const AddressTile({super.key, required this.hint});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return ListTile(
      leading: const Icon(Icons.location_on_outlined),
      title: Text(switch (context.watch<AddressProvider>().state) {
        ResultInitial() => hint,
        ResultLoading() => l10n.loadingAddress,
        ResultLoaded(:final data) => data,
        ResultError() => l10n.addressNotFound,
      }),
    );
  }
}
