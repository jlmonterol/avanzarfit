import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/db/database.dart';
import '../../../data/db/database_provider.dart';
import 'routine_repository.dart';
import 'split_repository.dart';

/// Ejercicio de una rutina preestablecida: clave del catálogo base, series
/// y, si aplica, una alternativa ("o polea").
class PresetItem {
  const PresetItem(this.exerciseKey, this.sets, {this.noteEs, this.noteEn})
      : distanceM = null,
        block = null,
        sendOffS = null,
        restS = null;

  /// Natación: [sets] repeticiones de [distanceM] metros en un bloque, con
  /// salida cada [sendOffS] o [restS] de descanso.
  const PresetItem.swim(this.exerciseKey, this.sets, double this.distanceM, SwimBlock this.block,
      {this.sendOffS, this.restS, this.noteEs, this.noteEn});

  final String exerciseKey;
  final int sets;
  final String? noteEs, noteEn;
  final double? distanceM;
  final SwimBlock? block;
  final int? sendOffS;
  final int? restS;

  bool get isSwim => block != null;

  String? note(String lang) => lang == 'es' ? noteEs : noteEn;
}

class PresetRoutine {
  const PresetRoutine(this.nameEs, this.nameEn, this.items);
  final String nameEs, nameEn;
  final List<PresetItem> items;

  String name(String lang) => lang == 'es' ? nameEs : nameEn;
}

/// Programa listo para usar: sus rutinas y la división que las agrupa (sin
/// [type] no se crea división, como en natación).
class PresetProgram {
  const PresetProgram(this.key, this.type, this.variant, this.nameEs, this.nameEn, this.routines);
  final String key;
  final SplitType? type;
  final String? variant;
  final String nameEs, nameEn;
  final List<PresetRoutine> routines;

  String name(String lang) => lang == 'es' ? nameEs : nameEn;
}

// Las rutinas preestablecidas traen solo ejercicios y series: las
// repeticiones, el peso y el descanso los define cada persona.

const routinePresets = <PresetProgram>[
  PresetProgram('upper_lower', SplitType.upperLower, 'ul2', 'Torso-Pierna (Tipo A)', 'Upper-Lower (Type A)', [
    PresetRoutine('Torso', 'Upper', [
      PresetItem('gym_lat_pulldown', 2),
      PresetItem('gym_smith_incline_press', 2),
      PresetItem('gym_machine_row', 2, noteEs: 'Agarre abierto', noteEn: 'Wide grip'),
      PresetItem('gym_pec_deck', 2, noteEs: 'O aperturas en polea', noteEn: 'Or cable flyes'),
      PresetItem('gym_machine_curl', 2),
      PresetItem('gym_db_skull_crusher', 2),
      PresetItem('gym_lateral_raise', 2),
      PresetItem('gym_wrist_curl', 2),
    ]),
    PresetRoutine('Pierna', 'Lower', [
      PresetItem('gym_seated_leg_curl', 2),
      PresetItem('gym_belt_squat', 2),
      PresetItem('gym_hip_thrust', 2),
      PresetItem('gym_glute_kickback_machine', 2, noteEs: 'Extensión de cadera', noteEn: 'Hip extension'),
      PresetItem('gym_standing_calf_raise', 2),
      PresetItem('gym_hip_adduction', 2),
    ]),
  ]),
  PresetProgram('upper_lower_b', SplitType.upperLower, 'ul2', 'Torso-Pierna (Tipo B)', 'Upper-Lower (Type B)', [
    PresetRoutine('Torso', 'Upper', [
      PresetItem('gym_bench_press', 3),
      PresetItem('gym_machine_row', 3),
      PresetItem('gym_lateral_raise', 3),
      PresetItem('gym_triceps_pushdown', 3),
      PresetItem('gym_machine_preacher_curl', 3),
      PresetItem('gym_cable_wrist_curl', 3),
    ]),
    PresetRoutine('Pierna', 'Lower', [
      PresetItem('gym_hip_adduction', 3),
      PresetItem('gym_leg_extension', 3),
      PresetItem('gym_db_romanian_deadlift', 3),
      PresetItem('gym_hack_squat', 3),
      PresetItem('gym_seated_leg_curl', 3),
      PresetItem('gym_leg_press_calf_raise', 3),
    ]),
  ]),
  PresetProgram('ppl', SplitType.ppl, 'ppl3', 'Empuje-Jalón-Pierna (Tipo A)', 'Push-Pull-Legs (Type A)', [
    PresetRoutine('Empuje', 'Push', [
      PresetItem('gym_machine_chest_press', 3),
      PresetItem('gym_incline_bench_press', 2),
      PresetItem('gym_cable_crossover', 2),
      PresetItem('gym_overhead_cable_extension', 3),
      PresetItem('gym_triceps_pushdown', 3),
      PresetItem('gym_lateral_raise', 3),
      PresetItem('gym_overhead_press', 3, noteEs: 'O elevaciones frontales', noteEn: 'Or front raises'),
    ]),
    PresetRoutine('Jalón', 'Pull', [
      PresetItem('gym_machine_row', 3),
      PresetItem('gym_lat_pulldown', 3),
      PresetItem('gym_preacher_curl', 3),
      PresetItem('gym_bayesian_curl', 3, noteEs: 'O curl inclinado con mancuernas', noteEn: 'Or incline dumbbell curl'),
      PresetItem('gym_rear_delt_machine', 3, noteEs: 'Pec deck invertido', noteEn: 'Reverse pec deck'),
      PresetItem('gym_wrist_curl', 3, noteEs: 'O curl inverso', noteEn: 'Or reverse curl'),
      PresetItem('cal_crunch', 3),
    ]),
    PresetRoutine('Pierna', 'Legs', [
      PresetItem('gym_back_squat', 3),
      PresetItem('gym_leg_extension', 3),
      PresetItem('gym_seated_leg_curl', 3),
      PresetItem('gym_romanian_deadlift', 3),
      PresetItem('gym_hip_thrust', 3),
      PresetItem('gym_standing_calf_raise', 3),
      PresetItem('gym_hip_adduction', 3),
    ]),
  ]),
  PresetProgram('push_pull_legs', SplitType.ppl, 'ppl3', 'Empuje-Jalón-Pierna (Tipo B)', 'Push-Pull-Legs (Type B)', [
    PresetRoutine('Empuje', 'Push', [
      PresetItem('gym_bench_press', 3),
      PresetItem('gym_incline_bench_press', 3),
      PresetItem('gym_lateral_raise', 3),
      PresetItem('gym_overhead_press', 3),
      PresetItem('gym_triceps_pushdown', 3),
      PresetItem('gym_db_skull_crusher', 3),
    ]),
    PresetRoutine('Jalón', 'Pull', [
      PresetItem('gym_lat_pulldown', 3),
      PresetItem('gym_t_bar_row', 3),
      PresetItem('cal_pull_up', 3),
      PresetItem('gym_db_curl', 3),
      PresetItem('gym_machine_preacher_curl', 3),
      PresetItem('gym_cable_wrist_extension', 3),
    ]),
    PresetRoutine('Pierna', 'Legs', [
      PresetItem('gym_back_squat', 3),
      PresetItem('gym_seated_leg_curl', 3),
      PresetItem('gym_leg_extension', 3),
      PresetItem('gym_hip_thrust', 3),
      PresetItem('gym_hip_adduction', 3),
      PresetItem('gym_hip_abduction', 3),
      PresetItem('gym_standing_calf_raise', 3),
    ]),
  ]),
  PresetProgram('full_body', SplitType.fullBody, 'fb1', 'Full Body', 'Full Body', [
    PresetRoutine('Full Body', 'Full Body', [
      PresetItem('gym_back_squat', 3),
      PresetItem('gym_lat_pulldown', 3, noteEs: 'O remo en polea (jalón horizontal)', noteEn: 'Or cable row (horizontal pull)'),
      PresetItem('gym_romanian_deadlift', 3),
      PresetItem('gym_bench_press', 3),
      PresetItem('gym_hip_thrust', 3),
      PresetItem('gym_overhead_press', 3),
      PresetItem('gym_lateral_raise', 3),
      PresetItem('gym_db_curl', 2),
      PresetItem('gym_triceps_pushdown', 2),
    ]),
  ]),
  PresetProgram('swim_base', null, null, 'Natación', 'Swimming', [
    PresetRoutine('Natación', 'Swimming', [
      PresetItem.swim('swim_easy', 1, 300, SwimBlock.warmup, noteEs: 'Crol suave', noteEn: 'Easy freestyle'),
      PresetItem.swim('swim_drill_catchup', 4, 50, SwimBlock.drill),
      PresetItem.swim('swim_kick_board', 4, 50, SwimBlock.kick),
      PresetItem.swim('swim_pull_buoy', 4, 100, SwimBlock.pull),
      PresetItem.swim('swim_freestyle', 8, 100, SwimBlock.main,
          noteEs: 'Define la salida con tu CSS', noteEn: 'Set the send-off from your CSS'),
      PresetItem.swim('swim_easy', 1, 200, SwimBlock.cooldown, noteEs: 'Estilos suave', noteEn: 'Easy mixed strokes'),
    ]),
  ]),
];

/// [name], o "name (2)", "name (3)"… si ya está en [taken].
String uniqueName(String name, Set<String> taken) {
  if (!taken.contains(name)) return name;
  var n = 2;
  while (taken.contains('$name ($n)')) {
    n++;
  }
  return '$name ($n)';
}

class RoutinePresetService {
  RoutinePresetService(this._db, this._routines, this._splits);
  final AppDatabase _db;
  final RoutineRepository _routines;
  final SplitRepository _splits;

  /// Crea las rutinas del programa y la división que las agrupa. Devuelve
  /// el id de la división (null si el programa no lleva).
  Future<String?> add(PresetProgram program, String lang) async {
    final keys = {for (final r in program.routines) for (final i in r.items) i.exerciseKey};
    final rows = await (_db.select(_db.exercises)..where((t) => t.builtinKey.isIn(keys))).get();
    final idOf = {for (final e in rows) e.builtinKey!: e.id};
    // Si ya hay una rutina o división con el mismo nombre (otro programa
    // con "Pierna", o el mismo agregado dos veces) se numera: "Pierna (2)".
    final taken = {
      for (final r in await (_db.select(_db.routines)..where((t) => t.archived.equals(false))).get()) r.name,
    };
    final takenSplits = {
      for (final s in await (_db.select(_db.splits)..where((t) => t.archived.equals(false))).get()) s.name,
    };
    final ids = <String>[];
    // Cada rutina lleva el tipo del programa: "Pierna (Tipo A)".
    final tag = RegExp(r'\([^)]*\)$').firstMatch(program.name(lang))?.group(0);
    for (final r in program.routines) {
      final name = uniqueName(tag == null ? r.name(lang) : '${r.name(lang)} $tag', taken);
      taken.add(name);
      ids.add(await _routines.saveRoutine(
        name: name,
        items: [
          for (final i in r.items)
            if (idOf[i.exerciseKey] != null)
              i.isSwim
                  ? RoutineItemDraft(
                      exerciseId: idOf[i.exerciseKey]!,
                      targetSets: i.sets,
                      targetDistanceM: i.distanceM,
                      targetDurationS: i.sendOffS,
                      restS: i.restS,
                      swimBlock: i.block,
                      notes: i.note(lang),
                    )
                  : RoutineItemDraft(
                      exerciseId: idOf[i.exerciseKey]!,
                      targetSets: i.sets,
                      notes: i.note(lang),
                    ),
        ],
      ));
    }
    final type = program.type;
    if (type == null) return null;
    return _splits.saveSplit(name: uniqueName(program.name(lang), takenSplits), type: type, variant: program.variant, routineIds: ids);
  }
}

final routinePresetServiceProvider = Provider((ref) => RoutinePresetService(
      ref.watch(databaseProvider),
      ref.watch(routineRepositoryProvider),
      ref.watch(splitRepositoryProvider),
    ));
