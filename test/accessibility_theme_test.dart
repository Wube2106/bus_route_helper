import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

double contrast(Color a, Color b) {
  final l1 = a.computeLuminance();
  final l2 = b.computeLuminance();
  final lighter = l1 > l2 ? l1 : l2;
  final darker = l1 > l2 ? l2 : l1;
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  test('Material 3 theme meets accessibility contrast targets', () {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF0B6B3A),
    );

    expect(
      contrast(scheme.onSurface, scheme.surface),
      greaterThanOrEqualTo(4.5),
      reason: 'Normal text must meet 4.5:1 contrast.',
    );

    expect(
      contrast(scheme.onSurface, scheme.surfaceContainerHighest),
      greaterThanOrEqualTo(4.5),
      reason: 'Map labels must meet 4.5:1 contrast.',
    );

    expect(
      contrast(scheme.onPrimary, scheme.primary),
      greaterThanOrEqualTo(4.5),
      reason: 'Button text must meet 4.5:1 contrast.',
    );

    expect(
      contrast(scheme.primary, scheme.surfaceContainerHighest),
      greaterThanOrEqualTo(3.0),
      reason: 'The route line must meet 3:1 graphical contrast.',
    );
    expect(
      contrast(scheme.primary, Colors.white),
      greaterThanOrEqualTo(3.0),
      reason: 'The stop marker outline must meet 3:1 graphical contrast against its white centre.',
    );

    expect(
      contrast(scheme.onSurfaceVariant, scheme.surfaceContainerHighest),
      greaterThanOrEqualTo(4.5),
      reason: 'Secondary text must meet 4.5:1 contrast.',
    );
  });
}
