import 'dart:math' as math;

import 'package:vector_math/vector_math_64.dart';

/// Samples an arc from [offsetAngle] through [angle] radians.
///
/// [precision] counts both ends of the arc and must be at least two.
List<Vector2> calculateArc({
  required Vector2 center,
  required double radius,
  required double angle,
  double offsetAngle = 0,
  int precision = 100,
}) {
  if (precision < 2) {
    throw RangeError.range(precision, 2, null, 'precision');
  }
  final stepAngle = angle / (precision - 1);

  final points = <Vector2>[];
  for (var i = 0; i < precision; i++) {
    final x = center.x + radius * math.cos((stepAngle * i) + offsetAngle);
    final y = center.y - radius * math.sin((stepAngle * i) + offsetAngle);

    final point = Vector2(x, y);
    points.add(point);
  }

  return points;
}

/// Samples a closed ellipse with its major axis along the y-axis.
///
/// [precision] includes the repeated point at the end and must be at least two.
List<Vector2> calculateEllipse({
  required Vector2 center,
  required double majorRadius,
  required double minorRadius,
  int precision = 100,
}) {
  assert(
    0 < minorRadius && minorRadius <= majorRadius,
    'smallRadius ($minorRadius) and bigRadius ($majorRadius) must be in '
    'range 0 < smallRadius <= bigRadius',
  );

  if (precision < 2) {
    throw RangeError.range(precision, 2, null, 'precision');
  }
  final stepAngle = 2 * math.pi / (precision - 1);

  final points = <Vector2>[];
  for (var i = 0; i < precision; i++) {
    final x = center.x + minorRadius * math.cos(stepAngle * i);
    final y = center.y - majorRadius * math.sin(stepAngle * i);

    final point = Vector2(x, y);
    points.add(point);
  }

  return points;
}

/// Samples a Bezier curve at intervals of [step] between 0 and 1.
///
/// Supply at least two [controlPoints]. The interval must be positive,
/// large enough to advance the parameter, and no greater than one.
List<Vector2> calculateBezierCurve({
  required List<Vector2> controlPoints,
  double step = 0.01,
}) {
  if (!step.isFinite || step > 1 || 1 + step <= 1) {
    throw ArgumentError.value(
      step,
      'step',
      'Use a positive interval that advances the curve and is at most 1',
    );
  }
  if (controlPoints.length < 2) {
    throw ArgumentError.value(
      controlPoints.length,
      'controlPoints.length',
      'A curve needs at least two points',
    );
  }

  var t = 0.0;
  final n = controlPoints.length - 1;
  final points = <Vector2>[];

  do {
    var x = 0.0;
    var y = 0.0;
    for (var i = 0; i <= n; i++) {
      final point = controlPoints[i];

      final weight = binomial(n, i) * math.pow(1 - t, n - i) * math.pow(t, i);
      x += weight * point.x;
      y += weight * point.y;
    }
    points.add(Vector2(x, y));

    t = t + step;
  } while (t <= 1);

  return points;
}

/// Returns the binomial coefficient for [n] and [k].
num binomial(num n, num k) {
  assert(0 <= k && k <= n, 'k ($k) and n ($n) must be in range 0 <= k <= n');

  if (k == 0 || n == k) {
    return 1;
  } else {
    return factorial(n) / (factorial(k) * factorial(n - k));
  }
}

/// Returns the factorial of [n].
num factorial(num n) {
  assert(n >= 0, 'Factorial is not defined for negative number n ($n)');

  if (n == 0 || n == 1) {
    return 1;
  } else {
    return n * factorial(n - 1);
  }
}

/// Returns the arithmetic mean of [vertices], with equal weight per vertex.
Vector2 centroid(List<Vector2> vertices) {
  assert(vertices.isNotEmpty, 'Vertices must not be empty');
  final sum = vertices.reduce((a, b) => a + b);
  return sum / vertices.length.toDouble();
}
