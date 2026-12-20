import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:story_app/l10n/app_localizations.dart';
import 'package:story_app/presentation/provider/address_provider.dart';
import 'package:story_app/presentation/widgets/address_tile.dart';

class PickLocationPage extends StatefulWidget {
  final LatLng? initialLocation;
  final ValueChanged<LatLng> onPicked;

  const PickLocationPage({
    super.key,
    required this.initialLocation,
    required this.onPicked,
  });

  @override
  State<PickLocationPage> createState() => _PickLocationPageState();
}

class _PickLocationPageState extends State<PickLocationPage> {
  static const _indonesia = CameraPosition(target: LatLng(-2.5, 118), zoom: 4);

  late LatLng? _location = widget.initialLocation;

  void _select(LatLng location) {
    setState(() => _location = location);
    context.read<AddressProvider>().fetchAddress(
      location.latitude,
      location.longitude,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final initialLocation = widget.initialLocation;
    final location = _location;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.pickLocationTitle)),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: GoogleMap(
                initialCameraPosition: initialLocation == null
                    ? _indonesia
                    : CameraPosition(target: initialLocation, zoom: 15),
                onTap: _select,
                markers: {
                  if (location != null)
                    Marker(
                      markerId: const MarkerId('picked'),
                      position: location,
                      onTap: () => _select(location),
                    ),
                },
                mapToolbarEnabled: false,
                myLocationButtonEnabled: false,
              ),
            ),
            AddressTile(hint: l10n.tapMapToPick),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: location == null
                      ? null
                      : () => widget.onPicked(location),
                  child: Text(l10n.useThisLocation),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
