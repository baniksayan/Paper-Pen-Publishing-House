import 'dart:convert';

import 'package:flutter/services.dart';

/// Reads and decodes JSON asset files into typed Maps.
class AssetJsonService {
  /// Creates an [AssetJsonService] backed by [bundle] (defaults to [rootBundle]).
  AssetJsonService({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;

  /// Loads a JSON object from [assetPath].
  Future<Map<String, dynamic>> loadJsonMap(String assetPath) async {
    final raw = await _bundle.loadString(assetPath, cache: false);
    final decoded = jsonDecode(raw);
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    throw FormatException('Expected JSON object at $assetPath');
  }
}
