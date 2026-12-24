import 'stage/demo.dart';

/// The demo's touches: (frame, x, y) at 60 fps from finger down to finger up,
/// in design points on the 402 x 874 canvas.
const int length = 420;
const List<Stroke> script = [
  // Pet the first critter.
  [(50, 200, 380), (55, 200, 380)],
  // Flick to the next, then catch it on the way and flick again.
  [(120, 310, 400), (124, 290, 400), (132, 150, 401)],
  [(142, 300, 420), (146, 280, 420), (153, 160, 420)],
  // Two berries in quick succession.
  [(215, 200, 795), (220, 200, 795)],
  [(232, 210, 797), (237, 210, 797)],
  // Read about it and drag the sheet away.
  [(310, 200, 558), (314, 200, 558)],
  [(372, 200, 680), (378, 200, 690), (386, 200, 800)],
];
