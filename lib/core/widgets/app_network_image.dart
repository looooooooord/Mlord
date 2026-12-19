import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_avif/flutter_avif.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../../features/library/presentation/widgets/library_badge.dart';
import '../../features/settings/application/settings_providers.dart';
import '../../features/settings/domain/app_settings.dart';
import '../constants/app_sizes.dart';
import '../storage/app_image_cache.dart';
import '../storage/source_image_provider.dart';
import 'image_placeholder.dart';

/// Cover image with a shimmer placeholder, fade-in and a quiet error state.
class AppNetworkImage extends ConsumerWidget {
  const AppNetworkImage({
    required this.url,
    this.borderRadius = AppSizes.radiusMd,
    this.memCacheWidth,
    this.showLibraryBadge = true,
    this.workKey,
    super.key,
  });

  final String url;
  final double borderRadius;
  final int? memCacheWidth;

  /// Draws the library bookmark over the cover when the work is saved.
  final bool showLibraryBadge;

  /// `sourceId|mangaId` of the work shown in this cover, used for the badge.
  final String? workKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool dataSaver = ref.watch(settingsProvider).dataSaver;
    final int? effectiveMemCacheWidth = memCacheWidth == null
        ? (dataSaver ? 240 : null)
        : (dataSaver ? (memCacheWidth! * 3 ~/ 5).clamp(120, memCacheWidth!) : memCacheWidth);
    final Widget image = url.startsWith('/')
        ? Image.file(
            File(url),
            fit: BoxFit.cover,
            cacheWidth: effectiveMemCacheWidth,
            errorBuilder: (
              BuildContext context,
              Object error,
              StackTrace? stack,
            ) => const _ImageError(),
          )
        : isAvifUrl(url)
        ? Image(
            image: NetworkAvifImage(url),
            fit: BoxFit.cover,
            frameBuilder:
                (
                  BuildContext context,
                  Widget child,
                  int? frame,
                  bool synchronous,
                ) {
                  if (frame == null && !synchronous) {
                    return ImagePlaceholder(url: url, borderRadius: borderRadius);
                  }
                  return child;
                },
            errorBuilder:
                (
                  BuildContext context,
                  Object error,
                  StackTrace? stack,
                ) => const _ImageError(),
          )
        : CachedNetworkImage(
            imageUrl: url,
            cacheKey: AppImageCache.keyFor(url),
            cacheManager: AppImageCache.manager,
            fit: BoxFit.cover,
            memCacheWidth: effectiveMemCacheWidth,
            fadeInDuration: const Duration(milliseconds: 250),
            placeholder: (BuildContext context, String url) =>
                ImagePlaceholder(url: url, borderRadius: borderRadius),
            errorWidget: (BuildContext context, String url, Object error) =>
                const _ImageError(),
          );
    final Widget key = workKey == null
        ? const SizedBox.shrink()
        : Align(
            alignment: AlignmentDirectional.topEnd,
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.xs),
              child: LibraryBadge(
                workKey: workKey!,
                visible: showLibraryBadge,
              ),
            ),
          );
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: showLibraryBadge && workKey != null
          ? Stack(
              fit: StackFit.expand,
              children: <Widget>[image, key],
            )
          : image,
    );
  }
}

class _ImageError extends StatelessWidget {
  const _ImageError();

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return ColoredBox(
      color: scheme.surfaceContainerHigh,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double side = constraints.biggest.shortestSide;
          return Center(
            child: Icon(
              PhosphorIconsRegular.imageBroken,
              size: side.isFinite ? side * 0.32 : 24,
              color: scheme.onSurfaceVariant.withValues(alpha: 0.5),
            ),
          );
        },
      ),
    );
  }
}
