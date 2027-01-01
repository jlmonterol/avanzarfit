# Lógica y datos de la Calculadora nutricional (AmazingCalc → AvanzarFIT)

> **En AvanzarFIT (1.2.0)** la base creció a 592 alimentos y 801 medidas. Este documento describe la
> original de AmazingCalc (523 y 700). `foods.json` agrega dos datos: `ml`, los gramos que pesa 1 ml de
> cada líquido (salen de su medida por volumen en el USDA; los líquidos empiezan en 200 ml), y un octavo
> campo opcional por alimento con otros nombres para la búsqueda.

Documento para llevar a la app **AvanzarFIT** (Flutter, SQLite, inglés y español) todo lo de la
ventana **Herramientas > Calculadora nutricional** de AmazingCalc 1.3:

- la base completa de alimentos: **523 alimentos** y **700 medidas caseras**, cada uno con energía,
  macronutrientes, 10 minerales y 12 vitaminas, en los dos idiomas;
- cómo se calcula una porción, el plato (la comida completa) y el porcentaje del valor diario de
  cada vitamina y mineral;
- el **método del plato** (plato saludable), con sus dos modelos y el consejo que da;
- el enlace con la calculadora de Calorías y proteína (ver [LOGICA_CALCKCAL.md](LOGICA_CALCKCAL.md)).

Todo sale del código y de los datos reales de AmazingCalc: `src/gui/common/nutricion.c` y `.h`
(la lógica), `src/gui/win32/nutricion.c` y `micronutrientes.c` (las ventanas) y
`datos/fuente/foods.csv` y `portions.csv` (los datos de fábrica). La versión en Dart de la sección
10 se comprobó contra el código C con los mismos ejemplos (sección 9).

## Archivos que acompañan este documento

En la carpeta **[LOGICA_CALCNUTRI/](LOGICA_CALCNUTRI/)**:

| Archivo | Qué es |
|---|---|
| `avanzarfit_alimentos.sql` | **Todo listo para SQLite:** crea las 5 tablas y mete todos los datos. Se ejecuta una vez (por ejemplo, al crear la base en `onCreate` de sqflite) |
| `alimentos.csv` | 523 alimentos: id, nombres en inglés y español, grupo, clase del plato, 27 valores por 100 g, fuente y registro del USDA |
| `porciones.csv` | 700 medidas caseras: id, alimento, medida en inglés y español, gramos |
| `grupos.csv` | 12 grupos de alimentos en los dos idiomas |
| `clases_plato.csv` | 10 clases del método del plato y a qué parte van en cada modelo |
| `nutrientes.csv` | 27 nutrientes: clave, tipo, nombres, unidad y valor diario |
| `nutricion.dart` | la lógica en Dart (sección 10) |
| `prueba_nutri.dart` | programa de prueba: lee los CSV y saca los ejemplos de la sección 9 (`dart run prueba_nutri.dart <carpeta>`) |
| `exportar_nutri.py` | el script que generó los CSV y el SQL desde AmazingCalc (`python exportar_nutri.py <carpeta de AmazingCalc> <salida>`); comprueba que el SQL se carga y coincide con el origen |

Los CSV y el SQL tienen los mismos datos; use el que le acomode. Están en UTF-8, separados por
coma, con comillas cuando el texto lleva comas (`"Whole egg, raw"`).

---

## 1. Base de datos

### 1.1 Esquema (SQLite)

```sql
CREATE TABLE food_group (key TEXT PRIMARY KEY, name_en TEXT NOT NULL, name_es TEXT NOT NULL,
                         sort_order INTEGER NOT NULL);
CREATE TABLE plate_class (key TEXT PRIMARY KEY, name_en TEXT NOT NULL, name_es TEXT NOT NULL,
                          minsa_part TEXT NOT NULL,     -- vegetables | proteins | carbohydrates | side
                          harvard_part TEXT NOT NULL);
CREATE TABLE nutrient (key TEXT PRIMARY KEY, kind TEXT NOT NULL,   -- energy | macro | mineral | vitamin
                       name_en TEXT NOT NULL, name_es TEXT NOT NULL, unit TEXT NOT NULL,
                       daily_value REAL, sort_order INTEGER NOT NULL);
CREATE TABLE food (
  id INTEGER PRIMARY KEY,
  name_en TEXT NOT NULL UNIQUE, name_es TEXT NOT NULL UNIQUE,
  group_key TEXT NOT NULL REFERENCES food_group(key),
  plate_class TEXT NOT NULL REFERENCES plate_class(key),
  kcal REAL NOT NULL, protein_g REAL NOT NULL, fat_g REAL NOT NULL, carbs_g REAL NOT NULL, fiber_g REAL,
  calcium_mg REAL, iron_mg REAL, magnesium_mg REAL, phosphorus_mg REAL, potassium_mg REAL,
  sodium_mg REAL, zinc_mg REAL, copper_mg REAL, manganese_mg REAL, selenium_ug REAL,
  vitamin_a_ug REAL, vitamin_c_mg REAL, vitamin_d_ug REAL, vitamin_e_mg REAL, vitamin_k_ug REAL,
  vitamin_b1_mg REAL, vitamin_b2_mg REAL, vitamin_b3_mg REAL, vitamin_b5_mg REAL, vitamin_b6_mg REAL,
  folate_ug REAL, vitamin_b12_ug REAL,
  source TEXT NOT NULL, fdc_id INTEGER,
  is_custom INTEGER NOT NULL DEFAULT 0     -- 1 = alimento creado por el usuario en AvanzarFIT
);
CREATE TABLE portion (id INTEGER PRIMARY KEY,
                      food_id INTEGER NOT NULL REFERENCES food(id) ON DELETE CASCADE,
                      measure_en TEXT NOT NULL, measure_es TEXT NOT NULL,
                      grams REAL NOT NULL CHECK (grams > 0));
CREATE INDEX portion_food ON portion(food_id);
CREATE INDEX food_group_idx ON food(group_key);
```

La unidad va en el nombre de la columna (`_g`, `_mg`, `_ug` = µg), para que no haya dudas en el
código. `is_custom` no existe en AmazingCalc: lo agregué para que AvanzarFIT distinga los alimentos
que cree el usuario de los de fábrica (por ejemplo, para no pisarlos al actualizar los datos).

### 1.2 Reglas de los datos

- **Todo es por 100 g de la parte comestible**, tal como se pesa (cocido si dice cocido, crudo si
  dice crudo).
- **`NULL` = el USDA no publicó el dato, no que sea cero.** Hay que mostrarlo como «—» y no sumarlo
  como 0 (sección 4). Los ceros reales vienen como `0`.
- `kcal`, `protein_g`, `fat_g` y `carbs_g` nunca son NULL. `fiber_g` es NULL en 8 alimentos; en
  los cálculos los macronutrientes sin dato cuentan como 0 (así lo hace AmazingCalc).
- Datos que faltan por columna (de 523): manganeso 118, B5 121, vitamina K 55, vitamina D 54,
  vitamina E 48, folato 30, vitamina A 24, vitamina C 21, B12 21, selenio 20, B6 8, fibra 8,
  cobre 6, zinc 5, B1/B2/B3 3, magnesio 2, potasio 2, fósforo 1, sodio 1.
- `fdc_id` es el registro de **USDA FoodData Central**; todos los alimentos lo tienen. Los datos
  se comprueban en `https://fdc.nal.usda.gov/food-details/<fdc_id>/nutrients`.
- `source`: 428 alimentos de *SR Legacy* (2018) y 95 de *FNDDS 2021-2023* (platos preparados y
  bebidas).
- 28 alimentos no tienen medida casera; con ellos sólo se usan g, kg, oz y lb.
- Los nombres en inglés y en español son únicos, así que también sirven para buscar.

### 1.3 Grupos (12)

| key | English | Español | Alimentos |
|---|---|---|---|
| `eggs_and_dairy` | Eggs and dairy | Huevos y lácteos | 45 |
| `meat_and_fish` | Meat and fish | Carnes y pescados | 72 |
| `grains_and_starchy_roots` | Grains and starchy roots | Cereales y tubérculos | 68 |
| `legumes` | Legumes | Legumbres | 26 |
| `nuts_and_seeds` | Nuts and seeds | Frutos secos y semillas | 18 |
| `fruit` | Fruit | Frutas | 51 |
| `vegetables` | Vegetables | Verduras | 54 |
| `fats_and_sugars` | Fats and sugars | Grasas y azúcares | 24 |
| `sweets_and_snacks` | Sweets and snacks | Dulces y pasabocas | 26 |
| `prepared_dishes` | Prepared dishes | Platos preparados | 70 |
| `beverages` | Beverages | Bebidas | 37 |
| `condiments_and_sauces` | Condiments and sauces | Condimentos y salsas | 32 |

Los alimentos dan prioridad a Colombia (arepas, patacón, yuca, lulo, uchuva, guanábana, fríjol
cargamanto...), luego a Latinoamérica (pupusas, tamales, tortillas, empanadas...) y luego a
platos y alimentos conocidos del resto del mundo.

### 1.4 Nutrientes y valor diario

Valor diario (VD) de las etiquetas de la **FDA** para adultos y niños desde 4 años
(21 CFR 101.9(c)(8)(iv); el del sodio, (c)(9)). El del sodio es un **límite**, no una meta.

| key | English | Español | Unidad | VD |
|---|---|---|---|---|
| `kcal` | Energy | Energía | kcal | — |
| `protein_g` | Protein | Proteína | g | — |
| `fat_g` | Fat | Grasa | g | — |
| `carbs_g` | Carbohydrates | Carbohidratos | g | — |
| `fiber_g` | Fibre | Fibra | g | — |
| `calcium_mg` | Calcium | Calcio | mg | 1300 |
| `iron_mg` | Iron | Hierro | mg | 18 |
| `magnesium_mg` | Magnesium | Magnesio | mg | 420 |
| `phosphorus_mg` | Phosphorus | Fósforo | mg | 1250 |
| `potassium_mg` | Potassium | Potasio | mg | 4700 |
| `sodium_mg` | Sodium (limit) | Sodio (límite) | mg | 2300 |
| `zinc_mg` | Zinc | Zinc | mg | 11 |
| `copper_mg` | Copper | Cobre | mg | 0.9 |
| `manganese_mg` | Manganese | Manganeso | mg | 2.3 |
| `selenium_ug` | Selenium | Selenio | µg | 55 |
| `vitamin_a_ug` | Vitamin A | Vitamina A | µg RAE | 900 |
| `vitamin_c_mg` | Vitamin C | Vitamina C | mg | 90 |
| `vitamin_d_ug` | Vitamin D | Vitamina D | µg (D2 + D3) | 20 |
| `vitamin_e_mg` | Vitamin E | Vitamina E | mg | 15 |
| `vitamin_k_ug` | Vitamin K | Vitamina K | µg (K1) | 120 |
| `vitamin_b1_mg` | Vitamin B1 (thiamin) | Vitamina B1 (tiamina) | mg | 1.2 |
| `vitamin_b2_mg` | Vitamin B2 (riboflavin) | Vitamina B2 (riboflavina) | mg | 1.3 |
| `vitamin_b3_mg` | Vitamin B3 (niacin) | Vitamina B3 (niacina) | mg | 16 |
| `vitamin_b5_mg` | Vitamin B5 (pantothenic acid) | Vitamina B5 (ácido pantoténico) | mg | 5 |
| `vitamin_b6_mg` | Vitamin B6 | Vitamina B6 | mg | 1.7 |
| `folate_ug` | Vitamin B9 (folate) | Vitamina B9 (folato) | µg DFE (EFD) | 400 |
| `vitamin_b12_ug` | Vitamin B12 | Vitamina B12 | µg | 2.4 |

### 1.5 Clases del método del plato (10)

| key | English | Español | Ejemplos | Modelo Minsa | Modelo Harvard |
|---|---|---|---|---|---|
| `vegetable` | vegetable | verdura | brócoli, tomate, lechuga | vegetables | vegetables |
| `protein` | protein | proteína | pollo, pescado, huevo, queso | proteins | proteins |
| `carbohydrate` | carbohydrate | carbohidrato | arroz, pan, quinua, papa, yuca | carbohydrates | carbohydrates |
| `legume` | legume | menestra | lentejas, frijoles, garbanzos | carbohydrates | proteins |
| `fruit` | fruit | fruta | naranja, mango | side | vegetables |
| `nut` | nut | fruto seco | maní, almendras | side | proteins |
| `dairy` | dairy | lácteo | leche, yogur | side | side |
| `fat` | fat | grasa | aceite, mantequilla, aguacate | side | side |
| `sugar` | sugar | azúcar | azúcar, miel, dulces | side | side |
| `other` | other | otro | sal, especias, café, té, agua, vino | side | side |

`side` = fuera del plato (acompañamiento). En AmazingCalc 24 condimentos y bebidas no tienen clase;
en la exportación quedaron como `other`, que es como el programa los cuenta («otros»).

---

## 2. Elegir el alimento: búsqueda y grupo

- Lista de grupos: «Todos» / «All» y los 12 grupos en el orden de `sort_order`.
- **Búsqueda mientras se escribe**, sin distinguir mayúsculas ni tildes (á→a, é→e, í→i, ó→o,
  ú→u, ü→u, ñ→n) y quitando espacios a los lados. El texto se busca **en el nombre en español y en
  el inglés a la vez**, así que «spinach» y «espin» encuentran la espinaca en cualquier idioma.
  Es «contiene», no «empieza por».
- La lista muestra el nombre en el idioma de la app y las kcal por 100 g.

---

## 3. La porción

1. **Medidas del alimento:** primero las 4 de peso, que valen para todos, y luego las caseras de
   ese alimento (tabla `portion`, en el orden de la tabla):

   | English | Español | Gramos |
   |---|---|---|
   | g (grams) | g (gramos) | 1 |
   | kg (kilograms) | kg (kilogramos) | 1000 |
   | oz (ounces) | oz (onzas) | 28.349523125 |
   | lb (pounds) | lb (libras) | 453.59237 |

   Ejemplos de medidas caseras: arroz blanco cocido «1 taza» = 158 g; aceite de oliva
   «1 cucharada» = 13.5 g; pechuga de pollo asada «1/2 pechuga» = 86 g.
2. **Cantidad:** número ≥ 0; acepta coma decimal («1,5»). Si no es válida: «Escriba un número.» /
   «Type a number.»
3. **Gramos = cantidad × gramos de la medida.**
4. **Valor de cada nutriente = valor por 100 g × gramos / 100.** Un micronutriente NULL sigue NULL.
5. **Reparto de las calorías** (de dónde vienen): proteína × 4, grasa × 9, carbohidratos × 4 (kcal
   por gramo), y cada parte se divide entre **la suma de las tres** (no entre las kcal de la
   etiqueta), para que den 100 %. Si la suma es 0 no se muestra.

Texto que muestra (kcal sin decimales, gramos con 1 decimal, % sin decimales):

| es | en |
|---|---|
| `= %s g` (los gramos; sin decimales si son enteros) | igual |
| `%s kcal · Proteína %s g · Grasa %s g · Carbohidratos %s g · Fibra %s g` | `%s kcal · Protein %s g · Fat %s g · Carbohydrates %s g · Fibre %s g` |
| `Calorías de: proteína %.0f % · grasa %.0f % · carbohidratos %.0f %` | `Calories from: protein %.0f % · fat %.0f % · carbohydrates %.0f %` |
| Elija un alimento de la lista. | Choose a food from the list. |

---

## 4. El plato (la comida completa)

- **Agregar al plato** guarda una copia de la porción: alimento, clase del plato, cantidad,
  medida, gramos y los 27 valores ya calculados. Se puede quitar una porción o vaciar el plato.
- **Total del plato:** suma, nutriente por nutriente, **sólo lo conocido**. Si ningún alimento del
  plato tiene el dato de un micronutriente, el total es NULL («—»).
- **Datos que faltan:** si a alguna porción le falta un micronutriente, el total es un **mínimo**
  y se muestra con «≥».
- Texto: `Total: %s kcal · Proteína %s g · Grasa %s g · Carbohidratos %s g · Fibra %s g` /
  `Total: %s kcal · Protein %s g · Fat %s g · Carbohydrates %s g · Fibre %s g`, más la línea del
  reparto de calorías. Plato vacío: «El plato está vacío: elija un alimento y pulse Agregar al
  plato.» / «The plate is empty: choose a food and press Add to plate.»
- **Meta del día** (si la calculadora de Calorías y proteína tiene datos válidos):
  «Este plato cubre el X % de su meta de K kcal y el Y % de sus P g de proteína.» / «This plate
  covers X % of your K kcal goal and Y % of your P g of protein.» Con X = 100 × kcal del plato / K
  e Y = 100 × proteína del plato / P (0 si P = 0). K y P salen de [LOGICA_CALCKCAL.md](LOGICA_CALCKCAL.md)
  (sección 8): las kcal del objetivo elegido y la proteína del centro del rango.

En AvanzarFIT el plato encaja como **una comida del diario** (desayuno, almuerzo...). Para
guardarlo, basta una tabla `meal_item(meal_id, food_id, qty, measure_en, measure_es, grams)`: los
valores se recalculan desde `food` (o se copian, si se quiere que no cambien al editar el alimento,
que es lo que hace AmazingCalc).

---

## 5. Vitaminas y minerales

Una tabla con los 22 micronutrientes para la porción elegida y para el plato: cantidad y % del
valor diario.

**Cantidad** (`microAmount`): con su unidad; decimales según el tamaño: **0** si es 0 o ≥ 100,
**1** si ≥ 10, **2** si ≥ 1, **3** si < 1. Sin dato: «—». Si es un mínimo: «≥ » delante.
Ejemplos: `2.71 mg`, `106 mg`, `0.774 mg`, `≥ 53.2 mg`.

**% del valor diario** (`microPercent`) = 100 × cantidad / VD, sin decimales. Si está entre 0 y 1
(y no es un mínimo) se escribe «< 1 %». Sin dato: «—». Mínimo: «≥ 53 %».

Nota de la ventana:

- es: «—»: el USDA no tiene el dato (no significa cero). «≥»: a algún alimento del plato le falta
  el dato, así que la suma es un mínimo. % del día: valor diario de las etiquetas de la FDA para
  adultos; el del sodio es un límite que no conviene pasar. Fuente: USDA FoodData Central. No
  sustituye la indicación de un médico o nutricionista.
- en: “—”: the USDA has no figure (it does not mean zero). “≥”: the figure is missing for some food
  on the plate, so the sum is a minimum. % daily: FDA label daily value for adults; the one for
  sodium is a limit best not exceeded. Source: USDA FoodData Central. Not a substitute for the
  advice of a doctor or dietitian.

(AmazingCalc dice «SR Legacy (2018)» en esa nota; como 95 alimentos son de FNDDS, en AvanzarFIT
conviene decir sólo «USDA FoodData Central».)

Cada alimento enlaza a su registro: `https://fdc.nal.usda.gov/food-details/<fdc_id>/nutrients`.

---

## 6. Método del plato (plato saludable)

Compara el plato con un **plato saludable**: **50 % verduras, 25 % proteínas y 25 %
carbohidratos**. Lácteos, grasas, azúcares y «otros» van siempre fuera del plato. Los dos modelos
difieren en dónde van las menestras, la fruta y los frutos secos (tabla 1.5):

| Modelo | English | Fruta | Menestras | Frutos secos |
|---|---|---|---|---|
| **Minsa (Perú)** — por omisión | Minsa (Peru) | fuera del plato (postre) | carbohidratos | fuera del plato |
| **Harvard y Canadá** | Harvard and Canada | con las verduras | proteínas | proteínas |

El del Minsa es el de las Guías Alimentarias para la Población Peruana (RM 1353-2018/MINSA: plato
de 23 cm); el de la Asociación Americana de Diabetes (*Plan Your Plate*) reparte igual. Harvard
(*Healthy Eating Plate*) y Canadá (*Eat well plate*) ponen la fruta con las verduras.

### Algoritmo (`plateCheck`)

1. Sumar los **gramos** de cada parte (verduras, proteínas, carbohidratos, fuera) según la clase
   de cada porción y el modelo.
2. `en_plato` = verduras + proteínas + carbohidratos. Si es 0, no hay análisis; se muestra «Agregue
   alimentos al plato para compararlo con el plato saludable: la mitad de verduras, un cuarto de
   proteínas y un cuarto de carbohidratos.» / «Add foods to the plate to compare it with the
   healthy plate: half vegetables, a quarter proteins and a quarter carbohydrates.»
3. Para cada parte: `% = 100 × gramos / en_plato`; `diferencia = % − meta` (50, 25, 25).
   Estado: **falta** si diferencia < −5, **sobra** si > +5, **bien** si está entre −5 y +5.
4. **Tamaño del plato equilibrado** = el mayor entre `en_plato` y, para cada parte que **no
   sobra**, `gramos × 100 / meta`. (Si una parte sobra, se sugiere reducirla en vez de agrandar
   todo lo demás; y nunca se achica lo que ya está servido.)
5. Para cada parte: `ajuste = tamaño × meta / 100 − gramos` (> 0: agregar; < 0: quitar).
6. Los gramos del consejo se redondean a 10 g, con un mínimo de 10:
   `truncar((n + 5) / 10) × 10`.

### Consejo (una línea por parte, en el orden verduras, proteínas, carbohidratos)

| Caso | es | en |
|---|---|---|
| bien | `Verduras: 48 % (meta 50 %) · bien` | `Vegetables: 48 % (goal 50 %) · good` |
| falta | `Verduras: 27 % (meta 50 %) · agregue unos 80 g` | `Vegetables: 27 % (goal 50 %) · add about 80 g` |
| sobra | `Carbohidratos: 47 % (meta 25 %) · porción grande: unos 70 g de más` | `Carbohydrates: 47 % (goal 25 %) · large portion: about 70 g too much` |
| fuera del plato | `Fuera del plato: fruta 131 g · grasas 14 g` | `Off the plate: fruit 131 g · fats 14 g` |
| nota final | Se compara por peso: el método mide la superficie del plato y las hojas pesan poco. Guía educativa: no reemplaza la indicación de su médico o nutricionista. | Compared by weight: the method measures plate area, and leafy greens weigh little. Educational guide: it does not replace the advice of your doctor or dietitian. |

Partes: Verduras / Vegetables, Proteínas / Proteins, Carbohidratos / Carbohydrates. «Fuera del
plato» lista, en este orden y sólo si hay gramos: fruta / fruit, lácteos / dairy, frutos secos /
nuts, menestras / legumes, grasas / fats, azúcares / sugars, y al final otros / other (si pasan de
0.5 g). Una clase sólo aparece ahí si ese modelo la deja fuera del plato.

AmazingCalc lo dibuja como un gráfico: un anillo exterior con la meta (50/25/25) y un círculo
interior con el plato armado. Colores de las partes: verduras `#5DAE4B`, proteínas `#D9704F`,
carbohidratos `#EBB943`.

**Límites:** la comparación es **por peso**, mientras que el método mide la superficie del plato
(las hojas pesan poco y ocupan mucho), así que es aproximada; y es una **guía educativa** que no
reemplaza a un médico o nutricionista, en especial con diabetes.

---

## 7. Textos y ayuda de la ventana

| es | en |
|---|---|
| Calculadora nutricional | Nutrition calculator |
| Buscar: | Search: |
| Todos | All |
| Plato saludable: | Healthy plate: |
| Escriba un número. | Type a number. |
| Elija un alimento de la lista. | Choose a food from the list. |

Los nombres de alimentos, grupos y medidas vienen de las tablas (`name_en`/`name_es`,
`measure_en`/`measure_es`), así que el cambio de idioma es elegir la columna.

---

## 8. Ideas para AvanzarFIT (no están en AmazingCalc)

- **Diario por comidas:** cada comida es un «plato»; la suma del día se compara con las metas de
  Calorías y proteína.
- **Alimentos propios** con `is_custom = 1`; dejar en NULL lo que no se sepa (no 0).
- **Favoritos y recientes:** una tabla `food_favorite(food_id)` y ordenar por uso.
- **Proteína por comida** (deporte): LOGICA_CALCKCAL calcula la proteína por comida; se puede
  avisar si una comida queda por debajo.
- **Búsqueda rápida:** con 523 filas basta filtrar en memoria; si crecen, un índice FTS5 sobre
  `name_en` y `name_es` (guardando una versión sin tildes).

---

## 9. Ejemplos para pruebas (calculados con el código C de AmazingCalc)

**Porción: 1 taza de arroz blanco cocido (158 g)**
- 205.40 kcal · proteína 4.25 g · grasa 0.44 g · carbohidratos 44.51 g · fibra 0.63 g
- Calorías de: proteína 8.54 % · grasa 2.00 % · carbohidratos 89.46 %
- Folato 153 µg (38 %) · sodio 1.58 mg (< 1 %) · hierro 1.90 mg (11 %) · vitamina C 0 mg (0 %)

**Plato:** arroz blanco cocido 1 taza (158 g) + pechuga de pollo asada (sin piel) 1/2 pechuga
(86 g) + brócoli 1 taza picado (91 g) + naranja 1 mediana (131 g) + aceite de oliva 1 cucharada
(13.5 g)
- Total: 559.15 kcal · proteína 34.73 g · grasa 17.51 g · carbohidratos 65.94 g · fibra 6.14 g
- Calorías de: proteína 24.79 % · grasa 28.12 % · carbohidratos 47.08 %
- Vitamina C 151 mg (168 %) · selenio 38.5 µg (70 %) · vitamina K 101 µg (84 %) · hierro 3.66 mg (20 %)
- **Minsa:** gramos verduras 91, proteínas 86, carbohidratos 158, fuera 144.5; en el plato 335;
  27.16 % / 25.67 % / 47.16 %; estados falta / bien / sobra; ajustes +81, 0, −72 g.
  ```
  Verduras: 27 % (meta 50 %) · agregue unos 80 g
  Proteínas: 26 % (meta 25 %) · bien
  Carbohidratos: 47 % (meta 25 %) · porción grande: unos 70 g de más
  Fuera del plato: fruta 131 g · grasas 14 g
  ```
- **Harvard:** verduras 222 (brócoli + naranja), proteínas 86, carbohidratos 158, fuera 13.5;
  47.64 % / 18.45 % / 33.91 %; bien / falta / sobra; ajustes +11, +30.5, −41.5 g.
  ```
  Verduras: 48 % (meta 50 %) · bien
  Proteínas: 18 % (meta 25 %) · agregue unos 30 g
  Carbohidratos: 34 % (meta 25 %) · porción grande: unos 40 g de más
  Fuera del plato: grasas 14 g
  ```

**Plato equilibrado** (Minsa): brócoli 300 g + pollo asado 150 g + arroz cocido 150 g → las tres
partes «bien» (50 / 25 / 25 %).

**Dato que falta:** naranja 100 g + camarones cocidos 100 g → vitamina C «≥ 53.2 mg» (los
camarones no tienen el dato; falta en 1 alimento).

**Otros:** 200 g de naranja → vitamina C 106 mg (118 %). Buscar «brocoli» → Brócoli; buscar
«spinach» en el grupo `vegetables` → Espinaca. `parseQty("1,5")` = 1.5; «-2» y «abc» no valen.
Espinaca: `fdc_id` 168462, hierro 2.71 mg por 100 g.

---

## 10. La lógica en Dart

Está completa en **[LOGICA_CALCNUTRI/nutricion.dart](LOGICA_CALCNUTRI/nutricion.dart)** (sin
dependencias; `dart analyze` sin avisos). `prueba_nutri.dart` lee los CSV y saca los números de la
sección 9, que coinciden con los del código C.

| Función | Hace |
|---|---|
| `measuresFor(porciones)` | medidas de peso + caseras del alimento |
| `fold`, `textSearch`, `foodMatches` | búsqueda sin tildes en los dos idiomas, con grupo |
| `parseQty` | cantidad con coma o punto decimal |
| `compute(food, grams)` | los 27 valores de una porción |
| `energySplit(valores)` | % de calorías de proteína, grasa y carbohidratos |
| `PlateItem`, `plateTotal`, `plateMissing` | el plato, su total y los datos que faltan |
| `microAmount`, `microPercent` | textos de vitaminas y minerales (con «—», «≥», «< 1 %») |
| `sourceUrl` | enlace al registro del USDA |
| `partOf`, `plateCheck`, `round10`, `plateAdvice` | método del plato y su consejo en es/en |

Para leer de SQLite (sqflite o drift), cada fila de `food` se convierte en un `Food` con
`per100g = {for (final k in nutrientKeys) k: (row[k] as num?)?.toDouble()}`; los `Measure` salen
de `portion` con `measure_en`, `measure_es` y `grams`.

---

## 11. Fuentes y licencias

- **Datos de los alimentos y de las medidas:** USDA, Agricultural Research Service, *FoodData
  Central* — SR Legacy (abril de 2018) y FNDDS 2021-2023. **Dominio público** (obra del gobierno
  de los EE. UU.); se puede usar en una app comercial. Conviene citar: «Fuente: USDA FoodData
  Central». La lista de cada alimento con el nombre de su registro está en
  `docs/FUENTES_ALIMENTOS.md` de AmazingCalc.
- **Nombres en español, grupos, clases del plato y la lógica:** de los autores de AmazingCalc
  (licencia MIT).
- **Valores diarios:** FDA, 21 CFR 101.9(c)(8)(iv) y (c)(9).
- **Método del plato:** Minsa (Perú), Guías Alimentarias para la Población Peruana, RM
  1353-2018/MINSA; ADA, *Plan Your Plate*; Harvard T.H. Chan, *Healthy Eating Plate*; Health
  Canada, *Eat well plate*.

Los valores son medias de referencia: cambian con la variedad, la receta y la forma de cocinar.
Todo es orientativo para adultos sanos y no reemplaza a un médico o nutricionista.
