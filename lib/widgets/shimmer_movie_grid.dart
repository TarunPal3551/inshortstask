/**
 * Created by TARUN PAL
 */

import 'package:flutter/material.dart';
import 'shimmer_movie_card.dart';

class ShimmerMovieGrid extends StatelessWidget {
  final int crossAxisCount;
  final int itemCount;
  final double spacing;

  const ShimmerMovieGrid({
    super.key,
    this.crossAxisCount = 2,
    this.itemCount = 6,
    this.spacing = 12,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final tileWidth =
            (constraints.maxWidth - spacing * (crossAxisCount - 1)) /
                crossAxisCount;
        final posterHeight = tileWidth * (3 / 2);
        const textHeight = 64.0;
        final tileHeight = posterHeight + textHeight;
        final ratio = tileWidth / tileHeight;

        return GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: spacing,
            mainAxisSpacing: spacing,
            childAspectRatio: ratio,
          ),
          itemCount: itemCount,
          itemBuilder: (context, index) {
            return const ShimmerMovieCard(margin: EdgeInsets.zero);
          },
        );
      },
    );
  }
}


