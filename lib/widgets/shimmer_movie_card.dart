/**
 * Created by TARUN PAL
 */

import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class ShimmerMovieCard extends StatelessWidget {
  final EdgeInsetsGeometry margin;
  final double aspectRatio;

  const ShimmerMovieCard({
    super.key,
    this.margin = const EdgeInsets.only(right: 12),
    this.aspectRatio = 2 / 3,
  });

  @override
  Widget build(BuildContext context) {
    final shimmerBase = Colors.grey.shade300;
    final shimmerHighlight = Colors.grey.shade100;

    return LayoutBuilder(
      builder: (context, constraints) {
        const fallbackWidth = 150.0;
        final cardWidth =
            constraints.maxWidth.isFinite ? constraints.maxWidth : fallbackWidth;

        return SizedBox(
          width: cardWidth,
          child: Container(
            margin: margin,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Shimmer.fromColors(
                    baseColor: shimmerBase,
                    highlightColor: shimmerHighlight,
                    child: AspectRatio(
                      aspectRatio: aspectRatio,
                      child: Container(color: shimmerBase),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Shimmer.fromColors(
                  baseColor: shimmerBase,
                  highlightColor: shimmerHighlight,
                  child: Container(
                    height: 14,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: shimmerBase,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Shimmer.fromColors(
                  baseColor: shimmerBase,
                  highlightColor: shimmerHighlight,
                  child: Container(
                    height: 12,
                    width: 60,
                    decoration: BoxDecoration(
                      color: shimmerBase,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}


