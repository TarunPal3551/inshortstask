/**
 * Created by TARUN PAL
 */

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/movie.dart';
import '../viewmodels/search_viewmodel.dart';
import '../widgets/movie_card.dart';
import '../widgets/shimmer_movie_grid.dart';
import 'movie_details_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Initialize controller with current query if any
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final viewModel = context.read<SearchViewModel>();
      if (viewModel.query.isNotEmpty && _controller.text != viewModel.query) {
        _controller.text = viewModel.query;
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Movies'),
        elevation: 0,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Consumer<SearchViewModel>(
              builder: (context, viewModel, child) {

                return TextField(
                  controller: _controller,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Search for movies...',
                    hintStyle: TextStyle(
                      color: Colors.white.withOpacity(0.6),
                    ),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: Colors.white70,
                    ),
                    suffixIcon: viewModel.query.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            color: Colors.white70,
                            onPressed: () {
                              _controller.clear();
                              viewModel.clearSearch();
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.08),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                  ),
                  textInputAction: TextInputAction.search,
                  onChanged: viewModel.onQueryChanged,
                  onSubmitted: viewModel.submitQuery,
                );
              },
            ),
          ),
          Expanded(
            child: Consumer<SearchViewModel>(
              builder: (context, viewModel, child) {
                if (viewModel.query.isEmpty) {
                  if (viewModel.history.isEmpty) {
                    return const _SearchPlaceholder(
                      icon: Icons.search,
                      message: 'Start typing to search for movies',
                    );
                  }
                  return Column(
                    children: [
                      _SearchHistoryView(
                        onSelect: (query, vm) {
                          _controller.value = TextEditingValue(
                            text: query,
                            selection: TextSelection.collapsed(offset: query.length),
                          );
                          vm.submitQuery(query);
                        },
                      ),
                      const Expanded(
                        child: _SearchPlaceholder(
                          icon: Icons.history,
                          message: 'Tap one of your recent searches above',
                        ),
                      ),
                    ],
                  );
                }

                if (viewModel.isSearching) {
                  return const SingleChildScrollView(
                    physics: BouncingScrollPhysics(),
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: ShimmerMovieGrid(),
                    ),
                  );
                }

                if (viewModel.error != null) {
                  return Column(
                    children: [
                      _SearchPlaceholder(
                        icon: Icons.error_outline,
                        message: viewModel.error!,
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: ElevatedButton(
                          onPressed: () => viewModel.submitQuery(viewModel.query),
                          child: const Text('Retry'),
                        ),
                      ),
                    ],
                  );
                }

                if (viewModel.searchResults.isEmpty && !viewModel.isSearching) {
                  return const _SearchPlaceholder(
                    icon: Icons.sentiment_dissatisfied,
                    message: 'No movies found. Try a different keyword.',
                  );
                }

                return _MovieGrid(
                  movies: viewModel.searchResults,
                  onMovieTap: (movie) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            MovieDetailsScreen(movieId: movie.id),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchHistoryView extends StatelessWidget {
  final void Function(String query, SearchViewModel viewModel) onSelect;

  const _SearchHistoryView({required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return Consumer<SearchViewModel>(
      builder: (context, viewModel, child) {
        if (viewModel.history.isEmpty) {
          return const SizedBox.shrink();
        }

        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recent searches',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  TextButton(
                    onPressed: viewModel.clearHistory,
                    child: const Text('Clear all'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: viewModel.history.map(
                    (query) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: InputChip(
                          label: Text(query),
                          onPressed: () {
                            onSelect(query, viewModel);
                          },
                          onDeleted: () => viewModel.removeHistoryItem(query),
                        ),
                      );
                    },
                  ).toList(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SearchPlaceholder extends StatelessWidget {
  final IconData icon;
  final String message;

  const _SearchPlaceholder({
    required this.icon,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 40, color: Colors.white.withOpacity(0.5)),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.white.withOpacity(0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MovieGrid extends StatelessWidget {
  final List<Movie> movies;
  final ValueChanged<Movie> onMovieTap;

  const _MovieGrid({
    required this.movies,
    required this.onMovieTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: LayoutBuilder(
        builder: (context, constraints) {
          const crossAxisCount = 2;
          const spacing = 12.0;

          final tileWidth = (constraints.maxWidth -
                  (spacing * (crossAxisCount - 1))) /
              crossAxisCount;
          final posterHeight = tileWidth * (3 / 2);
          const textHeight = 70.0;
          final tileHeight = posterHeight + textHeight;
          final childAspectRatio = tileWidth / tileHeight;

          return GridView.builder(
            physics: const BouncingScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              childAspectRatio: childAspectRatio,
              crossAxisSpacing: spacing,
              mainAxisSpacing: spacing,
            ),
            itemCount: movies.length,
            itemBuilder: (context, index) {
              final movie = movies[index];
              return MovieCard(
                movie: movie,
                margin: EdgeInsets.zero,
                onTap: () => onMovieTap(movie),
              );
            },
          );
        },
      ),
    );
  }
}

