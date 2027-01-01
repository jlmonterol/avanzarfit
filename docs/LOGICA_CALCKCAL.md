# Lógica de la calculadora de Calorías y proteína (AmazingCalc)

Documento para llevar a otro proyecto (Flutter: Windows, Linux y Android) la lógica y los datos de
la ventana **Herramientas > Calorías y proteína** de AmazingCalc 1.3. Todo sale del código real:
`src/gui/common/energia.h` y `energia.c` (las fórmulas, sin interfaz) y `src/gui/win32/energia.c`
(la ventana: cómo se combinan y se muestran). Los ejemplos de la sección 9 se calcularon
compilando ese mismo `energia.c`, así que sirven como pruebas para la versión en Dart.

La calculadora **no usa tablas ni base de datos**: son fórmulas y unas pocas constantes. Está
escrita por los autores de AmazingCalc (licencia MIT) a partir de publicaciones científicas
citadas abajo; no viene de Calc98.

---

## 1. Datos de entrada

| Campo | Tipo | Unidad | Valor inicial | Válido |
|---|---|---|---|---|
| Sexo | hombre / mujer | — | mujer | — |
| Edad | número | años | 30 | 15 a 100 |
| Estatura | número | cm | 165 | 120 a 230 |
| Peso | número | kg | 65 | 30 a 300 |
| % de grasa corporal | número, opcional | % | (vacío) | 3 a 70, **sólo obligatorio con Katch-McArdle** |
| Actividad | lista de 5 | — | Sedentario | índice 0..4 |
| Fórmula | lista de 4 | — | Mifflin-St Jeor | índice 0..3 |
| Objetivo | lista de 6 | — | Mantener el peso | índice 0..5 |
| Proteína según la actividad | lista de 5 | — | Poca actividad física | índice 0..4 |
| Dieta vegetariana | casilla | — | no | — |
| Comidas al día | número | — | 4 | 1 a 10 (fuera de rango se usa 4) |

Si el % de grasa está vacío se guarda como **−1** (desconocido).

### Validación (en este orden; se muestra sólo el primer error)

| Condición que falla | Mensaje (es) | Mensaje (en) |
|---|---|---|
| edad < 15 o > 100 | La edad debe estar entre 15 y 100 años: las fórmulas son para adultos y adolescentes mayores. | Age must be between 15 and 100: the formulas are for adults and older teenagers. |
| estatura < 120 o > 230 | La estatura debe estar entre 120 y 230 cm. | Height must be between 120 and 230 cm. |
| peso < 30 o > 300 | El peso debe estar entre 30 y 300 kg. | Weight must be between 30 and 300 kg. |
| fórmula Katch-McArdle y grasa < 3 o > 70 (o vacía) | La fórmula de Katch-McArdle necesita el % de grasa corporal (entre 3 y 70). | The Katch-McArdle formula needs the body fat % (between 3 and 70). |

Con datos no válidos no se calcula nada y se borran las metas que usa la calculadora
nutricional (sección 8).

---

## 2. Metabolismo basal (TMB, en inglés BMR)

P = peso (kg), E = estatura (cm), A = edad (años). Resultado en kcal/día.

| # | Fórmula | Hombres | Mujeres |
|---|---|---|---|
| 0 | **Mifflin-St Jeor (1990)** — por omisión | 10 P + 6.25 E − 5 A + 5 | 10 P + 6.25 E − 5 A − 161 |
| 1 | Harris-Benedict revisada (Roza y Shizgal, 1984) | 88.362 + 13.397 P + 4.799 E − 5.677 A | 447.593 + 9.247 P + 3.098 E − 4.330 A |
| 2 | Harris-Benedict original (1918) | 66.473 + 13.7516 P + 5.0033 E − 6.755 A | 655.0955 + 9.5634 P + 1.8496 E − 4.6756 A |
| 3 | Katch-McArdle (usa el % de grasa) | 370 + 21.6 × MM | igual (no depende del sexo) |

MM = masa magra = P × (1 − grasa / 100). Katch-McArdle tampoco usa edad ni estatura. Si el % de
grasa es −1 devuelve −1 (no se puede calcular; la validación ya lo impide).

Por qué Mifflin por omisión: es la que mejor estima el gasto de reposo en adultos según la revisión
de la Academia de Nutrición y Dietética (Frankenfield y otros, 2005). Katch-McArdle conviene a
personas muy musculosas que conocen su % de grasa.

Nombres en la lista:

| # | es | en |
|---|---|---|
| 0 | Mifflin-St Jeor (1990) | Mifflin-St Jeor (1990) |
| 1 | Harris-Benedict revisada (1984) | Harris-Benedict revised (1984) |
| 2 | Harris-Benedict original (1918) | Harris-Benedict original (1918) |
| 3 | Katch-McArdle (usa el % de grasa) | Katch-McArdle (uses body fat %) |

---

## 3. Gasto diario total (en inglés TDEE)

**Gasto diario = TMB × factor de actividad.** Si el índice está fuera de rango se usa 1.2.

| # | Factor | Nombre (es) | Nombre (en) | Descripción (es) | Descripción (en) |
|---|---|---|---|---|---|
| 0 | 1.2 | Sedentario | Sedentary | poco o ningún ejercicio, trabajo sentado | little or no exercise, desk job |
| 1 | 1.375 | Actividad ligera | Light activity | ejercicio ligero 1 a 3 días por semana | light exercise 1 to 3 days a week |
| 2 | 1.55 | Actividad moderada | Moderate activity | ejercicio moderado 3 a 5 días por semana | moderate exercise 3 to 5 days a week |
| 3 | 1.725 | Actividad intensa | Intense activity | ejercicio intenso 6 o 7 días por semana | intense exercise 6 or 7 days a week |
| 4 | 1.9 | Actividad muy intensa | Very intense activity | ejercicio muy intenso o trabajo físico y entrenamiento diario | very intense exercise, or physical work plus daily training |

La descripción se muestra debajo de la lista al elegir la actividad.

---

## 4. Índice de masa corporal y peso de referencia

- **IMC** = P / (E/100)²  (kg/m²).
- **Peso de referencia** = 25 × (E/100)²: el peso que daría un IMC de 25 con esa estatura. Sólo
  se usa para la proteína cuando el IMC es 30 o más (sección 6).

---

## 5. Objetivos de calorías

Constante: **1 kg de peso corporal ≈ 7700 kcal** (aproximación clásica; el cuerpo se adapta y la
pérdida real se hace más lenta).

| # | Objetivo (es) | Objetivo (en) | kcal/día |
|---|---|---|---|
| 0 | Mantener el peso | Maintain weight | G |
| 1 | Bajar 0,25 kg por semana | Lose 0.25 kg per week | G − 0.25 × 7700 / 7 = **G − 275** |
| 2 | Bajar 0,5 kg por semana | Lose 0.5 kg per week | G − 0.5 × 7700 / 7 = **G − 550** |
| 3 | Bajar 1 kg por semana | Lose 1 kg per week | G − 1 × 7700 / 7 = **G − 1100** |
| 4 | Ganar músculo (superávit de 5 %) | Gain muscle (5 % surplus) | G × 1.05 |
| 5 | Ganar músculo (superávit de 10 %) | Gain muscle (10 % surplus) | G × 1.10 |

G = gasto diario. Para cada objetivo también se calcula:

- **Cambio de peso por semana** (kg; negativo al bajar) = (kcal del objetivo − G) × 7 / 7700.
- **Mínimo sin supervisión profesional**: **1200 kcal** (mujeres) o **1500 kcal** (hombres).

### Tabla que muestra la ventana (una fila por objetivo)

| Columna | Contenido |
|---|---|
| Objetivo | nombre |
| kcal/día | kcal del objetivo, sin decimales |
| Diferencia | kcal − G con signo (`%+.0f`); "0" en Mantener |
| kg/semana | cambio de peso con signo y 2 decimales (`%+.2f kg`); "0" en Mantener |
| Nota | **"bajo el mínimo"** / "below the minimum" si kcal < mínimo; si no, **"más del 1 % del peso"** / "over 1 % of weight" si se pierde por semana más del 1 % del peso (−cambio > 0.01 × P); si no, vacía |

Las filas muestran el valor tal cual, aunque esté bajo el mínimo (puede salir incluso muy bajo,
ver el ejemplo G). **Para el objetivo elegido** la ventana nunca propone menos del mínimo: si
kcal < mínimo, usa el mínimo y lo dice (sección 7). Ojo: esto también se aplica a *Mantener*
cuando el gasto diario es menor que el mínimo (persona pequeña y sedentaria): se propone el
mínimo aunque sea más que su gasto.

---

## 6. Proteína

Gramos por kilo de peso al día, con un rango mínimo–máximo según la actividad:

| # | Actividad (es) | Actividad (en) | g/kg mín. | g/kg máx. | Base |
|---|---|---|---|---|---|
| 0 | Poca actividad física | Little physical activity | 0.8 | 1.0 | ingesta recomendada de 0.8 g/kg (Institute of Medicine, 2005) |
| 1 | Ejercicio aeróbico o de resistencia | Aerobic or endurance exercise | 1.2 | 1.4 | ACSM, Academia de Nutrición y Dietistas de Canadá (Thomas y otros, 2016) |
| 2 | Fuerza, para ganar músculo | Strength training, to gain muscle | 1.6 | 2.2 | metaanálisis de Morton y otros (2018): beneficio hasta unos 1.6 g/kg, rango superior 2.2 |
| 3 | Bajar grasa entrenando fuerza | Fat loss with strength training | 1.8 | 2.7 | Helms y otros (2014): 2.3 a 3.1 g/kg de masa magra |
| 4 | Adulto mayor (65 años o más) | Older adult (65 or over) | 1.0 | 1.2 | grupo PROT-AGE (Bauer y otros, 2013) |

Cálculo:

1. **Peso usado**: si IMC ≥ 30, el peso de referencia (IMC 25); si no, el peso real. Así no se
   exagera la cantidad en personas con obesidad.
2. **Vegetariana**: los dos g/kg se multiplican por **1.10** (la proteína vegetal se digiere algo
   peor).
3. **g/día mínimo** = g/kg mín. × peso usado; **máximo** = g/kg máx. × peso usado.
4. **Centro** = (mínimo + máximo) / 2. Es la cifra que se usa como meta y en el reparto.
5. **Por comida** = centro / comidas al día (si comidas ≤ 0, se divide entre 1). Referencia:
   unos 0.4 g/kg por comida en 4 comidas (Schoenfeld y Aragon, 2018).

El nivel de proteína es independiente del factor de actividad de las calorías: se eligen por
separado. La edad no cambia el nivel automáticamente (el adulto mayor se elige en la lista).

---

## 7. Reparto de las calorías (macronutrientes)

Para las kcal del objetivo elegido (ya subidas al mínimo si hacía falta) y la proteína del centro
del rango:

- kcal de proteína = proteína (g) × **4**
- kcal de grasa = kcal × **0.30**; grasa (g) = kcal de grasa / **9**
- kcal de carbohidratos = kcal − kcal de proteína − kcal de grasa (si da negativo, 0);
  carbohidratos (g) = kcal de carbohidratos / **4**
- porcentajes = cada parte / (suma de las tres) × 100

(Si la proteína es muy alta y los carbohidratos quedan en 0, la suma pasa de las kcal del
objetivo y los porcentajes se reparten sobre esa suma.)

### Textos del resumen (con los valores formateados)

Formato estilo C (`%.0f` = sin decimales, `%.1f` = uno, `%.4g` = el factor tal cual, `\n` = salto de línea, `%%` = signo %):

| Parte | es | en |
|---|---|---|
| Cabecera | `Metabolismo basal: %.0f kcal/día · Gasto diario: %.0f kcal/día (× %.4g)\nÍndice de masa corporal: %.1f kg/m²` | `Basal metabolic rate: %.0f kcal/day · Daily expenditure: %.0f kcal/day (× %.4g)\nBody mass index: %.1f kg/m²` |
| Objetivo elegido | `Para «%s»: %.0f kcal al día` | `For "%s": %.0f kcal a day` |
| Si se subió al mínimo | ` (se usa el mínimo de %.0f kcal)` | ` (the minimum of %.0f kcal is used)` |
| Proteína (mín., máx., g/kg mín., g/kg máx., por comida, comidas) | `\nProteína: %.0f a %.0f g al día (%.1f a %.1f g/kg), unos %.0f g en cada una de %.0f comidas` | `\nProtein: %.0f to %.0f g a day (%.1f to %.1f g/kg), about %.0f g in each of %.0f meals` |
| Si se usó el peso de referencia | `\n(con IMC de 30 o más se calcula con el peso de referencia: %.0f kg)` | `\n(with a BMI of 30 or more the reference weight is used: %.0f kg)` |
| Reparto | `\nReparto: proteína %.0f g (%.0f %%) · grasa %.0f g (%.0f %%) · carbohidratos %.0f g (%.0f %%)` | `\nSplit: protein %.0f g (%.0f %%) · fat %.0f g (%.0f %%) · carbohydrates %.0f g (%.0f %%)` |

Nota fija de la ventana:

- es: *Son estimaciones para adultos sanos: el gasto real puede diferir un 10 % o más. Revise su
  peso de 2 a 4 semanas y ajuste. No sustituye la indicación de un médico o nutricionista
  (embarazo, lactancia, diabetes, enfermedad renal...).*
- en: *These are estimates for healthy adults: real expenditure can differ by 10 % or more. Check
  your weight over 2 to 4 weeks and adjust. Not a substitute for a doctor's or dietitian's advice
  (pregnancy, breastfeeding, diabetes, kidney disease...).*

Botones: **Insertar kcal** e **Insertar proteína** (escriben en la calculadora el número
redondeado sin decimales); se desactivan con datos no válidos. Todo se recalcula al cambiar
cualquier campo, sin botón Calcular.

---

## 8. Enlace con la calculadora nutricional

Cada vez que se recalcula con datos válidos se guardan como metas diarias **kcal del objetivo
elegido** y **proteína (centro)**; con datos no válidos se ponen en 0 (= sin meta). La
calculadora nutricional, si hay meta, añade al total del plato:

> Este plato cubre el X % de su meta de K kcal y el Y % de sus P g de proteína.
>
> *This plate covers X % of your K kcal goal and Y % of your P g of protein.*

X = 100 × kcal del plato / K; Y = 100 × proteína del plato / P (0 si P = 0). En Flutter conviene
guardar estas dos metas en un estado compartido (Provider, Riverpod...) y persistir también los
campos de entrada, que AmazingCalc recuerda mientras está abierto.

---

## 9. Ejemplos para pruebas (calculados con el `energia.c` real)

Valores sin redondear a 2 decimales. "obj n" sigue la numeración de la sección 5.

**A. Mujer, 30 años, 165 cm, 65 kg, sedentaria, Mifflin; proteína nivel 0, no vegetariana, 4 comidas; objetivo 2**
- TMB 1370.25 · gasto 1644.30 · IMC 23.88 · mínimo 1200
- obj0 1644.30 · obj1 1369.30 · obj2 1094.30 (bajo el mínimo) · obj3 544.30 · obj4 1726.52 (+0.075 kg/sem) · obj5 1808.73 (+0.149)
- Proteína 52.00–65.00 g (0.80–1.00 g/kg), centro 58.50, 14.625 por comida (C lo muestra 14.62 y Dart 14.63 por el redondeo)
- Objetivo 2 → se usa el mínimo, 1200 kcal: proteína 58.50 g (19.50 %), grasa 40.00 g (30 %), carbohidratos 151.50 g (50.50 %)

**B. Hombre, 40 años, 180 cm, 80 kg, moderada, Mifflin; proteína nivel 2; 4 comidas; objetivo 4**
- TMB 1730.00 · gasto 2681.50 · IMC 24.69 · mínimo 1500
- obj1 2406.50 · obj2 2131.50 · obj3 1581.50 · obj4 2815.58 (+0.122) · obj5 2949.65 (+0.244)
- Proteína 128.00–176.00 g (1.60–2.20 g/kg), centro 152.00, 38.00 por comida
- Objetivo 4 → 2815.58 kcal: proteína 152.00 g (21.59 %), grasa 93.85 g (30 %), carbohidratos 340.73 g (48.41 %)

**C. Igual que B con Harris-Benedict revisada; proteína nivel 1; objetivo 0**
- TMB 1796.86 · gasto 2785.14
- Proteína 96.00–112.00 g, centro 104.00, 26.00 por comida
- 2785.14 kcal: proteína 104.00 g (14.94 %), grasa 92.84 g (30 %), carbohidratos 383.40 g (55.06 %)

**D. Mujer, 50 años, 160 cm, 70 kg, ligera, Harris-Benedict original; proteína nivel 0 vegetariana; 3 comidas; objetivo 1**
- TMB 1386.69 · gasto 1906.70 · IMC 27.34
- Proteína 61.60–77.00 g (0.88–1.10 g/kg), centro 69.30, 23.10 por comida
- Objetivo 1 → 1631.70 kcal: proteína 69.30 g (16.99 %), grasa 54.39 g (30 %), carbohidratos 216.25 g (53.01 %)

**E. Hombre, 25 años, 175 cm, 75 kg, 15 % de grasa, intensa, Katch-McArdle; proteína nivel 3; 5 comidas; objetivo 3**
- TMB 1747.00 (MM = 63.75 kg) · gasto 3013.58 · IMC 24.49
- obj3 1913.58 (−1.000 kg/sem; más del 1 % del peso: 1 > 0.75)
- Proteína 135.00–202.50 g (1.80–2.70 g/kg), centro 168.75, 33.75 por comida
- Objetivo 3 → 1913.58 kcal: proteína 168.75 g (35.27 %), grasa 63.79 g (30 %), carbohidratos 166.13 g (34.73 %)

**F. Mujer, 45 años, 160 cm, 95 kg (obesidad), sedentaria, Mifflin; proteína nivel 0; 4 comidas; objetivo 3**
- TMB 1564.00 · gasto 1876.80 · IMC 37.11 · peso de referencia 64.00
- Proteína con el peso de referencia: 51.20–64.00 g, centro 57.60, 14.40 por comida
- Objetivo 3 (776.80) → se usa el mínimo 1200 kcal: proteína 57.60 g (19.20 %), grasa 40.00 g (30 %), carbohidratos 152.40 g (50.80 %)

**G. Mujer, 70 años, 155 cm, 50 kg, sedentaria, Mifflin; proteína nivel 4; 3 comidas; objetivo 3**
- TMB 957.75 · gasto 1149.30 (menor que el mínimo) · IMC 20.81
- obj0 1149.30 (bajo el mínimo) · obj3 49.30 (la fila lo muestra así)
- Proteína 50.00–60.00 g (1.00–1.20 g/kg), centro 55.00, 18.33 por comida
- Objetivo 3 → mínimo 1200 kcal: proteína 55.00 g (18.33 %), grasa 40.00 g (30 %), carbohidratos 155.00 g (51.67 %)

---

## 10. Traducción directa a Dart

```dart
// energia.dart — misma lógica que src/gui/common/energia.c de AmazingCalc
enum Formula { mifflin, hbRevised, hbOriginal, katch }

const kcalPerKg = 7700.0;
const activityFactor = [1.2, 1.375, 1.55, 1.725, 1.9];
const proteinLo = [0.8, 1.2, 1.6, 1.8, 1.0];
const proteinHi = [1.0, 1.4, 2.2, 2.7, 1.2];

class Person {
  final bool male;
  final double age, height, weight; // años, cm, kg
  final double fatPct;              // -1 si no se conoce
  final int activity;               // 0..4
  final Formula formula;
  const Person({required this.male, required this.age, required this.height,
      required this.weight, this.fatPct = -1, this.activity = 0,
      this.formula = Formula.mifflin});
}

/// null si es válido; si no, la clave del mensaje de error
String? validate(Person p) {
  if (p.age < 15 || p.age > 100) return 'age';
  if (p.height < 120 || p.height > 230) return 'height';
  if (p.weight < 30 || p.weight > 300) return 'weight';
  if (p.formula == Formula.katch && (p.fatPct < 3 || p.fatPct > 70)) return 'fat';
  return null;
}

double bmr(Person p) {
  final w = p.weight, h = p.height, a = p.age;
  switch (p.formula) {
    case Formula.hbRevised:
      return p.male ? 88.362 + 13.397 * w + 4.799 * h - 5.677 * a
                    : 447.593 + 9.247 * w + 3.098 * h - 4.330 * a;
    case Formula.hbOriginal:
      return p.male ? 66.473 + 13.7516 * w + 5.0033 * h - 6.755 * a
                    : 655.0955 + 9.5634 * w + 1.8496 * h - 4.6756 * a;
    case Formula.katch:
      if (p.fatPct < 0) return -1;
      return 370 + 21.6 * w * (1 - p.fatPct / 100);
    case Formula.mifflin:
      return 10 * w + 6.25 * h - 5 * a + (p.male ? 5 : -161);
  }
}

double factorOf(int a) => (a >= 0 && a < 5) ? activityFactor[a] : 1.2;

double tdee(Person p) { final b = bmr(p); return b < 0 ? -1 : b * factorOf(p.activity); }

double goalKcal(Person p, int goal) {
  final t = tdee(p);
  if (t < 0) return -1;
  switch (goal) {
    case 1: return t - 0.25 * kcalPerKg / 7;
    case 2: return t - 0.5 * kcalPerKg / 7;
    case 3: return t - 1.0 * kcalPerKg / 7;
    case 4: return t * 1.05;
    case 5: return t * 1.10;
    default: return t;
  }
}

double goalRate(Person p, int goal) {
  final t = tdee(p);
  return t < 0 ? 0 : (goalKcal(p, goal) - t) * 7 / kcalPerKg;
}

double minKcal(Person p) => p.male ? 1500 : 1200;
double bmi(Person p) { final h = p.height / 100; return h > 0 ? p.weight / (h * h) : 0; }
double referenceWeight(Person p) { final h = p.height / 100; return 25 * h * h; }

/// nota de la fila de un objetivo: '', 'below_min' o 'over_1pct'
String goalNote(Person p, int goal) {
  final kc = goalKcal(p, goal), rate = goalRate(p, goal);
  if (kc < minKcal(p)) return 'below_min';
  if (rate < 0 && -rate > p.weight * 0.01) return 'over_1pct';
  return '';
}

class Protein {
  final double weightUsed, gkgLo, gkgHi, lo, hi, mid, perMeal;
  final bool adjusted;
  Protein(this.weightUsed, this.adjusted, this.gkgLo, this.gkgHi, this.lo, this.hi,
      this.mid, this.perMeal);
}

Protein protein(Person p, int level, bool vegetarian, int meals) {
  if (level < 0 || level >= 5) level = 0;
  final adjusted = bmi(p) >= 30;
  final w = adjusted ? referenceWeight(p) : p.weight;
  final k = vegetarian ? 1.10 : 1.0;
  final gLo = proteinLo[level] * k, gHi = proteinHi[level] * k;
  final lo = gLo * w, hi = gHi * w, mid = (lo + hi) / 2;
  return Protein(w, adjusted, gLo, gHi, lo, hi, mid, mid / (meals > 0 ? meals : 1));
}

class Macros { final double fatG, carbG, pctProt, pctFat, pctCarb;
  Macros(this.fatG, this.carbG, this.pctProt, this.pctFat, this.pctCarb); }

Macros macros(double kcal, double proteinG) {
  final pk = proteinG * 4, fk = kcal * 0.30;
  var ck = kcal - pk - fk;
  if (ck < 0) ck = 0;
  final sum = pk + fk + ck;
  double pct(double x) => sum > 0 ? 100 * x / sum : 0;
  return Macros(fk / 9, ck / 4, pct(pk), pct(fk), pct(ck));
}

/// lo que muestra la ventana para el objetivo elegido
({double kcal, bool raisedToMin, Protein prot, Macros mac}) plan(
    Person p, int goal, int proteinLevel, bool vegetarian, int meals) {
  if (meals < 1 || meals > 10) meals = 4;
  final pr = protein(p, proteinLevel, vegetarian, meals);
  var kc = goalKcal(p, goal);
  final raised = kc < minKcal(p);
  if (raised) kc = minKcal(p);
  return (kcal: kc, raisedToMin: raised, prot: pr, mac: macros(kc, pr.mid));
}
```

El código de arriba se comprobó con `dart analyze` (sin avisos) y da los mismos números que el
`energia.c` de AmazingCalc en los siete ejemplos de la sección 9.

Prueba mínima (`flutter test`), con el ejemplo B:

```dart
import 'package:test/test.dart';
import 'energia.dart';

void main() {
  test('ejemplo B', () {
    const p = Person(male: true, age: 40, height: 180, weight: 80, activity: 2);
    expect(bmr(p), closeTo(1730.00, 0.01));
    expect(tdee(p), closeTo(2681.50, 0.01));
    final r = plan(p, 4, 2, false, 4);
    expect(r.kcal, closeTo(2815.58, 0.01));
    expect(r.prot.mid, closeTo(152.00, 0.01));
    expect(r.mac.fatG, closeTo(93.85, 0.01));
    expect(r.mac.carbG, closeTo(340.73, 0.01));
  });
}
```

---

## 11. Fuentes

- Mifflin MD, St Jeor ST y otros (1990). *A new predictive equation for resting energy expenditure in healthy individuals.* Am J Clin Nutr 51:241-247.
- Roza AM, Shizgal HM (1984). *The Harris Benedict equation reevaluated.* Am J Clin Nutr 40:168-182.
- Harris JA, Benedict FG (1918). *A biometric study of human basal metabolism.* PNAS 4:370-373.
- McArdle WD, Katch FI, Katch VL. *Exercise Physiology: Nutrition, Energy, and Human Performance* (texto de referencia de la ecuación 370 + 21.6 × masa magra).
- Frankenfield D y otros (2005). *Comparison of predictive equations for resting metabolic rate in healthy nonobese and obese adults: a systematic review.* J Am Diet Assoc 105:775-789.
- Institute of Medicine (2005). *Dietary Reference Intakes for Energy, Carbohydrate, Fiber, Fat, Fatty Acids, Cholesterol, Protein, and Amino Acids.*
- Thomas DT, Erdman KA, Burke LM (2016). *Nutrition and Athletic Performance* (posición conjunta ACSM, Academia de Nutrición y Dietética y Dietistas de Canadá).
- Morton RW y otros (2018). *A systematic review, meta-analysis and meta-regression of the effect of protein supplementation on resistance training-induced gains in muscle mass and strength.* Br J Sports Med 52:376-384.
- Helms ER y otros (2014). *A systematic review of dietary protein during caloric restriction in resistance trained lean athletes.* Int J Sport Nutr Exerc Metab 24:127-138.
- Bauer J y otros (2013). *Evidence-based recommendations for optimal dietary protein intake in older people: a position paper from the PROT-AGE Study Group.* J Am Med Dir Assoc 14:542-559.
- Schoenfeld BJ, Aragon AA (2018). *How much protein can the body use in a single meal for muscle-building?* J Int Soc Sports Nutr 15:10.

Aviso para la app: son estimaciones para adultos sanos; no sirven para embarazo, lactancia,
niños ni enfermedades (por ejemplo, la renal, en la que la proteína se limita), y no reemplazan
a un profesional. Conviene mostrar ese aviso en la pantalla, como hace AmazingCalc.
