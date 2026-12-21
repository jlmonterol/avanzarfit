import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:avanzarfit/core/export/xlsx.dart';
import 'package:avanzarfit/data/db/enums.dart';
import 'package:avanzarfit/features/progress/domain/progress_math.dart';
import 'package:avanzarfit/features/report/domain/report.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final today = DateTime(2026, 12, 21);

  test('período del informe y período anterior de igual duración', () {
    final week = reportPeriod(const ChartPeriod(ChartRange.week), today);
    expect((week.from, week.to, week.days), (DateTime(2026, 12, 15), DateTime(2026, 12, 22), 7));
    expect((week.previous.from, week.previous.to), (DateTime(2026, 12, 8), DateTime(2026, 12, 15)));
    expect(week.contains(DateTime(2026, 12, 21, 23, 59)), isTrue);
    expect(week.contains(DateTime(2026, 12, 14, 23)), isFalse);

    final month = reportPeriod(const ChartPeriod(ChartRange.month), today);
    expect((month.from, month.lastDay), (DateTime(2026, 11, 22), DateTime(2026, 12, 21)));
    expect(month.weeks, closeTo(30 / 7, 0.001));

    final custom = reportPeriod(
        ChartPeriod(ChartRange.custom, from: DateTime(2026, 11, 1), to: DateTime(2026, 11, 30)), today);
    expect((custom.from, custom.to, custom.days), (DateTime(2026, 11, 1), DateTime(2026, 12, 1), 30));
    expect(custom.previous.from, DateTime(2026, 10, 2));
  });

  ExerciseSessionStat stat({double oneRm = 0, int reps = 0, double dist = 0, int dur = 0}) =>
      ExerciseSessionStat(
          sessionId: 's', date: today, sets: 1, best1rmKg: oneRm, maxReps: reps, distanceM: dist, durationS: dur, timedDistanceM: dist);

  test('mejoras, retrocesos y sin cambios', () {
    final up = compareExercise(
        exerciseId: 'a', measure: MeasureType.weightReps,
        previous: [stat(oneRm: 90), stat(oneRm: 95)], current: [stat(oneRm: 102)])!;
    expect((up.before, up.after, up.trend), (95.0, 102.0, Trend.up));
    expect(up.changePct, closeTo(7.37, 0.01));

    final same = compareExercise(
        exerciseId: 'b', measure: MeasureType.bodyweightReps,
        previous: [stat(reps: 50)], current: [stat(reps: 50 + 0)])!;
    expect(same.trend, Trend.same);

    // Ritmo: bajar los segundos por km es mejorar.
    final pace = compareExercise(
        exerciseId: 'c', measure: MeasureType.distanceTime,
        previous: [stat(dist: 5000, dur: 1800)], current: [stat(dist: 5000, dur: 1650)])!;
    expect(pace.trend, Trend.up);

    // Sin datos en el período anterior no se compara.
    expect(compareExercise(exerciseId: 'd', measure: MeasureType.weightReps, previous: [], current: [stat(oneRm: 50)]),
        isNull);
  });

  test('edad cumplida', () {
    expect(ageOn(DateTime(1988, 12, 22), today), 37);
    expect(ageOn(DateTime(1988, 12, 21), today), 38);
  });

  test('el Excel trae sus hojas, encabezados y valores', () {
    final bytes = buildXlsx([
      XlsxSheet('Resumen', [
        ['Dato', 'Valor'],
        ['Nombre', 'Ana & <Luis>'],
        ['Sesiones', 12],
      ]),
      XlsxSheet('Ejercicios: [todos]', [
        ['Fecha'],
        [DateTime(2026, 12, 1, 18)],
      ]),
    ]);
    final zip = ZipDecoder().decodeBytes(bytes);
    String file(String name) => utf8.decode(zip.findFile(name)!.content);
    expect(file('xl/workbook.xml'), contains('name="Resumen"'));
    expect(file('xl/workbook.xml'), contains('name="Ejercicios todos"'));
    final s1 = file('xl/worksheets/sheet1.xml');
    expect(s1, contains('<c r="A1" t="inlineStr" s="1">'));
    expect(s1, contains('Ana &amp; &lt;Luis&gt;'));
    expect(s1, contains('<c r="B3"><v>12</v></c>'));
    expect(file('xl/worksheets/sheet2.xml'), contains('s="2"><v>${excelDate(DateTime(2026, 12, 1, 18))}</v>'));
    expect(columnName(0), 'A');
    expect(columnName(27), 'AB');
    expect(excelDate(DateTime(2026, 1, 1)), 46023);
  });
}
