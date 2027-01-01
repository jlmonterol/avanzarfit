import 'concepts.dart';

/// Conceptos 1 a 20 (1RM → DOMS).
const List<TrainingConcept> conceptsPart1 = [
  TrainingConcept(
    key: 'one_rm',
    topic: ConceptTopic.strength,
    art: ConceptArtId.oneRm,
    target: ConceptAppTarget.oneRm,
    related: ['strength_hypertrophy_endurance', 'rir', 'progressive_overload', 'bilbo_method'],
    es: ConceptText(
      title: '1RM (Repetición máxima)',
      aliases: ['rm', 'una repeticion maxima', 'one rep max', 'peso maximo', 'epley'],
      summary:
          'Es el mayor peso que puedes levantar una sola vez con técnica completa y segura en un ejercicio determinado.',
      body: [
        'Conocer tu 1RM sirve como brújula para elegir cargas según lo que busques: trabajar cerca del 85 %–95 % de tu 1RM prioriza la fuerza máxima, moverte entre el 65 % y el 85 % es muy práctico para hipertrofia, y cargas menores permiten acumular más repeticiones y resistencia.',
        'No hace falta arriesgarse probando un levantamiento límite real en cada ejercicio. A partir de una serie exigente de entre 3 y 10 repeticiones bien hechas, fórmulas probadas (como Epley o Brzycki) estiman tu 1RM con gran precisión y mucho menor riesgo articular.',
        'Recuerda que tu 1RM no es un número fijo para siempre: sube a medida que progresas y también puede variar ligeramente en un día de mal sueño o mucha fatiga.',
      ],
      example:
          'Si haces 5 repeticiones limpias con 80 kg en press de banca, tu 1RM estimado ronda los 93 kg. Sin cargar esos 93 kg en la barra, ya sabes que el 75 % para trabajar series de 8 a 10 repeticiones son unos 70 kg.',
      inApp:
          'En Herramientas → Calculadora 1RM puedes estimarlo con siete fórmulas reconocidas y ver la tabla de porcentajes. Además, en Progreso por ejercicio la app grafica automáticamente cómo evoluciona tu mejor 1RM estimado sesión tras sesión.',
      caution:
          'Si algún día decides probar un 1RM real en barra libre, calienta con series de aproximación y usa siempre barras de seguridad o un compañero que te asista.',
    ),
    en: ConceptText(
      title: '1RM (One-rep max)',
      aliases: ['rm', 'one repetition maximum', 'max weight', 'epley'],
      summary:
          'The heaviest weight you can lift once through a full, safe range of motion in a given exercise.',
      body: [
        'Knowing your 1RM acts as a compass for picking training loads: lifting around 85%–95% of your 1RM targets maximal strength, 65%–85% sits right in the sweet spot for muscle growth, and lighter percentages build muscular endurance.',
        'You do not need to risk an all-out single-rep attempt to use it. From a hard set of 3 to 10 clean reps, validated formulas (such as Epley or Brzycki) estimate your 1RM accurately with far less joint stress.',
        'Keep in mind that your 1RM is not carved in stone: it climbs as you get stronger and fluctuates slightly with sleep, nutrition and daily fatigue.',
      ],
      example:
          'If you bench press 80 kg for 5 clean reps, your estimated 1RM is roughly 93 kg. Without ever loading 93 kg, you already know that 75% for sets of 8–10 reps is around 70 kg.',
      inApp:
          'Open Tools → 1RM Calculator to estimate your max across seven classic formulas and check percentage tables. Exercise Progress also charts your best estimated 1RM automatically over time.',
      caution:
          'If you ever test a true 1RM with free weights, build up with ramp-up sets and always use safety pins or an experienced spotter.',
    ),
  ),
  TrainingConcept(
    key: 'afap',
    topic: ConceptTopic.timerCardio,
    target: ConceptAppTarget.timer,
    related: ['amrap', 'chipper', 'emom_etot', 'technical_failure'],
    es: ConceptText(
      title: 'AFAP (As Fast As Possible) y Time Cap',
      aliases: ['por tiempo', 'for time', 'tiempo limite', 'lo mas rapido posible'],
      summary:
          'Formato de entrenamiento en el que tienes una tarea fija de ejercicios y repeticiones y buscas completarla en el menor tiempo posible sin perder la buena técnica.',
      body: [
        'En un AFAP (también llamado "For Time" o "Por tiempo") el trabajo total no cambia: lo que mide tu avance es cuánto tardas en terminarlo y qué tan bien dosificas tu energía.',
        'Suele acompañarse de un Time Cap (tiempo límite): un tope máximo razonable para evitar que la sesión se alargue demasiado si elegiste un peso o volumen excesivo. Si suena el límite, anotas hasta dónde llegaste.',
        'El error más frecuente es salir a máxima velocidad en el primer minuto, quedarse sin aire y perder la postura en la segunda mitad. Un ritmo constante desde el inicio casi siempre logra un mejor tiempo final.',
      ],
      example:
          'Completar 3 rondas de 15 sentadillas, 10 flexiones y 10 remos con un Time Cap de 10 minutos. Si hoy lo terminas en 7:40 y en un mes en 6:50 con la misma técnica, tu capacidad de trabajo mejoró claramente.',
      inApp:
          'En la pestaña Timer elige la metodología AFAP, define los ejercicios y, si quieres, un tiempo límite. El cronómetro cuenta hacia arriba hasta que tocas terminar (o hasta llegar al tope).',
    ),
    en: ConceptText(
      title: 'AFAP (As Fast As Possible) and Time Cap',
      aliases: ['for time', 'time cap', 'time limit'],
      summary:
          'A workout format where the total work is fixed and your goal is to complete it in the shortest time possible while keeping solid form.',
      body: [
        'In an AFAP ("For Time") session, the reps and exercises stay constant: progress is measured by how efficiently you pace yourself and finish the work.',
        'It often includes a Time Cap: a sensible maximum duration so the workout does not drag on if the load was too ambitious. If you hit the cap, you simply log the work completed.',
        'Going all-out in the first minute is the classic mistake—it spikes fatigue early and ruins form. A steady, sustainable pace almost always produces a faster overall time.',
      ],
      example:
          'Complete 3 rounds of 15 squats, 10 push-ups and 10 rows within a 10-minute Time Cap. Finishing in 7:40 today and 6:50 next month with the same form shows clear conditioning gains.',
      inApp:
          'In the Timer tab, choose AFAP, add your exercises and set an optional time cap. The clock counts up until you tap finish or reach the cap.',
    ),
  ),
  TrainingConcept(
    key: 'grips',
    topic: ConceptTopic.strength,
    related: ['compound_isolation', 'mind_muscle', 'agonist_synergist', 'rom'],
    es: ConceptText(
      title: 'Agarres (prono, supino, neutro y mixto)',
      aliases: ['agarre prono', 'agarre supino', 'agarre neutro', 'agarre mixto', 'hook grip', 'pronacion', 'supinacion'],
      summary:
          'La orientación de las palmas al sujetar una barra, mancuerna o banda cambia qué músculos ayudan más y qué tan cómoda se siente la articulación.',
      body: [
        '• Agarre prono (palmas hacia abajo o al frente al colgarse): muy común en dominadas pronas, remo con barra y press. Da gran estabilidad y reparte el tirón entre dorsal, espalda alta y antebrazo.',
        '• Agarre supino (palmas hacia arriba o hacia ti): coloca al bíceps en una línea de fuerza más favorable, como en dominadas supinas (chin-ups) o curl con barra.',
        '• Agarre neutro (palmas enfrentadas entre sí): suele ser el más amigable para hombros, codos y muñecas, muy usado en dominadas neutras, curl martillo y press con mancuernas.',
        '• Agarre mixto o gancho (una palma hacia ti y otra hacia afuera, o pulgar sujeto bajo los dedos): evita que una barra muy pesada gire y se resbale en peso muerto, aunque conviene alternar manos o reservarlo para las series más pesadas.',
      ],
      example:
          'Si en las dominadas pronas sientes molestia en los codos o te cuesta iniciar el tirón, cambiar a dominadas con agarre neutro o supino suele sentirse más natural sin dejar de trabajar fuerte el dorsal.',
      inApp:
          'El catálogo de AvanzarFIT diferencia las variantes por agarre (dominadas pronas, supinas y neutras; jalón abierto, estrecho y supino; curl normal, martillo e inverso) con sus músculos principales y secundarios específicos.',
    ),
    en: ConceptText(
      title: 'Grips (overhand, underhand, neutral and mixed)',
      aliases: ['pronated grip', 'supinated grip', 'neutral grip', 'mixed grip', 'hook grip'],
      summary:
          'How your palms face on a bar, dumbbell or band shifts which helper muscles contribute most and how comfortable your joints feel.',
      body: [
        '• Overhand / pronated grip (palms facing down or away): standard for pull-ups, barbell rows and presses. Great stability with balanced upper-back, lat and forearm involvement.',
        '• Underhand / supinated grip (palms facing up or toward you): puts the biceps in a stronger mechanical position, as in chin-ups or barbell curls.',
        '• Neutral grip (palms facing each other): usually the friendliest angle for shoulders, elbows and wrists, common in neutral pull-ups, hammer curls and dumbbell presses.',
        '• Mixed or hook grip (one palm in, one out, or thumb locked under fingers): stops a heavy barbell from rolling out of your hands on deadlifts; alternate hands or save it for your heaviest sets.',
      ],
      example:
          'If strict overhand pull-ups bother your elbows, switching to neutral-grip pull-ups or chin-ups often feels much smoother while still training your lats hard.',
      inApp:
          'AvanzarFIT includes separate catalog entries for key grip variations (pull-up, chin-up, neutral pull-up; wide, close and reverse-grip pulldowns; standard, hammer and reverse curls) with their exact target muscles.',
    ),
  ),
  TrainingConcept(
    key: 'amrap',
    topic: ConceptTopic.timerCardio,
    art: ConceptArtId.amrap,
    target: ConceptAppTarget.timer,
    related: ['emom_etot', 'afap', 'hiit_tabata', 'pacing_zones'],
    es: ConceptText(
      title: 'AMRAP (As Many Rounds/Reps As Possible)',
      aliases: ['tantas rondas como sea posible', 'maximas rondas', 'circuito por tiempo'],
      summary:
          'Consiste en fijar un tiempo determinado y completar tantas rondas o repeticiones limpias de un circuito como puedas dentro de ese reloj.',
      body: [
        'A diferencia de AFAP (donde el trabajo es fijo y varía el tiempo), en un AMRAP el tiempo es fijo y lo que mide tu progreso es la cantidad total de trabajo de calidad que logras acumular.',
        'Es excelente para entrenar resistencia muscular y capacidad aeróbica en poco tiempo, porque tú mismo regulas breves pausas de respiración cuando las necesitas sin detener el reloj.',
        'Prioriza siempre repeticiones completas: hacer más rondas recortando la mitad del recorrido engaña al registro y reduce el estímulo real.',
      ],
      example:
          'AMRAP de 12 minutos con 10 flexiones, 15 sentadillas con peso corporal y 20 segundos de plancha. Si logras 6 rondas completas más 10 flexiones, la próxima vez tienes una marca clara para intentar superar.',
      inApp:
          'En la pestaña Timer selecciona AMRAP, elige la duración total y agrega los ejercicios del circuito. Al finalizar puedes guardar la sesión directamente en tu historial.',
    ),
    en: ConceptText(
      title: 'AMRAP (As Many Rounds/Reps As Possible)',
      aliases: ['max rounds', 'max reps in time'],
      summary:
          'A timed workout where the clock is fixed and you complete as many clean rounds or reps of a circuit as possible before time runs out.',
      body: [
        'Unlike AFAP (fixed work, variable time), an AMRAP fixes the duration and measures progress by how much quality work you accumulate inside that window.',
        'It builds work capacity and muscular endurance efficiently because you self-regulate short breathing pauses while the timer keeps running.',
        'Keep every rep honest: squeezing in extra rounds by cutting range of motion inflates the score while reducing actual training benefit.',
      ],
      example:
          'A 12-minute AMRAP of 10 push-ups, 15 bodyweight squats and a 20-second plank. Logging 6 full rounds plus 10 push-ups gives you a clear benchmark for next time.',
      inApp:
          'In the Timer tab, pick AMRAP, set your time cap and add your exercises. When the bell rings, you can save the completed work straight to your workout history.',
    ),
  ),
  TrainingConcept(
    key: 'tempo',
    topic: ConceptTopic.strength,
    art: ConceptArtId.tempo,
    related: ['movement_phases', 'mind_muscle', 'rom', 'progressive_overload'],
    es: ConceptText(
      title: 'Cadencia o tempo',
      aliases: ['velocidad de ejecucion', 'tiempo bajo tension', 'tut', '3-1-1-0'],
      summary:
          'Es la velocidad controlada a la que realizas cada parte de una repetición: bajada, pausa abajo, subida y pausa arriba.',
      body: [
        'En planes de entrenamiento suele escribirse con cuatro cifras en segundos (por ejemplo, 3-1-1-0): 3 s frenando la bajada (excéntrica), 1 s de pausa al final del estiramiento, 1 s subiendo con intención (concéntrica) y 0 s antes de iniciar la siguiente.',
        'No necesitas contar con cronómetro cada serie, pero sí aplicar la regla práctica más valiosa: baja el peso bajo control (unos 2 a 3 segundos) sin dejarlo caer por gravedad ni rebotar, y empuja o tira con decisión.',
        'Hacer una pausa breve en la parte más difícil del ejercicio elimina el rebote elástico, cuida los tendones y vuelve mucho más estimulante incluso un peso moderado.',
      ],
      example:
          'En press de banca o en sentadilla, bajar en 3 segundos y hacer una pausa de 1 segundo abajo hace que 60 kg trabajen el músculo con enorme control y seguridad, sin rebotar en el pecho ni en las rodillas.',
      inApp:
          'En las fichas de técnica de AvanzarFIT verás cuándo conviene pausar o frenar el regreso. También puedes anotar un tempo específico (ej. "pausa 1 s abajo") en las notas del ejercicio dentro de tu rutina.',
    ),
    en: ConceptText(
      title: 'Cadence or tempo',
      aliases: ['lifting speed', 'time under tension', 'tut', '3-1-1-0'],
      summary:
          'The controlled speed used for each part of a repetition: lowering, bottom pause, lifting and top pause.',
      body: [
        'Programs often write tempo as four numbers in seconds (for example, 3-1-1-0): 3 s lowering under control (eccentric), 1 s pause in the stretched position, 1 s lifting forcefully (concentric) and 0 s at the top.',
        'You do not need to count like a metronome on every set—just follow the golden rule: control the lowering phase for 2–3 seconds instead of letting gravity drop the weight, and drive up decisively.',
        'Adding a brief pause at the bottom removes bounce, protects tendons and makes moderate weights surprisingly challenging.',
      ],
      example:
          'Taking 3 seconds to lower a squat or bench press and pausing 1 second at the bottom turns 60 kg into high-tension, joint-friendly work without bouncing.',
      inApp:
          'AvanzarFIT technique cards highlight where controlled lowering and brief pauses matter most, and you can jot down custom tempo notes on any routine item.',
    ),
  ),
  TrainingConcept(
    key: 'chipper',
    topic: ConceptTopic.timerCardio,
    target: ConceptAppTarget.timer,
    related: ['afap', 'amrap', 'muscular_failure', 'rest_between_sets'],
    es: ConceptText(
      title: 'Chipper',
      aliases: ['entrenamiento chipper', 'lista larga de ejercicios'],
      summary:
          'Entrenamiento compuesto por una fila de varios ejercicios distintos en el que debes completar todas las repeticiones de uno antes de pasar al siguiente.',
      body: [
        'El nombre viene del inglés "to chip away" (ir avanzando poco a poco): frente a bloques grandes de repeticiones (por ejemplo 40, 30, 20, 10), la clave es partir cada ejercicio en miniseries manejables antes de llegar al fallo.',
        'Al cambiar de grupo muscular de una estación a la siguiente (por ejemplo, de piernas a empuje y luego a abdomen), puedes mantener las pulsaciones altas mientras los músculos recién trabajados se recuperan parcialmente.',
        'Evita llegar al fallo muscular al inicio del Chipper: quedarte bloqueado en el primer ejercicio te hará perder mucho más tiempo que haber hecho pausas cortas de 5 a 10 segundos.',
      ],
      example:
          'Un Chipper de 50 sentadillas al aire, 40 abdominales, 30 zancadas, 20 flexiones y 10 burpees. Partir las 20 flexiones en 8 + 7 + 5 con respiraciones breves permite fluir sin trabarse.',
      inApp:
          'En Timer → Chipper puedes armar la secuencia de ejercicios con tiempo abierto o con tiempo límite para medir cuánto tardas en completarla.',
    ),
    en: ConceptText(
      title: 'Chipper',
      aliases: ['chipper workout', 'sequential workout'],
      summary:
          'A single-pass workout through a list of exercises where you finish all reps of one movement before moving on to the next.',
      body: [
        'Named after "chipping away" at big rep blocks (such as 50, 40, 30, 20, 10), success in a Chipper comes from breaking large sets into smart mini-sets well before hitting muscular failure.',
        'Alternating body regions from one station to the next (legs, then push, then core) keeps heart rate elevated while previously taxed muscles recover.',
        'Hitting failure early costs far more time than taking deliberate 5–10 second breaths between crisp sub-sets.',
      ],
      example:
          '50 air squats, 40 sit-ups, 30 lunges, 20 push-ups and 10 burpees. Splitting the 20 push-ups into 8 + 7 + 5 keeps you moving smoothly.',
      inApp:
          'Choose Chipper in the Timer tab to set up your exercise list with either an open stopwatch or a time cap.',
    ),
  ),
  TrainingConcept(
    key: 'mind_muscle',
    topic: ConceptTopic.strength,
    related: ['tempo', 'compound_isolation', 'technical_failure', 'agonist_synergist'],
    es: ConceptText(
      title: 'Conexión mente-músculo',
      aliases: ['foco interno', 'sentir el musculo', 'activacion muscular'],
      summary:
          'Es dirigir tu atención a contraer y estirar el músculo que quieres trabajar, en vez de pensar únicamente en subir y bajar el peso como sea.',
      body: [
        'Cuando solo piensas en mover la carga del punto A al punto B, el cuerpo busca el camino más fácil y suele transferir el esfuerzo a otros músculos o al impulso (por ejemplo, tirar con los brazos y la cintura en un remo sin usar apenas la espalda).',
        'Es especialmente útil en ejercicios de aislamiento o con cargas moderadas (elevaciones laterales, jalones, remo con banda, puente de glúteos, curl de bíceps): pensar en el recorrido del codo o de la cadera mejora notablemente la activación del músculo objetivo.',
        'En levantamientos muy pesados (como un peso muerto o sentadilla pesada de 3 a 5 repeticiones), conviene más concentrarse en pistas externas de postura ("empuja el suelo", "pecho firme") que en un músculo aislado.',
      ],
      example:
          'En un jalón al pecho o remo, imaginar que tus manos son simples ganchos y concentrarte en llevar los codos hacia abajo y atrás hace que sientas el dorsal de inmediato, en lugar de agotar primero los antebrazos.',
      inApp:
          'Las figuras anatómicas de cada ejercicio en AvanzarFIT te muestran en verde el músculo principal que debes sentir trabajar y en azul los secundarios que acompañan el movimiento.',
    ),
    en: ConceptText(
      title: 'Mind-muscle connection',
      aliases: ['internal focus', 'muscle activation', 'feeling the muscle'],
      summary:
          'Focusing your attention on stretching and contracting the target muscle rather than just moving the weight from point A to point B by any means.',
      body: [
        'When your only goal is heaving the weight up, your body naturally takes shortcuts—using momentum or stronger neighbouring muscles (like turning a back row into an arm-and-lower-back swing).',
        'It shines most on isolation and moderate-load movements (lateral raises, pulldowns, band rows, glute bridges, curls), where thinking about driving with your elbows or hips noticeably improves target muscle recruitment.',
        'On very heavy compound lifts (like a 3–5 rep squat or deadlift), simple external posture cues ("push the floor away", "brace tall") work better than focusing on a single muscle.',
      ],
      example:
          'During lat pulldowns, picturing your hands as hooks and focusing on driving your elbows down toward your hips shifts the work out of your forearms and straight into your lats.',
      inApp:
          'Every exercise figure in AvanzarFIT highlights the primary muscle in green and secondary helpers in blue so you always know where the effort should land.',
    ),
  ),
  TrainingConcept(
    key: 'consistency_adherence',
    topic: ConceptTopic.progression,
    target: ConceptAppTarget.goals,
    related: ['training_splits', 'progressive_overload', 'active_rest', 'deload'],
    es: ConceptText(
      title: 'Constancia y adherencia',
      aliases: ['disciplina', 'habito', 'regularidad', 'adherencia al plan'],
      summary:
          'La adherencia es tu capacidad real de sostener un plan de entrenamiento y alimentación a lo largo de meses y años sin abandonarlo.',
      body: [
        'La mejor rutina del mundo en el papel no sirve si exige 6 días de dos horas que tu trabajo o familia no te permiten cumplir, provocando que la dejes a la tercera semana.',
        'Un plan sencillo de 3 días por semana sostenido durante todo un año supera por enorme diferencia a entrenar perfecto durante 15 días y parar un mes entero.',
        'Si una semana se complica, hacer una sesión corta de 25 minutos con los ejercicios básicos mantiene vivo el hábito y conserva tus adaptaciones mucho mejor que saltártela por no tener una hora completa.',
      ],
      example:
          'Cumplir 3 entrenamientos por semana durante 12 semanas seguidas suma 36 sesiones efectivas. Intentar ir 6 días, agotarte y abandonar en la semana 3 deja solo 15 sesiones y frustración.',
      inApp:
          'En Progreso → Metas puedes crear una meta de Constancia (por ejemplo, entrenar 3 o 4 días por semana durante 8 semanas seguidas) y ver tu racha real en el calendario de Rutinas.',
    ),
    en: ConceptText(
      title: 'Consistency and adherence',
      aliases: ['habit', 'sticking to the plan', 'regularity'],
      summary:
          'Adherence is how realistically you can sustain your training and nutrition plan across months and years without burning out.',
      body: [
        'The "perfect" 6-day routine on paper is useless if your schedule cannot support it and you quit by week three.',
        'Three solid sessions every week for a full year beats two weeks of extreme effort followed by a month off every single time.',
        'When life gets busy, a focused 25-minute session of two or three staple exercises preserves both your strength and your habit far better than skipping altogether.',
      ],
      example:
          'Hitting 3 workouts a week for 12 straight weeks gives you 36 productive sessions—more than double someone who tries 6 days a week and quits halfway through week three.',
      inApp:
          'In Progress → Goals you can set a Consistency goal (e.g. 3 or 4 training days per week for several consecutive weeks) and track your attendance on the Routines calendar.',
    ),
  ),
  TrainingConcept(
    key: 'core_stability',
    topic: ConceptTopic.strength,
    related: ['breathing_bracing', 'movement_phases', 'compound_isolation', 'joint_vs_muscle_pain'],
    es: ConceptText(
      title: 'Core y estabilidad antimovimiento',
      aliases: ['zona media', 'antirrotacion', 'antiextension', 'press pallof', 'abdominales'],
      summary:
          'El core no es solo el abdomen visible: es todo el cinturón muscular que rodea tu tronco y protege la columna evitando que se doble o gire bajo carga.',
      body: [
        'Incluye recto abdominal, oblicuos, transverso profundo, glúteos, suelo pélvico y erectores lumbares. Su función principal en el deporte y en los levantamientos no es tanto doblar la columna cientos de veces, sino transmitir fuerza entre piernas y brazos manteniendo el tronco estable.',
        'Por eso el entrenamiento moderno del core combina flexión controlada (crunch) con tres patrones "antimovimiento":',
        '• Antiextensión (evitar que la zona lumbar se hunda): plancha frontal, rueda abdominal, bicho muerto.',
        '• Antirrotación (evitar que el tronco se tuerza): Press Pallof con polea o banda, plancha con toque de hombro.',
        '• Antiflexión lateral (evitar inclinarse de lado): plancha lateral y paseo del granjero unilateral (con una sola mancuerna).',
      ],
      example:
          'Al sostener una mancuerna pesada en una sola mano (paseo del granjero unilateral) o hacer Press Pallof con banda, tus oblicuos trabajan intensamente para que tu tronco permanezca recto sin ladearse ni girar.',
      inApp:
          'En el catálogo tienes las secciones Abdomen, Oblicuos y Zona lumbar en gimnasio, calistenia y bandas, incluyendo planchas, bicho muerto, rueda abdominal y Press Pallof con sus fichas de técnica.',
    ),
    en: ConceptText(
      title: 'Core and anti-movement stability',
      aliases: ['midsection', 'anti-rotation', 'anti-extension', 'pallof press', 'trunk stability'],
      summary:
          'Your core is more than visible abs: it is the entire muscular cylinder around your trunk that stabilizes your spine and transfers force between lower and upper body.',
      body: [
        'It includes the rectus abdominis, obliques, deep transverse abdominis, spinal erectors and glutes. During heavy lifts and sports, its primary job is resisting unwanted spinal bending or twisting under load.',
        'Balanced core training pairs controlled flexion (crunches, leg raises) with three key anti-movement patterns:',
        '• Anti-extension (resisting lower-back sag): front planks, ab wheel rollouts, dead bugs.',
        '• Anti-rotation (resisting torso twist): cable or band Pallof presses, plank shoulder taps.',
        '• Anti-lateral flexion (resisting side lean): side planks and single-arm farmer’s walks.',
      ],
      example:
          'During a band Pallof press or a single-arm farmer’s walk, your obliques fire hard just to keep your torso upright and square.',
      inApp:
          'Browse Abs, Obliques and Lower back across Gym, Calisthenics and Bands in the catalog—complete with planks, dead bugs, ab wheel and Pallof presses.',
    ),
  ),
  TrainingConcept(
    key: 'creatine',
    topic: ConceptTopic.nutritionBody,
    art: ConceptArtId.creatine,
    target: ConceptAppTarget.creatine,
    related: ['protein_powder', 'progressive_overload', 'hydration_electrolytes', 'glycogen'],
    es: ConceptText(
      title: 'Creatina (monohidrato, energía ATP y fase de carga)',
      aliases: ['creatina monohidratada', 'fosfocreatina', 'atp', 'suplemento creatina'],
      summary:
          'Compuesto natural presente en los músculos (y en alimentos como carnes y pescados) que ayuda a recargar rápido la energía explosiva (ATP) en esfuerzos cortos e intensos.',
      body: [
        'En los primeros segundos de una serie pesada o un sprint, tus músculos usan una moneda de energía inmediata llamada ATP. Al gastarse, queda convertida en ADP. Las reservas de fosfocreatina del músculo donan energía al instante para volver a formar ATP y permitirte sacar 1 o 2 repeticiones extra de calidad.',
        'La forma con mayor respaldo científico, seguridad y mejor relación calidad-precio es el monohidrato de creatina. Se toma todos los días (entrenes o descanses), a cualquier hora, porque actúa por acumulación en el músculo y no como un estimulante tipo cafeína.',
        'No es obligatorio hacer "fase de carga": tomar una dosis diaria constante (alrededor de 0,05 a 0,1 g por kg de peso corporal, típicamente 3 a 5 g al día) llena las reservas igual en unas 3 a 4 semanas con menos molestias digestivas. Es normal subir entre 0,5 y 1,5 kg de agua intracelular dentro del músculo al principio.',
      ],
      example:
          'Para una persona de 70 kg, tomar unos 3,5 a 5 g diarios todos los días satura los depósitos musculares en un mes; ese pequeño empujón repetido semana tras semana se traduce en más repeticiones y mejor sobrecarga progresiva.',
      inApp:
          'En Herramientas → Creatina puedes calcular tu dosis diaria personalizada según tu peso corporal (con o sin fase de carga), ver cuánto te dura un envase al mes y consultar los estudios científicos de referencia.',
      caution:
          'Si tienes enfermedad renal, estás embarazada o eres menor de 18 años, consulta siempre con un médico antes de suplementarte. En exámenes de sangre, avisa que tomas creatina porque puede elevar ligeramente la creatinina sin que signifique daño renal.',
    ),
    en: ConceptText(
      title: 'Creatine (monohydrate, ATP energy and loading)',
      aliases: ['creatine monohydrate', 'phosphocreatine', 'atp', 'creatine supplement'],
      summary:
          'A natural compound stored in muscle tissue that rapidly recycles immediate cellular energy (ATP) during short, high-intensity efforts.',
      body: [
        'During heavy sets or sprints, your muscles burn through immediate ATP energy within seconds, leaving ADP behind. Muscle phosphocreatine donates a phosphate group right away to regenerate ATP, helping you squeeze out an extra clean rep or two.',
        'Creatine monohydrate is the most researched, effective and affordable form. Because it works by saturating muscle stores over weeks—not as an acute stimulant like caffeine—you take it daily (training and rest days alike) at whatever time is easiest to remember.',
        'A 5–7 day "loading phase" saturates stores faster, but a steady daily dose (around 3–5 g/day, scaled to body weight) reaches the exact same saturation in 3–4 weeks with less stomach discomfort. A 0.5–1.5 kg rise from intracellular water inside the muscle is normal.',
      ],
      example:
          'For a 70 kg lifter, taking 3.5–5 g every day saturates muscle stores within a month, supporting extra quality reps that compound into long-term strength and muscle gains.',
      inApp:
          'Use Tools → Creatine to calculate your exact daily or loading dose from your body weight, see monthly usage and read the underlying peer-reviewed studies.',
      caution:
          'Consult a physician first if you have kidney disease, are pregnant or are under 18. Let your doctor know before blood tests, as creatine can mildly raise serum creatinine.',
    ),
  ),
  TrainingConcept(
    key: 'css_sendoff',
    topic: ConceptTopic.timerCardio,
    target: ConceptAppTarget.css,
    related: ['pacing_zones', 'rpe', 'progressive_overload', 'rest_between_sets'],
    es: ConceptText(
      title: 'CSS (Velocidad crítica de nado) y Salida (Send-off)',
      aliases: ['critical swim speed', 'umbral natacion', 'tiempo de salida', 'intervalos piscina'],
      summary:
          'La CSS es tu ritmo aeróbico umbral por cada 100 metros en piscina; el tiempo de salida (send-off) es el intervalo total de reloj que suma tanto el nado como el descanso.',
      body: [
        'En lugar de pruebas largas agotadoras, la CSS se obtiene nadando un test de 400 m y otro de 200 m fuertes (con buen descanso entre ambos): la fórmula (T400 − T200) / 2 estima tu ritmo sostenible por cada 100 m.',
        'A partir de ese ritmo base sabes exactamente a qué paso nadar tus series suaves de técnica, tus bloques de resistencia aeróbica, tus series de umbral (justo a ritmo CSS) y tus sprints de VO₂ máx.',
        'En natación es muy común programar series "con salida cada X tiempo" (send-off) en vez de descanso fijo: si haces 8 × 100 m con salida cada 2:00 y nadas en 1:45, descansas 15 segundos en la pared antes de salir al minuto 2:00 exacto.',
      ],
      example:
          'Si nadas 400 m en 7:20 (440 s) y 200 m en 3:20 (200 s), tu CSS es (440 − 200) / 2 = 120 s, es decir, 2:00 por cada 100 m. Una serie umbral ideal sería 8 × 100 m saliendo cada 2:10.',
      inApp:
          'En Herramientas → Natación · CSS ingresas tus tiempos de 400 y 200 para obtener tu ritmo, tus 4 zonas de entrenamiento y la salida sugerida. Al entrenar natación puedes anotar repeticiones, distancia, salida o descanso y tiempo promedio.',
    ),
    en: ConceptText(
      title: 'CSS (Critical Swim Speed) and Send-off',
      aliases: ['swim threshold', 'send off time', 'pool intervals'],
      summary:
          'CSS is your threshold pace per 100 meters or yards in the pool; send-off is a repeating clock interval that includes both your swim time and your wall rest.',
      body: [
        'Calculated from two timed swims—a 400 and a 200 swum hard with full recovery between them—the formula (T400 − T200) / 2 gives your sustainable threshold pace per 100.',
        'From your CSS you can set precise paces for easy recovery/drill work, aerobic endurance, threshold sets (right around CSS) and fast VO₂ max intervals.',
        'Swimmers often use a "send-off" clock instead of fixed rest: on 8 × 100 with a 2:00 send-off, finishing a repeat in 1:45 gives you 15 seconds of rest before pushing off again right on the 2:00 mark.',
      ],
      example:
          'Swimming 400 m in 7:20 (440 s) and 200 m in 3:20 (200 s) yields a CSS of (440 − 200) / 2 = 120 s (2:00 / 100 m), making a 2:10 send-off ideal for threshold 100s.',
      inApp:
          'Open Tools → Swimming · CSS to compute your pace, four training zones and suggested send-off, and log swim blocks with send-off or rest directly in your swim workouts.',
    ),
  ),
  TrainingConcept(
    key: 'death_by',
    topic: ConceptTopic.timerCardio,
    target: ConceptAppTarget.timer,
    related: ['emom_etot', 'amrap', 'muscular_failure', 'technical_failure'],
    es: ConceptText(
      title: 'Death By (Muerte por…)',
      aliases: ['escalera por minuto', 'death by burpees', 'emom incremental'],
      summary:
          'Variante progresiva del EMOM en la que empiezas con pocas repeticiones en el primer minuto y sumas repeticiones cada minuto hasta que ya no alcanzas a completarlas dentro del reloj.',
      body: [
        'Los primeros minutos sirven de calentamiento específico y parecen muy fáciles porque sobran 45 o 50 segundos de descanso. Sin embargo, a medida que suben las repeticiones, el trabajo crece al mismo tiempo que el descanso se encoge.',
        'Es una prueba mental y física excelente para medir resistencia muscular localizada o capacidad cardiovascular con un solo ejercicio (dominadas, burpees, flexiones, sentadillas o thrusters).',
        'Detén la prueba cuando el minuto se agote antes de terminar la cuota o cuando sientas fallo técnico.',
      ],
      example:
          'En un "Death By Burpees" empezando en 3 y sumando 1 por minuto: haces 3 en el minuto 1, 4 en el minuto 2, 5 en el 3… Si logras completar el minuto 12 (14 burpees) pero no terminas los 15 del minuto 13, tu marca son 12 rondas completas.',
      inApp:
          'En la pestaña Timer elige Death By, configura con cuántas repeticiones arrancas, cuántas se suman por minuto y el tope máximo de rondas; la pantalla y la voz te guiarán minuto a minuto.',
    ),
    en: ConceptText(
      title: 'Death By',
      aliases: ['ascending emom', 'minute ladder'],
      summary:
          'An ascending EMOM challenge where you start with low reps in minute one and add reps every minute until you can no longer finish within the 60-second window.',
      body: [
        'Early minutes act as a built-in warm-up with 45+ seconds of rest. As the rounds climb, required reps increase right as your remaining rest shrinks, creating a rapid conditioning test.',
        'It works especially well with a single movement like pull-ups, push-ups, burpees, squats or thrusters to benchmark stamina.',
        'End the test as soon as the clock beats you on a round or your technique breaks down.',
      ],
      example:
          'Starting at 3 burpees and adding 1 each minute: 3 in minute 1, 4 in minute 2… Completing minute 12 (14 burpees) before missing 15 in minute 13 records 12 completed rounds.',
      inApp:
          'Select Death By in the Timer tab, set your starting reps, per-minute increment and max minutes, and let the timer track the rising target each round.',
    ),
  ),
  TrainingConcept(
    key: 'caloric_balance',
    topic: ConceptTopic.nutritionBody,
    art: ConceptArtId.caloricBalance,
    target: ConceptAppTarget.energy,
    related: ['bmr_tdee', 'macronutrients', 'body_recomposition', 'neat'],
    es: ConceptText(
      title: 'Déficit calórico, mantenimiento y superávit',
      aliases: ['balance energetico', 'etapa de volumen', 'etapa de definicion', 'perder grasa', 'ganar masa'],
      summary:
          'Es la relación entre la energía que comes y la que tu cuerpo gasta al día: define si tu cuerpo usa reservas de grasa, mantiene su peso o dispone de energía extra para construir músculo.',
      body: [
        '• Déficit calórico (comer menos de lo que gastas): obliga al cuerpo a cubrir la diferencia usando sus reservas de grasa. Un déficit moderado (unas 300 a 500 kcal menos al día, perdiendo ~0,25 a 0,5 kg por semana) combinado con entrenamiento de fuerza y suficiente proteína protege tu masa muscular mucho mejor que las dietas extremas.',
        '• Mantenimiento (comer similar a lo que gastas): ideal para sostener resultados, rendir alto en tu deporte o buscar recomposición corporal gradual.',
        '• Superávit calórico o "volumen" (comer un poco más de lo que gastas): facilita ganar masa muscular y fuerza. Un superávit ligero (+150 a +300 kcal diarias, o +5 % a +10 %) construye músculo minimizando la ganancia innecesaria de grasa. Comer más no basta por sí solo: el músculo se construye con proteína suficiente cada día y entrenamiento de fuerza.',
      ],
      example:
          'Si tu gasto diario total (GET/TDEE) es de 2.400 kcal: comer unas 2.000 kcal con buen aporte proteico te coloca en un déficit sostenible para definir; comer unas 2.600 kcal te da margen limpio para ganar masa muscular.',
      inApp:
          'En Herramientas → Calorías y proteína calculas tu gasto diario y ves las calorías sugeridas según quieras mantener, bajar gradualmente o subir masa, enlazadas con la calculadora de Nutrición.',
      caution:
          'Evita déficits agresivos sostenidos: reducen tu energía para entrenar, afectan el sueño y las hormonas y favorecen el efecto rebote.',
    ),
    en: ConceptText(
      title: 'Caloric deficit, maintenance and surplus',
      aliases: ['energy balance', 'cutting', 'bulking', 'fat loss', 'muscle gain'],
      summary:
          'The balance between the calories you eat and the calories you burn each day—determining whether you tap into fat stores, hold weight steady or fuel new muscle growth.',
      body: [
        '• Caloric deficit (eating below expenditure): prompts your body to draw on stored fat. A moderate deficit (roughly 300–500 kcal below maintenance, losing ~0.25–0.5 kg per week) paired with strength training and adequate protein preserves muscle far better than crash diets.',
        '• Maintenance (matching expenditure): great for athletic performance, holding results or gradual body recomposition.',
        '• Caloric surplus / lean bulk (eating slightly above expenditure): supports faster muscle and strength gains. A controlled surplus (+5% to +10%, or ~150–300 kcal/day) builds tissue without excessive fat gain. Eating more is not enough on its own: muscle is built with adequate daily protein and strength training.',
      ],
      example:
          'With a daily expenditure (TDEE) of 2,400 kcal, ~2,000 kcal creates a steady fat-loss deficit, while ~2,600 kcal provides a clean surplus for building muscle.',
      inApp:
          'Open Tools → Calories and protein to estimate your TDEE and compare daily targets for maintenance, fat loss or muscle gain, linked directly with the Nutrition plate builder.',
      caution:
          'Avoid aggressive, prolonged calorie cuts—they sap workout performance, disrupt sleep and recovery, and increase rebound risk.',
    ),
  ),
  TrainingConcept(
    key: 'active_rest',
    topic: ConceptTopic.progression,
    target: ConceptAppTarget.routines,
    related: ['supercompensation_sleep', 'neat', 'mobility_vs_stretching', 'overtraining_fatigue'],
    es: ConceptText(
      title: 'Descanso activo vs. descanso total',
      aliases: ['recuperacion activa', 'dia de descanso', 'caminata suave'],
      summary:
          'Un día sin entrenar fuerza intensa no significa quedarse inmóvil todo el día: moverse suave acelera la circulación y ayuda a recuperarte sin sumar fatiga.',
      body: [
        '• Descanso activo: actividades ligeras donde puedes hablar con total comodidad (caminar 20–40 minutos, paseo suave en bici, nado tranquilo de soltura o 15 minutos de movilidad articular). Aumenta el riego sanguíneo a los músculos trabajados, alivia la rigidez y suma movimiento saludable (NEAT).',
        '• Descanso total: días en que priorizas dormir más, relajarte y no hacer esfuerzo físico estructurado. Es necesario cuando arrastras falta de sueño, resfriados, estrés alto o tras una competencia o prueba muy dura.',
        'El error en el descanso activo es convertirlo sin querer en otro entrenamiento exigente: si terminas jadeando o con las piernas pesadas, dejó de ser recuperación.',
      ],
      example:
          'Después de un día intenso de piernas, salir al día siguiente a caminar 30 minutos a paso cómodo y hacer movilidad de cadera suele aliviar las agujetas mucho más rápido que pasar todo el domingo en el sofá.',
      inApp:
          'En Rutinas → Programación puedes marcar tus días fijos de descanso semanal para que Inicio respete tu recuperación y sugiera la siguiente rutina de tu rotación en el día que sí entrenas.',
    ),
    en: ConceptText(
      title: 'Active recovery vs. complete rest',
      aliases: ['active rest', 'rest day', 'easy walk', 'recovery day'],
      summary:
          'A day off from hard training does not mean staying motionless: gentle movement boosts blood flow and eases stiffness without adding fatigue.',
      body: [
        '• Active recovery: easy, conversational movement—a 20–40 minute walk, a relaxed bike spin, an easy recovery swim or 15 minutes of joint mobility. It promotes circulation, reduces soreness and keeps daily activity up.',
        '• Complete rest: days dedicated to extra sleep and zero structured exercise—essential when you are sleep-deprived, fighting illness, under high life stress or recovering from an all-out event.',
        'The classic trap is turning active recovery into another hard session: if you finish out of breath or with heavy legs, it was training, not recovery.',
      ],
      example:
          'The day after heavy squats, a 30-minute easy walk and gentle hip mobility usually leaves your legs feeling fresher than sitting still all day.',
      inApp:
          'In Routines → Schedule you can mark your weekly rest days so Home respects your recovery and holds the next routine in your split for your next training day.',
    ),
  ),
  TrainingConcept(
    key: 'rest_between_sets',
    topic: ConceptTopic.progression,
    related: ['creatine', 'compound_isolation', 'supersets', 'weekly_volume'],
    es: ConceptText(
      title: 'Descanso entre series',
      aliases: ['pausa entre series', 'tiempo de descanso', 'recuperacion entre series'],
      summary:
          'Es el tiempo que dejas pasar entre terminar una serie y empezar la siguiente para recuperar respiración, energía muscular (ATP) y concentración.',
      body: [
        'Antiguamente se creía que descansar solo 30 o 45 segundos era mejor para hipertrofia porque quemaba más. Hoy la evidencia muestra lo contrario: si descansas demasiado poco, en la segunda y tercera serie haces muchas menos repeticiones y el estímulo mecánico total cae.',
        'Guía práctica según el tipo de ejercicio:',
        '• Ejercicios compuestos pesados (sentadilla, peso muerto, press de banca, dominadas lastradas): 2 a 4 minutos.',
        '• Compuestos moderados o máquinas (remos, jalones, prensa, zancadas): 90 segundos a 2,5 minutos.',
        '• Aislamiento y grupos pequeños (bíceps, tríceps, elevaciones laterales, gemelos, abdomen): 60 a 90 segundos.',
      ],
      example:
          'Si con 60 kg en press haces 10 repeticiones, descansas solo 45 s y en la siguiente apenas sacas 5, la prisa te quitó la mitad de la serie. Descansando 2 minutos probablemente habrías logrado 9 o 10 repeticiones sólidas.',
      inApp:
          'Puedes fijar el descanso objetivo de cada ejercicio en tu rutina o activarlo durante el entrenamiento tocando "Descansar": al marcar cada serie con ✓, el temporizador arranca solo y te avisa con sonido o voz.',
    ),
    en: ConceptText(
      title: 'Rest between sets',
      aliases: ['inter-set rest', 'rest periods', 'set recovery'],
      summary:
          'The pause between finishing one set and starting the next so your breathing, muscle ATP stores and focus recover enough to perform quality reps again.',
      body: [
        'Old gym lore claimed 30–45 second rests were best for muscle growth because of the "burn". Modern studies consistently show the opposite: cutting rest too short slashes reps on subsequent sets and lowers total effective tension.',
        'Practical guidelines by movement type:',
        '• Heavy compound lifts (squats, deadlifts, bench press, weighted pull-ups): 2 to 4 minutes.',
        '• Moderate compounds and machines (rows, pulldowns, leg press, lunges): 90 seconds to 2.5 minutes.',
        '• Isolation and smaller muscles (curls, pushdowns, lateral raises, calves, abs): 60 to 90 seconds.',
      ],
      example:
          'Pressing 60 kg for 10 reps, resting just 45 s and dropping to 5 reps costs you half your productive volume. Resting 2 minutes often lets you hit 9–10 strong reps again.',
      inApp:
          'Set a target rest per exercise in your routine or tap Rest while training to enable auto-rest: checking off a set starts the countdown automatically with beeps and optional voice cues.',
    ),
  ),
  TrainingConcept(
    key: 'deload',
    topic: ConceptTopic.progression,
    art: ConceptArtId.deload,
    related: ['overtraining_fatigue', 'plateau', 'supercompensation_sleep', 'progressive_overload'],
    es: ConceptText(
      title: 'Descarga (semana de descarga / deload)',
      aliases: ['deload', 'semana de descarga', 'bajar carga', 'desfatiga'],
      summary:
          'Es una reducción planificada y temporal de la exigencia (menos series, menos peso o mayor RIR) durante unos 5 a 7 días para eliminar la fatiga acumulada sin perder tus ganancias.',
      body: [
        'Cada semana de entrenamiento duro suma dos cosas: adaptación positiva (fuerza y músculo) y fatiga residual (sistema nervioso, tendones y articulaciones). Tras 4 a 8 semanas intensas, la fatiga puede tapar tu fuerza real y frenar tu avance.',
        'Hacer una semana de descarga NO es perder el tiempo ni retroceder: la fatiga desaparece en pocos días mientras que el músculo y la fuerza ganados se mantienen durante semanas. Al terminar la descarga sueles volver sintiendo los pesos más livianos.',
        'Dos formas sencillas de hacerla: 1) mantener tus pesos habituales pero hacer la mitad de las series quedando lejos del fallo (RIR 3–4), o 2) reducir un 10 %–20 % el peso cuidando una técnica impecable.',
      ],
      example:
          'Si llevas 6 semanas subiendo cargas y notas pesadez articular, sueño inquieto o 3 sesiones seguidas estancado en 80 kg, bajar una semana a 2 series suaves con 70–72 kg permite que a la siguiente superes los 80 kg con frescura.',
      inApp:
          'Cuando AvanzarFIT detecta que llevas 3 sesiones seguidas sin mejorar en un ejercicio de fuerza, su sugerencia de progresión te propone automáticamente una pequeña descarga del 10 % para retomar impulso.',
    ),
    en: ConceptText(
      title: 'Deload (deload week)',
      aliases: ['deload week', 'planned recovery week', 'backing off'],
      summary:
          'A planned, short reduction in training stress (fewer sets, lighter load or higher RIR) for 5–7 days to clear accumulated fatigue while keeping your gains.',
      body: [
        'Hard training builds both fitness and residual fatigue in your joints, tendons and nervous system. After 4 to 8 tough weeks, accumulated fatigue can mask your true strength and stall progress.',
        'A deload is never wasted time: fatigue dissipates within days while muscle and strength adaptations stick around much longer, often letting you rebound past previous records right afterward.',
        'Two simple ways to deload: 1) cut your working sets roughly in half while staying 3–4 reps shy of failure, or 2) reduce weights by 10%–20% and focus on crisp technique.',
      ],
      example:
          'After six hard weeks and three stalled sessions at 80 kg, spending one week doing 2 smooth sets at 70–72 kg lets your joints and nervous system freshen up to push past 80 kg next week.',
      inApp:
          'When AvanzarFIT spots 3 consecutive stalled sessions on a weighted lift, its progression hint automatically suggests a 10% deload so you can reset and build back stronger.',
    ),
  ),
  TrainingConcept(
    key: 'training_splits',
    topic: ConceptTopic.progression,
    target: ConceptAppTarget.routines,
    related: ['training_frequency', 'weekly_volume', 'consistency_adherence', 'active_rest'],
    es: ConceptText(
      title: 'División de entrenamiento (Split: Full Body, Torso-Pierna, PPL)',
      aliases: ['split', 'torso pierna', 'upper lower', 'push pull legs', 'empuje tiron pierna', 'full body', 'weider', 'bro split'],
      summary:
          'Es la manera en que organizas qué grupos musculares entrenas en cada sesión de la semana según los días que tienes disponibles.',
      body: [
        'Ninguna división es mágica por sí sola; la mejor es la que se adapta a tus días reales y te permite cumplir un buen volumen semanal con frecuencia adecuada:',
        '• Full Body (Cuerpo completo, ideal para 2 o 3 días/semana): trabajas tren superior e inferior en cada sesión con pocos ejercicios compuestos. Si faltas un día, ningún músculo se queda sin entrenar esa semana.',
        '• Torso-Pierna (Upper-Lower, ideal para 4 días/semana): dos días de tren superior y dos de tren inferior; equilibrio excelente entre estímulo y recuperación.',
        '• Empuje-Tirón-Pierna (PPL, común en 3, 5 o 6 días/semana): un día pecho/hombro/tríceps, otro espalda/bíceps y otro piernas.',
        '• Por grupo muscular ("Bro split") o Híbrida (ej. Torso + Pierna + Full Body): útiles cuando quieres especializar o adaptar días concretos.',
      ],
      example:
          'Si puedes entrenar lunes, miércoles y viernes, una Full Body (A, B, C) o una rotación PPL continua que sigue donde quedaste te dará mejores resultados que una rutina pensada para 6 días que nunca logras completar.',
      inApp:
          'En la pestaña Rutinas puedes crear Divisiones que rotan solas en orden (aunque una semana entrenes menos días, Inicio siempre sabe cuál sigue) o cargar Programas preestablecidos listos para empezar.',
    ),
    en: ConceptText(
      title: 'Training split (Full Body, Upper-Lower, PPL)',
      aliases: ['workout split', 'upper lower', 'push pull legs', 'ppl', 'full body', 'bro split'],
      summary:
          'How you divide muscle groups across your weekly sessions based on how many days you can train.',
      body: [
        'No split is magic on its own—the best split matches your calendar and lets you hit productive weekly volume with good recovery:',
        '• Full Body (great for 2–3 days/week): trains upper and lower body each session with staple lifts; missing one day never leaves a muscle untrained all week.',
        '• Upper-Lower (ideal for 4 days/week): two upper-body and two lower-body days—an outstanding balance of frequency and recovery.',
        '• Push-Pull-Legs (PPL, popular for 3–6 days/week): separates pushing muscles (chest/shoulders/triceps), pulling muscles (back/biceps) and lower body.',
        '• Body-part ("Bro split") or Hybrid (e.g. Upper + Lower + Full Body): flexible options for custom schedules.',
      ],
      example:
          'Training Monday, Wednesday and Friday works wonderfully with a 3-day Full Body plan or a rotating split that picks up right where you left off.',
      inApp:
          'In the Routines tab you can build rotating Splits (Home automatically suggests whichever routine is next in line) or pick from ready-made Preset programs.',
    ),
  ),
  TrainingConcept(
    key: 'double_progression',
    topic: ConceptTopic.progression,
    art: ConceptArtId.doubleProgression,
    related: ['progressive_overload', 'rir', 'deload', 'plateau'],
    es: ConceptText(
      title: 'Doble progresión',
      aliases: ['rango de repeticiones', 'progresar en reps y peso', '8 a 12 repeticiones'],
      summary:
          'Método práctico para aplicar la sobrecarga progresiva: primero aumentas repeticiones dentro de un rango fijo manteniendo el mismo peso y, cuando alcanzas el tope en todas las series, subes el peso y vuelves al mínimo del rango.',
      body: [
        'Intentar subir discos a la barra todas las semanas funciona solo las primeras semanas; muy pronto los saltos de 2,5 kg se vuelven demasiado grandes (sobre todo en hombros, brazos o mancuernas) y te estancas o pierdes la técnica.',
        'La doble progresión resuelve esto dándote peldaños intermedios: eliges un rango (por ejemplo, 3 series de 8 a 12 repeticiones). Mientras estés debajo de 12, tu meta sesión a sesión es sumar 1 repetición en alguna serie con el mismo peso.',
        'Recién el día en que logras completar 12, 12 y 12 con buena forma en todas las series, te ganaste el derecho de subir un escalón de peso en la siguiente sesión, bajando de nuevo a unas 8 repeticiones para repetir el ciclo.',
      ],
      example:
          'Con mancuernas de 14 kg en press de hombros (meta 8–12): Semana 1 haces 10, 9, 8. Semana 2 haces 11, 10, 9. Semana 4 logras 12, 12, 12. En la Semana 5 pasas a mancuernas de 16 kg y haces 8, 8, 8.',
      inApp:
          'Es exactamente el motor que usa AvanzarFIT en sus sugerencias de progresión durante tu entrenamiento: lee tu rango de repeticiones (de 8 a 12 si no fijas uno en la rutina), te propone +1 rep mientras subes y te indica cuándo aumentar el peso (o pasar a una banda más fuerte).',
    ),
    en: ConceptText(
      title: 'Double progression',
      aliases: ['rep range progression', '8-12 reps progression'],
      summary:
          'A practical way to apply progressive overload: first add reps within a target range at the same weight; once every set hits the top of the range, add weight and drop back to the bottom of the range.',
      body: [
        'Adding weight to the bar every single week stalls quickly—especially on smaller muscles or dumbbells where even a 2 kg jump is a big percentage increase.',
        'Double progression gives you smooth intermediate steps: pick a rep range (say, 3 sets of 8–12). Keep the load steady and aim to add a rep here and there across sessions.',
        'Once you hit 12, 12, 12 with clean form across all working sets, you increase the weight by one small step next session and build back up from 8 reps.',
      ],
      example:
          'Shoulder pressing 14 kg dumbbells (target 8–12): Week 1 you hit 10, 9, 8; Week 2 you hit 11, 10, 9; Week 4 you hit 12, 12, 12. Week 5 you move to 16 kg dumbbells for 8, 8, 8.',
      inApp:
          'This is the exact logic behind AvanzarFIT’s live progression hints while you train—guiding you rep by rep to the top of your range (8 to 12 by default, unless you set one in the routine) before suggesting a weight jump.',
    ),
  ),
  TrainingConcept(
    key: 'joint_vs_muscle_pain',
    topic: ConceptTopic.progression,
    related: ['doms', 'technical_failure', 'warmup_sets', 'deload'],
    es: ConceptText(
      title: 'Dolor muscular del esfuerzo vs. dolor articular',
      aliases: ['lesion', 'dolor agudo', 'molestia articular', 'tendinitis', 'seguridad'],
      summary:
          'Aprender a distinguir la fatiga o ardor normal de un músculo trabajando frente a una punzada articular o tendinosa es la habilidad más importante para entrenar muchos años sin lesionarte.',
      body: [
        '• Esfuerzo muscular normal: se siente como ardor, pesadez o congestión amplia en la parte carnosa del músculo durante la serie (que cede segundos después de soltar el peso) o como rigidez simétrica a las 24–48 horas (agujetas).',
        '• Señal de alerta (dolor articular, tendinoso o nervioso): es agudo, punzante, eléctrico o muy localizado en un punto exacto (hombro frontal, codo, muñeca, rodilla o columna), aparece en un solo lado o empeora al cargar peso.',
        'Nunca "entrenes encima" de un dolor punzante esperando que se caliente y se pase: detén la serie, revisa la técnica, prueba otro agarre o ejercicio que no moleste (por ejemplo, agarre neutro con mancuernas en vez de barra recta) y consulta si persiste.',
      ],
      example:
          'Sentir que los muslos queman en las últimas repeticiones de una prensa es fatiga normal; sentir un pinchazo agudo debajo de la rótula o en la ingle al bajar es señal inmediata de parar y ajustar.',
      inApp:
          'Cada ficha de técnica del catálogo incluye un consejo específico de seguridad articular y los errores posturales más frecuentes que conviene evitar.',
      caution:
          'Ante dolor agudo, inflamación, adormecimiento o pérdida de fuerza repentina, suspende el ejercicio y acude a un médico o fisioterapeuta.',
    ),
    en: ConceptText(
      title: 'Normal muscle effort vs. joint pain',
      aliases: ['injury prevention', 'sharp pain', 'tendon pain', 'joint discomfort'],
      summary:
          'Telling normal muscular burn apart from sharp joint or tendon pain is the single most valuable skill for staying injury-free over years of training.',
      body: [
        '• Normal muscular effort: a broad burning, fullness or heavy fatigue in the belly of the muscle during a set that fades shortly after racking the weight, or symmetrical soreness 24–48 hours later.',
        '• Warning pain (joint, tendon or nerve): sharp, stabbing, pinching, shooting or pinpoint pain inside a joint (front of the shoulder, elbow, wrist, knee or spine), often one-sided.',
        'Never push through sharp pain hoping to "tough it out": stop the set, check form, switch to a pain-free grip or variation (such as neutral-grip dumbbells instead of a straight bar), and get persistent pain checked.',
      ],
      example:
          'A deep burn across both quads on leg press is normal effort; a sharp pinch right under one kneecap or in your lower back is a clear stop sign.',
      inApp:
          'Every technique card in AvanzarFIT includes common form mistakes and a dedicated joint-safety tip.',
      caution:
          'Stop immediately and consult a physician or physical therapist if you experience sharp pain, swelling, numbness or sudden weakness.',
    ),
  ),
  TrainingConcept(
    key: 'doms',
    topic: ConceptTopic.progression,
    related: ['joint_vs_muscle_pain', 'active_rest', 'progressive_overload', 'supercompensation_sleep'],
    es: ConceptText(
      title: 'DOMS (Dolor muscular tardío o agujetas)',
      aliases: ['agujetas', 'dolor post entreno', 'molestia muscular', 'acido lactico mito'],
      summary:
          'Es la sensibilidad o rigidez muscular que aparece entre 12 y 48 horas después de un ejercicio nuevo, desacostumbrado o con mucha tensión en el estiramiento.',
      body: [
        'Contrario al viejo mito, las agujetas NO son "cristales de ácido láctico" (el lactato se limpia de la sangre en menos de una hora tras entrenar). Se deben a microestrés mecánico e inflamación reparadora normal en las fibras y su tejido conectivo, sobre todo por la fase excéntrica (la bajada).',
        'Tener muchas agujetas NO significa que entrenaste mejor, y dejar de sentirlas cuando tu cuerpo se acostumbra a tu rutina NO significa que el entrenamiento dejó de funcionar. El verdadero indicador de progreso es que tu fuerza, repeticiones o control mejoren con las semanas.',
        'Si tienes agujetas leves o moderadas puedes entrenar calentando bien o hacer descanso activo (caminar alivia la rigidez); si son tan intensas que alteran tu postura o te impiden mover la articulación completa, dale un día más a ese músculo.',
      ],
      example:
          'La primera semana que incluyes peso muerto rumano o zancadas es normal sentir los isquios y glúteos sensibles por dos días. A la tercera semana casi no duelen al día siguiente, aunque estés levantando 10 kg más y ganando más músculo.',
      inApp:
          'Por eso AvanzarFIT evalúa tu avance en Progreso con datos objetivos (peso, repeticiones, volumen y récords) y no por qué tan cansado o adolorido terminaste.',
    ),
    en: ConceptText(
      title: 'DOMS (Delayed onset muscle soreness)',
      aliases: ['muscle soreness', 'post workout soreness', 'lactic acid myth'],
      summary:
          'The muscle tenderness and stiffness that peaks 24 to 48 hours after unfamiliar exercise or movements with heavy eccentric stretching.',
      body: [
        'Despite the old myth, DOMS is not caused by lactic acid (lactate clears within an hour of finishing). It comes from microscopic mechanical stress and normal repair signalling, especially from the lowering (eccentric) phase.',
        'Severe soreness does NOT mean a better workout, and minimal soreness once you adapt to a routine does NOT mean you stopped growing. Objective progression in load, reps and control is what proves a plan works.',
        'Light soreness usually loosens up after a thorough warm-up or an active recovery walk; if soreness is so intense it alters your posture or limits range of motion, give that muscle another day.',
      ],
      example:
          'Your first week doing Romanian deadlifts or lunges often leaves your legs sore for two days. By week three soreness is mild even though you are lifting 10 kg more and building more muscle.',
      inApp:
          'AvanzarFIT tracks progress through objective metrics—weights, reps, volume and records—rather than chasing soreness.',
    ),
  ),
];
