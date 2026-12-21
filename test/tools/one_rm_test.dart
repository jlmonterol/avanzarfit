import 'package:avanzarfit/features/tools/domain/one_rm.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('100 kg × 5 con las tres fórmulas', () {
    final r = oneRmAll(100, 5);
    expect(r.epley, closeTo(116.7, 0.05));
    expect(r.brzycki, closeTo(112.5, 0.05));
    expect(r.lander, closeTo(113.7, 0.05));
    expect(r.average, closeTo(114.3, 0.05));
  });

  test('con 1 repetición el 1RM es el mismo peso', () {
    final r = oneRmAll(80, 1);
    expect((r.epley, r.brzycki, r.lander, r.average), (80.0, 80.0, 80.0, 80.0));
  });

  test('tabla de porcentajes y redondeo a los discos', () {
    expect([for (final p in oneRmPercents) repsAtPercent(p)], [2, 3, 5, 8, 10, 13, 16, 20, 25, 30]);
    expect(roundToStep(114.3 * 0.85, 2.5), 97.5);
    expect(roundToStep(251 * 0.9, 5), 225);
  });
}
