import 'package:flutter/widgets.dart';

import '../../../core/theme/design_tokens.dart';

abstract final class ArchivePalette {
  static const double pagePadding = 18;
  static const double bottomPadding = 118;
  static const double cardRadius = 20;
  static const double cardPadding = 18;
  static const double cardGap = 14;

  static const List<double> _alphas = <double>[
    1,
    0.78,
    0.6,
    0.45,
    0.34,
    0.26,
    0.2,
    0.15,
  ];

  static const Map<String, int> _builtinIndexes = <String, int>{
    'tag-work': 0,
    'tag-study': 1,
    'tag-read': 2,
    'tag-write': 3,
    'tag-explore': 4,
  };

  static int colorIndex(String tagId) =>
      _builtinIndexes[tagId] ?? (_fnv1a32(tagId) % _alphas.length);

  static Color colorFor(String tagId, DesignTokens tokens) =>
      tokens.inkPrimary.withValues(alpha: _alphas[colorIndex(tagId)]);

  static int _fnv1a32(String value) {
    int hash = 0x811c9dc5;
    for (final int codeUnit in value.codeUnits) {
      hash ^= codeUnit;
      hash = (hash * 0x01000193) & 0xFFFFFFFF;
    }
    return hash;
  }
}
