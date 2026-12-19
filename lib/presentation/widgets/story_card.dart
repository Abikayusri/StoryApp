import 'package:material_ui/material_ui.dart';
import 'package:story_app/domain/entities/story.dart';
import 'package:story_app/presentation/widgets/story_photo.dart';

class StoryCard extends StatelessWidget {
  final Story story;
  final VoidCallback onTap;

  const StoryCard({super.key, required this.story, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 4 / 3,
              child: StoryPhoto(url: story.photoUrl, ownerName: story.name),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                story.name,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
