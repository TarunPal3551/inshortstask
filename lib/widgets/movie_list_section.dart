/**
 * Created by TARUN PAL
 */

import 'package:flutter/material.dart';
import '../models/movie.dart';
import 'movie_card.dart';
import 'shimmer_movie_card.dart';

class MovieListSection extends StatelessWidget {
  final String title;
  final String? subtitle;
  final List<Movie> movies;
  final Function(Movie) onMovieTap;
  final bool isLoading;
  final Widget? emptyState;

  const MovieListSection({
    super.key,
    required this.title,
    required this.movies,
    required this.onMovieTap,
    this.subtitle,
    this.isLoading = false,
    this.emptyState,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final content = _buildContent();
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withOpacity(0.65),
                    ),
                  ),
                ],
              ],
            ),
          ),
          content,
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (isLoading) {
      return SizedBox(
        height: 280,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: 5,
          itemBuilder: (context, index) {
            return const ShimmerMovieCard();
          },
        ),
      );
    }

    if (movies.isEmpty) {
      return emptyState ?? const SizedBox.shrink();
    }

    return SizedBox(
      height: 280,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: movies.length,
        itemBuilder: (context, index) {
          return MovieCard(
            movie: movies[index],
            onTap: () => onMovieTap(movies[index]),
          );
        },
      ),
    );
  }
}

