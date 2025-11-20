/**
 * Created by TARUN PAL
 */

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../repositories/movie_repository.dart';
import '../viewmodels/movie_details_viewmodel.dart';
import '../widgets/movie_card.dart';
import '../utils/app_router.dart';
import '../models/movie_video.dart';
import '../models/movie_credits.dart';
import '../models/movie_review.dart';
import '../models/movie.dart';

class MovieDetailsScreen extends StatelessWidget {
  final int movieId;

  const MovieDetailsScreen({super.key, required this.movieId});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => MovieDetailsViewModel(
        Provider.of<MovieRepository>(context, listen: false),
        movieId,
      ),
      child: Scaffold(
        body: Consumer<MovieDetailsViewModel>(
          builder: (context, viewModel, child) {
            if (viewModel.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (viewModel.error != null || viewModel.movieDetails == null) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Error loading movie details'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Go Back'),
                    ),
                  ],
                ),
              );
            }

            final movie = viewModel.movieDetails!;

            return CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                _buildHeroAppBar(context, movie, viewModel),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                    child: _DetailsBody(viewModel: viewModel),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _handleBookmark(
    BuildContext context,
    MovieDetailsViewModel viewModel,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final bookmarked = await viewModel.toggleBookmark();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            bookmarked
                ? 'Added to your saved list'
                : 'Removed from your saved list',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Unable to update bookmark. Please try again.'),
        ),
      );
    }
  }

  void _shareMovie(BuildContext context, dynamic movie) {
    final shareText = 'Check out this movie: ${movie.title}\n'
        '${AppRouter.getDeepLink(movie.id)}';
    Share.share(shareText);
  }

  SliverAppBar _buildHeroAppBar(
    BuildContext context,
    dynamic movie,
    MovieDetailsViewModel viewModel,
  ) {
    return SliverAppBar(
      expandedHeight: 320,
      pinned: true,
      stretch: true,
      flexibleSpace: FlexibleSpaceBar(
        title: Text(movie.title),
        background: Stack(
          fit: StackFit.expand,
          children: [
            CachedNetworkImage(
              imageUrl: movie.fullBackdropPath,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(color: Colors.grey[300]),
              errorWidget: (context, url, error) =>
                  Container(color: Colors.grey[300], child: const Icon(Icons.error)),
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.2),
                    Colors.black.withOpacity(0.85),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        IconButton(
          icon: Icon(
            viewModel.isBookmarked ? Icons.bookmark : Icons.bookmark_border,
          ),
          onPressed: () => _handleBookmark(context, viewModel),
        ),
        IconButton(
          icon: const Icon(Icons.share),
          onPressed: () => _shareMovie(context, movie),
        ),
      ],
    );
  }
}

class _DetailsBody extends StatelessWidget {
  final MovieDetailsViewModel viewModel;

  const _DetailsBody({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    final movie = viewModel.movieDetails!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          movie.title,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 8),
        if (movie.releaseDate != null)
          Text(
            'Released: ${movie.releaseDate}',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[500],
                ),
          ),
        const SizedBox(height: 16),
        Row(
          children: [
            const Icon(Icons.star, color: Colors.amber, size: 20),
            const SizedBox(width: 4),
            Text(
              movie.voteAverage?.toStringAsFixed(1) ?? 'N/A',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            if (movie.voteCount != null) ...[
              const SizedBox(width: 8),
              Text(
                '(${movie.voteCount})',
                style: TextStyle(color: Colors.grey[500]),
              ),
            ],
            if (movie.runtime != null) ...[
              const SizedBox(width: 16),
              const Icon(Icons.timer, size: 18),
              const SizedBox(width: 4),
              Text('${movie.runtime} min'),
            ],
          ],
        ),
        if (movie.genres != null && movie.genres!.isNotEmpty) ...[
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            children: movie.genres!
                .map((genre) => Chip(label: Text(genre.name)))
                .toList(),
          ),
        ],
        const SizedBox(height: 24),
        Text(
          'Overview',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        Text(
          movie.overview ?? 'No overview available',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.5),
        ),
        const SizedBox(height: 24),
        if (viewModel.isExtrasLoading)
          const Center(child: CircularProgressIndicator())
        else ...[
          if (viewModel.trailer != null) _TrailerSection(video: viewModel.trailer!),
          if (viewModel.cast.isNotEmpty) ...[
            const SizedBox(height: 24),
            _CastSection(cast: viewModel.cast),
          ],
          if (viewModel.reviews.isNotEmpty) ...[
            const SizedBox(height: 24),
            _ReviewSection(reviews: viewModel.reviews),
          ],
          if (viewModel.similarMovies.isNotEmpty) ...[
            const SizedBox(height: 24),
            _SimilarSection(movies: viewModel.similarMovies),
          ],
        ],
        const SizedBox(height: 32),
      ],
    );
  }
}

class _TrailerSection extends StatelessWidget {
  final MovieVideo video;

  const _TrailerSection({required this.video});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Official Trailer',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        GestureDetector(
          onTap: () => _launch(video.videoUrl),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              alignment: Alignment.center,
              children: [
                CachedNetworkImage(
                  imageUrl: video.thumbnailUrl,
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
                Container(
                  height: 200,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [Colors.black54, Colors.transparent],
                    ),
                  ),
                ),
                const CircleAvatar(
                  radius: 32,
                  backgroundColor: Colors.white70,
                  child: Icon(Icons.play_arrow, size: 36, color: Colors.black),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  static Future<void> _launch(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}

class _CastSection extends StatelessWidget {
  final List<CastMember> cast;

  const _CastSection({required this.cast});

  @override
  Widget build(BuildContext context) {
    final topCast = cast.take(12).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Top Cast',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 150,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: topCast.length,
            itemBuilder: (context, index) {
              final member = topCast[index];
              return Container(
                width: 90,
                margin: const EdgeInsets.only(right: 12),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 36,
                      backgroundImage: member.profilePath != null
                          ? NetworkImage(member.fullProfilePath)
                          : null,
                      child: member.profilePath == null
                          ? const Icon(Icons.person)
                          : null,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      member.name,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    if (member.character != null)
                      Text(
                        member.character!,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ReviewSection extends StatelessWidget {
  final List<MovieReview> reviews;

  const _ReviewSection({required this.reviews});

  @override
  Widget build(BuildContext context) {
    final subset = reviews.take(3).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Reviews', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        ...subset.map(
          (review) => Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundImage: review.authorDetails.avatarPath != null
                          ? NetworkImage(review.authorDetails.avatarUrl)
                          : null,
                      child: review.authorDetails.avatarPath == null
                          ? const Icon(Icons.person, size: 18)
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        review.authorDetails.displayName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (review.authorDetails.rating != null)
                      Row(
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 16),
                          const SizedBox(width: 4),
                          Text(review.authorDetails.rating!.toStringAsFixed(1)),
                        ],
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  review.content,
                  maxLines: 5,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(height: 1.4),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SimilarSection extends StatelessWidget {
  final List<Movie> movies;

  const _SimilarSection({required this.movies});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('You May Also Like', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        SizedBox(
          height: 280,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: movies.length,
            itemBuilder: (context, index) {
              final movie = movies[index];
              return SizedBox(
                width: 160,
                child: MovieCard(
                  movie: movie,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MovieDetailsScreen(movieId: movie.id),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

