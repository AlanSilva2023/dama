import 'position.dart';

class Move {
  final Position from;
  final Position to;
  final List<Position> captures;
  final bool promotes;

  const Move({
    required this.from,
    required this.to,
    this.captures = const [],
    this.promotes = false,
  });

  bool get isCapture => captures.isNotEmpty;

  @override
  String toString() => '$from -> $to captures:$captures promotes:$promotes';
}
