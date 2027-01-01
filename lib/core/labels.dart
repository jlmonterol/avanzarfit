import '../data/db/enums.dart';
import '../l10n/app_localizations.dart';

/// Textos traducidos para las enumeraciones de la base.
extension EnumLabels on AppLocalizations {
  String discipline(Discipline d) => switch (d) {
        Discipline.gym => disciplineGym,
        Discipline.calisthenics => disciplineCalisthenics,
        Discipline.bands => disciplineBands,
        Discipline.running => disciplineRunning,
        Discipline.cycling => disciplineCycling,
        Discipline.swimming => disciplineSwimming,
      };

  String goal(Goal g) => switch (g) {
        Goal.muscleGain => goalMuscleGain,
        Goal.fatLoss => goalFatLoss,
        Goal.definition => goalDefinition,
      };

  String measure(MeasureType m) => switch (m) {
        MeasureType.weightReps => measureWeightReps,
        MeasureType.bodyweightReps => measureBodyweightReps,
        MeasureType.holdTime => measureHoldTime,
        MeasureType.distanceTime => measureDistanceTime,
        MeasureType.swim => measureSwim,
      };

  String swimBlockName(SwimBlock b) => switch (b) {
        SwimBlock.warmup => swimBlockWarmup,
        SwimBlock.drill => swimBlockDrill,
        SwimBlock.kick => swimBlockKick,
        SwimBlock.pull => swimBlockPull,
        SwimBlock.main => swimBlockMain,
        SwimBlock.cooldown => swimBlockCooldown,
      };

  String splitTypeName(SplitType t) => switch (t) {
        SplitType.ppl => splitTypePpl,
        SplitType.upperLower => splitTypeUpperLower,
        SplitType.fullBody => splitTypeFullBody,
        SplitType.broSplit => splitTypeBroSplit,
        SplitType.hybrid => splitTypeHybrid,
      };

  String methodology(TimerMethodology m) => switch (m) {
        TimerMethodology.tabata => methodTabata,
        TimerMethodology.hiit => methodHiit,
        TimerMethodology.emom => methodEmom,
        TimerMethodology.etot => methodEtot,
        TimerMethodology.amrap => methodAmrap,
        TimerMethodology.afap => methodAfap,
        TimerMethodology.chipper => methodChipper,
        TimerMethodology.deathBy => methodDeathBy,
        TimerMethodology.circuit => methodCircuit,
      };

  String methodologyHint(TimerMethodology m) => switch (m) {
        TimerMethodology.tabata => methodTabataHint,
        TimerMethodology.hiit => methodHiitHint,
        TimerMethodology.emom => methodEmomHint,
        TimerMethodology.etot => methodEtotHint,
        TimerMethodology.amrap => methodAmrapHint,
        TimerMethodology.afap => methodAfapHint,
        TimerMethodology.chipper => methodChipperHint,
        TimerMethodology.deathBy => methodDeathByHint,
        TimerMethodology.circuit => methodCircuitHint,
      };

  /// Inicial del día (1 = lunes … 7 = domingo).
  String weekdayShort(int d) => switch (d) {
        1 => weekdayShort1,
        2 => weekdayShort2,
        3 => weekdayShort3,
        4 => weekdayShort4,
        5 => weekdayShort5,
        6 => weekdayShort6,
        _ => weekdayShort7,
      };

  String weekdayLong(int d) => switch (d) {
        1 => weekday1,
        2 => weekday2,
        3 => weekday3,
        4 => weekday4,
        5 => weekday5,
        6 => weekday6,
        _ => weekday7,
      };
}

/// Medida por defecto al crear un ejercicio de cada disciplina.
MeasureType defaultMeasureFor(Discipline d) => switch (d) {
      Discipline.gym || Discipline.bands => MeasureType.weightReps,
      Discipline.calisthenics => MeasureType.bodyweightReps,
      Discipline.running || Discipline.cycling => MeasureType.distanceTime,
      Discipline.swimming => MeasureType.swim,
    };
