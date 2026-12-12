class IdeaPosition {
  final double x;
  final double y;

  const IdeaPosition({required this.x, required this.y});

  // Each axis spans -1 to 1. One unit is half the map width.
  static const minimumDistance = 1.0;

  static IdeaPosition? read(Object? data) {
    if (data is! Map) return null;
    final x = data['x'];
    final y = data['y'];
    if (x is! num || y is! num ||
        !x.isFinite || !y.isFinite || x.abs() > 1 || y.abs() > 1) {
      return null;
    }
    return IdeaPosition(x: x.toDouble(), y: y.toDouble());
  }

  Map<String, double> toMap() => {'x': x, 'y': y};

  double distanceSquared(IdeaPosition other) {
    final dx = x - other.x;
    final dy = y - other.y;
    return dx * dx + dy * dy;
  }

  bool isFarFrom(IdeaPosition? other) =>
      other != null && distanceSquared(other) >= minimumDistance * minimumDistance;

  List<T> distantItems<T>(
    Iterable<T> items,
    Map<String, IdeaPosition> positions,
    String? Function(T) authorId,
    String Function(T) postId,
  ) {
    final ranked = <({T item, double distance})>[];
    for (final item in items) {
      final point = positions[authorId(item)];
      if (point == null || !isFarFrom(point)) continue;
      ranked.add((item: item, distance: distanceSquared(point)));
    }
    ranked.sort((a, b) {
      final order = b.distance.compareTo(a.distance);
      return order != 0 ? order : postId(b.item).compareTo(postId(a.item));
    });
    return [for (final row in ranked) row.item];
  }
}
