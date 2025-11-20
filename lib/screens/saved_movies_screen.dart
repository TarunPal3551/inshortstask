/**
 * Created by TARUN PAL
 */

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/saved_movies_viewmodel.dart';
import '../widgets/movie_card.dart';
import '../widgets/shimmer_movie_grid.dart';
import 'movie_details_screen.dart';

class SavedMoviesScreen extends StatelessWidget {
  const SavedMoviesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved Movies'),
        elevation: 0,
        actions: [
          Consumer<SavedMoviesViewModel>(
            builder: (context, viewModel, child) {
              final hasBookmarks =
                  viewModel.bookmarkedMovies.isNotEmpty && !viewModel.isLoading;
              if (!hasBookmarks) return const SizedBox.shrink();

              if (viewModel.isClearing) {
                return const Padding(
                  padding: EdgeInsets.only(right: 16),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                );
              }

              return IconButton(
                tooltip: 'Clear all saved movies',
                icon: const Icon(Icons.delete_sweep_outlined),
                onPressed: () => _confirmClearAll(context),
              );
            },
          ),
        ],
      ),
      body: Consumer<SavedMoviesViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.isLoading) {
            return const SingleChildScrollView(
              physics: BouncingScrollPhysics(),
              child: Padding(
                padding: EdgeInsets.all(16),
                child: ShimmerMovieGrid(),
              ),
            );
          }

          if (viewModel.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Error: ${viewModel.error}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => viewModel.refresh(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (viewModel.bookmarkedMovies.isEmpty) {
            return const Center(
              child: Text(
                'No saved movies yet',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
            );
          }

          final width = MediaQuery.of(context).size.width - 32;
          const spacing = 12.0;
          const crossAxisCount = 2;
          final tileWidth =
              (width - (spacing * (crossAxisCount - 1))) / crossAxisCount;
          final posterHeight = tileWidth * (3 / 2);
          const textHeight = 70.0;
          final tileHeight = posterHeight + textHeight;
          final childAspectRatio = tileWidth / tileHeight;

          return RefreshIndicator(
            onRefresh: () => viewModel.refresh(),
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Saved Movies',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'You have ${viewModel.bookmarkedMovies.length} favorites ready to watch anytime.',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Colors.grey[600],
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverGrid(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      childAspectRatio: childAspectRatio,
                      crossAxisSpacing: spacing,
                      mainAxisSpacing: spacing,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final movie = viewModel.bookmarkedMovies[index];
                        return MovieCard(
                          movie: movie,
                          margin: EdgeInsets.zero,
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    MovieDetailsScreen(movieId: movie.id),
                              ),
                            );
                            // Ensure UI reflects any changes after returning.
                            await viewModel.refresh();
                          },
                        );
                      },
                      childCount: viewModel.bookmarkedMovies.length,
                    ),
                  ),
                ),
                const SliverPadding(padding: EdgeInsets.only(bottom: 32)),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _confirmClearAll(BuildContext context) async {
    final viewModel = context.read<SavedMoviesViewModel>();
    final messenger = ScaffoldMessenger.of(context);

    final shouldClear = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Clear saved movies'),
            content: const Text(
              'This will remove all bookmarked movies. This action cannot be undone.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Clear all'),
              ),
            ],
          ),
        ) ??
        false;

    if (!shouldClear) return;

    await viewModel.clearAllBookmarks();
    messenger.showSnackBar(
      const SnackBar(
        content: Text('All saved movies have been cleared.'),
      ),
    );
  }
}

