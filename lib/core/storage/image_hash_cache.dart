import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:fast_thumbhash/fast_thumbhash.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ImageHashCache {
  ImageHashCache(this._prefs);

  final SharedPreferences _prefs;
  static const String _prefix = 'thumbhash.';
  final Map<String, Uint8List?> _memory = <String, Uint8List?>{};

  static ImageHashCache? _instance;
  static ImageHashCache instance(SharedPreferences prefs) =>
      _instance ??= ImageHashCache(prefs);

  Uint8List? get(String url) {
    if (_memory.containsKey(url)) return _memory[url];
    final String? raw = _prefs.getString('$_prefix$url');
    if (raw == null) {
      _memory[url] = null;
      return null;
    }
    try {
      final Uint8List bytes = base64Decode(raw);
      _memory[url] = bytes;
      return bytes;
    } on FormatException {
      _memory[url] = null;
      return null;
    }
  }

  Future<void> set(String url, Uint8List hash) async {
    _memory[url] = hash;
    await _prefs.setString('$_prefix$url', base64Encode(hash));
  }

  bool has(String url) => get(url) != null;
}

class ImageHashScheduler {
  ImageHashScheduler._();
  static final ImageHashScheduler instance = ImageHashScheduler._();

  int _active = 0;

  Future<T> run<T>(Future<T> Function() task) async {
    while (_active >= 3) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    _active++;
    try {
      return await task();
    } finally {
      _active--;
    }
  }
}

Future<Uint8List?> generateThumbHashForUrl(String url) async {
  return ImageHashScheduler.instance.run(() async {
    try {
      final ImageProvider provider = NetworkImage(url);
      final ImageStream stream = provider.resolve(const ImageConfiguration());
      final Completer<ui.Image> completer = Completer<ui.Image>();
      late final ImageStreamListener listener;
      listener = ImageStreamListener(
        (ImageInfo info, bool synchronous) {
          if (!completer.isCompleted) completer.complete(info.image);
        },
        onError: (Object error, StackTrace? stack) {
          if (!completer.isCompleted) completer.completeError(error);
        },
      );
      stream.addListener(listener);
      final ui.Image image = await completer.future.timeout(
        const Duration(seconds: 10),
      );
      stream.removeListener(listener);
      const int maxSize = 32;
      final double scale = maxSize /
          (image.width > image.height ? image.width : image.height);
      final int w = (image.width * scale).round().clamp(1, maxSize);
      final int h = (image.height * scale).round().clamp(1, maxSize);
      final ByteData? data = await image.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      );
      if (data == null) return null;
      final Uint8List rgba = data.buffer.asUint8List();
      final Uint8List hash = await rgbaToThumbHashAsync(w, h, rgba);
      return hash;
    } on Object {
      return null;
    }
  });
}