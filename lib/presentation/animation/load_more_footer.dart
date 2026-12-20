import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:story_app/presentation/provider/story_list_provider.dart';
import 'package:story_app/presentation/widgets/error_view.dart';

class LoadMoreFooter extends StatelessWidget {
  const LoadMoreFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StoryListProvider>();

    if (provider.loadMoreError case final message?) {
      return ErrorView(message: message, onRetry: provider.fetchNextPage);
    }

    // The list only builds this row near its end, so building it asks for the next page.
    Future.microtask(provider.fetchNextPage);
    return const Padding(
      padding: EdgeInsets.all(16),
      child: Center(child: CircularProgressIndicator()),
    );
  }
}
