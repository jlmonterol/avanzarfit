import 'dart:convert';

/// Por qué no se pudo guardar la copia automática.
enum BackupFailure {
  /// Se perdió el permiso para escribir en el destino.
  permission,

  /// La carpeta o el archivo ya no existe.
  missing,

  /// No se pudo escribir (sin espacio, unidad desconectada…).
  io,
}

/// Una copia hecha por la app: su ruta o dirección y cuándo se hizo.
typedef BackupFile = ({String id, DateTime at});

/// Copia automática de este equipo: dónde, cada cuánto y cómo va. Vive en los
/// ajustes, que no viajan en la copia de seguridad.
class BackupPlan {
  const BackupPlan({
    this.target,
    this.label = '',
    this.cloud = false,
    this.days = 7,
    this.last,
    this.failure,
    this.files = const [],
    this.lastManual,
    this.snoozedUntil,
  });

  /// Días que se pueden elegir entre una copia y otra.
  static const frequencies = [1, 7, 30];

  /// Copias que se conservan en una carpeta.
  static const keep = 5;

  /// Días sin copia a partir de los que se recuerda en Inicio, y días que se
  /// calla el aviso con «Ahora no».
  static const remindAfterDays = 30;

  /// Ruta o dirección del destino; null = copia automática apagada.
  final String? target;

  /// Nombre del destino, para mostrarlo.
  final String label;

  /// Un solo archivo que se actualiza (Google Drive), no una carpeta.
  final bool cloud;
  final int days;

  /// Última copia automática que quedó bien.
  final DateTime? last;

  /// Falló el último intento.
  final BackupFailure? failure;

  /// Copias de la carpeta actual, de la más antigua a la más nueva. Solo se
  /// borran estas: nunca un archivo que la app no haya creado.
  final List<BackupFile> files;

  /// Última copia exportada a mano.
  final DateTime? lastManual;
  final DateTime? snoozedUntil;

  bool get enabled => target != null;

  /// La copia más reciente, automática o manual.
  DateTime? get latest => switch ((last, lastManual)) {
        (final a?, final b?) => a.isAfter(b) ? a : b,
        (final a, final b) => a ?? b,
      };

  /// Toca hacer una copia. Se cuentan días de calendario, para que la hora de
  /// abrir la app no la vaya corriendo.
  bool due(DateTime now) =>
      enabled && (failure != null || last == null || daysBetween(last!, now) >= days);

  /// Hay que avisar en Inicio: la copia automática falla, o no hay ninguna
  /// copia reciente. [firstData] es la fecha del primer entrenamiento.
  bool needsAttention(DateTime now, DateTime? firstData) {
    if (enabled) return failure != null;
    if (snoozedUntil != null && now.isBefore(snoozedUntil!)) return false;
    final since = latest ?? firstData;
    return since != null && firstData != null && daysBetween(since, now) >= remindAfterDays;
  }

  /// Días de calendario de [from] a [to]; si el reloj se atrasó, los cuenta
  /// igual para no quedarse sin copias.
  static int daysBetween(DateTime from, DateTime to) {
    final a = from.toLocal(), b = to.toLocal();
    return DateTime.utc(b.year, b.month, b.day)
        .difference(DateTime.utc(a.year, a.month, a.day))
        .inDays
        .abs();
  }

  /// Destino nuevo: empieza sin copias. Las del anterior se quedan donde están.
  BackupPlan withTarget(String target, String label, {required bool cloud}) => BackupPlan(
        target: target,
        label: label,
        cloud: cloud,
        days: days,
        lastManual: latest,
      );

  BackupPlan withoutTarget() => BackupPlan(days: days, lastManual: latest, snoozedUntil: snoozedUntil);

  BackupPlan withDays(int days) => _copy(days: days);
  BackupPlan exported(DateTime at) => _copy(lastManual: at);
  BackupPlan snoozed(DateTime until) => _copy(snoozedUntil: until);
  BackupPlan failed(BackupFailure failure) => _copy(failure: failure);

  /// Copia hecha. Devuelve también las que sobran: la anterior del mismo día y
  /// las más viejas.
  (BackupPlan, List<BackupFile>) succeeded(String id, DateTime at) {
    if (cloud) return (_copy(last: at, clearFailure: true), const []);
    final others = [for (final f in files) if (f.id != id) f];
    final kept = [
      for (final f in others) if (daysBetween(f.at, at) > 0) f,
      (id: id, at: at),
    ];
    final recent = kept.length > keep ? kept.sublist(kept.length - keep) : kept;
    return (
      _copy(last: at, files: recent, clearFailure: true),
      [for (final f in others) if (!recent.contains(f)) f],
    );
  }

  BackupPlan _copy({
    int? days,
    DateTime? last,
    BackupFailure? failure,
    bool clearFailure = false,
    List<BackupFile>? files,
    DateTime? lastManual,
    DateTime? snoozedUntil,
  }) =>
      BackupPlan(
        target: target,
        label: label,
        cloud: cloud,
        days: days ?? this.days,
        last: last ?? this.last,
        failure: clearFailure ? null : failure ?? this.failure,
        files: files ?? this.files,
        lastManual: lastManual ?? this.lastManual,
        snoozedUntil: snoozedUntil ?? this.snoozedUntil,
      );

  String encode() => jsonEncode({
        'target': ?target,
        'label': label,
        'cloud': cloud,
        'days': days,
        'last': ?last?.toUtc().toIso8601String(),
        'failure': ?failure?.name,
        'files': [
          for (final f in files) {'id': f.id, 'at': f.at.toUtc().toIso8601String()},
        ],
        'lastManual': ?lastManual?.toUtc().toIso8601String(),
        'snoozedUntil': ?snoozedUntil?.toUtc().toIso8601String(),
      });

  /// Un texto vacío o dañado deja la copia automática apagada.
  factory BackupPlan.decode(String? text) {
    if (text == null) return const BackupPlan();
    try {
      final j = jsonDecode(text) as Map<String, Object?>;
      DateTime? date(String k) => j[k] is String ? DateTime.parse(j[k] as String) : null;
      final days = j['days'];
      return BackupPlan(
        target: j['target'] as String?,
        label: j['label'] as String? ?? '',
        cloud: j['cloud'] == true,
        days: frequencies.contains(days) ? days as int : 7,
        last: date('last'),
        failure: BackupFailure.values.asNameMap()[j['failure']],
        files: [
          for (final f in (j['files'] as List? ?? const []).cast<Map<String, Object?>>())
            (id: f['id'] as String, at: DateTime.parse(f['at'] as String)),
        ],
        lastManual: date('lastManual'),
        snoozedUntil: date('snoozedUntil'),
      );
    } catch (_) {
      return const BackupPlan();
    }
  }
}
