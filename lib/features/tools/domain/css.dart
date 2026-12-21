/// Velocidad crítica de nado (CSS, Critical Swim Speed): el ritmo por 100
/// que se puede sostener sin agotarse, a partir de un test de 400 y 200 a
/// tope. CSS = (T400 − T200) / 2, en segundos por 100 (en la unidad de la
/// piscina). null si los tiempos no tienen sentido.
double? cssPer100(int t400s, int t200s) {
  if (t400s <= 0 || t200s <= 0 || t400s <= t200s) return null;
  return (t400s - t200s) / 2;
}

/// Zona de ritmo por 100, de [fromS] a [toS] segundos.
typedef CssZone = ({double fromS, double toS});

/// Ritmos de entrenamiento por 100 alrededor de la CSS (guía habitual):
/// suave +10 a +15 s, resistencia +5 a +8 s, umbral ±2 s y VO₂ máx −3 a −6 s.
({CssZone easy, CssZone endurance, CssZone threshold, CssZone vo2}) cssZones(double css) => (
      easy: (fromS: css + 10, toS: css + 15),
      endurance: (fromS: css + 5, toS: css + 8),
      threshold: (fromS: css - 2, toS: css + 2),
      vo2: (fromS: css - 6, toS: css - 3),
    );

/// Salida sugerida para repeticiones de 100 a ritmo CSS: unos 10 s de
/// descanso, redondeado hacia arriba a múltiplos de 5 s.
int cssSendOff(double css) => (((css + 10) / 5).ceil() * 5);
