import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:story_app/l10n/app_localizations.dart';

class StoryPhoto extends StatelessWidget {
  final String url;
  final String ownerName;

  const StoryPhoto({super.key, required this.url, required this.ownerName});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: AppLocalizations.of(context).storyPhotoBy(ownerName),
      child: CachedNetworkImage(
        imageUrl: url,
        fit: BoxFit.cover,
        placeholder: (_, _) => const Center(child: CircularProgressIndicator()),
        errorWidget: (_, _, _) => const Center(child: Icon(Icons.broken_image)),
      ),
    );
  }
}
