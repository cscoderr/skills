import 'dart:math' as m;

import 'package:flutter/widgets.dart';

/// The app's colours by job, not by name. Make one per appearance, and let a
/// test check [weak], so that a pretty but unreadable pair cannot slip in.
class Kit {
  const Kit({
    this.paper = const Color(0xFFF6F3EC),
    this.card = const Color(0xFFFFFFFF),
    this.ink = const Color(0xFF1C1B22),
    this.soft = const Color(0xFF63616D),
    this.accent = const Color(0xFF3D5BD9),
    this.onAccent = const Color(0xFFFFFFFF),
    this.off = const Color(0xFFE4E0D6),
    this.onOff = const Color(0xFF5F5C54),
    this.line = const Color(0xFF8B8892),
  });

  /// Background, raised surface, main text, quiet text.
  final Color paper, card, ink, soft;

  /// The one action colour and what is written on it.
  final Color accent, onAccent;

  /// A control that cannot be used yet. It still has to be readable: its label
  /// says what is missing.
  final Color off, onOff;

  /// Outlines that carry meaning, such as an empty checkbox.
  final Color line;

  /// The pairs below 4.5:1 for text and 3:1 for outlines. Empty is good.
  List<String> weak() => [
        for (final (name, a, b, need) in [
          ('ink on paper', ink, paper, 4.5),
          ('ink on card', ink, card, 4.5),
          ('soft on paper', soft, paper, 4.5),
          ('soft on card', soft, card, 4.5),
          ('onAccent on accent', onAccent, accent, 4.5),
          ('onOff on off', onOff, off, 4.5),
          ('accent on paper', accent, paper, 3.0),
          ('line on card', line, card, 3.0),
        ])
          if (contrast(a, b) < need) '$name is ${contrast(a, b).toStringAsFixed(1)}, needs $need',
      ];
}

/// The contrast ratio of two opaque colours, 1 to 21.
double contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (m.max(x, y) + .05) / (m.min(x, y) + .05);
}

/// Distances in points. Everything on a screen uses one of these.
abstract final class Gap {
  static const double hair = 4, tight = 8, row = 12, block = 20, section = 32;

  /// Screen edge to content.
  static const double margin = 20;
}

/// Heights. 48 is enough for both iOS (44) and Android (48).
abstract final class Tall {
  static const double button = 56, target = 48, tab = 62, icon = 24;
}

/// Corner radii. An inner corner is the outer one minus the gap between them.
abstract final class Corner {
  static const double chip = 14, button = 20, card = 28, sheet = 36;
  static double inside(double outer, double gap) => m.max(6, outer - gap);
}
