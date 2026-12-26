import 'package:flutter/widgets.dart';
import 'pen.dart';

/// One named piece of a page, with its drawing inside. Used like a widget: a page lists its parts and
/// each part is read in its own file.
///
/// Parts share one canvas instead of being Flutter widgets, because food, coins and the character
/// cross from one part to the next.
abstract class Part {
  const Part();
  void paint(Pen p);
}

/// A part made of other parts, listed from back to front like the children of a [Stack].
abstract class PartStack extends Part {
  const PartStack();
  List<Part> build();

  @override
  void paint(Pen p) {
    for (final part in build()) {
      part.paint(p);
    }
  }
}

/// A page the character stands on: [build] goes behind it and [buildFront] in front.
abstract class StandingPage {
  const StandingPage();
  List<Part> build();
  List<Part> buildFront() => const [];

  void paint(Pen p) {
    for (final part in build()) {
      part.paint(p);
    }
  }

  void front(Pen p) {
    for (final part in buildFront()) {
      part.paint(p);
    }
  }
}

/// A round-ended line.
Paint stroke(Color colour, double width) => Paint()
  ..color = colour
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;
