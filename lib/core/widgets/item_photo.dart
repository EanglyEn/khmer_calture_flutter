import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:khmer_calture/core/theme/theme.dart';
import 'package:khmer_calture/core/widgets/khmer_icon.dart';
import 'package:khmer_calture/data/models.dart';

class CategoryArtwork extends StatelessWidget {
  const CategoryArtwork({super.key, required this.category, this.watermarkSize = 140, this.showBadgeIcon = true});

  final CultureCategory category;
  final double watermarkSize;
  final bool showBadgeIcon;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(gradient: KhmerTheme.of(context).artwork.gradient),
      clipBehavior: Clip.hardEdge,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            right: -watermarkSize / 4,
            bottom: -watermarkSize / 4,
            child: Transform.rotate(
              angle: -12 * 3.14159 / 180,
              child: category.icon(size: watermarkSize, color: Colors.white.withValues(alpha: 0.16)),
            ),
          ),
          if (showBadgeIcon)
            Center(
              child: category.icon(size: watermarkSize * 0.32, color: Colors.white.withValues(alpha: 0.92)),
            ),
        ],
      ),
    );
  }
}

class ItemPhoto extends StatelessWidget {
  const ItemPhoto({super.key, required this.item, this.fallbackIconSize = 120, this.overlay});

  final CulturalItem item;
  final double fallbackIconSize;
  final Widget? overlay;

  @override
  Widget build(BuildContext context) {
    final artwork = CategoryArtwork(category: item.category, watermarkSize: fallbackIconSize);
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final needed = constraints.biggest.longestSide * dpr;
            final decodeWidth = _decodeSizes.firstWhere((w) => w >= needed, orElse: () => _decodeSizes.last);
            return CachedNetworkImage(
              imageUrl: item.imageUrl,
              fit: BoxFit.cover,
              memCacheWidth: needed.isFinite ? decodeWidth : null,
              fadeInDuration: const Duration(milliseconds: 250),
              placeholder: (_, _) => artwork,
              errorWidget: (_, _, _) => artwork,
            );
          },
        ),
        ?overlay,
      ],
    );
  }

  static const _decodeSizes = [256, 512, 960];
}
