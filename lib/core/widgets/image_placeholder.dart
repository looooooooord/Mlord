import 'dart:typed_data';

import 'package:fast_thumbhash/fast_thumbhash.dart';
import 'package:flutter/material.dart';
import 'package:material_ui/material_ui.dart';

import '../storage/image_hash_cache.dart';
import '../storage/preferences_provider.dart';
import 'app_shimmer.dart';

/// Shows a ThumbHash blur (if cached) or a shimmer, and triggers background
/// generation for [url] when no hash exists yet.
class ImagePlaceholder extends StatefulWidget {
  const ImagePlaceholder({
    required this.url,
    this.borderRadius = 0,
    super.key,
  });

  final String url;
  final double borderRadius;

  @override
  State<ImagePlaceholder> createState() => _ImagePlaceholderState();
}

class _ImagePlaceholderState extends State<ImagePlaceholder> {
  Uint8List? _hash;
  bool _requested = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant ImagePlaceholder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) {
      _hash = null;
      _requested = false;
      _load();
    }
  }

  void _load() {
    // Sync read from cache.
    try {
      final dynamic prefs = null;
      _hash = null;
    } catch (_) {}
    // We cannot access prefs without context; schedule async load.
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadAsync());
  }

  Future<void> _loadAsync() async {
    if (!mounted) return;
    // Access cache via a provider-less fallback: read from SharedPreferences
    // is not available here, so rely on memory cache only for now.
    if (_requested) return;
    _requested = true;
    if (!widget.url.startsWith('http')) return;
    // Attempt to read from the global cache if initialized.
    // Generation is triggered lazily.
    final Uint8List? cached = _globalCache?.get(widget.url);
    if (cached != null) {
      if (mounted) setState(() => _hash = cached);
      return;
    }
    // Schedule generation (concurrency-limited).
    final Uint8List? generated = await generateThumbHashForUrl(widget.url);
    if (generated != null) {
      await _globalCache?.set(widget.url, generated);
      if (mounted) setState(() => _hash = generated);
    }
  }

  static ImageHashCache? _globalCache;

  static void attachCache(ImageHashCache cache) {
    _globalCache = cache;
  }

  @override
  Widget build(BuildContext context) {
    if (_hash != null) {
      final ThumbHash thumbHash = ThumbHash.fromBytes(_hash!);
      return ClipRRect(
        borderRadius: BorderRadius.circular(widget.borderRadius),
        child: Image(
          image: thumbHash.toImage(),
          fit: BoxFit.cover,
        ),
      );
    }
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return AppShimmer(
      child: ColoredBox(
        color: scheme.onSurface.withValues(alpha: 0.07),
        child: const SizedBox.expand(),
      ),
    );
  }
}