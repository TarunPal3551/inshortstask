/**
 * Created by TARUN PAL
 */

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/home_viewmodel.dart';
import '../widgets/movie_list_section.dart';
import 'movie_details_screen.dart';
import 'saved_movies_screen.dart';
import 'search_screen.dart';
import '../theme/app_theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<String> _trendingFilters = const ['Today', 'This Week', 'Coming Soon'];
  int _selectedFilterIndex = 1;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppTheme.deepNavy,
                AppTheme.darkBackground,
              ],
            ),
          ),
          child: Consumer<HomeViewModel>(
            builder: (context, viewModel, child) {
              if (viewModel.error != null && !viewModel.isLoading) {
                return _ErrorView(
                  message: viewModel.error!,
                  onRetry: viewModel.refresh,
                );
              }

              return RefreshIndicator(
                color: AppTheme.tealAccent,
                onRefresh: () => viewModel.refresh(),
                child: CustomScrollView(
                  physics: const BouncingScrollPhysics(),
                  slivers: [
                    SliverAppBar(
                      pinned: true,
                      floating: false,
                      elevation: 0,
                      backgroundColor: AppTheme.deepNavy,
                      automaticallyImplyLeading: false,
                      flexibleSpace: _PremiumNav(
                        onMenuTap: () {},
                        onSavedTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SavedMoviesScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: _HeroBanner(
                        isLoading: viewModel.isLoading,
                        onSearchTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SearchScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: _PremiumUpsellCard(
                        onUpgradeTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SavedMoviesScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: _FilterChips(
                        filters: _trendingFilters,
                        selectedIndex: _selectedFilterIndex,
                        onChanged: (index) {
                          setState(() {
                            _selectedFilterIndex = index;
                          });
                        },
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: MovieListSection(
                        title: 'Trending',
                        subtitle:
                            '$_selectedFilterLabel · Hand-picked for premium members',
                        movies: viewModel.trendingMovies,
                        isLoading: viewModel.isLoading &&
                            viewModel.trendingMovies.isEmpty,
                        emptyState: const _EmptyState(
                          icon: Icons.local_fire_department,
                          message: 'No trending movies available right now.',
                        ),
                        onMovieTap: (movie) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  MovieDetailsScreen(movieId: movie.id),
                            ),
                          );
                        },
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: MovieListSection(
                        title: 'Now Playing',
                        subtitle: 'Grab a ticket for tonight’s showtime',
                        movies: viewModel.nowPlayingMovies,
                        isLoading: viewModel.isLoading &&
                            viewModel.nowPlayingMovies.isEmpty,
                        emptyState: const _EmptyState(
                          icon: Icons.movie_outlined,
                          message: 'Couldn\'t load now playing movies.',
                        ),
                        onMovieTap: (movie) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  MovieDetailsScreen(movieId: movie.id),
                            ),
                          );
                        },
                      ),
                    ),
                    const SliverToBoxAdapter(
                      child: SizedBox(height: 32),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  String get _selectedFilterLabel => _trendingFilters[_selectedFilterIndex];
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onRetry,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;

  const _EmptyState({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 140,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.grey[500]),
            const SizedBox(height: 8),
            Text(
              message,
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }
}

class _PremiumNav extends StatelessWidget {
  final VoidCallback onMenuTap;
  final VoidCallback onSavedTap;

  const _PremiumNav({
    required this.onMenuTap,
    required this.onSavedTap,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.menu, color: Colors.white),
              onPressed: onMenuTap,
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: const [
                Text(
                  'THE MOVIE',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                    fontSize: 12,
                  ),
                ),
                Text(
                  'VAULT PRO',
                  style: TextStyle(
                    color: AppTheme.tealAccent,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 2,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const Spacer(),
            IconButton(
              icon: const Icon(Icons.bookmark, color: Colors.white),
              onPressed: onSavedTap,
            ),
            IconButton(
              icon: const Icon(Icons.notifications_none, color: Colors.white),
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroBanner extends StatelessWidget {
  final bool isLoading;
  final VoidCallback onSearchTap;

  const _HeroBanner({
    required this.isLoading,
    required this.onSearchTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(
        height: 240,
        padding: const EdgeInsets.all(0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          image: const DecorationImage(
            image: NetworkImage(
              'https://image.tmdb.org/t/p/w1280/oqP1qEZccq5AD9TVTIaO6IGUj7o.jpg',
            ),
            fit: BoxFit.cover,
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withOpacity(0.55),
                Colors.black.withOpacity(0.85),
              ],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Welcome.',
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Millions of movies, premium curation and early access for members.',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: onSearchTap,
                  child: AbsorbPointer(
                    child: TextField(
                      readOnly: true,
                      decoration: InputDecoration(
                        hintText: 'Search...',
                        prefixIcon: const Icon(Icons.search, color: Colors.white70),
                        suffixIcon: Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ElevatedButton(
                            onPressed: onSearchTap,
                            child: const Text('Search'),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PremiumUpsellCard extends StatelessWidget {
  final VoidCallback onUpgradeTap;

  const _PremiumUpsellCard({required this.onUpgradeTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.06),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.08)),
        ),
        child: Row(
          children: [
            const Icon(Icons.workspace_premium, color: AppTheme.tealAccent, size: 32),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Unlock Movie Vault+',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Priority recommendations, offline library and concierge alerts.',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: onUpgradeTap,
              child: const Text('Go Premium'),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChips extends StatelessWidget {
  final List<String> filters;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  const _FilterChips({
    required this.filters,
    required this.selectedIndex,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: List.generate(filters.length, (index) {
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(filters[index]),
                selected: selectedIndex == index,
                onSelected: (_) => onChanged(index),
              ),
            );
          }),
        ),
      ),
    );
  }
}

