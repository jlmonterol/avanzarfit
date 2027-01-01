import 'concepts.dart';

/// Conceptos 21 a 40 (Drop set → Método Bilbo).
const List<TrainingConcept> conceptsPart2 = [
  TrainingConcept(
    key: 'intensity_techniques',
    topic: ConceptTopic.strength,
    related: ['muscular_failure', 'rir', 'weekly_volume', 'supersets'],
    es: ConceptText(
      title: 'Drop set, Rest-pause y Myo-reps',
      aliases: ['series descendentes', 'pausa descanso', 'myoreps', 'tecnicas de intensidad', 'series avanzadas'],
      summary:
          'Técnicas avanzadas para concentrar más repeticiones estimulantes en muy poco tiempo al final de un ejercicio, reduciendo el peso o haciendo micropausas.',
      body: [
        '• Drop set (serie descendente): haces una serie hasta quedar cerca del fallo, bajas el peso enseguida un 20 %–30 % sin descansar y sacas más repeticiones.',
        '• Rest-pause y Myo-reps: haces una serie inicial exigente (activación, ej. 12–15 reps), respiras solo 15 a 20 segundos y haces miniseries de 3 a 5 repeticiones con el mismo peso hasta que ya no salgan.',
        'Son muy útiles cuando tienes poco tiempo, sobre todo en máquinas, poleas, mancuernas o bandas (elevaciones laterales, curl, extensión de tríceps, prensa). No convienen en ejercicios libres complejos como peso muerto o sentadilla con barra, donde la fatiga aguda compromete la columna.',
      ],
      example:
          'En tu última serie de elevaciones laterales con mancuernas de 10 kg llegas a 12 repeticiones, las dejas y tomas de inmediato las de 7 kg para hacer 8 repeticiones más: completaste un drop set en menos de un minuto.',
      inApp:
          'Puedes registrar cada tramo del drop set o rest-pause como una serie adicional consecutiva en tu tarjeta de ejercicio y anotar "Drop set" en las notas si quieres recordarlo.',
    ),
    en: ConceptText(
      title: 'Drop sets, Rest-pause and Myo-reps',
      aliases: ['descending sets', 'rest pause', 'myoreps', 'intensity techniques'],
      summary:
          'Time-saving intensity techniques that pack extra high-effort reps onto the end of an exercise by immediately lowering load or taking brief 15-second breaths.',
      body: [
        '• Drop set: perform a set near failure, immediately reduce the weight by 20%–30% with minimal pause, and continue for extra reps.',
        '• Rest-pause / Myo-reps: complete a hard activation set (e.g. 12–15 reps), rest just 15–20 seconds, then perform short clusters of 3–5 reps with the same weight.',
        'They work best as a fast finisher on machines, cables, dumbbells or bands (lateral raises, curls, pushdowns, leg extensions)—avoid them on heavy technical free-weight squats or deadlifts where lower-back fatigue compromises safety.',
      ],
      example:
          'On your final set of lateral raises you hit 12 reps with 10 kg dumbbells, immediately grab the 7 kg pair and do 8 more reps—finishing in under a minute.',
      inApp:
          'Log each drop or mini-cluster as an immediate extra set row on the exercise card, and add a quick note on the routine item if planned.',
    ),
  ),
  TrainingConcept(
    key: 'unilateral_bilateral',
    topic: ConceptTopic.strength,
    target: ConceptAppTarget.measurements,
    related: ['body_measurements_symmetry', 'compound_isolation', 'core_stability', 'grips'],
    es: ConceptText(
      title: 'Ejercicio unilateral y bilateral',
      aliases: ['a una mano', 'a una pierna', 'desbalance muscular', 'asimetria'],
      summary:
          'Un ejercicio bilateral mueve ambos lados del cuerpo a la vez con una misma carga; uno unilateral trabaja cada brazo o pierna por separado.',
      body: [
        'En movimientos bilaterales (sentadilla con barra, press de banca, jalón con barra) puedes mover más peso absoluto y ahorrar tiempo, pero es normal que tu lado dominante empuje un poco más sin que lo notes.',
        'Incluir ejercicios unilaterales (zancada búlgara, remo a una mano, press con mancuerna o banda a un brazo, curl femoral a una pierna) evita que un lado esconda la debilidad del otro, mejora el equilibrio y exige gran trabajo estabilizador del core y la cadera.',
        'Regla práctica para corregir asimetrías: empieza siempre la serie por tu lado más débil, anota cuántas repeticiones limpias lograste y haz exactamente esa misma cantidad con el lado fuerte (aunque pudiera sacar más).',
      ],
      example:
          'En remo con mancuerna o con banda a una mano, si tu brazo izquierdo logra 10 repeticiones limpias con RIR 1, haces también 10 con el derecho; en pocas semanas ambos lados se igualan.',
      inApp:
          'En Progreso → Cuerpo → Medidas corporales, AvanzarFIT compara automáticamente tus medidas de brazo, muslo y pantorrilla izquierda frente a derecha para mostrarte si existe diferencia entre lados.',
    ),
    en: ConceptText(
      title: 'Unilateral and bilateral exercises',
      aliases: ['single arm', 'single leg', 'muscle imbalance', 'symmetry'],
      summary:
          'Bilateral movements use both limbs together on a shared load; unilateral movements train one arm or leg independently.',
      body: [
        'Bilateral lifts (barbell squats, bench press, lat pulldowns) let you move maximum total load efficiently, though a stronger side can subtly take over extra work.',
        'Adding unilateral exercises (Bulgarian split squats, single-arm rows, single-arm presses, single-leg curls) exposes and fixes left-right strength gaps while challenging hip and core stability.',
        'Golden rule for fixing imbalances: always start with your weaker side, match the exact same reps and load on your stronger side, and let the weaker limb catch up over time.',
      ],
      example:
          'If your left arm gets 10 clean single-arm rows at RIR 1, stop at 10 on your right arm too—within a few weeks both sides even out.',
      inApp:
          'In Progress → Body → Body measurements, AvanzarFIT automatically calculates left-vs-right differences for arms, thighs and calves.',
    ),
  ),
  TrainingConcept(
    key: 'compound_isolation',
    topic: ConceptTopic.strength,
    related: ['agonist_synergist', 'rest_between_sets', 'training_splits', 'weekly_volume'],
    es: ConceptText(
      title: 'Ejercicios compuestos y de aislamiento',
      aliases: ['multiarticulares', 'monoarticulares', 'ejercicios basicos', 'ejercicios accesorios'],
      summary:
          'Los compuestos mueven varias articulaciones y grupos musculares a la vez; los de aislamiento mueven una sola articulación para enfocar un músculo concreto.',
      body: [
        '• Ejercicios compuestos (multiarticulares): sentadillas, peso muerto, zancadas, press de banca, press de hombros, dominadas, fondos y remos. Son la columna vertebral de cualquier rutina porque dan el mayor retorno por tu tiempo y construyen fuerza funcional coordinada.',
        '• Ejercicios de aislamiento (monoarticulares): curl de bíceps, extensión de tríceps, elevaciones laterales, aperturas, curl femoral o elevación de talones. Permiten completar el estímulo de músculos que en los compuestos solo participaron como ayudantes, con mucha menos fatiga general.',
        'En la mayoría de sesiones conviene ubicar los compuestos al principio, cuando estás fresco y concentrado, y dejar los aislados para la segunda mitad.',
      ],
      example:
          'En un día de torso, empezar con press inclinado y remo (compuestos) trabaja pecho, espalda, hombros y brazos; cerrar con elevaciones laterales y curl de bíceps (aislamiento) remata esos grupos sin agotar tu espalda baja.',
      inApp:
          'Al ver cualquier ejercicio en AvanzarFIT notarás que los compuestos muestran un músculo en verde y varios en azul (sumando 1 serie al principal y 0,5 a los secundarios en tu volumen semanal), mientras que los aislados concentran todo en verde.',
    ),
    en: ConceptText(
      title: 'Compound and isolation exercises',
      aliases: ['multi-joint', 'single-joint', 'main lifts', 'accessory exercises'],
      summary:
          'Compound lifts move multiple joints and muscle groups together; isolation lifts move a single joint to zero in on one specific muscle.',
      body: [
        '• Compound (multi-joint) exercises: squats, deadlifts, lunges, bench and overhead presses, pull-ups, dips and rows. They deliver the highest return on your training time and build coordinated full-body strength.',
        '• Isolation (single-joint) exercises: biceps curls, triceps pushdowns, lateral raises, flyes, leg curls and calf raises. They let you directly target muscles that only assisted during compounds, with minimal systemic fatigue.',
        'Most routines work best placing demanding compound lifts first while you are fresh, followed by isolation work.',
      ],
      example:
          'Starting an upper-body session with incline presses and rows trains chest, back, shoulders and arms together; finishing with lateral raises and curls tops off side delts and biceps cleanly.',
      inApp:
          'In AvanzarFIT, compound exercises highlight one green primary muscle plus blue secondary muscles (counting 1 set for primary and 0.5 sets for secondary in weekly muscle volume), whereas isolation moves highlight just the target muscle.',
    ),
  ),
  TrainingConcept(
    key: 'emom_etot',
    topic: ConceptTopic.timerCardio,
    art: ConceptArtId.emomEtot,
    target: ConceptAppTarget.timer,
    related: ['amrap', 'death_by', 'hiit_tabata', 'rest_between_sets'],
    es: ConceptText(
      title: 'EMOM (Every Minute On the Minute) y ETOT',
      aliases: ['cada minuto en el minuto', 'every time on the time', 'bloques por minuto'],
      summary:
          'Metodología de intervalos en la que inicias una serie al comenzar cada minuto (EMOM) —o cada ventana fija de segundos en ETOT— y descansas el tiempo que sobre hasta el siguiente aviso.',
      body: [
        'Es una de las herramientas más versátiles que existen porque ordena automáticamente tu ritmo y tus descansos: si el minuto empieza y tu tarea de 8 dominadas te toma 22 segundos, tienes 38 segundos libres antes del próximo pitido.',
        'Puedes usarlo tanto para acondicionamiento metabólico como para fuerza de alta calidad (por ejemplo, 3 a 5 repeticiones explosivas cada minuto o cada 90 segundos en ETOT, acumulando gran volumen técnico sin llegar al fallo).',
        'También puedes alternar dos ejercicios en minutos pares e impares (minuto 1 empuje, minuto 2 tirón), dándole casi dos minutos de recuperación a cada grupo muscular mientras mantienes un ritmo dinámico.',
      ],
      example:
          'EMOM de 10 minutos alternando: minutos impares 10 flexiones, minutos pares 12 remos con banda. Al terminar habrás completado 50 flexiones y 60 remos con excelente postura en exactamente 10 minutos.',
      inApp:
          'En la pestaña Timer tienes tanto EMOM (ventanas de 1 minuto) como ETOT (eliges libremente ventanas de 45 s, 90 s, 2 min…), con soporte para alternar varios ejercicios ronda a ronda y avisos de voz.',
    ),
    en: ConceptText(
      title: 'EMOM (Every Minute On the Minute) and ETOT',
      aliases: ['every time on the time', 'on the minute'],
      summary:
          'An interval method where you start a set at the top of every minute (EMOM)—or every custom time window in ETOT—and rest for whatever seconds remain until the next beep.',
      body: [
        'EMOM naturally enforces disciplined pacing and rest: if 8 pull-ups take 22 seconds, you earn 38 seconds of rest before the next minute starts.',
        'It works equally well for conditioning or crisp strength/skill work (e.g. 3–5 fast reps every 60 or 90 seconds, accumulating high-quality volume well away from failure).',
        'Adding two exercises alternates them automatically on odd and even windows—giving each muscle group nearly two minutes to recover while keeping the session moving.',
      ],
      example:
          'A 10-minute alternating EMOM: odd minutes 10 push-ups, even minutes 12 band rows—delivering 50 push-ups and 60 rows with clean form in exactly 10 minutes.',
      inApp:
          'In the Timer tab you can choose EMOM or ETOT (custom window length), assign one or multiple alternating exercises, and follow visual and voice cues.',
    ),
  ),
  TrainingConcept(
    key: 'plateau',
    topic: ConceptTopic.progression,
    related: ['deload', 'double_progression', 'supercompensation_sleep', 'caloric_balance'],
    es: ConceptText(
      title: 'Estancamiento (plateau)',
      aliases: ['no subo de peso', 'meseta', 'bloqueo en progreso'],
      summary:
          'Ocurre cuando pasan varias semanas seguidas entrenando con constancia sin poder mejorar el peso, las repeticiones ni la facilidad en tus ejercicios.',
      body: [
        'Es importante no confundir la desaceleración natural con un estancamiento real: un principiante mejora casi cada sesión, mientras que alguien intermedio o avanzado puede tardar varias semanas en consolidar una repetición o 2,5 kg extra, y eso sigue siendo un gran avance.',
        'Cuando sí hay un bloqueo real durante 3 o más sesiones, revisa en orden estos cuatro factores antes de cambiar toda tu rutina:',
        '1. Recuperación y fatiga: ¿estás durmiendo menos de 7 horas o llevas dos meses entrenando al fallo sin hacer descarga?',
        '2. Energía: ¿estás en un déficit calórico muy largo donde es normal solo mantener la fuerza?',
        '3. Descanso y técnica: ¿descansas muy poco entre series o saltaste de peso demasiado rápido?',
        '4. Estímulo: a veces basta con una descarga del 10 %, cambiar a un paso de peso más pequeño o rotar a una variante cercana (de press con barra a mancuernas) para volver a avanzar.',
      ],
      example:
          'Si llevas 4 sesiones atascado en 3 × 7 con 70 kg, bajar una o dos sesiones a 62,5 kg buscando 3 × 10 controladas y dormir mejor suele romper la barrera de los 70 kg al volver.',
      inApp:
          'En Progreso por ejercicio puedes mirar la gráfica de peso, repeticiones y 1RM por trimestre o semestre para distinguir un mal día aislado de una meseta real, y apoyarte en la sugerencia automática de descarga.',
    ),
    en: ConceptText(
      title: 'Training plateau',
      aliases: ['stalled progress', 'stuck at same weight', 'strength plateau'],
      summary:
          'A stretch of several consecutive weeks where consistent training produces no improvement in weight, reps or ease of execution.',
      body: [
        'First separate a true plateau from normal intermediate pacing: beginners add reps almost every workout, whereas experienced lifters naturally take weeks to earn another rep or 2.5 kg.',
        'If a lift truly stalls for 3+ sessions, check four culprits before scrapping your whole routine:',
        '1. Fatigue and sleep: have you slept poorly or pushed near failure for two months without a deload?',
        '2. Nutrition: are you deep in a calorie deficit where maintaining strength is already a win?',
        '3. Rest and jumps: are you rushing inter-set rest or taking weight jumps that are too big?',
        '4. Stimulus: a brief 10% reset, smaller weight increments or swapping to a close variation often restarts progress immediately.',
      ],
      example:
          'Stuck at 3 × 7 with 70 kg for four workouts? Resetting to 62.5 kg for crisp 3 × 10 sets and catching up on sleep often lets you breeze past 70 kg two weeks later.',
      inApp:
          'Check Exercise Progress charts across 1-month or 3-month views to separate one flat day from a real plateau, and use AvanzarFIT’s automatic deload suggestion when a lift stalls.',
    ),
  ),
  TrainingConcept(
    key: 'muscular_failure',
    topic: ConceptTopic.strength,
    art: ConceptArtId.muscularFailure,
    related: ['technical_failure', 'rir', 'intensity_techniques', 'overtraining_fatigue'],
    es: ConceptText(
      title: 'Fallo muscular',
      aliases: ['serie al fallo', 'fallo concéntrico', 'rir 0', 'llegar al limite'],
      summary:
          'Es el instante de una serie en que tus músculos ya no pueden seguir subiendo o sosteniendo la carga para completar la repetición, por más esfuerzo que pongas.',
      body: [
        'Llegar cerca del fallo es lo que recluta todas las fibras del músculo y estimula el crecimiento, pero cruzar hasta el fallo absoluto (RIR 0) tiene un costo alto de fatiga nerviosa y muscular que alarga el tiempo de recuperación.',
        'Los estudios actuales muestran que quedarte a 1 o 2 repeticiones del fallo (RIR 1–2) produce prácticamente el mismo crecimiento muscular que llegar al fallo total, permitiendo hacer mejores series en el resto de la sesión.',
        '¿Cuándo sí tiene sentido ir al fallo? Ocasionalmente en la última serie de ejercicios seguros y estables (máquinas, poleas, bandas, curls, elevaciones laterales) para confirmar dónde está realmente tu límite. Evítalo en sentadillas libres, peso muerto o press de banca sin topes ni ayudante.',
      ],
      example:
          'En extensión de cuádriceps o curl en polea, llevar la tercera y última serie hasta que el peso ya no sube del todo es seguro y útil; hacerlo en la primera serie de sentadilla con barra arruinará tus series siguientes y pondrá en riesgo tu espalda.',
      inApp:
          'Durante un entrenamiento puedes tocar el número de cualquier serie y marcar "Al fallo" (se resalta en rojo y equivale a RIR 0), para que tu historial y tus sugerencias de progresión lo tengan en cuenta.',
      caution:
          'No busques el fallo muscular en ejercicios con barra libre sobre el pecho, cuello o espalda sin soportes de seguridad ajustados.',
    ),
    en: ConceptText(
      title: 'Muscular failure',
      aliases: ['training to failure', 'concentric failure', 'rir 0', 'all out set'],
      summary:
          'The point in a set where your working muscles physically cannot complete another repetition despite maximum effort and proper posture.',
      body: [
        'Training close to failure recruits high-threshold muscle fibers and drives growth, but pushing all the way to true failure (RIR 0) carries a steep spike in nervous-system and recovery cost.',
        'Research consistently shows that stopping 1–2 reps shy of failure (RIR 1–2) builds virtually the same muscle as going to complete failure while preserving strength for your remaining sets.',
        'Save true failure for the final set of safe, stable exercises (machines, cables, bands, curls, lateral raises)—and avoid it on free-weight barbell squats, deadlifts or unspotted bench presses.',
      ],
      example:
          'Taking your last set of cable curls or leg extensions until the weight stops moving is safe and productive; hitting failure on set one of barbell squats wrecks the rest of your workout.',
      inApp:
          'Tap any set number during a workout and mark "To failure" (highlighted in red, equal to RIR 0) so your history and progression hints account for the max effort.',
      caution:
          'Never push to muscular failure with a free barbell over your chest, neck or spine without properly set safety pins or a spotter.',
    ),
  ),
  TrainingConcept(
    key: 'technical_failure',
    topic: ConceptTopic.strength,
    art: ConceptArtId.technicalFailure,
    related: ['muscular_failure', 'rir', 'joint_vs_muscle_pain', 'rom'],
    es: ConceptText(
      title: 'Fallo técnico',
      aliases: ['perder la tecnica', 'trampear repeticiones', 'mala postura', 'cheat reps'],
      summary:
          'Es el punto de la serie en el que ya no puedes hacer otra repetición manteniendo una postura limpia y el recorrido completo, aunque todavía pudieras mover el peso haciendo trampa o rebotando.',
      body: [
        'Aparece justo antes del fallo muscular real: es cuando en una sentadilla se meten las rodillas o se dobla la espalda, cuando en un press levantas los glúteos del banco, o cuando en un curl o elevación lateral das un latigazo con la cintura.',
        'En el entrenamiento inteligente, el fallo técnico debe tratarse como el final real de la serie. Esas repeticiones extra "trampeadas" apenas suman estímulo al músculo objetivo, pero multiplican la tensión indebida sobre discos vertebrales, hombros y tendones.',
        'Además, respetar siempre el mismo estándar técnico es la única forma de saber si progresaste de verdad: hacer 10 repeticiones balanceándote no supera a 8 repeticiones estrictas de la semana pasada.',
      ],
      example:
          'En dominadas, si haces 7 subiendo la barbilla limpia sobre la barra con el cuerpo controlado y en la 8 tienes que patear al aire y estirar el cuello sin llegar, tu serie efectiva fue de 7 repeticiones (al fallo técnico).',
      inApp:
          'Anota únicamente las repeticiones que cumpliste con buena técnica: así las gráficas de Progreso y las sugerencias de AvanzarFIT reflejarán mejoras reales de fuerza.',
    ),
    en: ConceptText(
      title: 'Technical failure',
      aliases: ['form breakdown', 'cheat reps', 'losing posture'],
      summary:
          'The moment in a set where you can no longer complete another repetition with clean posture and full range of motion—even if you could heave the weight up by cheating.',
      body: [
        'Technical failure arrives right before muscular failure: knees caving or lower back rounding on a squat, hips lifting off the bench on a press, or swinging your lower back to finish a curl.',
        'Smart lifters treat technical failure as the true end of the set. Sloppy "ego reps" add minimal stimulus to the target muscle while multiplying shear stress on joints and tendons.',
        'Holding a consistent form standard also keeps your log honest: 10 swinging reps is not real progress over last week’s 8 strict reps.',
      ],
      example:
          'If you perform 7 clean pull-ups with your chin over the bar and have to kick wildly while falling short on rep 8, stop and log 7 clean reps.',
      inApp:
          'Log only clean, full-range reps so AvanzarFIT’s Progress charts and progression hints track genuine strength improvements.',
    ),
  ),
  TrainingConcept(
    key: 'movement_phases',
    topic: ConceptTopic.strength,
    art: ConceptArtId.movementPhases,
    related: ['tempo', 'rom', 'doms', 'band_variable_resistance'],
    es: ConceptText(
      title: 'Fases del movimiento (concéntrica, excéntrica e isométrica)',
      aliases: ['fase concentrica', 'fase excentrica', 'fase isometrica', 'negativas', 'estatico'],
      summary:
          'Toda repetición se compone de tres momentos: vencer la resistencia (concéntrica), frenar su retorno (excéntrica) y sostener la posición sin movimiento (isométrica).',
      body: [
        '• Fase concéntrica (positiva): el músculo se acorta al vencer el peso (subir en una dominada, empujar en un press, levantarse en una sentadilla). Conviene hacerla con intención firme.',
        '• Fase excéntrica (negativa): el músculo se alarga bajo tensión mientras frena la bajada del peso. Eres más fuerte en esta fase que en la subida, y controlarla (2–3 segundos) es clave para ganar masa muscular, fortalecer tendones o aprender movimientos difíciles como tu primera dominada haciendo "negativas".',
        '• Fase isométrica (estática): el músculo genera fuerza sin cambiar de longitud. Puede ser una pausa de 1 segundo en mitad de una repetición o el ejercicio completo medido por tiempo (plancha, L-sit, pino o sentadilla en pared).',
      ],
      example:
          'En una dominada: subir hasta pasar la barra es la fase concéntrica, sostenerte 1 segundo arriba es isométrica y bajar despacio en 3 segundos hasta estirar los brazos es la fase excéntrica.',
      inApp:
          'AvanzarFIT soporta ejercicios dinámicos por repeticiones y ejercicios isométricos medidos por "Tiempo sostenido" (segundos), sugiriendo progresar +5 s por sesión en tus isométricos.',
    ),
    en: ConceptText(
      title: 'Movement phases (concentric, eccentric and isometric)',
      aliases: ['concentric phase', 'eccentric phase', 'isometric hold', 'negatives'],
      summary:
          'Every exercise combines three muscular actions: lifting against resistance (concentric), controlling the return (eccentric) and holding still under tension (isometric).',
      body: [
        '• Concentric (lifting / positive): the muscle shortens to overcome load—pulling up to the bar, pressing overhead, standing up from a squat. Perform it forcefully under control.',
        '• Eccentric (lowering / negative): the muscle lengthens while braking the load. Muscles are stronger eccentrically, and controlling this 2–3 second descent drives hypertrophy, tendon resilience and skill progressions like negative pull-ups.',
        '• Isometric (static hold): generating tension without joint movement—either a 1-second pause inside a rep or a full timed hold like a plank, L-sit or wall sit.',
      ],
      example:
          'On a pull-up: pulling your chin over the bar is concentric, pausing 1 second at the top is isometric, and lowering smoothly over 3 seconds is eccentric.',
      inApp:
          'AvanzarFIT supports both rep-based lifts and isometric "Hold time" exercises measured in seconds—automatically suggesting +5 s progressions on timed holds.',
    ),
  ),
  TrainingConcept(
    key: 'training_frequency',
    topic: ConceptTopic.progression,
    related: ['weekly_volume', 'training_splits', 'supercompensation_sleep', 'rest_between_sets'],
    es: ConceptText(
      title: 'Frecuencia de entrenamiento',
      aliases: ['frecuencia 2', 'veces por semana', 'reparto semanal'],
      summary:
          'Es cuántas veces por semana entrenas un mismo grupo muscular (por ejemplo, trabajar pecho o piernas 1, 2 o 3 días en la semana).',
      body: [
        'Lo que más determina tus ganancias es el volumen semanal de series de calidad, pero la frecuencia es la herramienta que te permite hacer esas series con mayor frescura.',
        'Si haces 16 series de piernas todas el lunes (frecuencia 1), a partir de la octava serie ya estás tan agotado que las últimas rinden poco y te dejan adolorido cuatro días. Si repartes esas mismas 16 series en 8 el lunes y 8 el jueves (frecuencia 2), cada serie se mueve con más peso, mejor técnica y menos fatiga excesiva.',
        'Para la mayoría de grupos musculares, una frecuencia de 2 veces por semana (o 3 en rutinas Full Body con pocas series por día) suele ser el punto más cómodo y productivo.',
      ],
      example:
          'Hacer 6 series de espalda el martes y 6 series el viernes (12 en total, frecuencia 2) suele permitir mejores marcas en dominadas y remos que intentar hacer las 12 juntas en un solo día.',
      inApp:
          'En Rutinas → Calendario y en Progreso → Series semanales por músculo puedes comprobar cómo queda repartido tu trabajo real de cada grupo a lo largo de la semana.',
    ),
    en: ConceptText(
      title: 'Training frequency',
      aliases: ['twice a week', 'muscle frequency', 'weekly frequency'],
      summary:
          'How many times per week a given muscle group is trained (for example, hitting chest or legs once, twice or three times weekly).',
      body: [
        'Total weekly quality volume drives most of your gains, while frequency determines how fresh you are when performing those sets.',
        'Cramming 16 leg sets into Monday alone (frequency 1) means the second half of the workout suffers from heavy fatigue. Splitting those same 16 sets into 8 on Monday and 8 on Thursday (frequency 2) lets you lift heavier with cleaner form on every set.',
        'For most lifters and muscle groups, hitting each muscle 2 times per week (or 3 times in lower-volume Full Body plans) hits the sweet spot.',
      ],
      example:
          'Doing 6 back sets on Tuesday and 6 on Friday (12 total, frequency 2) typically produces stronger pull-ups and rows than doing all 12 back-to-back in one session.',
      inApp:
          'Use the Routines Calendar and Progress → Weekly sets by muscle group to see how evenly your work is spread across the week.',
    ),
  ),
  TrainingConcept(
    key: 'strength_hypertrophy_endurance',
    topic: ConceptTopic.strength,
    art: ConceptArtId.strengthHypertrophyEndurance,
    related: ['one_rm', 'rir', 'weekly_volume', 'rest_between_sets'],
    es: ConceptText(
      title: 'Fuerza máxima, hipertrofia y resistencia muscular',
      aliases: ['ganar masa muscular', 'ganar fuerza', 'rangos de repeticiones', 'hipertrofia sarcoplasmatica'],
      summary:
          'Son las tres adaptaciones principales del entrenamiento contra resistencia; aunque se solapan entre sí, cada una responde mejor a ciertos rangos de peso y repeticiones.',
      body: [
        '• Fuerza máxima (capacidad de mover cargas altas, común entre 1 y 6 repeticiones con 80 %–95 % del 1RM y descansos largos): enseña a tu sistema nervioso a coordinar y reclutar fibras con máxima eficiencia.',
        '• Hipertrofia (aumento del tamaño de las fibras musculares): hoy sabemos que ocurre en un abanico amplio —desde unas 5 hasta 25–30 repeticiones— siempre que la serie termine cerca del fallo (RIR 1–3). Sin embargo, el rango de 6 a 15 repeticiones suele ser el más práctico porque estimula al máximo sin machacar las articulaciones ni eternizar la serie.',
        '• Resistencia muscular (sostener esfuerzos repetidos, 15 a 30+ repeticiones o circuitos): mejora la tolerancia a la fatiga local y la capilarización del músculo.',
        'No son compartimentos aislados: hacerte más fuerte a medianas repeticiones con buena alimentación es el camino más directo para ganar músculo.',
      ],
      example:
          'Combinar un básico a 5–8 repeticiones al inicio de la sesión (fuerza + hipertrofia) seguido de ejercicios complementarios a 10–15 repeticiones (hipertrofia cómoda para las articulaciones) aprovecha lo mejor de ambos mundos.',
      inApp:
          'Al editar cada ejercicio de tu rutina puedes definir su rango objetivo (ej. 4 × 5–6 para fuerza o 3 × 10–15 para hipertrofia) y elegir tu propósito general en tu Perfil.',
    ),
    en: ConceptText(
      title: 'Maximal strength, hypertrophy and muscular endurance',
      aliases: ['muscle growth', 'rep ranges', 'strength vs hypertrophy'],
      summary:
          'The three main adaptations to resistance training; while they overlap significantly, each responds best to specific load and rep zones.',
      body: [
        '• Maximal strength (1–6 reps at ~80%–95% 1RM with full rest): trains both muscle tissue and your nervous system’s ability to recruit force efficiently.',
        '• Hypertrophy (muscle size growth): occurs across a wide spectrum—roughly 5 to 25+ reps—as long as sets finish close to failure (RIR 1–3). In practice, 6–15 reps is usually the most comfortable sweet spot between joint load and cardiovascular fatigue.',
        '• Muscular endurance (15–30+ reps or timed circuits): builds local fatigue resistance and work capacity.',
        'They reinforce each other: getting stronger over time in moderate rep ranges with solid nutrition is the most reliable driver of muscle growth.',
      ],
      example:
          'Opening a workout with a compound lift for 5–8 reps and following up with accessory exercises for 10–15 reps blends strength and hypertrophy seamlessly.',
      inApp:
          'Set custom target rep ranges on every item in your Routine (e.g. 5–6 or 10–15) and align them with your overall goal in Profile.',
    ),
  ),
  TrainingConcept(
    key: 'glycogen',
    topic: ConceptTopic.nutritionBody,
    related: ['macronutrients', 'hydration_electrolytes', 'caloric_balance', 'creatine'],
    es: ConceptText(
      title: 'Glucógeno muscular',
      aliases: ['reservas de energia', 'carbohidratos en el musculo', 'retencion de agua', 'peso en bascula'],
      summary:
          'Es la forma en que tu cuerpo almacena los carbohidratos dentro de los músculos y el hígado para usarlos como combustible rápido durante series intensas, sprints y cardio exigente.',
      body: [
        'Cuando entrenas pesas, calistenia intensa, HIIT o series de carrera y natación, el glucógeno muscular es tu gasolina principal. Llegar con reservas muy vacías suele hacer que te sientas "desinflado" y pierdas repeticiones a mitad del entrenamiento.',
        'Un dato clave para no asustarse con la báscula: cada gramo de glucógeno se almacena en el músculo unido a unos 3 gramos de agua. Por eso, cuando empiezas un déficit o bajas carbohidratos puedes perder 1 a 2 kg en pocos días (es glucógeno + agua, no grasa pura), y tras una comida abundante en carbohidratos puedes pesar 1 kg más al día siguiente sin haber engordado.',
        'Ese agua dentro del músculo no es "retención mala": da volumen firme al músculo y favorece su rendimiento.',
      ],
      example:
          'Si el domingo cenas pasta o arroz abundante y el lunes pesas 800 g más pero en el gimnasio sientes mucha fuerza y mejores repeticiones, simplemente recargaste glucógeno e hidratación intracelular.',
      inApp:
          'Por eso en Progreso → Peso corporal conviene mirar la tendencia de varias semanas en la gráfica en lugar de preocuparse por subidas o bajadas bruscas de un día a otro.',
    ),
    en: ConceptText(
      title: 'Muscle glycogen',
      aliases: ['carb stores', 'muscle fuel', 'scale weight fluctuations', 'water weight'],
      summary:
          'The stored form of carbohydrates inside your muscles and liver, serving as your primary high-octane fuel for hard sets, sprints and intense cardio.',
      body: [
        'Lifting weights, tough calisthenics, HIIT and fast pool or track intervals all rely heavily on muscle glycogen. Training with depleted stores often makes muscles feel flat and cuts reps short.',
        'Understanding glycogen also takes the stress out of daily scale swings: every gram of stored glycogen binds roughly 3 grams of water inside the muscle. Cutting carbs can drop 1–2 kg of water in days, while a carb-rich meal can bump scale weight up 1 kg overnight without any actual fat gain.',
        'Intramuscular water is beneficial—it keeps muscles full, hydrated and ready to perform.',
      ],
      example:
          'Weighing 0.8 kg more on Monday after a pasta dinner—followed by a great, energetic lifting session—simply reflects topped-up muscle glycogen and water.',
      inApp:
          'Use Progress → Body weight charts to follow multi-week trends rather than reacting to normal day-to-day glycogen and water fluctuations.',
    ),
  ),
  TrainingConcept(
    key: 'hydration_electrolytes',
    topic: ConceptTopic.nutritionBody,
    related: ['glycogen', 'creatine', 'micronutrients', 'pacing_zones'],
    es: ConceptText(
      title: 'Hidratación y electrolitos',
      aliases: ['agua', 'sales minerales', 'sodio potasio magnesio', 'deshidratacion', 'calambres'],
      summary:
          'Mantener el equilibrio de agua y minerales (sodio, potasio, magnesio) es indispensable para contraer los músculos, regular la temperatura y sostener la fuerza.',
      body: [
        'Perder apenas un 2 % de tu peso corporal por sudor (por ejemplo, 1,4 kg en alguien de 70 kg entrenando en clima cálido) ya reduce de forma medible tu fuerza, tu resistencia aeróbica y tu coordinación, haciendo que el mismo peso se sienta mucho más pesado.',
        'Para sesiones normales de hasta una hora en clima templado, tomar agua antes, a pequeños sorbos durante y después de entrenar —junto con una alimentación normal— suele bastar. Una guía sencilla y confiable es el color de la orina: amarillo claro indica buena hidratación; oscuro pide beber más agua.',
        'En entrenamientos largos (más de 60–90 minutos) o con mucha sudoración y calor, reponer también electrolitos (especialmente sodio y potasio, presentes en sales de hidratación o alimentos reales) previene mareos, bajones de rendimiento y calambres.',
      ],
      example:
          'Si entrenas al mediodía en clima caluroso y llegas ya con sed, beber solo al final no alcanza: empezar bien hidratado desde un par de horas antes marca una diferencia inmediata en tus series.',
      inApp:
          'En Herramientas → Nutrición puedes revisar cuánto potasio, magnesio, calcio y sodio aportan tus alimentos diarios dentro de la tabla de minerales del plato.',
    ),
    en: ConceptText(
      title: 'Hydration and electrolytes',
      aliases: ['water intake', 'sodium potassium magnesium', 'dehydration', 'cramps'],
      summary:
          'Maintaining fluid and mineral balance (sodium, potassium, magnesium) is essential for muscle contraction, temperature control and sustained strength.',
      body: [
        'Losing just 2% of body weight through sweat measurably reduces strength, endurance and focus, making familiar weights feel noticeably heavier.',
        'For standard workouts up to an hour in moderate temperatures, drinking water throughout the day and sipping during training is plenty. Pale-straw urine color is a simple, reliable sign of good hydration.',
        'During long sessions (60–90+ minutes) or heavy sweating in hot weather, replacing electrolytes—especially sodium and potassium—helps maintain blood volume and prevent fatigue or cramping.',
      ],
      example:
          'Starting a warm afternoon session already thirsty hurts performance from set one; arriving hydrated and sipping steadily keeps output strong.',
      inApp:
          'In Tools → Nutrition you can inspect the exact potassium, magnesium, calcium and sodium content of your meals under the minerals breakdown.',
    ),
  ),
  TrainingConcept(
    key: 'hiit_tabata',
    topic: ConceptTopic.timerCardio,
    art: ConceptArtId.hiitTabata,
    target: ConceptAppTarget.timer,
    related: ['emom_etot', 'amrap', 'rpe', 'pacing_zones'],
    es: ConceptText(
      title: 'HIIT y Tabata',
      aliases: ['entrenamiento intervalico de alta intensidad', '20 10', 'intervalos intensos'],
      summary:
          'El HIIT alterna ráfagas cortas de esfuerzo muy intenso con pausas breves de recuperación; el Tabata es su protocolo más famoso (8 rondas de 20 s de trabajo intenso por 10 s de descanso, en 4 minutos).',
      body: [
        'Su objetivo es estimular con fuerza el sistema cardiovascular y el consumo máximo de oxígeno (VO₂ máx) en mucho menos tiempo que un cardio continuo largo.',
        'Para que sea un verdadero HIIT, los tramos de trabajo deben ser realmente exigentes y cortos (entre 15 y 60 segundos), eligiendo movimientos seguros donde no pierdas la postura con el cansancio (bicicleta estática, remo, sprints en cuesta, cuerda, burpees o saltos controlados).',
        'Por su alta demanda, 1 o 2 sesiones de HIIT por semana son suficientes como complemento de tu entrenamiento de fuerza o de tus rodajes suaves en Zona 2.',
      ],
      example:
          'Un Tabata en bicicleta estática o saltando la cuerda: calientas 5 minutos suave, haces 8 bloques de 20 s rápidos + 10 s de pausa (4 minutos intensos en total) y enfrias 3 minutos suave.',
      inApp:
          'En la pestaña Timer elige Tabata HIIT: ya viene listo con 20 s / 10 s × 8 rondas (o puedes personalizar trabajo, descanso, rondas, ciclos y colores de alta visibilidad con avisos de voz).',
    ),
    en: ConceptText(
      title: 'HIIT and Tabata',
      aliases: ['high intensity interval training', '20/10 intervals', 'sprint intervals'],
      summary:
          'HIIT alternates short bursts of very high effort with brief recovery periods; Tabata is its classic 4-minute protocol (8 rounds of 20 s hard work and 10 s rest).',
      body: [
        'HIIT strongly challenges cardiovascular capacity and VO₂ max in a fraction of the time of steady cardio.',
        'True HIIT relies on genuinely hard 15–60 second efforts using movements that stay safe under fatigue—such as stationary bike sprints, rowing erg, jump rope, sled pushes or bodyweight conditioning.',
        'Because recovery demand is high, 1–2 HIIT sessions per week complement strength training and easy Zone 2 cardio far better than doing HIIT every day.',
      ],
      example:
          'After a 5-minute easy warm-up on a stationary bike, perform 8 rounds of 20 s hard pedaling with 10 s easy coasting (4 intense minutes), followed by a 3-minute cool-down.',
      inApp:
          'Pick Tabata HIIT in the Timer tab—preloaded with 20 s / 10 s × 8 rounds and fully customizable with cycles, high-visibility color schemes and voice countdowns.',
    ),
  ),
  TrainingConcept(
    key: 'bmi_ffmi',
    topic: ConceptTopic.nutritionBody,
    art: ConceptArtId.bmiFfmi,
    target: ConceptAppTarget.body,
    related: ['muscle_fat_composition', 'body_measurements_symmetry', 'body_recomposition', 'caloric_balance'],
    es: ConceptText(
      title: 'IMC e IMLG / FFMI',
      aliases: ['indice de masa corporal', 'bmi', 'indice de masa libre de grasa', 'fat free mass index'],
      summary:
          'El IMC relaciona peso y estatura total, mientras que el IMLG (FFMI) mide cuánta masa libre de grasa tienes en relación con tu estatura, separando músculo de grasa.',
      body: [
        '• IMC (peso en kg / estatura en m²): útil como referencia poblacional rápida, pero tiene una limitación enorme en personas que entrenan fuerza: no sabe si pesas más por tener grasa acumulada o por haber ganado masa muscular.',
        '• IMLG / FFMI (masa sin grasa en kg / estatura en m²): al descontar primero tu porcentaje de grasa corporal, evalúa específicamente tu desarrollo muscular. Valores alrededor de 17–20 kg/m² en hombres y 14,5–17 kg/m² en mujeres son habituales; cifras superiores reflejan una masa muscular destacada.',
        'Por eso nunca conviene mirar el IMC aislado: al leer juntos IMC + % de grasa corporal + IMLG + perímetro de cintura obtienes un diagnóstico honesto y completo.',
      ],
      example:
          'Dos hombres de 1,75 m y 82 kg tienen exactamente el mismo IMC de 26,8 ("sobrepeso" en la tabla clásica). Pero si uno tiene 28 % de grasa y el otro 13 % de grasa con un IMLG de 23,3, el segundo está en excelente forma atlética.',
      inApp:
          'En Progreso → Cuerpo, cuando registras tu peso y % de grasa (con tu estatura en el Perfil), AvanzarFIT calcula y explica juntos tu IMC, tu nivel de grasa por edad/sexo y tu IMLG.',
    ),
    en: ConceptText(
      title: 'BMI and FFMI (Fat-free mass index)',
      aliases: ['body mass index', 'imlg', 'lean mass index'],
      summary:
          'BMI compares total body weight to height, whereas FFMI measures how much fat-free mass you carry relative to height—separating muscle from body fat.',
      body: [
        '• BMI (weight in kg / height in m²): a quick general screening number, but blind to body composition—it cannot tell whether extra weight comes from body fat or hard-earned muscle.',
        '• FFMI (fat-free mass in kg / height in m²): once body-fat percentage is factored out, FFMI specifically reflects muscular development (typical ranges sit around 16.7–19.8 kg/m² for men and 14.6–16.8 kg/m² for women, with higher scores indicating substantial muscle mass).',
        'Reading BMI, body-fat percentage, FFMI and waist circumference together gives the true picture.',
      ],
      example:
          'Two 1.75 m lifters weighing 82 kg share the exact same BMI of 26.8 ("overweight" on standard charts), yet one at 13% body fat has an athletic FFMI of 23.3.',
      inApp:
          'In Progress → Body, logging weight and body-fat percentage alongside your Profile height lets AvanzarFIT display and interpret BMI, age-adjusted body fat and FFMI side by side.',
    ),
  ),
  TrainingConcept(
    key: 'weighted_assisted_calisthenics',
    topic: ConceptTopic.strength,
    related: ['progressive_overload', 'double_progression', 'band_variable_resistance', 'one_rm'],
    es: ConceptText(
      title: 'Lastre y ejercicios asistidos',
      aliases: ['dominadas con peso', 'fondos lastrados', 'dominadas asistidas con banda', 'cinturon de lastre', 'chaleco lastrado'],
      summary:
          'Son las dos formas de graduar con precisión la carga cuando entrenas con tu propio peso corporal: restar peso con ayuda (asistido) o sumar peso extra (lastre).',
      body: [
        'En máquinas o barras eliges desde 5 kg hasta 200 kg, pero en calistenia tu cuerpo pesa completo desde el primer día. La asistencia y el lastre convierten cualquier ejercicio corporal en uno totalmente escalable:',
        '• Ejercicios asistidos (para lograr tus primeras repeticiones o series limpias): usar una banda elástica cerrada bajo el pie o la rodilla en dominadas y fondos, apoyar rodillas en flexiones o usar la máquina asistida del gimnasio. A medida que progresas pasas a una banda más delgada hasta hacerlo libre.',
        '• Lastre (cuando ya dominas 10 a 15 repeticiones estrictas con tu peso): añadir carga mediante un cinturón con cadena y discos, una mancuerna entre los pies, mochila firme o chaleco lastrado (+5 kg, +10 kg…) para seguir aplicando sobrecarga progresiva.',
      ],
      example:
          'Pasar de hacer 6 dominadas con banda media → 6 con banda fina → 6 libres → 12 libres → 6 con +5 kg de lastre es una línea continua de progreso durante años en el mismo patrón.',
      inApp:
          'En los ejercicios de peso corporal AvanzarFIT muestra la casilla "+kg" (o "+lb") para anotar tu lastre opcional y suma tu peso corporal + el lastre al calcular el volumen real movido.',
    ),
    en: ConceptText(
      title: 'Weighted and assisted bodyweight training',
      aliases: ['added weight', 'dip belt', 'weighted vest', 'band assisted pull ups'],
      summary:
          'The two ways to scale bodyweight exercises smoothly: subtracting load with assistance when building up, or adding external weight once bodyweight becomes easy.',
      body: [
        'Unlike dumbbells where you can pick any weight, bodyweight lifts start with your entire mass. Assistance and added weight make calisthenics infinitely scalable:',
        '• Assisted variations: looping a resistance band under your foot or knee for pull-ups and dips, elevating hands on push-ups or using an assisted machine. Progress by moving to lighter bands until you perform strict unassisted reps.',
        '• Weighted calisthenics: once you own 10–15 strict bodyweight reps, adding load with a dip belt, weighted vest or dumbbell (+5 kg, +10 kg…) lets you keep applying progressive overload.',
      ],
      example:
          'Progressing from 6 pull-ups with a medium band → 6 with a light band → 6 strict bodyweight → 12 strict → 6 with +5 kg builds years of continuous back strength.',
      inApp:
          'Bodyweight exercises display a "+kg" (or "+lb") column for optional added weight, and AvanzarFIT automatically combines your body weight plus added load when computing training volume.',
    ),
  ),
  TrainingConcept(
    key: 'macronutrients',
    topic: ConceptTopic.nutritionBody,
    target: ConceptAppTarget.nutrition,
    related: ['caloric_balance', 'healthy_plate', 'protein_powder', 'glycogen'],
    es: ConceptText(
      title: 'Macronutrientes (proteína, carbohidratos y grasas)',
      aliases: ['macros', 'proteinas', 'hidratos de carbono', 'lipidos', 'calorias por gramo'],
      summary:
          'Son los tres grandes nutrientes que aportan energía (calorías) y materiales de construcción al organismo; cada uno cumple una tarea insustituible cuando entrenas.',
      body: [
        '• Proteínas (4 kcal por gramo): son los "ladrillos" que reparan y construyen músculo, tendones, enzimas y defensas. Para quien entrena fuerza o cardio exigente, apuntar entre 1,6 y 2,2 g por kg de peso al día (un poco más en definición) optimiza la recuperación y la saciedad.',
        '• Carbohidratos (4 kcal por gramo): son la fuente de energía preferida para entrenar intenso porque recargan el glucógeno muscular, además de aportar fibra y micronutrientes en frutas, verduras, tubérculos, cereales integrales y legumbres.',
        '• Grasas saludables (9 kcal por gramo): esenciales para producir hormonas, absorber vitaminas (A, D, E y K), proteger órganos y cuidar el cerebro (aguacate, aceite de oliva, huevos, frutos secos, pescados azules). No conviene bajarlas a cero.',
      ],
      example:
          'Un almuerzo con pechuga o pescado (proteína), arroz o papa (carbohidrato), ensalada variada con aguacate o aceite de oliva (fibra, micronutrientes y grasa saludable) cubre los tres macronutrientes en equilibrio.',
      inApp:
          'Calcula tu meta diaria en Herramientas → Calorías y proteína y arma tus comidas con porciones caseras reales en Herramientas → Nutrición para ver al instante calorías y gramos de cada macro.',
    ),
    en: ConceptText(
      title: 'Macronutrients (protein, carbohydrates and fats)',
      aliases: ['macros', 'protein carbs fat', 'calories per gram'],
      summary:
          'The three major nutrients that supply dietary energy and building blocks—each playing a distinct, irreplaceable role in training and health.',
      body: [
        '• Protein (4 kcal/g): supplies amino acids to repair and build muscle, tendons and enzymes. Active lifters typically thrive around 1.6–2.2 g per kg of body weight daily (and slightly higher during fat loss for muscle retention and satiety).',
        '• Carbohydrates (4 kcal/g): refill muscle glycogen to power hard sets, sprints and endurance work, while whole sources (fruit, tubers, oats, rice, legumes, vegetables) provide fiber and key micronutrients.',
        '• Dietary fats (9 kcal/g): vital for hormone production, cell membranes and absorbing fat-soluble vitamins A, D, E and K (olive oil, avocado, eggs, nuts, fatty fish).',
      ],
      example:
          'A meal of chicken or fish (protein), rice or potatoes (carbs) and mixed vegetables with olive oil or avocado (micronutrients, fiber and healthy fats) covers all three cleanly.',
      inApp:
          'Estimate your daily targets in Tools → Calories and protein, then build meals using household portions in Tools → Nutrition to see exact macro totals.',
    ),
  ),
  TrainingConcept(
    key: 'muscle_fat_composition',
    topic: ConceptTopic.nutritionBody,
    target: ConceptAppTarget.body,
    related: ['bmi_ffmi', 'body_recomposition', 'body_measurements_symmetry', 'glycogen'],
    es: ConceptText(
      title: 'Masa muscular, masa esquelética y grasa corporal (%)',
      aliases: ['porcentaje de grasa', 'composicion corporal', 'bioimpedancia', 'masa magra', 'bascula inteligente'],
      summary:
          'Desglosan de qué está hecho tu peso en la báscula: cuánta proporción corresponde a tejido graso de reserva y cuánta a músculo y estructura ósea.',
      body: [
        '• Grasa corporal (%): incluye la grasa esencial para vivir y las reservas de energía. Los rangos saludables cambian según el sexo y la edad (las mujeres necesitan fisiológicamente un porcentaje mayor de grasa esencial que los hombres para su salud hormonal).',
        '• Masa libre de grasa / muscular / esquelética: abarca tus músculos esqueléticos (los que entrenas y dan fuerza), huesos, órganos y agua intracelular.',
        'Si usas una báscula de bioimpedancia en casa, ten presente que estima estos valores pasando una pequeña corriente cuyo resultado varía bastante según cuánta agua hayas bebido o si acabas de entrenar. Por eso el secreto para que sea útil es pesarte siempre en las mismas condiciones: por la mañana, en ayunas y después de ir al baño, mirando la tendencia mensual.',
      ],
      example:
          'Si en tres meses pasas de 78 kg con 22 % de grasa a 77 kg con 18 % de grasa, aunque la báscula solo bajó 1 kg, en realidad perdiste más de 3 kg de grasa y ganaste más de 2 kg de masa magra.',
      inApp:
          'Al registrar tu peso en Perfil o en Progreso → Cuerpo puedes anotar opcionalmente masa muscular, % de grasa y masa esquelética para ver sus gráficas separadas en el tiempo.',
    ),
    en: ConceptText(
      title: 'Muscle mass, skeletal mass and body fat (%)',
      aliases: ['body fat percentage', 'body composition', 'bioimpedance scale', 'lean mass'],
      summary:
          'Break down what your total scale weight is actually made of—separating stored fat tissue from skeletal muscle and bone.',
      body: [
        '• Body fat (%): includes essential fat plus energy reserves. Healthy ranges depend on sex and age (women naturally carry higher essential body fat than men for normal hormonal function).',
        '• Muscle and skeletal mass: tracks your contractile muscle tissue and structural bone mass alongside intracellular water.',
        'Home bioimpedance scales estimate these numbers via electrical resistance, which shifts with hydration and recent meals. For reliable tracking, always weigh under identical conditions—first thing in the morning after using the bathroom—and watch multi-week trends.',
      ],
      example:
          'Moving from 78 kg at 22% body fat to 77 kg at 18% body fat over three months looks like just 1 kg on a plain scale, yet represents ~3.3 kg of fat lost and over 2 kg of lean mass gained.',
      inApp:
          'Whenever you log body weight in Profile or Progress → Body, you can optionally record muscle mass, body-fat % and skeletal mass to chart each trend separately.',
    ),
  ),
  TrainingConcept(
    key: 'body_measurements_symmetry',
    topic: ConceptTopic.nutritionBody,
    target: ConceptAppTarget.measurements,
    related: ['body_recomposition', 'bmi_ffmi', 'unilateral_bilateral', 'muscle_fat_composition'],
    es: ConceptText(
      title: 'Medidas corporales (perímetros) y simetría',
      aliases: ['cinta metrica', 'contorno de cintura', 'perimetro de brazo', 'medidas antropometricas'],
      summary:
          'Medir con una cinta métrica contornos clave (cintura, cadera, pecho, cuello, brazos, muslos y pantorrillas) revela cambios reales que la báscula muchas veces esconde.',
      body: [
        'El perímetro de cintura es uno de los indicadores más fieles y sencillos de pérdida de grasa visceral y salud metabólica: si tu cintura baja centímetros mientras tus brazos, pecho o piernas se mantienen o crecen, tu composición corporal está mejorando aunque peses igual.',
        'Para que las medidas sean comparables entre un mes y otro, mide siempre en el mismo punto anatómico (por ejemplo, cintura a la altura del ombligo sin meter el abdomen; brazos y muslos en su parte más gruesa), a la misma hora del día y ajustando la cinta sobre la piel sin apretarla.',
        'No hace falta medirse todos los días: hacerlo cada 2 a 4 semanas, acompañado de fotos de progreso de frente y de perfil con la misma luz, muestra el avance con total claridad.',
      ],
      example:
          'En 8 semanas de recomposición tu peso sigue en 74 kg, pero tu cintura bajó de 86 cm a 82 cm y tus brazos subieron de 34 cm a 35 cm: la cinta confirma un progreso excelente.',
      inApp:
          'En Progreso → Cuerpo → Medidas corporales tienes una silueta interactiva con indicaciones exactas de cómo medir cada zona, gráficas de evolución, diferencia izquierda/derecha y comparador de Fotos en Perfil.',
    ),
    en: ConceptText(
      title: 'Body measurements (circumferences) and symmetry',
      aliases: ['tape measure', 'waist circumference', 'arm size', 'girth measurements'],
      summary:
          'Tracking key body circumferences with a simple tape measure (waist, hips, chest, neck, arms, thighs and calves) captures real physique changes the scale often misses.',
      body: [
        'Waist circumference is one of the clearest markers of fat loss and metabolic health: if your waist shrinks while chest, limbs and strength hold steady or climb, body composition is improving even at the exact same body weight.',
        'Consistency is everything: measure at the exact same anatomical landmark each time (e.g. waist at navel level after exhaling normally, limbs at their thickest point), snug against the skin without indenting it.',
        'Checking measurements every 2–4 weeks—paired with front and side progress photos in consistent lighting—gives clear, motivating feedback.',
      ],
      example:
          'Holding steady at 74 kg over eight weeks while your waist drops from 86 cm to 82 cm and your arms grow from 34 cm to 35 cm proves unmistakable progress.',
      inApp:
          'Open Progress → Body → Body measurements for an interactive body silhouette with step-by-step measuring cues, history charts and left-vs-right comparisons, plus side-by-side Progress Photos in Profile.',
    ),
  ),
  TrainingConcept(
    key: 'bmr_tdee',
    topic: ConceptTopic.nutritionBody,
    target: ConceptAppTarget.energy,
    related: ['caloric_balance', 'neat', 'macronutrients', 'muscle_fat_composition'],
    es: ConceptText(
      title: 'Metabolismo basal (TMB) y gasto diario total (GET / TDEE)',
      aliases: ['tasa metabolica basal', 'bmr', 'tdee', 'calorias de mantenimiento', 'mifflin st jeor', 'katch mcardle'],
      summary:
          'La TMB es la energía mínima que tu cuerpo consume al día en reposo absoluto para mantenerte vivo; el GET (o TDEE) es tu gasto real completo sumando tu actividad diaria y tus entrenamientos.',
      body: [
        '• TMB / BMR (Tasa Metabólica Basal): representa entre el 60 % y el 70 % de lo que quemas en el día (latido cardíaco, respiración, cerebro, temperatura y mantenimiento de órganos y músculos). Nunca debes hacer dietas que coman de forma crónica muy por debajo de tu TMB.',
        '• GET / TDEE (Gasto Energético Total Diario): suma tu TMB + el gasto por digerir alimentos + tu movimiento cotidiano (NEAT) + el ejercicio. Se estima multiplicando la TMB por tu factor de actividad (de 1,2 en vida sedentaria hasta 1,9 en trabajo físico intenso y entrenamiento diario).',
        'Fórmulas como Mifflin-St Jeor son muy confiables para la población general, y Katch-McArdle resulta especialmente útil cuando conoces con buen criterio tu porcentaje de grasa corporal.',
      ],
      example:
          'Si tu TMB es de 1.650 kcal/día (lo que gastarías acostado todo el día) y entrenas fuerza 4 veces por semana con actividad moderada (factor 1,55), tu GET/TDEE ronda las 2.550 kcal/día.',
      inApp:
          'En Herramientas → Calorías y proteína puedes elegir entre las fórmulas Mifflin-St Jeor, Harris-Benedict y Katch-McArdle para ver tanto tu metabolismo basal como tu gasto diario total.',
      caution:
          'Todas las ecuaciones ofrecen un punto de partida orientativo: observa cómo responde tu peso promedio tras 2 o 3 semanas y ajusta entre 100 y 200 kcal si hace falta.',
    ),
    en: ConceptText(
      title: 'Basal metabolic rate (BMR) and Total daily energy expenditure (TDEE)',
      aliases: ['tmb', 'get', 'maintenance calories', 'mifflin st jeor', 'katch mcardle'],
      summary:
          'BMR is the baseline energy your body burns at complete rest to keep vital organs running; TDEE is your full 24-hour calorie burn once daily movement and workouts are added.',
      body: [
        '• BMR (Basal Metabolic Rate): accounts for roughly 60%–70% of daily burn (brain, heart, breathing, cellular repair and lean tissue maintenance). Avoid chronic dieting far below your BMR.',
        '• TDEE (Total Daily Energy Expenditure): combines BMR + digestion energy + everyday movement (NEAT) + structured exercise, estimated by multiplying BMR by an activity factor (1.2 sedentary up to 1.9 very active).',
        'Mifflin-St Jeor is the standard general formula, while Katch-McArdle works great when you have a solid estimate of your body-fat percentage.',
      ],
      example:
          'A BMR of 1,650 kcal/day paired with moderate activity and 4 weekly workouts (1.55 factor) puts your TDEE around 2,550 kcal/day.',
      inApp:
          'Open Tools → Calories and protein to compare Mifflin-St Jeor, Harris-Benedict and Katch-McArdle estimates for both BMR and TDEE.',
      caution:
          'All calorie formulas are starting estimates—track your 2–3 week average weight trend and fine-tune by 100–200 kcal as needed.',
    ),
  ),
  TrainingConcept(
    key: 'bilbo_method',
    topic: ConceptTopic.timerCardio,
    target: ConceptAppTarget.bilbo,
    related: ['one_rm', 'progressive_overload', 'rir', 'plyometrics_power'],
    es: ConceptText(
      title: 'Método Bilbo',
      aliases: ['serie bilbo', 'jesus maria varela', 'jesus varela', 'press banca explosivo', 'altas repeticiones'],
      summary:
          'Sistema creado por Jesús María Varela para mejorar fuerza y potencia explosiva mediante una sola serie rápida de altas repeticiones (entre 15 y 50) sin llegar al fallo, subiendo un poco el peso en cada sesión.',
      body: [
        'Aunque nació en el press de banca, puede aplicarse a otros ejercicios básicos seguros. El ciclo arranca con una carga ligera —alrededor del 45 % al 50 % de tu 1RM— buscando mover cada repetición a la máxima velocidad controlada posible y parando siempre 1 o 2 repeticiones antes del fallo.',
        'En la siguiente sesión (dejando al menos 48 horas de descanso para ese músculo) subes un paso pequeño de peso (por ejemplo 2,5 kg) y vuelves a hacer una única serie explosiva. Naturalmente irán saliendo menos repeticiones a medida que la barra pesa más.',
        'El ciclo termina el día en que ya no alcanzas el mínimo fijado (normalmente 15 repeticiones). Tras ello, inicias un nuevo ciclo arrancando unos kilos por encima de donde empezaste el anterior, batiendo récords con muy poco desgaste articular.',
      ],
      example:
          'Con un 1RM de 100 kg en banca, inicias el Ciclo 1 con 50 kg y logras 34 reps explosivas; la siguiente sesión haces 52,5 kg × 31; semanas después llegas a 75 kg × 16 y en 77,5 kg sacas 14: fin del ciclo y nuevo récord estimado.',
      inApp:
          'En Herramientas → Método Bilbo puedes crear y seguir planes por ejercicio: la app sugiere tu peso de arranque, controla las 48 h de recuperación, indica qué peso toca hoy, detecta el fin de ciclo y grafica tu evolución.',
    ),
    en: ConceptText(
      title: 'Bilbo method',
      aliases: ['bilbo set', 'jesus maria varela', 'jesus varela', 'explosive high rep bench'],
      summary:
          'A strength and power progression method created by Jesús María Varela built around one fast, explosive set of 15–50 reps stopped shy of failure, adding a small weight step every session.',
      body: [
        'Originally famous for the bench press, a Bilbo cycle starts around 50% of your 1RM. You perform a single explosive set at crisp speed, stopping 1–2 reps before failure, followed by normal accessory work.',
        'After at least 48 hours of recovery for that muscle, you add a small increment (e.g. 2.5 kg) next session and perform one explosive set again. Reps gradually trend down as the bar gets heavier across weeks.',
        'When your reps finally dip below the cycle minimum (typically 15 reps), the cycle ends—and you start Cycle 2 slightly heavier than Cycle 1, building impressive strength with low joint strain.',
      ],
      example:
          'With a 100 kg bench 1RM, Cycle 1 starts at 50 kg × 34 fast reps, then 52.5 kg × 31… reaching 75 kg × 16 before hitting 77.5 kg × 14 to close the cycle.',
      inApp:
          'Tools → Bilbo method manages the whole plan: suggesting starting load, checking the 48-hour rest window, telling you today’s target weight and tracking cycle records.',
    ),
  ),
];
