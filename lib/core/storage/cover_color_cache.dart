import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:palette_generator_plus/palette_generator_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CoverColorCache {
  CoverColorCache(this._prefs);

  final SharedPreferences _prefs;
  static const String _prefix = 'covercolor.';
  final Map<String, Color?> _memory = <String, Color?>{};

  static CoverColorCache? _instance;
  static CoverColorCache instance(SharedPreferences prefs) =>
      _instance ??= CoverColorCache(prefs);

  Color? get(String url) {
    if (_memory.containsKey(url)) return _memory[url];
    final String? raw = _prefs.getString('$_prefix$url');
    if (raw == null) {
      _memory[url] = null;
      return null;
    }
    try {
      final Color c = Color(int.parse(raw));
      _memory[url] = c;
      return c;
    } on FormatException {
      _memory[url] = null;
      return null;
    }
  }

  Future<void> set(String url, Color color) async {
    _memory[url] = color;
    await _prefs.setString('$_prefix$url', color.toARGB32().toString());
  }

  Future<Color?> extract(String url) async {
    final Color? cached = get(url);
    if (cached != null) return cached;
    try {
      final PaletteGenerator gen = await PaletteGenerator.fromImageProvider(
        NetworkImage(url),
        size: const Size(64, 64),
        maximumColorCount: 8,
      );
      final Color? color = gen.dominantColor?.color ?? gen.vibrantColor?.color;
      if (color != null) {
        await set(url, color);
      }
      return color;
    } on Object {
      return null;
    }
  }
}