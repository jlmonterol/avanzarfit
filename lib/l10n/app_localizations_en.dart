// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'AvanzarFIT';

  @override
  String get navHome => 'Home';

  @override
  String get navRoutines => 'Routines';

  @override
  String get navTimer => 'Timer';

  @override
  String get navProgress => 'Progress';

  @override
  String get navSettings => 'Settings';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get homeGreeting => 'Hi';

  @override
  String get homeTodayTitle => 'Today\'s routine';

  @override
  String get homeNoRoutineToday =>
      'You don\'t have routines in your weekly plan yet.';

  @override
  String get homeLastWorkout => 'Last workout';

  @override
  String get homeNoWorkouts => 'You haven\'t logged any workouts yet.';

  @override
  String get homeFreeWorkout => 'Free workout';

  @override
  String get homeQuickTimer => 'Quick timer';

  @override
  String get routinesDescription =>
      'Your routines will appear here. You\'ll be able to create, copy, assign them to weekdays, import and share them.';

  @override
  String get workoutTitle => 'Workout';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get languageSystem => 'System';

  @override
  String get languageEs => 'Español';

  @override
  String get languageEn => 'English';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsUnits => 'Units';

  @override
  String get settingsWeightUnit => 'Weight';

  @override
  String get settingsDistanceUnit => 'Distance';

  @override
  String get unitKg => 'kg';

  @override
  String get unitLb => 'lb';

  @override
  String get unitKm => 'km';

  @override
  String get unitMi => 'mi';

  @override
  String get settingsData => 'Data';

  @override
  String get settingsProfile => 'Profile';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get copy => 'Copy';

  @override
  String get archive => 'Archive';

  @override
  String get discard => 'Discard';

  @override
  String get discardChanges => 'Discard changes?';

  @override
  String get saved => 'Saved';

  @override
  String get requiredField => 'Required field';

  @override
  String get invalidNumber => 'Invalid number';

  @override
  String get notes => 'Notes';

  @override
  String get date => 'Date';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileFirstName => 'First name';

  @override
  String get profileLastName => 'Last name';

  @override
  String get profileBirthDate => 'Date of birth';

  @override
  String profileAge(int age) {
    return '$age years old';
  }

  @override
  String profileHeight(String unit) {
    return 'Height ($unit)';
  }

  @override
  String get profileGoal => 'Goal';

  @override
  String get goalMuscleGain => 'Muscle gain';

  @override
  String get goalFatLoss => 'Fat loss';

  @override
  String get goalDefinition => 'Muscle definition';

  @override
  String get profileDisciplines => 'Disciplines';

  @override
  String get profileHealthNote =>
      'Date of birth, height and weight are stored only on this device. They only leave it if you export a backup.';

  @override
  String get profileSetUp => 'Set up your profile';

  @override
  String get disciplineGym => 'Gym';

  @override
  String get disciplineCalisthenics => 'Calisthenics';

  @override
  String get disciplineRunning => 'Running';

  @override
  String get disciplineCycling => 'Cycling';

  @override
  String get bodyWeightTitle => 'Body weight';

  @override
  String get bodyWeightAdd => 'Log weight';

  @override
  String bodyWeightField(String unit) {
    return 'Weight ($unit)';
  }

  @override
  String get bodyWeightEmpty => 'You haven\'t logged your weight yet.';

  @override
  String get tabRoutines => 'Routines';

  @override
  String get tabExercises => 'Exercises';

  @override
  String get catalogSearch => 'Search exercise (name or other name)';

  @override
  String get catalogAll => 'All';

  @override
  String get catalogEmpty => 'No exercises match this filter.';

  @override
  String get catalogCustom => 'Custom';

  @override
  String get catalogNoGroup => 'No muscle group';

  @override
  String get exerciseNew => 'New exercise';

  @override
  String get exerciseEdit => 'Edit exercise';

  @override
  String get exerciseBuiltin =>
      'Built-in exercise. Its name and data can\'t be changed, but you can archive it to hide it.';

  @override
  String get exerciseName => 'Name';

  @override
  String get exerciseDiscipline => 'Discipline';

  @override
  String get exerciseMeasure => 'How it\'s measured';

  @override
  String get measureWeightReps => 'Weight and reps';

  @override
  String get measureBodyweightReps => 'Bodyweight reps';

  @override
  String get measureHoldTime => 'Hold time';

  @override
  String get measureDistanceTime => 'Distance and time';

  @override
  String get exercisePrimaryGroup => 'Primary muscle group';

  @override
  String get exerciseNewGroup => 'New muscle group';

  @override
  String get exerciseGroupName => 'Group name';

  @override
  String get exerciseUsesBodyweight => 'Add body weight to volume';

  @override
  String get exerciseArchived =>
      'Exercise archived. You can restore it in Settings → Archived.';

  @override
  String get routineNew => 'New routine';

  @override
  String get routineEdit => 'Edit routine';

  @override
  String get routineName => 'Routine name';

  @override
  String get routinesEmpty =>
      'You don\'t have routines yet. Create the first one with the + button.';

  @override
  String routineExerciseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exercises',
      one: '1 exercise',
      zero: 'No exercises',
    );
    return '$_temp0';
  }

  @override
  String routineCopyName(String name) {
    return '$name (copy)';
  }

  @override
  String routineArchiveConfirm(String name) {
    return 'Archive \"$name\"? It leaves the list and the weekly plan; history is kept. You can restore it in Settings → Archived.';
  }

  @override
  String get routineItemsEmpty => 'Add exercises with the button below.';

  @override
  String get routineAddExercise => 'Add exercise';

  @override
  String get routinePickExercise => 'Choose exercise';

  @override
  String get targetSets => 'Sets';

  @override
  String get targetRepsMin => 'Min reps';

  @override
  String get targetRepsMax => 'Max reps';

  @override
  String targetWeight(String unit) {
    return 'Weight ($unit)';
  }

  @override
  String targetExtraWeight(String unit) {
    return 'Added weight ($unit)';
  }

  @override
  String get targetHold => 'Time (s)';

  @override
  String targetDistance(String unit) {
    return 'Distance ($unit)';
  }

  @override
  String get targetDuration => 'Duration (min)';

  @override
  String get targetRest => 'Rest (s)';

  @override
  String restShort(int seconds) {
    return 'rest $seconds s';
  }

  @override
  String get weekdayShort1 => 'M';

  @override
  String get weekdayShort2 => 'T';

  @override
  String get weekdayShort3 => 'W';

  @override
  String get weekdayShort4 => 'T';

  @override
  String get weekdayShort5 => 'F';

  @override
  String get weekdayShort6 => 'S';

  @override
  String get weekdayShort7 => 'S';

  @override
  String get weekday1 => 'Monday';

  @override
  String get weekday2 => 'Tuesday';

  @override
  String get weekday3 => 'Wednesday';

  @override
  String get weekday4 => 'Thursday';

  @override
  String get weekday5 => 'Friday';

  @override
  String get weekday6 => 'Saturday';

  @override
  String get weekday7 => 'Sunday';

  @override
  String homeGreetingName(String name) {
    return 'Hi, $name';
  }

  @override
  String get homeStart => 'Start workout';

  @override
  String get homeCreateRoutine => 'Create routine';

  @override
  String get timerTitle => 'Timer';

  @override
  String get tabSchedule => 'Schedule';

  @override
  String get splitNew => 'New split';

  @override
  String get splitEdit => 'Edit split';

  @override
  String get splitName => 'Split name';

  @override
  String get splitType => 'Split type';

  @override
  String get splitTypePpl => 'Push-Pull-Legs (PPL)';

  @override
  String get splitTypeUpperLower => 'Upper-Lower';

  @override
  String get splitTypeFullBody => 'Full Body';

  @override
  String get splitTypeBroSplit => 'Weider / Bro Split';

  @override
  String get splitTypeHybrid => 'Hybrid';

  @override
  String get splitRoutines => 'Split routines (in rotation order)';

  @override
  String get splitRoutinesEmpty => 'This split has no routines yet.';

  @override
  String get splitSuggestTitle => 'Suggested routines for this type';

  @override
  String get splitSuggestCreate => 'Create these empty routines';

  @override
  String get splitAddRoutine => 'Add existing routine';

  @override
  String get splitNewRoutine => 'Create new routine';

  @override
  String splitArchiveConfirm(String name) {
    return 'Archive the split \"$name\"? Its routines are kept, without a split. You can restore it in Settings → Archived.';
  }

  @override
  String get splitNone => 'No split';

  @override
  String get routineSplit => 'Split';

  @override
  String get routinesNewWhat => 'What do you want to create?';

  @override
  String get routineNewHint => 'One training session, e.g. Upper A.';

  @override
  String get splitNewHint => 'A group of rotating routines, e.g. Upper-Lower.';

  @override
  String get scheduleActiveSplit => 'Active split';

  @override
  String get scheduleActiveSplitHint =>
      'If a day has no scheduled routine, Home suggests the next routine of this split.';

  @override
  String get scheduleDays => 'Days (optional)';

  @override
  String get scheduleDaysHint =>
      'Assign a routine to any days you want. Days without one use the active split\'s rotation.';

  @override
  String get scheduleNoRoutine => 'Not scheduled';

  @override
  String get scheduleNeedsRoutines =>
      'First create routines in the Routines tab.';

  @override
  String homeSuggested(String split) {
    return 'Suggested: next in $split';
  }

  @override
  String get homeScheduled => 'Scheduled for today';

  @override
  String get homeChooseRoutine => 'Choose another routine';

  @override
  String get homeChooseTitle => 'What are you training?';

  @override
  String get workoutFree => 'Free workout';

  @override
  String get workoutFinish => 'Finish';

  @override
  String get workoutFinishTitle => 'Finish workout';

  @override
  String workoutUnmarked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'There are $count unmarked sets',
      one: 'There is 1 unmarked set',
    );
    return '$_temp0.';
  }

  @override
  String get workoutUnmarkedKeep => 'Mark them as done';

  @override
  String get workoutUnmarkedDrop => 'Discard them';

  @override
  String get workoutSaved => 'Workout saved';

  @override
  String get workoutDiscard => 'Discard workout';

  @override
  String get workoutDiscardConfirm =>
      'Discard this workout? Everything logged will be deleted.';

  @override
  String get workoutDelete => 'Delete session';

  @override
  String get workoutDeleteConfirm =>
      'Delete this session from history? This cannot be undone.';

  @override
  String get workoutEmpty => 'Add the first exercise with the button below.';

  @override
  String get workoutAddExercise => 'Add exercise';

  @override
  String get workoutAddSet => 'Add set';

  @override
  String get workoutAddSegment => 'Add segment';

  @override
  String get workoutSet => 'Set';

  @override
  String get workoutPrevious => 'Previous';

  @override
  String get workoutReps => 'Reps';

  @override
  String get workoutSeconds => 'Sec.';

  @override
  String get workoutWarmupShort => 'W';

  @override
  String get workoutWarmup => 'Warm-up set';

  @override
  String get workoutDeleteSet => 'Delete set';

  @override
  String workoutTarget(String summary) {
    return 'Target: $summary';
  }

  @override
  String get workoutRemoveExercise => 'Remove exercise';

  @override
  String get workoutMoveUp => 'Move up';

  @override
  String get workoutMoveDown => 'Move down';

  @override
  String get workoutRest => 'Rest';

  @override
  String get workoutRestSkip => 'Skip';

  @override
  String get workoutRestDone => 'Next set!';

  @override
  String get workoutDateTime => 'Date and time';

  @override
  String get workoutStart => 'Start';

  @override
  String get workoutDurationMin => 'Duration (min)';

  @override
  String get workoutSegment => 'Segment';

  @override
  String workoutDistance(String unit) {
    return 'Distance ($unit)';
  }

  @override
  String get workoutTime => 'Time (mm:ss)';

  @override
  String get workoutPace => 'Pace';

  @override
  String get workoutInvalidTime => 'Use minutes:seconds, e.g. 5:30';

  @override
  String get workoutActiveTitle => 'Workout in progress';

  @override
  String get workoutContinue => 'Continue';

  @override
  String get workoutActiveExists =>
      'You have a workout in progress. What do you want to do?';

  @override
  String get workoutDiscardAndStart => 'Discard it and start';

  @override
  String get workoutLogPast => 'Log a past workout';

  @override
  String get workoutLogPastRoutine => 'Which routine?';

  @override
  String get historyTitle => 'History';

  @override
  String get historyEmpty => 'No workouts logged yet.';

  @override
  String get historySeeAll => 'See history';

  @override
  String summaryExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exercises',
      one: '1 exercise',
    );
    return '$_temp0';
  }

  @override
  String summarySets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sets',
      one: '1 set',
    );
    return '$_temp0';
  }

  @override
  String summaryVolume(String value) {
    return 'Volume $value';
  }

  @override
  String summaryMinutes(int count) {
    return '$count min';
  }

  @override
  String get methodTabata => 'Tabata';

  @override
  String get methodHiit => 'Tabata HIIT';

  @override
  String get methodEmom => 'EMOM';

  @override
  String get methodEtot => 'ETOT';

  @override
  String get methodAmrap => 'AMRAP';

  @override
  String get methodAfap => 'AFAP / For Time';

  @override
  String get methodChipper => 'Chipper';

  @override
  String get methodDeathBy => 'Death By';

  @override
  String get methodCircuit => 'Circuit';

  @override
  String get methodTabataHint => '20 s work, 10 s rest, 8 rounds.';

  @override
  String get methodHiitHint =>
      'Work and rest in rounds. Starts with classic Tabata: 20 s work, 10 s rest, 8 rounds; adjust it as you like.';

  @override
  String get methodEmomHint =>
      'Every minute do the block and rest the remainder.';

  @override
  String get methodEtotHint => 'Like EMOM, in 30-second intervals.';

  @override
  String get methodAmrapHint => 'As many rounds as possible in a fixed time.';

  @override
  String get methodAfapHint => 'As fast as possible; the clock counts up.';

  @override
  String get methodChipperHint => 'A list of exercises in order, for time.';

  @override
  String get methodDeathByHint => 'One more rep each minute, until you can\'t.';

  @override
  String get methodCircuitHint => 'Stations with work and rest, in rounds.';

  @override
  String get timerMethodologies => 'Methodologies';

  @override
  String get timerSaved => 'Saved';

  @override
  String get timerSetup => 'Set up';

  @override
  String get timerPrepare => 'Get ready';

  @override
  String get timerWork => 'Work';

  @override
  String get timerRest => 'Rest';

  @override
  String get timerRestStations => 'Rest between stations';

  @override
  String get timerRounds => 'Rounds';

  @override
  String get timerLaps => 'Laps';

  @override
  String get timerCycles => 'Blocks';

  @override
  String get timerCycleRest => 'Rest between blocks';

  @override
  String get timerLapRest => 'Rest between laps';

  @override
  String get timerInterval => 'Interval';

  @override
  String get timerMinutes => 'Minutes';

  @override
  String get timerMaxMinutes => 'Maximum minutes';

  @override
  String get timerStartReps => 'Reps in the first minute';

  @override
  String get timerRepsIncrement => 'Reps added each minute';

  @override
  String get timerDurationMin => 'Duration';

  @override
  String get timerCapMin => 'Time cap (empty = no cap)';

  @override
  String timerTotal(String time) {
    return 'Total time: $time';
  }

  @override
  String get timerOpenEnded => 'Ends when you mark it';

  @override
  String get timerExercises => 'Exercises (optional)';

  @override
  String get timerExercisesHint =>
      'They are logged as sets when you save the workout.';

  @override
  String get timerAddExercise => 'Add exercise';

  @override
  String get timerExerciseReps => 'Reps';

  @override
  String timerExerciseWeight(String unit) {
    return 'Weight or extra load ($unit)';
  }

  @override
  String get timerStart => 'Start';

  @override
  String get timerSavePreset => 'Save setup';

  @override
  String get timerPresetName => 'Name';

  @override
  String get timerPresetSaved => 'Setup saved';

  @override
  String timerPresetDeleteConfirm(String name) {
    return 'Delete the setup \"$name\"?';
  }

  @override
  String get phasePrepare => 'Get ready';

  @override
  String get phaseWork => 'Work';

  @override
  String get phaseRest => 'Rest';

  @override
  String get phaseCycleRest => 'Long rest';

  @override
  String get phaseDone => 'Done!';

  @override
  String get phasePaused => 'Paused';

  @override
  String timerRoundOf(int round, int total) {
    return 'Round $round / $total';
  }

  @override
  String timerMinuteOf(int round, int total) {
    return 'Minute $round / $total';
  }

  @override
  String timerBlockOf(int cycle, int total) {
    return 'Block $cycle / $total';
  }

  @override
  String timerNext(String what) {
    return 'Next: $what';
  }

  @override
  String timerRepsCount(int count) {
    return '$count reps';
  }

  @override
  String get timerPause => 'Pause';

  @override
  String get timerResume => 'Resume';

  @override
  String get timerSkip => 'Skip phase';

  @override
  String get timerStop => 'Stop';

  @override
  String get timerStopConfirm =>
      'Stop the timer? What you did so far can be saved.';

  @override
  String get timerAddRound => '+1 round';

  @override
  String timerRoundsDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rounds',
      one: '1 round',
    );
    return '$_temp0';
  }

  @override
  String get timerFinished => 'I\'m done';

  @override
  String get timerNextExercise => 'Next exercise';

  @override
  String get timerFailed => 'I couldn\'t finish';

  @override
  String timerResultTime(String time) {
    return 'Time: $time';
  }

  @override
  String timerResultMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes completed',
      one: '1 minute completed',
    );
    return '$_temp0';
  }

  @override
  String get timerSaveSession => 'Save workout';

  @override
  String get timerDiscard => 'Discard';

  @override
  String get progressTabExercises => 'Exercises';

  @override
  String get progressTabSessions => 'Sessions';

  @override
  String get progressTabBody => 'Body';

  @override
  String get progressEmpty =>
      'Once you finish workouts, your progress will show here.';

  @override
  String progressSessionsCount(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessions',
      one: '1 session',
    );
    return '$_temp0 · last: $date';
  }

  @override
  String get progressPickExercise => 'Pick an exercise to see its progress.';

  @override
  String get metricWeight => 'Load';

  @override
  String get metricExtraWeight => 'Extra load';

  @override
  String get metricReps => 'Reps';

  @override
  String get metricVolume => 'Volume';

  @override
  String get metricOneRm => '1RM';

  @override
  String get metricHold => 'Time';

  @override
  String get metricDistance => 'Distance';

  @override
  String get metricPace => 'Pace';

  @override
  String get metricDuration => 'Duration';

  @override
  String get metricSets => 'Sets';

  @override
  String get metricBodyWeight => 'Weight';

  @override
  String get range1m => '1 month';

  @override
  String get range3m => '3 months';

  @override
  String get range6m => '6 months';

  @override
  String get range1y => '1 year';

  @override
  String get rangeAll => 'All';

  @override
  String get chartNoData => 'No data in this period.';

  @override
  String get compareTitle => 'Comparison with your last session';

  @override
  String get compareTitleBody => 'Comparison with your latest entry';

  @override
  String compareLatest(String date) {
    return 'Latest: $date';
  }

  @override
  String get compareWeek => 'vs 1 week';

  @override
  String get compareFortnight => 'vs 15 days';

  @override
  String get compareMonth => 'vs 1 month';

  @override
  String get compareQuarter => 'vs 3 months';

  @override
  String get compareHalf => 'vs 6 months';

  @override
  String get compareYear => 'vs 1 year';

  @override
  String get compareNone => 'No session';

  @override
  String get compareNeedTwo => 'You need at least two sessions to compare.';

  @override
  String get recordsTitle => 'Records';

  @override
  String get recordHint => '1RM is estimated with the Epley formula.';

  @override
  String get progressRecentSessions => 'Sessions';

  @override
  String get progressAllRoutines => 'All sessions';

  @override
  String get progressFreeOnly => 'Free workouts';

  @override
  String get bodyAdd => 'Log weight';

  @override
  String get bodyEmpty => 'You haven\'t logged your body weight yet.';

  @override
  String bodyLatest(String value) {
    return 'Current: $value';
  }

  @override
  String get backupExport => 'Export backup';

  @override
  String get backupExportHint => 'All your data and photos in a ZIP file.';

  @override
  String get backupImport => 'Import backup';

  @override
  String get backupImportHint => 'From another device or an earlier backup.';

  @override
  String get backupSaved => 'Backup saved.';

  @override
  String fileSavedAt(String path) {
    return 'Saved to $path';
  }

  @override
  String get backupImportTitle => 'Import backup';

  @override
  String backupContents(String date) {
    return 'Backup from $date';
  }

  @override
  String get backupContentsUnknownDate => 'Backup';

  @override
  String backupCounts(int sessions, int routines, int exercises, int weights) {
    String _temp0 = intl.Intl.pluralLogic(
      sessions,
      locale: localeName,
      other: '$sessions sessions',
      one: '1 session',
    );
    String _temp1 = intl.Intl.pluralLogic(
      routines,
      locale: localeName,
      other: '$routines routines',
      one: '1 routine',
    );
    String _temp2 = intl.Intl.pluralLogic(
      exercises,
      locale: localeName,
      other: '$exercises custom exercises',
      one: '1 custom exercise',
    );
    String _temp3 = intl.Intl.pluralLogic(
      weights,
      locale: localeName,
      other: '$weights weight entries',
      one: '1 weight entry',
    );
    return '$_temp0 · $_temp1 · $_temp2 · $_temp3';
  }

  @override
  String get backupHowTitle => 'How do you want to import it?';

  @override
  String get backupMerge => 'Merge';

  @override
  String get backupMergeHint =>
      'Adds what you don\'t have. If something exists on both sides, the most recently modified version is kept.';

  @override
  String get backupReplace => 'Replace';

  @override
  String get backupReplaceHint =>
      'Deletes this device\'s data and keeps only the backup\'s.';

  @override
  String get backupReplaceConfirm =>
      'All workouts, routines, custom exercises and weight entries on this device will be deleted and replaced with the backup\'s. This can\'t be undone. Continue?';

  @override
  String get backupReplaceTip =>
      'If you\'re not sure, export a backup of what you have first.';

  @override
  String get backupImported => 'Backup imported.';

  @override
  String get fileErrorNotJson => 'The file isn\'t valid JSON.';

  @override
  String get fileErrorWrongFormatBackup =>
      'The file isn\'t an AvanzarFIT backup.';

  @override
  String get fileErrorWrongFormatRoutines =>
      'The file isn\'t a shared AvanzarFIT routine.';

  @override
  String get fileErrorNewer =>
      'The file comes from a newer AvanzarFIT version. Update the app to import it.';

  @override
  String get fileErrorCorrupt =>
      'The file is damaged or incomplete. Nothing was changed.';

  @override
  String get fileErrorOpen => 'Couldn\'t open the file picker.';

  @override
  String get fileErrorSave => 'Couldn\'t save the file.';

  @override
  String get share => 'Share';

  @override
  String get routineShared => 'Routine ready to share.';

  @override
  String get splitShare => 'Share split';

  @override
  String get routinesImport => 'Import routines';

  @override
  String get routinesImportTitle => 'Import routines';

  @override
  String routinesImportSplit(String name, String type) {
    return 'Split: $name ($type)';
  }

  @override
  String routinesImportRoutines(String names) {
    return 'Routines: $names';
  }

  @override
  String routinesImportNewExercises(String names) {
    return 'New exercises to add to your catalog: $names';
  }

  @override
  String get routinesImportNote =>
      'They\'re created as new copies; your routines and schedule don\'t change.';

  @override
  String get routinesImportAction => 'Import';

  @override
  String routinesImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count routines imported.',
      one: '1 routine imported.',
    );
    return '$_temp0';
  }

  @override
  String get profileSaved => 'Profile saved';

  @override
  String get photoTake => 'Take photo';

  @override
  String get photoChoose => 'Choose image';

  @override
  String get photoRemove => 'Remove photo';

  @override
  String get photoChange => 'Change photo';

  @override
  String get photoSwitchCamera => 'Switch camera';

  @override
  String get photoCapture => 'Capture';

  @override
  String get photoCameraError => 'Couldn\'t use this device\'s camera.';

  @override
  String get photoError => 'Couldn\'t open the image.';

  @override
  String get photoProcessing => 'Processing photo…';

  @override
  String get progressPhotosTitle => 'Progress photos';

  @override
  String get progressPhotosHint =>
      'A full-body front and side photo, dated, to see your progress.';

  @override
  String get progressPhotosAdd => 'Add';

  @override
  String get progressPhotosEmpty => 'You have no progress photos yet.';

  @override
  String get progressPhotosSeeAll => 'See all';

  @override
  String get progressPhotoNew => 'New photos';

  @override
  String get progressPhotoEdit => 'Edit photos';

  @override
  String get photoFront => 'Front';

  @override
  String get photoSide => 'Side';

  @override
  String get progressPhotoNeedOne => 'Add at least one photo.';

  @override
  String get progressPhotoDeleteConfirm =>
      'Delete this day\'s photos? This can\'t be undone.';

  @override
  String get progressPhotosCompare => 'Compare';

  @override
  String get progressPhotosCompareHint => 'Tap two dates to compare them.';

  @override
  String get progressPhotosCompareTitle => 'Compare photos';

  @override
  String get progressPhotoTip =>
      'Tip: use the same place, light, distance and pose for every photo.';

  @override
  String get progressPhotoNoPhoto => 'No photo';

  @override
  String progressPhotoDaysApart(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days apart',
      one: '1 day apart',
      zero: 'Same day',
    );
    return '$_temp0';
  }

  @override
  String backupPhotoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '1 photo',
      zero: 'No photos',
    );
    return '$_temp0';
  }

  @override
  String get routineSplitTitle => 'Split (optional)';

  @override
  String get splitVariant => 'How is it organized?';

  @override
  String get splitVariantFree => 'Free (you define the routines)';

  @override
  String get routineSplitSlot => 'Which routine of the split is this?';

  @override
  String get routineSplitNewHint =>
      'The split is created when you save. When you create its other routines, they\'ll show up here as suggestions.';

  @override
  String get exerciseAliases => 'Other names (optional)';

  @override
  String get exerciseAliasesHint => 'Comma-separated, e.g. Dips, Bar dips';

  @override
  String exerciseAlsoKnownAs(String names) {
    return 'Also known as: $names';
  }

  @override
  String get timerFinalRest => 'Final rest';

  @override
  String get timerFinalRestHint => 'Done at the end, before the next part.';

  @override
  String get phaseFinalRest => 'Final rest';

  @override
  String timerPartOf(int n, int total) {
    return 'Part $n / $total';
  }

  @override
  String get timerChainTitle => 'Chain';

  @override
  String get timerChainHint =>
      'When this part and its final rest end, the next one starts by itself. Each part has its own methodology, exercises or routine and final rest.';

  @override
  String get timerChainAdd => 'Add another part';

  @override
  String get timerChainChoose => 'Which methodology comes next?';

  @override
  String get timerPartDone => 'Done';

  @override
  String get timerUseRoutine => 'Use a routine';

  @override
  String timerRoutineLoaded(String name) {
    return 'Routine: $name';
  }

  @override
  String get timerNoRoutines => 'You have no routines yet.';

  @override
  String get timerReviewTitle => 'How much did you do?';

  @override
  String get timerReviewHint =>
      'Check the reps and weight of each exercise before saving.';

  @override
  String timerChainSummary(String names) {
    return 'Chain: $names';
  }

  @override
  String get timerNewConfig => 'New setup';

  @override
  String get settingsAbout => 'About';

  @override
  String get aboutDeveloper => 'Developer';

  @override
  String get aboutEmail => 'Email';

  @override
  String get aboutLocation => 'Location';

  @override
  String get aboutRepository => 'GitHub repository';

  @override
  String get aboutVersion => 'Version';

  @override
  String get aboutVersionDate => 'Version date';

  @override
  String get aboutCopy => 'Copy';

  @override
  String get aboutPrivacy => 'Privacy policy';

  @override
  String get aboutLicenses => 'Open source licenses';

  @override
  String aboutCopied(String text) {
    return 'Copied: $text';
  }

  @override
  String aboutVersionLine(String version, String date) {
    return 'Version $version · $date';
  }

  @override
  String get restPickTitle => 'Rest between sets';

  @override
  String get restCustom => 'Other time';

  @override
  String get unitSeconds => 'sec';

  @override
  String get unitMinutes => 'min';

  @override
  String get restNone => 'No rest';

  @override
  String get ok => 'OK';

  @override
  String get restConfigure => 'Set rest';

  @override
  String restOf(String time) {
    return 'Rest: $time';
  }

  @override
  String get workoutRestNow => 'Rest';

  @override
  String workoutRestStart(String time) {
    return 'Rest $time';
  }

  @override
  String get routineStartQuestion => 'Do you want to start the workout?';

  @override
  String get routineStart => 'Start';

  @override
  String workoutLastTime(String date, String sets) {
    return 'Last time ($date): $sets';
  }

  @override
  String get workoutExerciseHistory => 'Exercise history';

  @override
  String get workoutFirstTime => 'First time doing this exercise';

  @override
  String get timerStopwatch => 'Stopwatch';

  @override
  String get timerStopwatchHint => 'Counts up, with laps.';

  @override
  String get timerRestQuick => 'Rest';

  @override
  String get timerRestQuickHint => 'Countdown to rest; it sounds when it ends.';

  @override
  String get swStart => 'Start';

  @override
  String get swLap => 'Lap';

  @override
  String get swReset => 'Reset';

  @override
  String swLapN(int n) {
    return 'Lap $n';
  }

  @override
  String get restqChoose => 'How long will you rest?';

  @override
  String get restqStart => 'Start';

  @override
  String get restqDone => 'Back to work!';

  @override
  String restqRepeat(String time) {
    return 'Repeat $time';
  }

  @override
  String get restqOther => 'Other time';

  @override
  String get restqAdd30 => '+30 s';

  @override
  String get profileSex => 'Sex';

  @override
  String get profileSexHint => 'Optional. The calorie calculator uses it.';

  @override
  String get sexMale => 'Male';

  @override
  String get sexFemale => 'Female';

  @override
  String get toolsTitle => 'Tools';

  @override
  String get toolsHint => 'Calculators and helpers for your training.';

  @override
  String get toolEnergy => 'Calories and protein';

  @override
  String get toolEnergyHint =>
      'How much to eat for your goal and how much protein you need.';

  @override
  String get energyYourData => 'Your data';

  @override
  String get energyUseProfile => 'Use profile data';

  @override
  String get energyAge => 'Age (years)';

  @override
  String get energyHeight => 'Height (cm)';

  @override
  String get energyWeight => 'Weight (kg)';

  @override
  String get energyFat => 'Body fat % (optional)';

  @override
  String get energyActivity => 'Activity';

  @override
  String get energyFormula => 'Formula';

  @override
  String get energyGoal => 'Goal';

  @override
  String get energyProtein => 'Protein by activity';

  @override
  String get energyVegetarian => 'Vegetarian diet';

  @override
  String get energyMeals => 'Meals a day';

  @override
  String get energyActivity0 => 'Sedentary';

  @override
  String get energyActivity1 => 'Light activity';

  @override
  String get energyActivity2 => 'Moderate activity';

  @override
  String get energyActivity3 => 'Intense activity';

  @override
  String get energyActivity4 => 'Very intense activity';

  @override
  String get energyActivityHint0 => 'little or no exercise, desk job';

  @override
  String get energyActivityHint1 => 'light exercise 1 to 3 days a week';

  @override
  String get energyActivityHint2 => 'moderate exercise 3 to 5 days a week';

  @override
  String get energyActivityHint3 => 'intense exercise 6 or 7 days a week';

  @override
  String get energyActivityHint4 =>
      'very intense exercise, or physical work plus daily training';

  @override
  String get energyFormula0 => 'Mifflin-St Jeor (1990)';

  @override
  String get energyFormula1 => 'Harris-Benedict revised (1984)';

  @override
  String get energyFormula2 => 'Harris-Benedict original (1918)';

  @override
  String get energyFormula3 => 'Katch-McArdle (uses body fat %)';

  @override
  String get energyGoal0 => 'Maintain weight';

  @override
  String get energyGoal1 => 'Lose 0.25 kg per week';

  @override
  String get energyGoal2 => 'Lose 0.5 kg per week';

  @override
  String get energyGoal3 => 'Lose 1 kg per week';

  @override
  String get energyGoal4 => 'Gain muscle (5 % surplus)';

  @override
  String get energyGoal5 => 'Gain muscle (10 % surplus)';

  @override
  String get energyProtein0 => 'Little physical activity';

  @override
  String get energyProtein1 => 'Aerobic or endurance exercise';

  @override
  String get energyProtein2 => 'Strength training, to gain muscle';

  @override
  String get energyProtein3 => 'Fat loss with strength training';

  @override
  String get energyProtein4 => 'Older adult (65 or over)';

  @override
  String get energyErrorAge =>
      'Age must be between 15 and 100: the formulas are for adults and older teenagers.';

  @override
  String get energyErrorHeight => 'Height must be between 120 and 230 cm.';

  @override
  String get energyErrorWeight => 'Weight must be between 30 and 300 kg.';

  @override
  String get energyErrorFat =>
      'The Katch-McArdle formula needs the body fat % (between 3 and 70).';

  @override
  String get energyKcalDay => 'kcal a day';

  @override
  String get energyProteinDay => 'g of protein a day';

  @override
  String energyBmr(String bmr) {
    return 'Basal metabolic rate: $bmr kcal/day';
  }

  @override
  String energyTdee(String tdee, String factor) {
    return 'Daily expenditure: $tdee kcal/day (× $factor)';
  }

  @override
  String energyBmi(String bmi) {
    return 'Body mass index: $bmi kg/m²';
  }

  @override
  String energyFor(String goal) {
    return 'For \"$goal\"';
  }

  @override
  String energyRaised(String kcal) {
    return 'The minimum of $kcal kcal is used: eating less is not advisable without professional supervision.';
  }

  @override
  String energyProteinLine(
    String low,
    String high,
    String gLow,
    String gHigh,
    String perMeal,
    int meals,
  ) {
    return 'Protein: $low to $high g a day ($gLow to $gHigh g/kg), about $perMeal g in each of $meals meals';
  }

  @override
  String energyReference(String kg) {
    return 'With a BMI of 30 or more the reference weight is used: $kg kg.';
  }

  @override
  String get energySplit => 'Split';

  @override
  String get energyProteinMacro => 'Protein';

  @override
  String get energyFatMacro => 'Fat';

  @override
  String get energyCarbMacro => 'Carbohydrates';

  @override
  String get energyGoalsTable => 'All goals';

  @override
  String get energyColKcal => 'kcal/day';

  @override
  String get energyColDiff => 'Difference';

  @override
  String get energyColRate => 'kg/week';

  @override
  String get energyNoteBelowMin => 'below the minimum';

  @override
  String get energyNoteOver1 => 'over 1 % of weight';

  @override
  String get energyDisclaimer =>
      'These are estimates for healthy adults: real expenditure can differ by 10 % or more. Check your weight over 2 to 4 weeks and adjust. Not a substitute for a doctor\'s or dietitian\'s advice (pregnancy, breastfeeding, diabetes, kidney disease...).';

  @override
  String get timeUnitSwitch => 'Switch between seconds and minutes';

  @override
  String get splitVariantCustom => 'Custom';

  @override
  String get splitVariantCustomHint => 'Type the names of your routines';

  @override
  String get splitVariantCustomNames => 'Routine names, separated by commas';

  @override
  String get splitVariantCustomExample =>
      'E.g.: Chest-Back, Legs, Shoulders-Arms';

  @override
  String splitVariantCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count routines',
      one: '1 routine',
    );
    return '$_temp0';
  }

  @override
  String get progressTabMuscles => 'Sets';

  @override
  String get musclesThisWeek => 'This week';

  @override
  String get musclesWeek => 'Week';

  @override
  String get musclesPrevWeek => 'Previous week';

  @override
  String get musclesNextWeek => 'Next week';

  @override
  String musclesRange(int min, int max) {
    return 'Reference: $min to $max sets per week';
  }

  @override
  String get musclesHowCounted =>
      'Each set adds 1 to the main muscle and 0.5 to the secondary ones. Warm-ups don\'t count.';

  @override
  String get musclesEmpty => 'No sets logged this week.';

  @override
  String musclesSummary(int optimal, int total) {
    return '$optimal of $total groups in range';
  }

  @override
  String get musclesMissing => 'No sets this week';

  @override
  String get musclesOptimal => 'Optimal';

  @override
  String get musclesLow => 'Low';

  @override
  String get musclesHigh => 'High';

  @override
  String musclesPrevious(String sets) {
    return 'Previous week: $sets';
  }

  @override
  String get musclesRangeTitle => 'Reference range';

  @override
  String get musclesRangeHint =>
      'Sets per muscle group per week. 12 to 20 is the most common reference; beginners progress with fewer too.';

  @override
  String get musclesRangeMin => 'Minimum';

  @override
  String get musclesRangeMax => 'Maximum';

  @override
  String get musclesRangeReset => '12 to 20';

  @override
  String get musclesRangeError =>
      'The minimum must be at least 1 and not above the maximum (up to 60).';

  @override
  String get range1w => '1 week';

  @override
  String get range15d => '15 days';

  @override
  String get rangeCustom => 'Custom';

  @override
  String get toolOneRm => '1RM calculator';

  @override
  String get toolOneRmHint =>
      'Estimate your one-rep max with Epley, Brzycki and Lander.';

  @override
  String get oneRmYourSet => 'Your set';

  @override
  String get oneRmWeight => 'Weight lifted';

  @override
  String get oneRmReps => 'Reps';

  @override
  String get oneRmUseBest => 'Use my best set';

  @override
  String oneRmFrom(String exercise, String date) {
    return 'Best set of $exercise ($date)';
  }

  @override
  String oneRmNoSets(String exercise) {
    return 'No weighted sets of 1 to 12 reps logged for $exercise.';
  }

  @override
  String get oneRmErrorWeight => 'Enter the weight you lifted.';

  @override
  String oneRmErrorReps(int max) {
    return 'Reps must be between 1 and $max: with more, the estimate isn\'t reliable.';
  }

  @override
  String get oneRmEstimated => 'Estimated 1RM';

  @override
  String get oneRmAverageHint => 'Average of the three formulas';

  @override
  String oneRmLessPrecise(int reps) {
    return 'With more than $reps reps the estimate is less precise.';
  }

  @override
  String get oneRmTable => 'Percentages of your 1RM';

  @override
  String oneRmTableHint(String step, String unit) {
    return 'Weight rounded to $step $unit and approximate reps.';
  }

  @override
  String get oneRmColWeight => 'Weight';

  @override
  String get oneRmColReps => 'Reps';

  @override
  String get oneRmDisclaimer =>
      'This is an estimate: the formulas lose precision with high reps and vary by person and exercise. To test a real 1RM, warm up well and train with a spotter or safety bars.';

  @override
  String get introTagline => 'Train · Track · Progress';

  @override
  String get introCopyright => '© 2027 JLMLSoft · All rights reserved.';

  @override
  String get toolBilbo => 'Bilbo method';

  @override
  String get toolBilboHint =>
      'One explosive set per session that goes up in weight. Track your cycles and progress.';

  @override
  String get bilboWhatIs => 'What is the Bilbo method?';

  @override
  String get bilboWhatIsHint =>
      'How it works, how to progress and precautions.';

  @override
  String get bilboPlans => 'Your plans';

  @override
  String get bilboNoPlans =>
      'No plans yet. Create one for the exercise you want to progress, for example the bench press.';

  @override
  String get bilboNewPlan => 'New plan';

  @override
  String bilboCycleN(int n) {
    return 'Cycle $n';
  }

  @override
  String bilboNext(String weight) {
    return 'Next set: $weight';
  }

  @override
  String get bilboCycleEnded => 'Cycle finished';

  @override
  String get bilboExercise => 'Exercise';

  @override
  String get bilboChooseExercise => 'Choose exercise';

  @override
  String get bilboStartWeight => 'Starting weight';

  @override
  String get bilboIncrement => 'Increase per session';

  @override
  String get bilboMinReps => 'Minimum reps';

  @override
  String bilboSuggested(String weight, String oneRm) {
    return 'Suggested: $weight (50 % of your estimated 1RM of $oneRm)';
  }

  @override
  String get bilboNoOneRm =>
      'No logged sets for this exercise: enter a weight you can do about 25 to 35 fast reps with.';

  @override
  String get bilboCreate => 'Create plan';

  @override
  String get bilboErrorExercise => 'Choose an exercise.';

  @override
  String get bilboErrorWeight => 'Enter a weight above 0.';

  @override
  String get bilboErrorReps => 'The minimum must be between 5 and 50.';

  @override
  String get bilboToday => 'Today';

  @override
  String get bilboTodayHint =>
      'A single set, as fast as possible. Don\'t go to failure: keep 1 to 3 reps in reserve.';

  @override
  String get bilboRegister => 'Log set';

  @override
  String get bilboRepsDone => 'Reps done';

  @override
  String get bilboWeightUsed => 'Weight used';

  @override
  String bilboTooSoon(int hours) {
    return 'You trained this exercise $hours h ago. The method asks for at least 48 h of rest for the same muscle.';
  }

  @override
  String bilboEndedTitle(int n) {
    return 'Cycle $n finished';
  }

  @override
  String bilboEndedBody(int reps, int min, int sessions, String best) {
    String _temp0 = intl.Intl.pluralLogic(
      reps,
      locale: localeName,
      other: '$reps reps',
      one: '1 rep',
    );
    String _temp1 = intl.Intl.pluralLogic(
      sessions,
      locale: localeName,
      other: '$sessions sessions',
      one: '1 session',
    );
    return 'You did $_temp0, below the minimum of $min. This cycle had $_temp1 and you reached $best with the minimum.';
  }

  @override
  String bilboEndedNoBest(int reps, int min) {
    String _temp0 = intl.Intl.pluralLogic(
      reps,
      locale: localeName,
      other: '$reps reps',
      one: '1 rep',
    );
    return 'You did $_temp0, below the minimum of $min.';
  }

  @override
  String bilboStartNext(int n) {
    return 'Start cycle $n';
  }

  @override
  String get bilboStartNextHint =>
      'Jesús Varela suggests starting the next cycle with the same starting weight. You can change it.';

  @override
  String get bilboChart => 'Weight of each set';

  @override
  String get bilboChartHint => 'Each cycle has its own color.';

  @override
  String get bilboCycles => 'Cycles';

  @override
  String bilboCycleSummary(int sessions, String start, String last, int reps) {
    String _temp0 = intl.Intl.pluralLogic(
      sessions,
      locale: localeName,
      other: '$sessions sessions',
      one: '1 session',
    );
    return '$_temp0 · from $start to $last · started with $reps reps';
  }

  @override
  String bilboCycleBest(String weight) {
    return 'Best weight with the minimum: $weight';
  }

  @override
  String get bilboSets => 'Logged sets';

  @override
  String bilboSetLine(String weight, int reps) {
    return '$weight × $reps reps';
  }

  @override
  String get bilboDeleteSet => 'Delete set';

  @override
  String get bilboDeleteSetConfirm =>
      'Delete this set? The plan is recalculated without it.';

  @override
  String get bilboSettings => 'Plan settings';

  @override
  String get bilboArchive => 'Archive plan';

  @override
  String get bilboArchiveConfirm =>
      'Archive this plan? It won\'t appear in the list anymore. You can restore it in Settings → Archived.';

  @override
  String get bilboSuggestedRoutine => 'Create suggested routine';

  @override
  String bilboRoutineName(String exercise) {
    return 'Bilbo · $exercise';
  }

  @override
  String get bilboRoutineBilboNote =>
      'Bilbo set: just one, explosive, not to failure (1 to 3 in reserve). The weight is shown in Tools → Bilbo method.';

  @override
  String get bilboRoutineWorkNote =>
      'Hypertrophy work after the Bilbo set: 8 to 12 reps with your usual weight.';

  @override
  String get bilboRoutineCreated => 'Routine created in Routines.';

  @override
  String get bilboInfo1Title => 'What it is';

  @override
  String get bilboInfo1Body =>
      'The Bilbo method was created by Jesús Varela, a bench press champion. At the start of the exercise you do a single set with a light weight, about 50 % of your max (1RM), as fast as possible: between 15 and 50 reps, in about 30 to 45 seconds. Each session you add a little weight. Over time that one set builds strength and muscle with less load on the joints.';

  @override
  String get bilboInfo2Title => 'How to progress';

  @override
  String get bilboInfo2Body =>
      '1. Start with about 50 % of your 1RM: usually 25 to 35 reps.\n2. Each session add weight (2.5 kg is typical) and repeat the explosive set.\n3. Reps will go down. While you get 15 or more, keep adding.\n4. When you can\'t reach 15, the cycle ends.';

  @override
  String get bilboInfo3Title => 'Cycles';

  @override
  String get bilboInfo3Body =>
      'When a cycle ends, start another. Jesús Varela suggests going back to the same starting weight as the first cycle: since you\'re stronger, you\'ll do more reps and get further. After a couple of cycles you can do a strength phase or test your 1RM.';

  @override
  String get bilboInfo4Title => 'The rest of the session';

  @override
  String get bilboInfo4Body =>
      'After the Bilbo set, continue your normal training: 5 to 10 sets per muscle of 8 to 12 reps. Do the Bilbo set about twice a week and leave at least 48 hours before training the same muscle again. It works best if you eat slightly above your expenditure.';

  @override
  String get bilboInfo5Title => 'Exercises';

  @override
  String get bilboInfo5Body =>
      'It was born on the bench press, but it works with exercises you can do explosively and safely: squat, overhead press, dips, pull-ups and machines.';

  @override
  String get bilboInfo6Title => 'Precautions';

  @override
  String get bilboInfo6Body =>
      '• Warm up well before the set.\n• Don\'t go to failure: keep 1 to 3 reps in reserve.\n• Technique comes before speed.\n• If you have an injury or pain, see a professional.';

  @override
  String get bilboInfo7Title => 'What the science says';

  @override
  String get bilboInfo7Body =>
      'A 2025 study in Applied Sciences (MDPI) compared, in powerlifters, light initial sets of many reps with traditional heavy bench press training and found similar gains in strength and muscle size. It doesn\'t test the Bilbo protocol exactly, but it supports the idea.';

  @override
  String get bilboInfoApp => 'How to use it in AvanzarFIT';

  @override
  String get bilboInfoAppBody =>
      'Create a plan for an exercise: the app suggests the starting weight from your estimated 1RM. Each time you train, log the reps of your Bilbo set and the app tells you the next weight. When the cycle ends you\'ll see its summary and can start the next one. \"Create suggested routine\" builds a routine with the Bilbo set and the 8 to 12 rep work.';

  @override
  String get bilboSources =>
      'Sources: BilboTeam (Jesús Varela\'s site), interview in Mundo Entrenamiento and the MDPI Applied Sciences study (2025).';

  @override
  String get progressGroupByMuscle => 'Muscle group';

  @override
  String get progressGroupByRoutine => 'Routine';

  @override
  String get progressGroupOther => 'Other';

  @override
  String get progressGroupNoRoutine => 'No routine';

  @override
  String progressInRoutines(String names) {
    return 'Routines: $names';
  }

  @override
  String workoutDuration(String time) {
    return 'Duration $time';
  }

  @override
  String get toolReport => 'Progress report';

  @override
  String get toolReportHint =>
      'Your summary by week, month, year or any dates. Export it as an image or Excel.';

  @override
  String get reportFull => 'Full report';

  @override
  String get reportCard => 'Card';

  @override
  String get reportExportImage => 'Export image';

  @override
  String get reportExportExcel => 'Export Excel';

  @override
  String get reportSaved => 'Report saved.';

  @override
  String get reportEmpty => 'No finished workouts in this period.';

  @override
  String reportOf(String period) {
    return 'Report · $period';
  }

  @override
  String reportAge(int years) {
    return '$years years';
  }

  @override
  String reportGoal(String goal) {
    return 'Goal: $goal';
  }

  @override
  String get reportSummary => 'Summary';

  @override
  String get reportSessions => 'sessions';

  @override
  String get reportDuration => 'total time';

  @override
  String get reportSets => 'sets';

  @override
  String reportVolume(String unit) {
    return 'volume ($unit)';
  }

  @override
  String get reportTraining => 'training';

  @override
  String reportVsPrevious(String change) {
    return '$change vs previous period';
  }

  @override
  String reportMuscles(int min, int max) {
    return 'Sets per muscle group (weekly average · target $min–$max)';
  }

  @override
  String get reportNoMuscles => 'No sets logged per muscle group.';

  @override
  String get reportImproved => 'You improved';

  @override
  String get reportWorsened => 'You dropped';

  @override
  String get reportStable => 'No change';

  @override
  String get reportExercise => 'Exercise';

  @override
  String get reportBefore => 'Before';

  @override
  String get reportNow => 'Now';

  @override
  String get reportChange => 'Change';

  @override
  String get reportNoChanges =>
      'No exercises to compare with the previous period.';

  @override
  String get reportCompareHint =>
      'Best mark of each exercise vs the previous period of the same length (estimated 1RM, reps, time or pace).';

  @override
  String reportGenerated(String date) {
    return 'Generated on $date';
  }

  @override
  String get reportTopGains => 'Top gains';

  @override
  String get reportMuscleGroups => 'Muscle groups';

  @override
  String reportMuscleCount(int ok, int low, int high) {
    return '$ok on target · $low low · $high high';
  }

  @override
  String get xlsSummary => 'Summary';

  @override
  String get xlsMuscles => 'Sets per group';

  @override
  String get xlsExercises => 'Exercises';

  @override
  String get xlsSessions => 'Sessions';

  @override
  String get xlsBodyWeight => 'Body weight';

  @override
  String get xlsField => 'Field';

  @override
  String get xlsValue => 'Value';

  @override
  String get xlsName => 'Name';

  @override
  String get xlsAge => 'Age';

  @override
  String get xlsHeight => 'Height (cm)';

  @override
  String get xlsGoal => 'Goal';

  @override
  String get xlsFrom => 'From';

  @override
  String get xlsTo => 'To';

  @override
  String get xlsGenerated => 'Generated';

  @override
  String get xlsPeriod => 'Period';

  @override
  String get xlsDurationMin => 'Total time (min)';

  @override
  String xlsVolume(String unit) {
    return 'Total volume ($unit)';
  }

  @override
  String xlsPrevVolume(String unit) {
    return 'Previous period volume ($unit)';
  }

  @override
  String get xlsPrevSessions => 'Previous period sessions';

  @override
  String get xlsMuscle => 'Muscle group';

  @override
  String get xlsWeeklySets => 'Sets per week';

  @override
  String get xlsStatus => 'Status';

  @override
  String get xlsMetric => 'Measure';

  @override
  String get xlsChangePct => 'Change %';

  @override
  String get xlsResult => 'Result';

  @override
  String get xlsDate => 'Date';

  @override
  String get xlsRoutine => 'Routine';

  @override
  String get xlsMinutes => 'Minutes';

  @override
  String get xlsExerciseCount => 'Exercises';

  @override
  String get xlsSets => 'Sets';

  @override
  String xlsWeight(String unit) {
    return 'Weight ($unit)';
  }

  @override
  String get workoutFailure => 'Set to failure';

  @override
  String get workoutFailureShort => 'F';

  @override
  String workoutTotals(int sets, String volume) {
    String _temp0 = intl.Intl.pluralLogic(
      sets,
      locale: localeName,
      other: '$sets sets',
      one: '1 set',
    );
    return '$_temp0 · $volume';
  }

  @override
  String get presetsTitle => 'Preset routines';

  @override
  String get presetsMenuHint =>
      'Ready-made programs: Upper-Lower, Push-Pull-Legs, Full Body and Swimming.';

  @override
  String get presetsHint =>
      'They only include the exercises and sets. You set the reps, weight and rest in each routine.';

  @override
  String presetsSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sets',
      one: '1 set',
    );
    return '$_temp0';
  }

  @override
  String get presetsAdd => 'Add to my routines';

  @override
  String presetsAdded(String name) {
    return '“$name” was added to your routines.';
  }

  @override
  String get presetsEmptyButton => 'See preset routines';

  @override
  String get areaBack => 'Back';

  @override
  String get areaChest => 'Chest';

  @override
  String get areaCore => 'Core';

  @override
  String get areaShoulders => 'Shoulders';

  @override
  String get areaArms => 'Arms';

  @override
  String get areaLegs => 'Legs';

  @override
  String get periodLastWeek => 'Last week';

  @override
  String get periodLast15 => 'Last 15 days';

  @override
  String get periodLastMonth => 'Last month';

  @override
  String get periodLast3m => 'Last 3 months';

  @override
  String get periodLast6m => 'Last 6 months';

  @override
  String get periodLastYear => 'Last year';

  @override
  String get periodCurrent => 'Current';

  @override
  String get periodPrevious => 'Previous';

  @override
  String get periodWorkouts => 'Workouts';

  @override
  String get periodDuration => 'Duration';

  @override
  String get periodSets => 'Sets';

  @override
  String periodBest(String metric) {
    return 'Best $metric';
  }

  @override
  String get periodTitle => 'This period vs the previous one';

  @override
  String get workoutInProgress => 'Workout in progress';

  @override
  String get workoutOpen => 'Open';

  @override
  String get workoutClear => 'Clear';

  @override
  String get workoutCleared => 'Reps cleared';

  @override
  String get undo => 'Undo';

  @override
  String get routineEmptyCannotStart =>
      'This routine has no exercises. Add at least one to start it.';

  @override
  String get routineAddExercises => 'Add exercises';

  @override
  String get homeTipTitle => 'Tip';

  @override
  String get homeTipNext => 'Another tip';

  @override
  String get disciplineSwimming => 'Swimming';

  @override
  String get measureSwim => 'Swim (reps × distance)';

  @override
  String get swimBlockWarmup => 'Warm-up';

  @override
  String get swimBlockDrill => 'Drill';

  @override
  String get swimBlockKick => 'Kick';

  @override
  String get swimBlockPull => 'Pull';

  @override
  String get swimBlockMain => 'Main set';

  @override
  String get swimBlockCooldown => 'Cool-down';

  @override
  String get swimBlock => 'Block';

  @override
  String get swimReps => 'Repetitions';

  @override
  String get swimDistance => 'Distance of each';

  @override
  String get swimSendOff => 'Send-off every';

  @override
  String get swimRest => 'Rest';

  @override
  String get swimTime => 'Average time per repetition';

  @override
  String get swimTimeHint => 'm:ss';

  @override
  String swimSetTitle(int reps, String distance) {
    return '$reps × $distance';
  }

  @override
  String swimSendOffShort(String time) {
    return 'Send-off $time';
  }

  @override
  String swimRestShort(String time) {
    return 'Rest $time';
  }

  @override
  String swimTimeShort(String time) {
    return 'Time $time';
  }

  @override
  String swimTotals(String distance, String lengths) {
    return 'Total $distance · $lengths lengths';
  }

  @override
  String swimPaceAvg(String pace) {
    return 'Average pace $pace';
  }

  @override
  String get swimEditTitle => 'Swim set';

  @override
  String get swimAddSet => 'Add set';

  @override
  String get swimSendOffOrRest =>
      'Use a send-off (fixed interval) or rest between repetitions.';

  @override
  String get settingsPool => 'Pool';

  @override
  String get settingsPoolHint => 'For swimming: distances and pace per 100.';

  @override
  String get poolUnitM => 'Meters';

  @override
  String get poolUnitYd => 'Yards';

  @override
  String get poolLength => 'Pool length';

  @override
  String get metricSwimDistance => 'Distance';

  @override
  String get metricSwimPace => 'Pace /100';

  @override
  String get cssTitle => 'Critical swim speed (CSS)';

  @override
  String get cssSubtitle =>
      'Your threshold pace per 100 from a 400 and 200 test';

  @override
  String get cssIntro =>
      'Warm up well and swim 400 all out; rest 5–10 minutes and swim 200 all out. Enter both times.';

  @override
  String get css400 => '400 time';

  @override
  String get css200 => '200 time';

  @override
  String get cssResult => 'Your CSS';

  @override
  String get cssZones => 'Training paces per 100';

  @override
  String get cssZoneEasy => 'Easy / technique';

  @override
  String get cssZoneEndurance => 'Endurance';

  @override
  String get cssZoneThreshold => 'Threshold (CSS)';

  @override
  String get cssZoneVo2 => 'VO₂ max / speed';

  @override
  String cssSendOff(String time) {
    return 'Suggested send-off for 100 at CSS pace: $time';
  }

  @override
  String get cssInvalid => 'The 400 time must be longer than the 200 time.';

  @override
  String get cssShortTitle => 'Swimming · CSS';

  @override
  String get workoutCountMenu => 'Rep options';

  @override
  String get workoutResetCounts => 'Reset';

  @override
  String get workoutCountsReset => 'Reps reset';

  @override
  String routineDeleteTitle(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get routineDeleteWarning =>
      'The routine is deleted for good, with its exercises and its day in the weekly plan. This can\'t be undone.';

  @override
  String routineDeleteHistory(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count workouts',
      one: '1 workout',
    );
    return 'It has $_temp0 in your history. If you don\'t delete them, they stay as free workouts.';
  }

  @override
  String routineDeleteHistoryToo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'those $count workouts',
      one: 'that workout',
    );
    return 'Also delete $_temp0 (that history is lost)';
  }

  @override
  String get routineDeleteArchiveHint =>
      'To just remove it from the list without losing anything, use Archive.';

  @override
  String get bodyCompositionTitle => 'Body composition (optional)';

  @override
  String get bodyCompositionHint =>
      'Weight alone doesn\'t tell you whether you gained muscle or fat. If your scale or test gives you these values, log them with the same weigh-in.';

  @override
  String bodyMuscleField(String unit) {
    return 'Muscle mass ($unit)';
  }

  @override
  String get bodyFatField => 'Body fat (%)';

  @override
  String bodySkeletalField(String unit) {
    return 'Skeletal mass ($unit)';
  }

  @override
  String get bodyMassTooHigh => 'Can\'t be more than your total weight';

  @override
  String get bodyMuscle => 'Muscle mass';

  @override
  String get bodyFat => 'Body fat';

  @override
  String get bodySkeletal => 'Skeletal mass';

  @override
  String get weightUnitMenu => 'Weight unit for this exercise';

  @override
  String weightUnitUse(String unit) {
    return 'Log in $unit';
  }

  @override
  String weightUnitFix(String unit) {
    return 'What I typed was in $unit';
  }

  @override
  String weightUnitFixed(String unit) {
    return 'Weights fixed: now in $unit';
  }

  @override
  String get restStartButton => 'Start rest';

  @override
  String get bodyAssessmentTitle => 'Assessment';

  @override
  String get bodyBmi => 'Body mass index (BMI)';

  @override
  String get bodyFfmi => 'Fat-free mass index';

  @override
  String bodyBmiLevel(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'low': 'Low',
      'normal': 'Normal',
      'high': 'Overweight',
      'other': 'Obese',
    });
    return '$_temp0';
  }

  @override
  String bodyLevel(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'low': 'Low',
      'normal': 'Normal',
      'high': 'High',
      'veryHigh': 'Very high',
      'other': 'Excellent',
    });
    return '$_temp0';
  }

  @override
  String bodyChangeSince(String date, String lean, String fat) {
    return 'Since $date: fat-free mass $lean · fat $fat';
  }

  @override
  String get bodyAssessmentNeedsFat =>
      'Log your body fat to see whether the change is muscle or fat.';

  @override
  String get bodyAssessmentNeedsProfile =>
      'Add your birth date, sex and height in your profile to see the full assessment.';

  @override
  String get bodyAssessmentOpenProfile => 'Open profile';

  @override
  String get bodyAssessmentNote =>
      'BMI can\'t tell muscle from fat. The fat-free mass index (lean weight ÷ height²) shows how much muscle you carry for your height. Ranges: WHO BMI, body fat by sex and age (Gallagher, 2000) and normal fat-free mass per Kyle and Schutz (2003). A guide, not a diagnosis.';

  @override
  String get nutriTitle => 'Nutrition calculator';

  @override
  String get nutriHint =>
      '523 foods: portions, plate, vitamins and healthy plate';

  @override
  String get nutriSearch => 'Search food';

  @override
  String get nutriGroup => 'Group';

  @override
  String get nutriAllGroups => 'All';

  @override
  String nutriResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count foods',
      one: '1 food',
    );
    return '$_temp0';
  }

  @override
  String get nutriNoResults => 'No food matches the search.';

  @override
  String nutriPer100(String kcal) {
    return '$kcal kcal/100 g';
  }

  @override
  String get nutriChoose => 'Choose a food from the list.';

  @override
  String get nutriQty => 'Amount';

  @override
  String get nutriMeasure => 'Measure';

  @override
  String get nutriTypeNumber => 'Type a number.';

  @override
  String nutriGrams(String grams) {
    return '= $grams g';
  }

  @override
  String nutriMacros(
    String kcal,
    String protein,
    String fat,
    String carbs,
    String fiber,
  ) {
    return '$kcal kcal · Protein $protein g · Fat $fat g · Carbohydrates $carbs g · Fibre $fiber g';
  }

  @override
  String nutriTotal(String line) {
    return 'Total: $line';
  }

  @override
  String nutriSplit(String protein, String fat, String carbs) {
    return 'Calories from: protein $protein % · fat $fat % · carbohydrates $carbs %';
  }

  @override
  String get nutriAdd => 'Add to plate';

  @override
  String nutriAdded(String food) {
    return '$food: added to plate';
  }

  @override
  String get nutriSource => 'Source: USDA FoodData Central';

  @override
  String nutriSourceRecord(int id) {
    return 'USDA FoodData Central · record $id';
  }

  @override
  String get nutriSourceCopied => 'Link to the USDA record copied';

  @override
  String get nutriPlate => 'Plate';

  @override
  String get nutriClear => 'Clear';

  @override
  String get nutriEmpty =>
      'The plate is empty: choose a food and press Add to plate.';

  @override
  String nutriItem(String qty, String measure, String grams, String kcal) {
    return '$qty × $measure · $grams g · $kcal kcal';
  }

  @override
  String nutriGoal(
    String kcalPct,
    String kcal,
    String proteinPct,
    String protein,
  ) {
    return 'This plate covers $kcalPct % of your $kcal kcal goal and $proteinPct % of your $protein g of protein.';
  }

  @override
  String get nutriGoalMissing =>
      'Fill in Calories and protein to see how much of your daily goal this plate covers.';

  @override
  String get nutriMicros => 'Vitamins and minerals';

  @override
  String get nutriMinerals => 'Minerals';

  @override
  String get nutriVitamins => 'Vitamins';

  @override
  String get nutriAmount => 'Amount';

  @override
  String get nutriDaily => '% daily';

  @override
  String get nutriMicroNote =>
      '“—”: the USDA has no figure (it does not mean zero). “≥”: the figure is missing for some food on the plate, so the sum is a minimum. % daily: FDA label daily value for adults; the one for sodium is a limit best not exceeded. Source: USDA FoodData Central. Not a substitute for the advice of a doctor or dietitian.';

  @override
  String get nutriHealthyPlate => 'Healthy plate';

  @override
  String get nutriModelMinsa => 'Minsa (Peru)';

  @override
  String get nutriModelHarvard => 'Harvard and Canada';

  @override
  String get nutriModelMinsaHint =>
      'Half vegetables, a quarter proteins and a quarter carbohydrates. Fruit and nuts go off the plate; legumes count as carbohydrates.';

  @override
  String get nutriModelHarvardHint =>
      'Half vegetables, a quarter proteins and a quarter carbohydrates. Fruit goes with the vegetables; legumes and nuts with the proteins.';

  @override
  String get nutriPlateCheckEmpty =>
      'Add foods to the plate to compare it with the healthy plate: half vegetables, a quarter proteins and a quarter carbohydrates.';

  @override
  String get nutriPartVegetables => 'Vegetables';

  @override
  String get nutriPartProteins => 'Proteins';

  @override
  String get nutriPartCarbs => 'Carbohydrates';

  @override
  String get nutriChartHint => 'Ring: the goal · Centre: your plate';

  @override
  String get unitM => 'm';

  @override
  String get restAfterSet => 'Start when the set is done';

  @override
  String get restAfterSetHint =>
      'The rest starts by itself each time you mark a set as done, in this workout.';

  @override
  String get restApply => 'Apply';

  @override
  String restAutoSet(String time) {
    return 'Automatic rest: $time after each set';
  }

  @override
  String get summaryTitle => 'Summary';

  @override
  String get summaryDone => 'Workout done!';

  @override
  String get summaryDuration => 'Total time';

  @override
  String get summarySetsLabel => 'Sets';

  @override
  String get summaryVolumeLabel => 'Total volume';

  @override
  String get summaryImprovements => 'Improvements over last time';

  @override
  String get summaryNoImprovements =>
      'You didn\'t beat your previous mark on any exercise this time. Consistency counts too!';

  @override
  String summaryImprovementLine(String metric, String before, String after) {
    return '$metric: $before → $after';
  }

  @override
  String get summaryRecord => 'Record';

  @override
  String get summaryClose => 'Done';

  @override
  String get scheduleRestDay => 'Rest';

  @override
  String get homeRestDay => 'Today is a rest day';

  @override
  String get homeRestDayHint =>
      'Muscle grows while you rest. If you still want to train, choose a routine.';

  @override
  String get calendarTitle => 'Training calendar';

  @override
  String get calendarPrev => 'Previous month';

  @override
  String get calendarNext => 'Next month';

  @override
  String calendarMonthCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count workouts this month',
      one: '1 workout this month',
      zero: 'No workouts this month',
    );
    return '$_temp0';
  }

  @override
  String get calendarMonthList => 'Workouts this month';

  @override
  String get calendarNothing => 'No workouts.';

  @override
  String get calendarRestDay => 'Rest day.';

  @override
  String get workoutNoTime => 'No time';

  @override
  String get workoutTimeOptional => 'Time (mm:ss, optional)';

  @override
  String get workoutTimeOptionalHint =>
      'If you don\'t know it, leave it empty: you confirm it when finishing.';

  @override
  String get routeConfirmTitle => 'Confirm your route';

  @override
  String get routeConfirmHint =>
      'Adjust the real time if you finished before tapping Finish.';

  @override
  String get summaryCardioTime => 'Route time';

  @override
  String get summaryDistance => 'Distance';

  @override
  String get summarySpeed => 'Average speed';

  @override
  String get summarySwimTime => 'Swim time';

  @override
  String get reportByMuscle => 'Exercises by muscle group';

  @override
  String get reportTotalReps => 'Total reps';

  @override
  String get reportMaxWeight => 'Max weight';

  @override
  String get reportMaxReps => 'Max reps';

  @override
  String get reportOtherMuscles => 'Other';

  @override
  String get reportDistances => 'Routes';

  @override
  String get reportDetailTitle => 'Workout detail';

  @override
  String get reportSet => 'Set';

  @override
  String get reportWeight => 'Weight';

  @override
  String get reportRest => 'Rest';

  @override
  String get reportWarmup => 'warm-up';

  @override
  String get reportFailure => 'failure';

  @override
  String get reportSegment => 'Segment';

  @override
  String get reportDetail => 'Detail';

  @override
  String get reportCustomize => 'Customize report';

  @override
  String get reportCustomizeTitle => 'What to include in the report?';

  @override
  String get reportOptByMuscle => 'Exercises by muscle group';

  @override
  String get reportOptTotalReps => 'Total reps per exercise';

  @override
  String get reportOptMaxWeight => 'Max weight per exercise';

  @override
  String get reportOptMaxReps => 'Max reps per exercise';

  @override
  String get reportOptDistances => 'Routes (running, cycling, swimming)';

  @override
  String get reportOptRest => 'Real rest between sets (in the detail)';

  @override
  String get reportOptRestHint => 'Time between one marked set and the next.';

  @override
  String get reportDay => 'Pick a day';

  @override
  String get reportCycle => 'Split cycle';

  @override
  String reportCycleOf(String split) {
    return '$split cycle';
  }

  @override
  String get reportCycleNone => 'There are no workouts of that split yet.';

  @override
  String get reportCycleChoose => 'Choose a split';

  @override
  String get nutriSaveTitle => 'Save plate';

  @override
  String get nutriSaveName => 'Plate name';

  @override
  String get nutriSaveNameMissing => 'Type a name.';

  @override
  String get nutriMealTime => 'Meal';

  @override
  String nutriSaved(String name) {
    return 'Plate “$name” saved';
  }

  @override
  String get nutriMyPlates => 'My plates';

  @override
  String get nutriNoSaved =>
      'You have no saved plates yet. Build a plate and tap Save plate.';

  @override
  String get nutriProteinShort => 'protein';

  @override
  String get mealBreakfast => 'Breakfast';

  @override
  String get mealMidMorning => 'Mid-morning snack';

  @override
  String get mealBrunch => 'Brunch';

  @override
  String get mealLunch => 'Lunch';

  @override
  String get mealAfternoon => 'Afternoon snack';

  @override
  String get mealDinner => 'Dinner';

  @override
  String get reportDayName => 'Day';

  @override
  String get reportPeriod => 'Period';

  @override
  String reportDetailedOf(String period) {
    return 'Detailed report · $period';
  }

  @override
  String get reportNoRoute => 'No route logged';

  @override
  String get reportSwimDistance => 'Swim distance';

  @override
  String reportSplit(String split) {
    return 'Split: $split';
  }

  @override
  String get rangeToday => 'Today';

  @override
  String get reportOptGeneralSummary => 'Overall summary';

  @override
  String get reportOptGeneralSummaryHint =>
      'Sessions, time, volume and sets across all disciplines';

  @override
  String get reportOptDistanceSummary => 'Distance summary';

  @override
  String get reportOptDistanceSummaryHint =>
      'Distance, time and average speed for running, cycling and swimming';

  @override
  String get archivedTitle => 'Archived';

  @override
  String get archivedHint =>
      'Routines, splits, exercises and plans you archived.';

  @override
  String get archivedRestore => 'Restore';

  @override
  String archivedRestored(String name) {
    return '“$name” is back in its list.';
  }

  @override
  String get archivedEmpty => 'You have nothing archived.';

  @override
  String get archivedSplits => 'Splits';

  @override
  String get archivedSplitHint =>
      'It comes back without routines: add them when you edit it.';

  @override
  String get welcomeSkip => 'Skip';

  @override
  String get welcomeNext => 'Next';

  @override
  String get welcomeDone => 'Done';

  @override
  String get settingsGuide => 'See the welcome guide';

  @override
  String get welcomeLogTitle => 'Log';

  @override
  String get welcomeLogBody => 'Write down each set in seconds.';

  @override
  String get welcomeLogArt =>
      'A person lifts a barbell and their set gets checked.';

  @override
  String get welcomeImproveTitle => 'Beat yourself';

  @override
  String get welcomeImproveBody =>
      'See what you did last time and go for more.';

  @override
  String get welcomeImproveArt =>
      'The same person lifted 40 kg last time and 42.5 kg today.';

  @override
  String get welcomeDisciplinesTitle => 'Your way';

  @override
  String get welcomeDisciplinesBody =>
      'Each discipline measures your progress differently.';

  @override
  String get welcomeDisciplinesArt =>
      'Gym, calisthenics, running, cycling and swimming, each with its own measure.';

  @override
  String get welcomeProgressTitle => 'See your progress';

  @override
  String get welcomeProgressBody =>
      'Records, charts and reports of your effort.';

  @override
  String get welcomeProgressArt =>
      'A chart climbs up to a record and a person lifts a trophy.';

  @override
  String get welcomeLastTime => 'Last time';

  @override
  String get welcomeToday => 'Today';

  @override
  String get welcomeRecord => 'Record';

  @override
  String get welcomeMeasureWeight => 'Weight';

  @override
  String get welcomeMeasureReps => 'Reps';

  @override
  String get welcomeMeasurePace => 'Pace';

  @override
  String get welcomeMeasureDistance => 'Distance';

  @override
  String get welcomeMeasureTime => 'Time';

  @override
  String get welcomeStartTitle => 'How do you want to start?';

  @override
  String get welcomeStartBody => 'You can change everything later in Settings.';

  @override
  String get welcomeStartProfile => 'Create my profile';

  @override
  String get welcomeStartSkip => 'Start without a profile';

  @override
  String get welcomeStartImport => 'I already have a backup';

  @override
  String get welcomeProfileTitle => 'Your profile';

  @override
  String get welcomeProfileBody =>
      'Just enough to start. Fill in the rest whenever you like.';

  @override
  String get welcomeProfileDisciplines => 'What do you train?';

  @override
  String welcomeProfileWeight(String unit) {
    return 'Body weight ($unit, optional)';
  }

  @override
  String get welcomeProfileSave => 'Start';

  @override
  String get settingsTraining => 'Training';

  @override
  String get settingsProgression => 'Suggest progression';

  @override
  String get settingsProgressionHint =>
      'For each exercise, what to try today based on your last times. You decide whether to apply it.';

  @override
  String get settingsRir => 'Record effort (RIR)';

  @override
  String get settingsRirHint =>
      'After checking a set, asks how many more reps you could have done.';

  @override
  String get rirQuestion => 'How many more could you do?';

  @override
  String rirValue(String n) {
    return 'RIR $n';
  }

  @override
  String get rirMenu => 'Effort (RIR)';

  @override
  String get hintApply => 'Apply';

  @override
  String get hintApplied => 'Suggestion applied to the unchecked sets.';

  @override
  String hintGoal(String goal) {
    return 'Today: $goal';
  }

  @override
  String hintUp(String goal) {
    return 'Today: go up to $goal';
  }

  @override
  String hintUpEach(String weight) {
    return 'Today: add $weight to each set';
  }

  @override
  String hintDown(String goal) {
    return 'Today: go down to $goal';
  }

  @override
  String get hintDownEach => 'Today: go down 10% on each set';

  @override
  String get hintRepEach => 'Today: aim for 1 more rep per set';

  @override
  String get hintHoldEach => 'Today: aim for 5 s more per set';

  @override
  String hintCompleteSets(int n) {
    return 'Today: complete all $n sets';
  }

  @override
  String get hintRepeat => 'Today: repeat last time';

  @override
  String hintTime(String distance, String time) {
    return '$distance in $time or less';
  }

  @override
  String hintWhyTop(int n) {
    return 'You reached $n reps on every set.';
  }

  @override
  String hintWhyTopBody(int n) {
    return 'You own $n reps: add weight or move to a harder variation.';
  }

  @override
  String get hintWhyReserve => 'You had 3 or more reps left on each set.';

  @override
  String hintWhyBelow(int n) {
    return 'Once you reach $n on every set, add weight.';
  }

  @override
  String hintWhyBelowBody(int n) {
    return 'Your next goal is $n on every set.';
  }

  @override
  String get hintWhyStalled =>
      '3 sessions without improvement: go down a little and build back up.';

  @override
  String get hintWhyFailure =>
      'Last time you reached failure: settle this weight before going up.';

  @override
  String hintWhyLayoff(int n) {
    return 'It has been $n days: ease back in.';
  }

  @override
  String get hintWhyMissing => 'You were short on sets last time.';

  @override
  String get hintWhyHold => 'A little more than last time.';

  @override
  String get hintWhyDistance => 'A little farther than last time.';

  @override
  String get hintWhyPace =>
      'You already cover your routine distance: now improve the time.';

  @override
  String get hintWhyWeekly =>
      'You already increased this week: let your body adapt.';

  @override
  String get hintWhySwimPace => 'A little faster on each rep.';

  @override
  String get hintWhySwimReps => 'One more rep than last time.';

  @override
  String get stepMenu => 'Progression suggestion…';

  @override
  String get stepEnabled => 'Suggest for this exercise';

  @override
  String stepField(String unit) {
    return 'Increase by ($unit)';
  }

  @override
  String stepHint(String step) {
    return 'Empty: $step, the usual step.';
  }

  @override
  String supersetTitle(String letter) {
    return 'Superset $letter';
  }

  @override
  String supersetRound(int n, int total) {
    return 'Round $n of $total';
  }

  @override
  String supersetNext(String label) {
    return 'next: $label';
  }

  @override
  String get supersetDone => 'complete';

  @override
  String get supersetLink => 'Link with next';

  @override
  String get supersetUnlink => 'Unlink from next';

  @override
  String get supersetUnlinkPrevious => 'Unlink from previous';

  @override
  String supersetNoRest(String label) {
    return 'No rest: $label is next';
  }

  @override
  String supersetRest(String rest) {
    return 'After the round: $rest';
  }

  @override
  String measureSite(String site) {
    String _temp0 = intl.Intl.selectLogic(site, {
      'neck': 'Neck',
      'chest': 'Chest',
      'waist': 'Waist',
      'hip': 'Hips',
      'armLeft': 'Left arm',
      'armRight': 'Right arm',
      'thighLeft': 'Left thigh',
      'thighRight': 'Right thigh',
      'calfLeft': 'Left calf',
      'calfRight': 'Right calf',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String measureHow(String site) {
    String _temp0 = intl.Intl.selectLogic(site, {
      'neck': 'Below the Adam’s apple.',
      'chest': 'At nipple level, after breathing out.',
      'waist': 'At navel level, without sucking in.',
      'hip': 'At the widest part of the glutes.',
      'armLeft':
          'At the thickest part, always the same way: relaxed or flexed.',
      'armRight': 'Same as the left one.',
      'thighLeft': 'At the thickest part, standing.',
      'thighRight': 'Same as the left one.',
      'calfLeft': 'At the thickest part, standing.',
      'calfRight': 'Same as the left one.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get measuresTitle => 'Body measurements';

  @override
  String get measuresHint => 'Neck, chest, waist, hips, arms and legs.';

  @override
  String measuresLast(String date) {
    return 'Last: $date';
  }

  @override
  String get measuresAdd => 'Record measurements';

  @override
  String get measuresTip =>
      'Measure only what you want, without squeezing the tape, at the same time of day.';

  @override
  String get measuresPick => 'Tap a body part to see its progress.';

  @override
  String get measuresNone => 'You have not recorded this measurement yet.';

  @override
  String get measuresNeedOne => 'Enter at least one measurement.';

  @override
  String measuresField(String site, String unit) {
    return '$site ($unit)';
  }

  @override
  String measuresPrevious(String value) {
    return 'Last time: $value';
  }

  @override
  String measuresChange(String change, String date) {
    return '$change since $date';
  }

  @override
  String measuresNoChange(String date) {
    return 'No change since $date';
  }

  @override
  String measuresSides(String value) {
    return 'Difference between sides: $value';
  }

  @override
  String get measuresHistory => 'History';

  @override
  String get measuresDeleted => 'Measurement deleted.';

  @override
  String get measuresFront =>
      'Front view: your right side is on the left of the drawing.';

  @override
  String get whtrTitle => 'Waist and height';

  @override
  String get whtrBelow => 'Your waist is less than half your height.';

  @override
  String get whtrAbove => 'Your waist is half your height or more.';

  @override
  String get whtrNote =>
      'As a general reference for adults, keeping it below half (0.5) is suggested. This is not a diagnosis: talk to a health professional if you have doubts.';

  @override
  String get whtrNeeds =>
      'Add your height to your profile to compare it with your waist.';

  @override
  String get goalBodyWeight => 'Body weight';

  @override
  String get goalsTitle => 'Goals';

  @override
  String get goalsEmpty =>
      'You have no goals yet. Create one and its progress will be worked out from what you log.';

  @override
  String get goalsNew => 'New goal';

  @override
  String get goalsEdit => 'Edit goal';

  @override
  String get goalsActive => 'In progress';

  @override
  String get goalsAchieved => 'Achieved';

  @override
  String goalsAchievedOn(String date) {
    return 'Achieved: $date';
  }

  @override
  String get goalsDone => 'Goal achieved!';

  @override
  String goalsDoneNamed(String name) {
    return 'Goal achieved! $name';
  }

  @override
  String get goalsDeleted => 'Goal deleted.';

  @override
  String get goalsSeeAll => 'See goals';

  @override
  String get goalsPin => 'Show on Home';

  @override
  String get goalsUnpin => 'Remove from Home';

  @override
  String get goalsPinFull =>
      'Home fits two goals. Remove one to show this one.';

  @override
  String goalsNow(String value) {
    return 'Now: $value';
  }

  @override
  String get goalsNoData => 'Nothing logged yet';

  @override
  String goalsDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days left',
      one: '1 day left',
      zero: 'Due today',
    );
    return '$_temp0';
  }

  @override
  String goalsOverdue(String date) {
    return 'Was due: $date';
  }

  @override
  String goalType(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'strength': 'Strength',
      'reps': 'Reps or time',
      'distance': 'Distance',
      'body': 'Body',
      'other': 'Consistency',
    });
    return '$_temp0';
  }

  @override
  String goalTypeHint(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'strength': 'Lift a weight in an exercise.',
      'reps': 'More reps or a longer hold in one set.',
      'distance': 'Run, ride or swim a distance in one session.',
      'body': 'Weight, body fat or a measurement.',
      'other': 'Train several days a week, for several weeks in a row.',
    });
    return '$_temp0';
  }

  @override
  String goalWrongExercise(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'strength': 'Choose an exercise with weight.',
      'reps': 'Choose an exercise with reps or a timed hold.',
      'other': 'Choose a running, cycling or swimming exercise.',
    });
    return '$_temp0';
  }

  @override
  String get goalPickExercise => 'Choose an exercise';

  @override
  String goalWeight(String unit) {
    return 'Weight ($unit)';
  }

  @override
  String get goalMinReps => 'Reps with that weight';

  @override
  String get goalReps => 'Reps in one set';

  @override
  String get goalHold => 'Time in one set';

  @override
  String goalDistance(String unit) {
    return 'Distance ($unit)';
  }

  @override
  String get goalTime => 'Maximum time (optional)';

  @override
  String get goalTimeHint => 'E.g. 25:00 or 1:05:00';

  @override
  String get goalWhat => 'What you want to change';

  @override
  String goalTarget(String unit) {
    return 'Value you want to reach ($unit)';
  }

  @override
  String get goalDaysPerWeek => 'Days per week';

  @override
  String get goalWeeks => 'Weeks in a row';

  @override
  String get goalDeadline => 'Deadline (optional)';

  @override
  String get goalNoDeadline => 'No date';

  @override
  String get goalClearDeadline => 'Remove date';

  @override
  String goalBaselineBest(String value) {
    return 'Your best in the last 3 months: $value';
  }

  @override
  String goalBaselineLast(String value) {
    return 'Your last entry: $value';
  }

  @override
  String get goalAlready => 'You already have that. Enter a better value.';

  @override
  String get goalLowBmi =>
      'That weight is below the reference range for your height. Talk to a health professional before aiming for it.';

  @override
  String goalWeightReps(String weight, int reps) {
    return '$weight × $reps';
  }

  @override
  String goalRepsValue(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n reps',
      one: '1 rep',
    );
    return '$_temp0';
  }

  @override
  String goalDistanceIn(String distance, String time) {
    return '$distance in $time';
  }

  @override
  String get goalConsistencyName => 'Train consistently';

  @override
  String goalConsistencyTarget(int days, int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    String _temp1 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks weeks in a row',
      one: '1 week',
    );
    return '$_temp0 a week, $_temp1';
  }

  @override
  String goalConsistencyNow(int done, int weeks, int days, int target) {
    return 'Weeks: $done of $weeks · This week: $days of $target';
  }

  @override
  String get techniqueTitle => 'Technique';

  @override
  String get techniqueSee => 'See technique';

  @override
  String techniqueMain(String muscles) {
    return 'Works: $muscles';
  }

  @override
  String techniqueAlso(String muscles) {
    return 'Also: $muscles';
  }

  @override
  String get techniqueSteps => 'How to do it';

  @override
  String get techniqueErrors => 'Common mistakes';

  @override
  String get techniqueTip => 'Safety tip';

  @override
  String get techniqueNote =>
      'This is a general guide and does not replace a trainer. If you feel pain, stop and talk to a professional.';

  @override
  String get timerRepeat => 'Repeat the sequence';

  @override
  String get timerRepeatTimes => 'Times';

  @override
  String get timerRepeatHint =>
      'Repeats everything in order: preparation, rounds, rests and chained parts.';

  @override
  String get timerRepeatNoRest =>
      'With no final rest, the next repetition starts right away. Add one above if you want to rest.';

  @override
  String timerRepetitions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count repetitions',
      one: '1 repetition',
    );
    return '$_temp0';
  }

  @override
  String timerRepetitionOf(int n, int total) {
    return 'Repetition $n / $total';
  }

  @override
  String timerRepetitionResult(int n, String result) {
    return 'Repetition $n: $result';
  }

  @override
  String get timerReviewHintRepeat =>
      'Check the reps and weight before saving. They apply to every time you did the sequence.';

  @override
  String get timerTapPause => 'Tap to pause';

  @override
  String get timerTapResume => 'Tap to resume';

  @override
  String timerLeft(String time) {
    return '$time left in total';
  }

  @override
  String get timerColorsTitle => 'Timer colors';

  @override
  String get timerColorsHint =>
      'They apply to every timer, the stopwatch and the rest, including the one that runs during a workout.';

  @override
  String get timerColorsNormal => 'Standard';

  @override
  String get timerColorsNormalHint => 'They follow light or dark mode.';

  @override
  String get timerColorsHigh => 'High visibility';

  @override
  String get timerColorsHighHint =>
      'Very high contrast, to read it from afar or in bright sun. They look the same in light and dark mode.';

  @override
  String get timerSchemeClassic => 'AvanzarFIT';

  @override
  String get timerSchemeOcean => 'Ocean';

  @override
  String get timerSchemeSunset => 'Sunset';

  @override
  String get timerSchemeForest => 'Forest';

  @override
  String get timerSchemeLavender => 'Lavender';

  @override
  String get timerSchemeTraffic => 'Traffic light';

  @override
  String get timerSchemeNeon => 'Neon on black';

  @override
  String get timerSchemeBlackWhite => 'Black and white';

  @override
  String get timerSchemeYellowBlack => 'Yellow and black';

  @override
  String get timerSchemeColorBlind => 'Blue and orange (color blind)';

  @override
  String get settingsTimers => 'Timers';

  @override
  String get settingsTimerVoice => 'Voice';

  @override
  String get settingsTimerVoiceHint =>
      'Along with the beeps, a voice calls out changes and the countdown in the app\'s language. When off, you only hear the beeps.';

  @override
  String get creatineTitle => 'Creatine';

  @override
  String get creatineHint => 'How much to take per day for your weight';

  @override
  String get creatineIntro =>
      'Creatine monohydrate dose for healthy adults, based on scientific evidence.';

  @override
  String creatineWeight(String unit) {
    return 'Your weight ($unit)';
  }

  @override
  String get creatineHow => 'How to start';

  @override
  String get creatineNoLoading => 'No loading';

  @override
  String get creatineLoading => 'Loading';

  @override
  String get creatineNoLoadingHint =>
      'The same dose every day. It\'s the simplest way and gets you to the same point, just more slowly.';

  @override
  String get creatineLoadingHint =>
      'A high dose for the first few days to get there sooner. It can upset your stomach, so it\'s split into 4 servings.';

  @override
  String get creatineLarge => 'I\'m a large athlete and train hard';

  @override
  String get creatineLargeHint =>
      'Some studies suggest they may need 5 to 10 g per day.';

  @override
  String get creatineCautions => 'Check what applies to you';

  @override
  String get creatineMinor => 'I\'m under 18';

  @override
  String get creatinePregnancy => 'I\'m pregnant or breastfeeding';

  @override
  String get creatineKidney =>
      'I have kidney disease or take medicine that affects the kidneys';

  @override
  String get creatineAskFirst => 'Talk to a health professional first';

  @override
  String get creatineMinorWhy =>
      'There are fewer studies in minors. The ISSN only considers it for young athletes who compete, with supervision and a good diet.';

  @override
  String get creatinePregnancyWhy =>
      'There are no good-quality clinical trials confirming it\'s safe during pregnancy.';

  @override
  String get creatineKidneyWhy =>
      'Most safety studies were done in healthy people. Your doctor should decide.';

  @override
  String creatineWeightError(String min, String max, String unit) {
    return 'Enter a weight between $min and $max $unit.';
  }

  @override
  String get creatineEveryDay => 'Every day';

  @override
  String get creatineStep1 => 'First: loading, 5 to 7 days';

  @override
  String get creatineStep2 => 'Then: every day';

  @override
  String creatinePerDay(String amount) {
    return '$amount per day';
  }

  @override
  String creatineSplit(int count, String amount) {
    return '$count servings of $amount, with meals';
  }

  @override
  String creatineRange(String min, String max) {
    return 'Supported range: $min to $max g per day';
  }

  @override
  String get creatineReadyDaily =>
      'Your muscles fill up with creatine in about 4 weeks.';

  @override
  String get creatineReadyLoading =>
      'Your muscles fill up with creatine in about a week.';

  @override
  String creatineMonth(String amount) {
    return 'For 30 days at the daily dose you need $amount.';
  }

  @override
  String get creatineTips => 'Good to know';

  @override
  String get creatineTipForm =>
      'Choose monohydrate: it\'s the most studied and effective form.';

  @override
  String get creatineTipTime =>
      'Timing doesn\'t matter much. What matters is taking it every day, rest days included.';

  @override
  String get creatineTipTraining =>
      'It mainly helps with short, intense efforts, and with gaining strength and muscle if you train.';

  @override
  String get creatineTipWater =>
      'With loading you may gain 1 to 3 kg (2 to 7 lb). It\'s mostly water, not fat.';

  @override
  String get creatineTipBlood =>
      'It can slightly raise creatinine in a blood test without anything being wrong with your kidneys. Tell your doctor you take it.';

  @override
  String get creatineSources => 'What this is based on';

  @override
  String get creatineSource1 =>
      'Loading and daily doses, large athletes, safety and minors.';

  @override
  String get creatineSource2 =>
      '0.1 g per kg dose, optional loading and weight gain.';

  @override
  String get creatineSource3 =>
      '3 g per day for 28 days fills the muscle about as much as 20 g for 6 days.';

  @override
  String get creatineSource4 => 'Timing, pregnancy and vegetarians.';

  @override
  String get creatineSource5 =>
      'Creatinine and kidney function: systematic review and meta-analysis.';

  @override
  String get creatineDisclaimer =>
      'General information; it doesn\'t replace advice from a health professional.';

  @override
  String get aboutMessageTitle => 'A message from the developer';

  @override
  String get aboutMessage =>
      'AvanzarFIT was made for those of us who love sports, discipline and, let\'s be honest, the perfect excuse to switch off from the day\'s to-do list. There are no annoying ads or hidden prices here, and I certainly won\'t ask for your email (I can\'t stand filling out those forms either). **The only thing that will cost you here is finishing the last set.** I hope it\'s a useful tool for your progress. Have a great day!';
}
