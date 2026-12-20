import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:story_app/l10n/app_localizations.dart';
import 'package:story_app/presentation/provider/address_provider.dart';
import 'package:story_app/presentation/widgets/address_tile.dart';

class StoryMap extends StatelessWidget {
  final double lat;
  final double lon;

  const StoryMap({super.key, required this.lat, required this.lon});

  @override
  Widget build(BuildContext context) {
    final position = LatLng(lat, lon);

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          SizedBox(
            height: 240,
            child: GoogleMap(
              initialCameraPosition: CameraPosition(target: position, zoom: 15),
              markers: {
                Marker(
                  markerId: const MarkerId('story'),
                  position: position,
                  onTap: () =>
                      context.read<AddressProvider>().fetchAddress(lat, lon),
                ),
              },
              mapToolbarEnabled: false,
              myLocationButtonEnabled: false,
              // Without this the page scrolls instead of the map.
              gestureRecognizers: {
                Factory<OneSequenceGestureRecognizer>(
                  EagerGestureRecognizer.new,
                ),
              },
            ),
          ),
          AddressTile(hint: AppLocalizations.of(context).tapMarkerForAddress),
        ],
      ),
    );
  }
}
