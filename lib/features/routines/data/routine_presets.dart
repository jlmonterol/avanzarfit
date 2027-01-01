import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/db/database.dart';
import '../../../data/db/database_provider.dart';
import 'routine_repository.dart';
import 'split_repository.dart';

/// Ejercicio o tramo dentro de una rutina preestablecida.
class PresetItem {
  const PresetItem(this.exerciseKey, int this.sets, {this.noteEs, this.noteEn})
      : distanceM = null,
        durationMin = null,
        block = null,
        sendOffS = null,
        restS = null,
        isCardio = false;

  /// Running o ciclismo: duración en minutos y/o distancia en metros.
  const PresetItem.cardio(this.exerciseKey, {this.durationMin, this.distanceM, this.noteEs, this.noteEn})
      : sets = null,
        block = null,
        sendOffS = null,
        restS = null,
        isCardio = true;

  /// Natación: [sets] repeticiones de [distanceM] metros en un bloque, con
  /// salida cada [sendOffS] o [restS] de descanso.
  const PresetItem.swim(this.exerciseKey, int this.sets, double this.distanceM, SwimBlock this.block,
      {this.sendOffS, this.restS, this.noteEs, this.noteEn})
      : durationMin = null,
        isCardio = false;

  final String exerciseKey;
  final int? sets;
  final String? noteEs, noteEn;
  final double? distanceM;
  final int? durationMin;
  final SwimBlock? block;
  final int? sendOffS;
  final int? restS;
  final bool isCardio;

  bool get isSwim => block != null;

  String? note(String lang) => lang == 'es' ? noteEs : noteEn;
}

class PresetRoutine {
  const PresetRoutine(this.nameEs, this.nameEn, this.items);
  final String nameEs, nameEn;
  final List<PresetItem> items;

  String name(String lang) => lang == 'es' ? nameEs : nameEn;
}

/// Programa listo para usar: su disciplina principal, sus rutinas y la
/// división que las agrupa (sin [type] no se crea división).
class PresetProgram {
  const PresetProgram(
    this.key,
    this.discipline,
    this.type,
    this.variant,
    this.nameEs,
    this.nameEn,
    this.routines,
  );
  final String key;
  final Discipline discipline;
  final SplitType? type;
  final String? variant;
  final String nameEs, nameEn;
  final List<PresetRoutine> routines;

  String name(String lang) => lang == 'es' ? nameEs : nameEn;
}

// Los programas de fuerza, calistenia y bandas traen los ejercicios y las
// series (las repeticiones, el peso y el descanso los ajusta cada persona);
// los de running, ciclismo y natación precargan tiempos o distancias base.

const routinePresets = <PresetProgram>[
  // -------------------------------------------------------------------------
  // Gimnasio y entrenamiento con pesas
  // -------------------------------------------------------------------------
  PresetProgram('upper_lower', Discipline.gym, SplitType.upperLower, 'ul2', 'Torso-Pierna (Tipo A)',
      'Upper-Lower (Type A)', [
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
  PresetProgram('upper_lower_b', Discipline.gym, SplitType.upperLower, 'ul2', 'Torso-Pierna (Tipo B)',
      'Upper-Lower (Type B)', [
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
  PresetProgram('ppl', Discipline.gym, SplitType.ppl, 'ppl3', 'Empuje-Jalón-Pierna (Tipo A)',
      'Push-Pull-Legs (Type A)', [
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
      PresetItem('gym_bayesian_curl', 3,
          noteEs: 'O curl inclinado con mancuernas', noteEn: 'Or incline dumbbell curl'),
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
  PresetProgram('push_pull_legs', Discipline.gym, SplitType.ppl, 'ppl3', 'Empuje-Jalón-Pierna (Tipo B)',
      'Push-Pull-Legs (Type B)', [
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
  PresetProgram('full_body', Discipline.gym, SplitType.fullBody, 'fb1', 'Full Body', 'Full Body', [
    PresetRoutine('Full Body', 'Full Body', [
      PresetItem('gym_back_squat', 3),
      PresetItem('gym_lat_pulldown', 3,
          noteEs: 'O remo en polea (jalón horizontal)', noteEn: 'Or cable row (horizontal pull)'),
      PresetItem('gym_romanian_deadlift', 3),
      PresetItem('gym_bench_press', 3),
      PresetItem('gym_hip_thrust', 3),
      PresetItem('gym_overhead_press', 3),
      PresetItem('gym_lateral_raise', 3),
      PresetItem('gym_db_curl', 2),
      PresetItem('gym_triceps_pushdown', 2),
    ]),
  ]),
  PresetProgram('gym_novice_ab', Discipline.gym, SplitType.fullBody, 'fb2', 'Gimnasio: Nivel Novato · Full Body A/B',
      'Gym: Novice · Full Body A/B', [
    PresetRoutine('Full Body A', 'Full Body A', [
      PresetItem('gym_goblet_squat', 3, noteEs: 'Bajada controlada y torso erguido', noteEn: 'Controlled descent, tall torso'),
      PresetItem('gym_bench_press', 3, noteEs: 'O press con mancuernas', noteEn: 'Or dumbbell bench press'),
      PresetItem('gym_seated_cable_row', 3, noteEs: 'Pausa de 1 s llevando codos atrás', noteEn: '1 s pause pulling elbows back'),
      PresetItem('gym_romanian_deadlift', 3, noteEs: 'Bisagra de cadera con espalda neutra', noteEn: 'Hip hinge with neutral spine'),
      PresetItem('gym_db_shoulder_press', 2),
      PresetItem('cal_plank', 3, noteEs: '20 a 45 s manteniendo abdomen firme', noteEn: '20 to 45 s bracing your core'),
    ]),
    PresetRoutine('Full Body B', 'Full Body B', [
      PresetItem('gym_leg_press', 3),
      PresetItem('gym_lat_pulldown', 3, noteEs: 'Lleva la barra a la parte alta del pecho', noteEn: 'Pull the bar to your upper chest'),
      PresetItem('gym_db_incline_press', 3),
      PresetItem('gym_hip_thrust', 3, noteEs: 'Pausa de 1 s arriba apretando glúteos', noteEn: '1 s pause at the top squeezing glutes'),
      PresetItem('gym_lateral_raise', 3),
      PresetItem('gym_face_pull', 2, noteEs: 'Salud de hombros y escápulas', noteEn: 'Shoulder and scapular health'),
      PresetItem('cal_dead_bug', 3, noteEs: 'Zona lumbar pegada al suelo', noteEn: 'Keep lower back pressed to the floor'),
    ]),
  ]),
  PresetProgram('gym_phul', Discipline.gym, SplitType.hybrid, 'phul', 'Gimnasio: Fuerza e Hipertrofia PHUL',
      'Gym: Power Hypertrophy PHUL', [
    PresetRoutine('Torso fuerza', 'Upper power', [
      PresetItem('gym_bench_press', 4, noteEs: 'Pesado: 3 a 5 reps (RIR 2)', noteEn: 'Heavy: 3 to 5 reps (RIR 2)'),
      PresetItem('gym_barbell_row', 4, noteEs: 'Pesado: 4 a 6 reps', noteEn: 'Heavy: 4 to 6 reps'),
      PresetItem('gym_overhead_press', 3, noteEs: '5 a 8 reps', noteEn: '5 to 8 reps'),
      PresetItem('cal_pull_up', 3, noteEs: 'O jalón al pecho pesado', noteEn: 'Or heavy lat pulldown'),
      PresetItem('gym_barbell_curl', 2),
      PresetItem('gym_skull_crusher', 2),
    ]),
    PresetRoutine('Pierna fuerza', 'Lower power', [
      PresetItem('gym_back_squat', 4, noteEs: 'Pesado: 3 a 5 reps (RIR 2)', noteEn: 'Heavy: 3 to 5 reps (RIR 2)'),
      PresetItem('gym_romanian_deadlift', 4, noteEs: '5 a 8 reps controladas', noteEn: '5 to 8 controlled reps'),
      PresetItem('gym_leg_press', 3),
      PresetItem('gym_lying_leg_curl', 3),
      PresetItem('gym_standing_calf_raise', 4),
      PresetItem('gym_farmers_walk', 3, noteEs: '30 a 45 s con carga exigente', noteEn: '30 to 45 s with challenging load'),
    ]),
    PresetRoutine('Torso hipertrofia', 'Upper hypertrophy', [
      PresetItem('gym_db_incline_press', 3, noteEs: '8 a 12 reps', noteEn: '8 to 12 reps'),
      PresetItem('gym_seated_cable_row', 3, noteEs: '8 a 12 reps', noteEn: '8 to 12 reps'),
      PresetItem('gym_cable_crossover', 3, noteEs: '12 a 15 reps', noteEn: '12 to 15 reps'),
      PresetItem('gym_close_grip_pulldown', 3),
      PresetItem('gym_cable_lateral_raise', 4, noteEs: '12 a 15 reps controladas', noteEn: '12 to 15 controlled reps'),
      PresetItem('gym_face_pull', 3),
      PresetItem('gym_incline_db_curl', 3),
      PresetItem('gym_rope_pushdown', 3),
    ]),
    PresetRoutine('Pierna hipertrofia', 'Lower hypertrophy', [
      PresetItem('gym_hack_squat', 3, noteEs: 'O prensa de piernas (8 a 12 reps)', noteEn: 'Or leg press (8 to 12 reps)'),
      PresetItem('gym_db_bulgarian_split_squat', 3, noteEs: '8 a 12 reps por pierna', noteEn: '8 to 12 reps per leg'),
      PresetItem('gym_hip_thrust', 3),
      PresetItem('gym_leg_extension', 3, noteEs: '12 a 15 reps', noteEn: '12 to 15 reps'),
      PresetItem('gym_seated_leg_curl', 3, noteEs: '12 a 15 reps', noteEn: '12 to 15 reps'),
      PresetItem('gym_seated_calf_raise', 3),
      PresetItem('gym_cable_crunch', 3),
    ]),
  ]),
  PresetProgram('home_dumbbells', Discipline.gym, SplitType.upperLower, 'ul2', 'Solo Mancuernas en Casa',
      'Dumbbells Only at Home', [
    PresetRoutine('Torso Mancuernas', 'Dumbbell Upper', [
      PresetItem('gym_db_bench_press', 3),
      PresetItem('gym_db_row', 3, noteEs: 'Apoya mano y rodilla en banco', noteEn: 'Support hand and knee on bench'),
      PresetItem('gym_db_incline_press', 3),
      PresetItem('gym_db_pullover', 3),
      PresetItem('gym_db_shoulder_press', 3),
      PresetItem('gym_lateral_raise', 3),
      PresetItem('gym_hammer_curl', 2),
      PresetItem('gym_overhead_triceps_extension', 2),
    ]),
    PresetRoutine('Pierna Mancuernas', 'Dumbbell Lower', [
      PresetItem('gym_goblet_squat', 3),
      PresetItem('gym_db_romanian_deadlift', 4),
      PresetItem('gym_db_bulgarian_split_squat', 3),
      PresetItem('gym_db_hip_thrust', 3),
      PresetItem('gym_db_calf_raise', 3, noteEs: 'En escalón, pausa de 1 s arriba', noteEn: 'On a step, 1 s pause at the top'),
      PresetItem('gym_suitcase_carry', 3, noteEs: '30 a 40 s por lado sin inclinar el tronco', noteEn: '30 to 40 s per side keeping torso upright'),
    ]),
  ]),

  // -------------------------------------------------------------------------
  // Calistenia (Novato, Intermedio y Avanzado)
  // -------------------------------------------------------------------------
  PresetProgram('cal_novice', Discipline.calisthenics, SplitType.fullBody, 'fb2', 'Calistenia: Nivel Novato',
      'Calisthenics: Novice Level', [
    PresetRoutine('Calistenia Novato A', 'Novice Calisthenics A', [
      PresetItem('cal_scapular_pull_up', 2, noteEs: 'Activación escapular sin doblar codos', noteEn: 'Scapular activation with straight arms'),
      PresetItem('cal_incline_push_up', 3, noteEs: 'Manos en banco o barra; o de rodillas', noteEn: 'Hands on bench or bar; or knee push-ups'),
      PresetItem('cal_inverted_row', 3, noteEs: 'Ajusta la altura para 8 a 12 reps limpias', noteEn: 'Adjust bar height for 8 to 12 clean reps'),
      PresetItem('cal_squat', 3, noteEs: 'Bajada controlada de 2 a 3 s', noteEn: 'Controlled 2 to 3 s descent'),
      PresetItem('cal_glute_bridge', 3, noteEs: 'Pausa de 1 s arriba apretando glúteos', noteEn: '1 s pause at top squeezing glutes'),
      PresetItem('cal_dead_bug', 3, noteEs: 'Zona lumbar pegada al suelo', noteEn: 'Lower back pressed into the floor'),
      PresetItem('cal_plank', 3, noteEs: '20 a 45 s con abdomen y glúteos firmes', noteEn: '20 to 45 s bracing abs and glutes'),
    ]),
    PresetRoutine('Calistenia Novato B', 'Novice Calisthenics B', [
      PresetItem('cal_dead_hang', 2, noteEs: 'Fuerza de agarre y descompresión', noteEn: 'Grip strength and shoulder decompression'),
      PresetItem('cal_negative_pull_up', 3, noteEs: 'Bajada lenta de 4 a 5 s (o con banda)', noteEn: 'Slow 4 to 5 s lowering (or band-assisted)'),
      PresetItem('cal_push_up', 3, noteEs: 'O inclinadas si pierdes la línea del tronco', noteEn: 'Or incline push-ups to keep body straight'),
      PresetItem('cal_reverse_lunge', 3, noteEs: 'Alternando piernas con control', noteEn: 'Alternating legs under control'),
      PresetItem('cal_calf_raise', 3),
      PresetItem('cal_bird_dog', 3, noteEs: 'Estabilidad lumbar sin arquear la espalda', noteEn: 'Lumbar stability without arching your back'),
      PresetItem('cal_side_plank', 2, noteEs: '20 a 35 s por cada lado', noteEn: '20 to 35 s per side'),
    ]),
  ]),
  PresetProgram('cal_intermediate', Discipline.calisthenics, SplitType.upperLower, 'ul4',
      'Calistenia: Nivel Intermedio', 'Calisthenics: Intermediate Level', [
    PresetRoutine('Torso A', 'Upper A', [
      PresetItem('cal_pull_up', 4, noteEs: 'Rango completo desde colgado activo', noteEn: 'Full range from active hang'),
      PresetItem('cal_dip', 4, noteEs: 'Ligera inclinación adelante', noteEn: 'Slight forward lean'),
      PresetItem('cal_inverted_row', 3, noteEs: 'Con pies elevados para mayor carga', noteEn: 'Feet elevated for higher load'),
      PresetItem('cal_pike_push_up', 3, noteEs: 'Énfasis vertical en hombros', noteEn: 'Vertical shoulder emphasis'),
      PresetItem('cal_hollow_body', 3, noteEs: '20 a 40 s de tensión global', noteEn: '20 to 40 s of full-body tension'),
    ]),
    PresetRoutine('Pierna A', 'Lower A', [
      PresetItem('cal_bulgarian_split_squat', 4, noteEs: 'Bajada profunda y controlada por pierna', noteEn: 'Deep controlled reps per leg'),
      PresetItem('cal_nordic_curl', 3, noteEs: 'Excéntrico lento o curl deslizante', noteEn: 'Slow eccentric or sliding curl'),
      PresetItem('cal_single_leg_hip_thrust', 3),
      PresetItem('cal_single_leg_calf_raise', 3, noteEs: 'En escalón para rango completo', noteEn: 'On a step for full range'),
      PresetItem('cal_hanging_knee_raise', 3, noteEs: 'Bascula la pelvis sin balanceo', noteEn: 'Curl pelvis up without swinging'),
    ]),
    PresetRoutine('Torso B', 'Upper B', [
      PresetItem('cal_chin_up', 4, noteEs: 'Énfasis en dorsal bajo y bíceps', noteEn: 'Lower lat and biceps emphasis'),
      PresetItem('cal_decline_push_up', 3, noteEs: 'Pies sobre banco', noteEn: 'Feet elevated on bench'),
      PresetItem('cal_ring_row', 3, noteEs: 'O remo australiano con pausa de 1 s', noteEn: 'Or inverted row with 1 s pause'),
      PresetItem('cal_diamond_push_up', 3),
      PresetItem('cal_l_sit', 3, noteEs: 'En paralelas o suelo (o variante tuck)', noteEn: 'On bars or floor (or tuck variation)'),
    ]),
    PresetRoutine('Pierna B', 'Lower B', [
      PresetItem('cal_step_up', 3, noteEs: 'Empuja solo con la pierna de arriba; baja en 3 s', noteEn: 'Drive with top leg only; 3 s lowering'),
      PresetItem('cal_jump_squat', 3, noteEs: '6 a 8 saltos explosivos, aterrizaje suave', noteEn: '6 to 8 explosive jumps, soft landing'),
      PresetItem('cal_cossack_squat', 3, noteEs: 'Fuerza lateral y movilidad de cadera', noteEn: 'Lateral strength and hip mobility'),
      PresetItem('cal_copenhagen_plank', 3, noteEs: 'Aductores y oblicuos por lado', noteEn: 'Adductors and obliques per side'),
      PresetItem('cal_ab_wheel', 3, noteEs: 'O plancha con toque de hombro', noteEn: 'Or plank shoulder taps'),
    ]),
  ]),
  PresetProgram('cal_advanced', Discipline.calisthenics, SplitType.ppl, 'ppl3',
      'Calistenia: Nivel Avanzado · Habilidades', 'Calisthenics: Advanced · Skills', [
    PresetRoutine('Empuje', 'Push', [
      PresetItem('cal_wall_handstand', 4, noteEs: 'Práctica técnica fresca o pino libre', noteEn: 'Fresh skill practice or freestanding'),
      PresetItem('cal_tuck_planche', 4, noteEs: '10 a 20 s con codos bloqueados (o Planche lean)', noteEn: '10 to 20 s locked elbows (or Planche lean)'),
      PresetItem('cal_handstand_push_up', 4, noteEs: 'Contra pared o pike con pies elevados', noteEn: 'Wall-facing or elevated pike push-ups'),
      PresetItem('cal_ring_dip', 3, noteEs: 'Bloqueo firme arriba (o paralelas con lastre)', noteEn: 'Turn rings out at top (or weighted bar dips)'),
      PresetItem('cal_pseudo_planche_push_up', 3, noteEs: 'Hombros adelantados respecto a muñecas', noteEn: 'Shoulders leaned forward past wrists'),
    ]),
    PresetRoutine('Jalón', 'Pull', [
      PresetItem('cal_bar_muscle_up', 4, noteEs: 'O dominadas explosivas al esternón (3 a 5 reps)', noteEn: 'Or explosive chest-to-bar pull-ups (3 to 5 reps)'),
      PresetItem('cal_tuck_front_lever', 4, noteEs: '8 a 15 s con escápulas retraídas', noteEn: '8 to 15 s with depressed/retracted scapulae'),
      PresetItem('cal_archer_pull_up', 3, noteEs: 'Asistencia mínima del brazo extendido', noteEn: 'Minimal assist from straight arm'),
      PresetItem('cal_front_lever_row', 3, noteEs: 'En posición tuck manteniendo cadera alta', noteEn: 'In tuck position keeping hips level'),
      PresetItem('cal_toes_to_bar', 3, noteEs: 'Control estricto sin balanceo', noteEn: 'Strict control without kipping'),
    ]),
    PresetRoutine('Pierna', 'Legs', [
      PresetItem('cal_pistol_squat', 4, noteEs: 'Control completo hasta abajo por pierna', noteEn: 'Full controlled depth per leg'),
      PresetItem('cal_nordic_curl', 4),
      PresetItem('cal_shrimp_squat', 3, noteEs: 'O sentadilla patinador controlada', noteEn: 'Or controlled skater squat'),
      PresetItem('cal_box_jump', 3, noteEs: '5 saltos máximos; baja caminando', noteEn: '5 max-effort jumps; step down'),
      PresetItem('cal_single_leg_calf_raise', 4, noteEs: 'Pausa de 2 s abajo y 1 s arriba', noteEn: '2 s pause at bottom and 1 s at top'),
      PresetItem('cal_dragon_flag', 3, noteEs: 'Cuerpo recto en bloque desde los hombros', noteEn: 'Body rigid in a straight line from shoulders'),
    ]),
  ]),

  // -------------------------------------------------------------------------
  // Bandas elásticas y de resistencia
  // -------------------------------------------------------------------------
  PresetProgram('bands_full_body', Discipline.bands, SplitType.fullBody, 'fb2',
      'Bandas: Cuerpo Completo en Casa o Viaje', 'Bands: Home & Travel Full Body', [
    PresetRoutine('Full Body A', 'Full Body A', [
      PresetItem('band_squat', 3),
      PresetItem('band_romanian_deadlift', 3, noteEs: 'Toma la banda corta para buena tensión abajo', noteEn: 'Grab band low for tension from the bottom'),
      PresetItem('band_chest_press', 3),
      PresetItem('band_seated_row', 3, noteEs: 'Pausa de 1 s juntando escápulas', noteEn: '1 s pause squeezing shoulder blades'),
      PresetItem('band_shoulder_press', 3),
      PresetItem('band_pull_apart', 2, noteEs: 'Postura y salud de hombros', noteEn: 'Posture and shoulder health'),
      PresetItem('band_pallof_press', 3, noteEs: 'Por lado, evitando que el tronco gire', noteEn: 'Per side, resisting torso rotation'),
    ]),
    PresetRoutine('Full Body B', 'Full Body B', [
      PresetItem('band_bulgarian_split_squat', 3),
      PresetItem('band_glute_bridge', 3, noteEs: 'Empuja rodillas ligeramente hacia afuera', noteEn: 'Push knees slightly outward against band'),
      PresetItem('band_push_up', 3),
      PresetItem('band_lat_pulldown', 3, noteEs: 'Anclaje alto seguro en puerta o barra', noteEn: 'Secure high door or bar anchor'),
      PresetItem('band_lateral_raise', 3),
      PresetItem('band_biceps_curl', 2),
      PresetItem('band_triceps_pushdown', 2),
      PresetItem('band_dead_bug', 3),
    ]),
  ]),
  PresetProgram('bands_upper_lower', Discipline.bands, SplitType.upperLower, 'ul2',
      'Bandas: Torso-Pierna y Glúteo', 'Bands: Upper-Lower & Glutes', [
    PresetRoutine('Torso', 'Upper', [
      PresetItem('band_chest_press', 3),
      PresetItem('band_lat_pulldown', 3),
      PresetItem('band_incline_chest_press', 3, noteEs: 'Anclaje bajo empujando en diagonal arriba', noteEn: 'Low anchor pressing diagonally upward'),
      PresetItem('band_seated_row', 3),
      PresetItem('band_face_pull', 3),
      PresetItem('band_lateral_raise', 3),
      PresetItem('band_hammer_curl', 2),
      PresetItem('band_overhead_triceps_extension', 2),
    ]),
    PresetRoutine('Pierna', 'Lower', [
      PresetItem('band_front_squat', 3),
      PresetItem('band_hip_thrust', 4, noteEs: 'Pausa de 2 s arriba en máxima tensión', noteEn: '2 s pause at peak band tension'),
      PresetItem('band_romanian_deadlift', 3),
      PresetItem('band_split_squat', 3),
      PresetItem('band_lateral_walk', 3, noteEs: 'Pasos cortos sin juntar del todo los pies', noteEn: 'Short steps keeping constant tension'),
      PresetItem('band_lying_leg_curl', 3),
      PresetItem('band_standing_calf_raise', 3),
      PresetItem('band_plank', 2, noteEs: '30 a 45 s manteniendo tensión en la mini banda', noteEn: '30 to 45 s keeping tension on mini-band'),
    ]),
  ]),

  // -------------------------------------------------------------------------
  // Running (Novato, Intermedio, Avanzado y Fuerza para Corredores)
  // -------------------------------------------------------------------------
  PresetProgram('run_novice', Discipline.running, SplitType.hybrid, 'free',
      'Running: Nivel Novato · De 0 a 5K', 'Running: Novice · Couch to 5K', [
    PresetRoutine('Running 0-5K · Día 1', 'Running 0-5K · Day 1', [
      PresetItem.cardio('run_walk', durationMin: 5, noteEs: 'Calentamiento a paso ágil', noteEn: 'Brisk warm-up walk'),
      PresetItem.cardio('run_easy',
          durationMin: 24,
          noteEs: '6 bloques de 2 min trote conversacional + 2 min caminata (sube 30 s de trote cada semana)',
          noteEn: '6 rounds of 2 min conversational jog + 2 min walk (add 30 s of jogging each week)'),
      PresetItem.cardio('run_walk', durationMin: 5, noteEs: 'Vuelta a la calma', noteEn: 'Easy cool-down walk'),
    ]),
    PresetRoutine('Running 0-5K · Día 2', 'Running 0-5K · Day 2', [
      PresetItem.cardio('run_walk', durationMin: 5, noteEs: 'Movilidad de tobillos y caminata ágil', noteEn: 'Ankle mobility and brisk walk'),
      PresetItem.cardio('run_intervals',
          durationMin: 20,
          noteEs: '8 × 1 min trote fluido alegre + 90 s caminata suave, sin jadear',
          noteEn: '8 × 1 min smooth lively jog + 90 s easy walk, without gasping'),
      PresetItem.cardio('run_walk', durationMin: 5, noteEs: 'Enfriamiento suave', noteEn: 'Gentle cool-down walk'),
    ]),
    PresetRoutine('Running 0-5K · Día 3', 'Running 0-5K · Day 3', [
      PresetItem.cardio('run_walk', durationMin: 5, noteEs: 'Activación progresiva', noteEn: 'Progressive warm-up walk'),
      PresetItem.cardio('run_long',
          durationMin: 30,
          distanceM: 4000,
          noteEs: 'Ritmo 100 % conversacional (Z1-Z2); camina 1 min cada 10 min si hace falta hasta lograr 5K seguidos',
          noteEn: '100% conversational pace (Z1-Z2); walk 1 min every 10 min if needed until reaching 5K continuous'),
    ]),
  ]),
  PresetProgram('run_intermediate', Discipline.running, SplitType.hybrid, 'free',
      'Running: Nivel Intermedio · 5K y 10K (80/20)', 'Running: Intermediate · 5K & 10K (80/20)', [
    PresetRoutine('Running 80/20 · Día 1 (Suave)', 'Running 80/20 · Day 1 (Easy)', [
      PresetItem.cardio('run_easy',
          durationMin: 40,
          distanceM: 6000,
          noteEs: 'Z1-Z2 conversacional; al final 4 × 20 s progresivos (rectas) con 40 s suaves',
          noteEn: 'Conversational Z1-Z2; finish with 4 × 20 s strides with 40 s easy recovery'),
    ]),
    PresetRoutine('Running 80/20 · Día 2 (Series)', 'Running 80/20 · Day 2 (Intervals)', [
      PresetItem.cardio('run_easy', durationMin: 15, noteEs: 'Calentamiento muy suave + movilidad dinámica', noteEn: 'Very easy warm-up + dynamic mobility'),
      PresetItem.cardio('run_intervals',
          durationMin: 22,
          distanceM: 4000,
          noteEs: '5 × 800 m (o 5 × 3 min) a ritmo de 5K con 2 min de trote muy suave entre series',
          noteEn: '5 × 800 m (or 5 × 3 min) at 5K pace with 2 min very easy jog between reps'),
      PresetItem.cardio('run_easy', durationMin: 10, noteEs: 'Trote regenerativo de enfriamiento', noteEn: 'Easy cool-down jog'),
    ]),
    PresetRoutine('Running 80/20 · Día 3 (Tempo)', 'Running 80/20 · Day 3 (Tempo)', [
      PresetItem.cardio('run_easy', durationMin: 10, noteEs: 'Calentamiento progresivo', noteEn: 'Progressive warm-up jog'),
      PresetItem.cardio('run_tempo',
          durationMin: 20,
          distanceM: 4000,
          noteEs: 'Ritmo umbral («cómodamente exigente»: solo puedes decir frases cortas)',
          noteEn: 'Threshold pace ("comfortably hard": short phrases only)'),
      PresetItem.cardio('run_easy', durationMin: 10, noteEs: 'Vuelta a la calma', noteEn: 'Easy cool-down'),
    ]),
    PresetRoutine('Running 80/20 · Día 4 (Tirada larga)', 'Running 80/20 · Day 4 (Long run)', [
      PresetItem.cardio('run_long',
          durationMin: 65,
          distanceM: 10000,
          noteEs: 'Estrictamente conversacional (Z1-Z2) para base aeróbica y capilarización',
          noteEn: 'Strictly conversational (Z1-Z2) for aerobic base and endurance'),
    ]),
  ]),
  PresetProgram('run_advanced', Discipline.running, SplitType.hybrid, 'free',
      'Running: Nivel Avanzado · 10K y Media Maratón', 'Running: Advanced · 10K & Half Marathon', [
    PresetRoutine('Running Avanzado · Día 1 (Regenerativo)', 'Advanced Running · Day 1 (Recovery)', [
      PresetItem.cardio('run_easy',
          durationMin: 45,
          distanceM: 8000,
          noteEs: 'Z1 muy cómodo (<75 % FCmáx) para asimilar carga',
          noteEn: 'Very easy Z1 (<75% HRmax) for active recovery'),
    ]),
    PresetRoutine('Running Avanzado · Día 2 (VO2máx)', 'Advanced Running · Day 2 (VO2max)', [
      PresetItem.cardio('run_easy', durationMin: 15, noteEs: 'Calentamiento + técnica de carrera', noteEn: 'Warm-up + running drills'),
      PresetItem.cardio('run_intervals',
          durationMin: 30,
          distanceM: 6000,
          noteEs: '6 × 1000 m a ritmo 5K-10K con 90 s trote suave (o alterna con Cuestas 8 × 45 s)',
          noteEn: '6 × 1000 m at 5K-10K pace with 90 s easy jog (or alternate with 8 × 45 s hill repeats)'),
      PresetItem.cardio('run_easy', durationMin: 10, noteEs: 'Enfriamiento muy suave', noteEn: 'Very easy cool-down'),
    ]),
    PresetRoutine('Running Avanzado · Día 3 (Aeróbico)', 'Advanced Running · Day 3 (Aerobic)', [
      PresetItem.cardio('run_easy',
          durationMin: 55,
          distanceM: 10000,
          noteEs: 'Z2 aeróbico estable + 6 × 100 m rectas fluidas al final',
          noteEn: 'Steady Z2 aerobic run + 6 × 100 m smooth strides at the end'),
    ]),
    PresetRoutine('Running Avanzado · Día 4 (Umbral)', 'Advanced Running · Day 4 (Threshold)', [
      PresetItem.cardio('run_easy', durationMin: 15, noteEs: 'Calentamiento progresivo', noteEn: 'Progressive warm-up'),
      PresetItem.cardio('run_tempo',
          durationMin: 30,
          distanceM: 7000,
          noteEs: '3 × 10 min a ritmo umbral (ritmo de 1 h / Media Maratón) con 2 min trote suave',
          noteEn: '3 × 10 min at threshold pace (1-hour / Half Marathon effort) with 2 min easy jog'),
      PresetItem.cardio('run_easy', durationMin: 10, noteEs: 'Enfriamiento', noteEn: 'Cool-down jog'),
    ]),
    PresetRoutine('Running Avanzado · Día 5 (Fondo 21K)', 'Advanced Running · Day 5 (Long Run)', [
      PresetItem.cardio('run_long',
          durationMin: 90,
          distanceM: 16000,
          noteEs: 'Primeros 65 min en Z2 conversacional y últimos 25 min progresando a ritmo Media Maratón',
          noteEn: 'First 65 min conversational Z2, final 25 min progressing to Half Marathon goal pace'),
    ]),
  ]),
  PresetProgram('run_strength', Discipline.running, SplitType.fullBody, 'fb2',
      'Fuerza y Prevención para Corredores', 'Strength & Injury Prevention for Runners', [
    PresetRoutine('Fuerza Corredor A', 'Runner Strength A', [
      PresetItem('cal_box_jump', 3, noteEs: '3 a 5 saltos reactivos; baja caminando', noteEn: '3 to 5 crisp jumps; step down'),
      PresetItem('gym_goblet_squat', 3, noteEs: '6 a 8 reps con carga moderada-alta (RIR 2)', noteEn: '6 to 8 reps moderately heavy (RIR 2)'),
      PresetItem('gym_single_leg_rdl', 3, noteEs: 'Estabilidad de cadera e isquiotibiales', noteEn: 'Hip stability and hamstring strength'),
      PresetItem('band_lateral_walk', 3, noteEs: 'Activación de glúteo medio', noteEn: 'Gluteus medius activation'),
      PresetItem('gym_seated_calf_raise', 3, noteEs: 'Énfasis en sóleo y tendón de Aquiles', noteEn: 'Soleus and Achilles tendon resilience'),
      PresetItem('cal_side_plank', 3, noteEs: '30 s por lado evitando caída pélvica', noteEn: '30 s per side preventing hip drop'),
    ]),
    PresetRoutine('Fuerza Corredor B', 'Runner Strength B', [
      PresetItem('cal_jump_rope', 3, noteEs: '45 s de rebote elástico de tobillo', noteEn: '45 s elastic ankle stiffness hops'),
      PresetItem('gym_db_bulgarian_split_squat', 3, noteEs: '6 a 8 reps por pierna', noteEn: '6 to 8 reps per leg'),
      PresetItem('gym_hip_thrust', 3, noteEs: 'Extensión potente de cadera', noteEn: 'Powerful hip extension'),
      PresetItem('gym_standing_calf_raise', 3, noteEs: 'Bajada excéntrica de 3 s', noteEn: '3 s eccentric lowering'),
      PresetItem('gym_tibialis_raise', 3, noteEs: '12 a 15 reps para prevenir periostitis tibial', noteEn: '12 to 15 reps to help prevent shin splints'),
      PresetItem('cal_dead_bug', 3),
    ]),
  ]),

  // -------------------------------------------------------------------------
  // Ciclismo
  // -------------------------------------------------------------------------
  PresetProgram('cycling_80_20', Discipline.cycling, SplitType.hybrid, 'free',
      'Ciclismo: Base e Intervalos (80/20)', 'Cycling: Aerobic Base & Intervals (80/20)', [
    PresetRoutine('Ciclismo · Día 1 (Cadencia Z2)', 'Cycling · Day 1 (Z2 Cadence)', [
      PresetItem.cardio('bike_road',
          durationMin: 60,
          distanceM: 25000,
          noteEs: 'Z2 conversacional a cadencia ágil (85 a 95 rpm); sirve en ruta, MTB o rodillo',
          noteEn: 'Conversational Z2 at smooth cadence (85 to 95 rpm); road, MTB or indoor trainer'),
    ]),
    PresetRoutine('Ciclismo · Día 2 (Umbral)', 'Cycling · Day 2 (Threshold)', [
      PresetItem.cardio('bike_intervals',
          durationMin: 50,
          noteEs: '15 min calentamiento + 3 × 8 min fuertes a umbral con 4 min suaves + 10 min soltar',
          noteEn: '15 min warm-up + 3 × 8 min threshold efforts with 4 min easy spin + 10 min cool-down'),
    ]),
    PresetRoutine('Ciclismo · Día 3 (Fondo Z2)', 'Cycling · Day 3 (Endurance Ride)', [
      PresetItem.cardio('bike_road',
          durationMin: 105,
          distanceM: 45000,
          noteEs: 'Resistencia aeróbica Z2 constante cuidando hidratación y energía por hora',
          noteEn: 'Steady Z2 endurance ride minding hourly hydration and fueling'),
    ]),
  ]),

  // -------------------------------------------------------------------------
  // Natación
  // -------------------------------------------------------------------------
  PresetProgram('swim_base', Discipline.swimming, null, null, 'Natación', 'Swimming', [
    PresetRoutine('Natación', 'Swimming', [
      PresetItem.swim('swim_easy', 1, 300, SwimBlock.warmup, noteEs: 'Crol suave', noteEn: 'Easy freestyle'),
      PresetItem.swim('swim_drill_catchup', 4, 50, SwimBlock.drill),
      PresetItem.swim('swim_kick_board', 4, 50, SwimBlock.kick),
      PresetItem.swim('swim_pull_buoy', 4, 100, SwimBlock.pull),
      PresetItem.swim('swim_freestyle', 8, 100, SwimBlock.main,
          noteEs: 'Define la salida con tu CSS', noteEn: 'Set the send-off from your CSS'),
      PresetItem.swim('swim_easy', 1, 200, SwimBlock.cooldown,
          noteEs: 'Estilos suave', noteEn: 'Easy mixed strokes'),
    ]),
  ]),
  PresetProgram('swim_css_speed', Discipline.swimming, SplitType.hybrid, 'free',
      'Natación: Umbral CSS y Velocidad', 'Swimming: CSS Threshold & Speed', [
    PresetRoutine('Natación · Umbral CSS (2400 m)', 'Swimming · CSS Threshold (2400 m)', [
      PresetItem.swim('swim_easy', 1, 300, SwimBlock.warmup, noteEs: 'Crol y espalda relajado', noteEn: 'Relaxed free and backstroke'),
      PresetItem.swim('swim_drill_fingertip', 4, 50, SwimBlock.drill, restS: 15, noteEs: 'Codo alto en recobro', noteEn: 'High elbow recovery'),
      PresetItem.swim('swim_kick_fins', 4, 50, SwimBlock.kick, restS: 15),
      PresetItem.swim('swim_freestyle', 12, 100, SwimBlock.main,
          restS: 15, noteEs: 'A ritmo CSS constante (calcúlalo en Herramientas → CSS)', noteEn: 'At steady CSS pace (calculate in Tools → CSS)'),
      PresetItem.swim('swim_pull_buoy', 3, 100, SwimBlock.pull, restS: 15, noteEs: 'Brazada larga controlada', noteEn: 'Long controlled stroke'),
      PresetItem.swim('swim_easy', 1, 200, SwimBlock.cooldown, noteEs: 'Soltar brazos y piernas', noteEn: 'Easy loosen-up'),
    ]),
    PresetRoutine('Natación · Velocidad y Respiración (2100 m)', 'Swimming · Speed & Breathing (2100 m)', [
      PresetItem.swim('swim_easy', 1, 300, SwimBlock.warmup),
      PresetItem.swim('swim_sculling', 4, 50, SwimBlock.drill, restS: 15, noteEs: 'Sensibilidad y agarre del agua', noteEn: 'Feel and catch of the water'),
      PresetItem.swim('swim_breathing', 4, 100, SwimBlock.pull, restS: 20, noteEs: 'Respiración bilateral cada 3 o 5 brazadas', noteEn: 'Bilateral breathing every 3 or 5 strokes'),
      PresetItem.swim('swim_sprint', 8, 50, SwimBlock.main, restS: 30, noteEs: '25 m rápidos + 25 m técnicos fluidos', noteEn: '25 m fast sprint + 25 m smooth form'),
      PresetItem.swim('swim_im', 4, 100, SwimBlock.main, restS: 25, noteEs: 'O estilo a elección a ritmo aeróbico', noteEn: 'Or choice stroke at aerobic pace'),
      PresetItem.swim('swim_easy', 1, 200, SwimBlock.cooldown),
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
    // Cuando el programa distingue variantes entre paréntesis al final
    // —ej. "Torso-Pierna (Tipo A)"— cada rutina conserva esa etiqueta.
    final tag = RegExp(r'\(Tipo [AB]\)$|\(Type [AB]\)$').firstMatch(program.name(lang))?.group(0);
    for (final r in program.routines) {
      final name = uniqueName(tag == null ? r.name(lang) : '${r.name(lang)} $tag', taken);
      taken.add(name);
      ids.add(await _routines.saveRoutine(
        name: name,
        items: [
          for (final i in r.items)
            if (idOf[i.exerciseKey] != null)
              if (i.isSwim)
                RoutineItemDraft(
                  exerciseId: idOf[i.exerciseKey]!,
                  targetSets: i.sets,
                  targetDistanceM: i.distanceM,
                  targetDurationS: i.sendOffS,
                  restS: i.restS,
                  swimBlock: i.block,
                  notes: i.note(lang),
                )
              else if (i.isCardio)
                RoutineItemDraft(
                  exerciseId: idOf[i.exerciseKey]!,
                  targetDistanceM: i.distanceM,
                  targetDurationS: i.durationMin == null ? null : i.durationMin! * 60,
                  notes: i.note(lang),
                )
              else
                RoutineItemDraft(
                  exerciseId: idOf[i.exerciseKey]!,
                  targetSets: i.sets,
                  notes: i.note(lang),
                ),
        ],
      ));
    }
    final type = program.type;
    if (type == null) return null;
    return _splits.saveSplit(
      name: uniqueName(program.name(lang), takenSplits),
      type: type,
      variant: program.variant,
      routineIds: ids,
    );
  }
}

final routinePresetServiceProvider = Provider((ref) => RoutinePresetService(
      ref.watch(databaseProvider),
      ref.watch(routineRepositoryProvider),
      ref.watch(splitRepositoryProvider),
    ));
