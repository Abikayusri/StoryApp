import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:story_app/common/result_state.dart';
import 'package:story_app/l10n/app_localizations.dart';
import 'package:story_app/presentation/animation/fade_slide_in.dart';
import 'package:story_app/presentation/animation/load_more_footer.dart';
import 'package:story_app/presentation/provider/story_list_provider.dart';
import 'package:story_app/presentation/widgets/error_view.dart';
import 'package:story_app/presentation/widgets/language_button.dart';
import 'package:story_app/presentation/widgets/story_card.dart';

class StoryListPage extends StatefulWidget {
  final ValueChanged<String> onTapStory;
  final VoidCallback onAddStory;
  final VoidCallback onLogout;

  const StoryListPage({
    super.key,
    required this.onTapStory,
    required this.onAddStory,
    required this.onLogout,
  });

  @override
  State<StoryListPage> createState() => _StoryListPageState();
}

class _StoryListPageState extends State<StoryListPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) context.read<StoryListProvider>().fetchStories();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final provider = context.watch<StoryListProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.storiesTitle),
        actions: [
          const LanguageButton(),
          IconButton(
            tooltip: l10n.logout,
            icon: const Icon(Icons.logout),
            onPressed: widget.onLogout,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: l10n.addStory,
        onPressed: widget.onAddStory,
        child: const Icon(Icons.add),
      ),
      body: switch (provider.state) {
        ResultInitial() ||
        ResultLoading() => const Center(child: CircularProgressIndicator()),
        ResultError(:final message) => ErrorView(
          message: message,
          onRetry: provider.fetchStories,
        ),
        ResultLoaded(:final data) => RefreshIndicator(
          onRefresh: provider.fetchStories,
          child: data.isEmpty
              ? ListView(
                  children: [
                    const SizedBox(height: 160),
                    Center(child: Text(l10n.emptyStories)),
                  ],
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                  itemCount: data.length + (provider.hasMore ? 1 : 0),
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    if (index == data.length) return const LoadMoreFooter();
                    return FadeSlideIn(
                      child: StoryCard(
                        story: data[index],
                        onTap: () => widget.onTapStory(data[index].id),
                      ),
                    );
                  },
                ),
        ),
      },
    );
  }
}
