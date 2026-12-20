import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:story_app/common/result_state.dart';
import 'package:story_app/domain/entities/story.dart';
import 'package:story_app/l10n/app_localizations.dart';
import 'package:story_app/presentation/provider/story_detail_provider.dart';
import 'package:story_app/presentation/widgets/error_view.dart';
import 'package:story_app/presentation/widgets/story_map.dart';
import 'package:story_app/presentation/widgets/story_photo.dart';

class StoryDetailPage extends StatelessWidget {
  final String storyId;

  const StoryDetailPage({super.key, required this.storyId});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StoryDetailProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).storyDetailTitle),
      ),
      body: switch (provider.state) {
        ResultInitial() ||
        ResultLoading() => const Center(child: CircularProgressIndicator()),
        ResultError(:final message) => ErrorView(
          message: message,
          onRetry: () => provider.fetchStory(storyId),
        ),
        ResultLoaded(:final data) => _StoryDetailContent(story: data),
      },
    );
  }
}

class _StoryDetailContent extends StatelessWidget {
  final Story story;

  const _StoryDetailContent({required this.story});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();
    final createdAt = DateFormat.yMMMMd(locale)
        .add_Hm()
        .format(story.createdAt.toLocal());

    return ListView(
      children: [
        AspectRatio(
          aspectRatio: 1,
          child: StoryPhoto(url: story.photoUrl, ownerName: story.name),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(story.name, style: textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(createdAt, style: textTheme.bodySmall),
              const SizedBox(height: 16),
              Text(story.description, style: textTheme.bodyLarge),
              if ((story.lat, story.lon) case (final lat?, final lon?)) ...[
                const SizedBox(height: 16),
                StoryMap(lat: lat, lon: lon),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
