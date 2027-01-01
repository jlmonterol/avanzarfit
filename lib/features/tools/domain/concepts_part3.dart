import 'concepts.dart';

/// Conceptos 41 a 60 (Método del plato saludable → Superseries y circuitos).
const List<TrainingConcept> conceptsPart3 = [
  TrainingConcept(
    key: 'healthy_plate',
    topic: ConceptTopic.nutritionBody,
    art: ConceptArtId.healthyPlate,
    target: ConceptAppTarget.nutrition,
    related: ['macronutrients', 'micronutrients', 'caloric_balance', 'consistency_adherence'],
    es: ConceptText(
      title: 'Método del plato saludable (50 % · 25 % · 25 %)',
      aliases: ['plato de harvard', 'plato minsa', 'proporciones del plato', 'armar comidas'],
      summary:
          'Guía visual sencilla para equilibrar tus comidas principales sin vivir pesando cada gramo: la mitad del plato en verduras/vegetales, un cuarto en alimentos ricos en proteína y un cuarto en carbohidratos de calidad.',
      body: [
        '• 50 % Verduras y hortalizas (y fruta según el modelo): aportan volumen que sacia, fibra, agua, antioxidantes, vitaminas y minerales con muy pocas calorías.',
        '• 25 % Proteínas de calidad: pollo, pescado, huevos, carnes magras, lácteos altos en proteína, tofu o legumbres, fundamentales para reparar masa muscular.',
        '• 25 % Carbohidratos complejos: papa, yuca, plátano, arroz, avena, pasta, quinua o pan integral, ajustables hacia arriba en días de mucho desgaste deportivo.',
        'Existen variantes reconocidas como el modelo de Harvard/Canadá (agrupa frutas con vegetales y legumbres/frutos secos junto a proteínas) y el modelo del Minsa en Latinoamérica (cuenta las legumbres dentro del cuarto de carbohidratos y deja fruta aparte).',
      ],
      example:
          'En el almuerzo: medio plato de ensalada fresca y brócoli salteado, un cuarto de filete de pescado o pollo a la plancha y un cuarto de arroz o papa cocida, acompañado de agua.',
      inApp:
          'En Herramientas → Nutrición puedes armar tus comidas con 523 alimentos reales, alternar entre los modelos Harvard y Minsa, ver el gráfico circular de tu plato y guardar tus platos frecuentes.',
    ),
    en: ConceptText(
      title: 'Healthy plate method (50% · 25% · 25%)',
      aliases: ['harvard plate', 'minsa plate', 'balanced meal proportions'],
      summary:
          'A simple visual guide for balanced meals: fill half your plate with vegetables, one quarter with quality protein and one quarter with wholesome carbohydrates.',
      body: [
        '• 50% Vegetables (and fruit depending on model): high-volume, fiber-rich foods packed with vitamins, minerals and satiety for very few calories.',
        '• 25% Quality proteins: poultry, fish, eggs, lean meats, Greek yogurt/cheese, tofu or legumes to support muscle repair.',
        '• 25% Complex carbohydrates: potatoes, rice, oats, whole-grain pasta, plantains or quinoa to fuel training.',
        'Well-known variations include the Harvard/Canada plate (fruits grouped with vegetables; legumes and nuts with proteins) and the Latin American Minsa model (legumes counted in the carb quarter and fruit on the side).',
      ],
      example:
          'Lunch with half a plate of mixed salad and roasted broccoli, a quarter plate of grilled chicken or fish, and a quarter plate of rice or boiled potatoes.',
      inApp:
          'In Tools → Nutrition you can assemble meals from 523 USDA foods, switch between Harvard and Minsa plate models to check your proportions, and save favourite plates.',
    ),
  ),
  TrainingConcept(
    key: 'micronutrients',
    topic: ConceptTopic.nutritionBody,
    target: ConceptAppTarget.nutrition,
    related: ['healthy_plate', 'macronutrients', 'hydration_electrolytes', 'supercompensation_sleep'],
    es: ConceptText(
      title: 'Micronutrientes (vitaminas, minerales y % Valor Diario)',
      aliases: ['vitaminas y minerales', 'hierro calcio zinc magnesio', 'vitamina d', 'valor diario vd'],
      summary:
          'A diferencia de los macronutrientes, las vitaminas y los minerales no aportan calorías, pero son indispensables en pequeñas cantidades para producir energía, transportar oxígeno, contraer músculos y fortalecer huesos.',
      body: [
        'Puedes cumplir tus calorías y gramos de proteína a base de ultraprocesados y aun así sentirte agotado si te faltan micronutrientes clave para quien entrena: hierro (transporte de oxígeno; su falta causa fatiga rápida), calcio y vitamina D (salud ósea y función muscular), magnesio y potasio (contracción y sistema nervioso), zinc y vitaminas del complejo B (metabolismo energético) y vitamina C (colágeno y defensas).',
        'El % de Valor Diario (% VD) indica qué parte de la recomendación diaria de referencia para un adulto cubre una comida: menos de 5 % se considera aporte bajo y 20 % o más se considera una fuente rica en ese nutriente.',
        'La forma más segura y efectiva de cubrirlos es variar colores y grupos de alimentos reales a lo largo de la semana, reservando suplementos específicos para deficiencias confirmadas por un médico.',
      ],
      example:
          'Combinar huevos o sardinas (vitamina D, B12, selenio), espinaca o lentejas con limón/naranja (hierro + vitamina C que mejora su absorción) y semillas o frutos secos (magnesio y zinc) eleva tu aporte diario sin pastillas innecesarias.',
      inApp:
          'En Herramientas → Nutrición cada plato muestra el desglose detallado y el % del Valor Diario de 10 minerales y 12 vitaminas a partir de datos del USDA.',
    ),
    en: ConceptText(
      title: 'Micronutrients (vitamins, minerals and % Daily Value)',
      aliases: ['vitamins and minerals', 'iron calcium magnesium zinc', 'vitamin d', 'daily value dv'],
      summary:
          'Vitamins and minerals supply zero calories, yet small daily amounts are essential for oxygen transport, bone strength, nerve signalling, immunity and energy metabolism.',
      body: [
        'Hitting calorie and protein targets on ultra-processed foods alone can still leave performance flat if key micronutrients lag behind—such as iron (oxygen delivery), calcium and vitamin D (bone and muscle function), magnesium and potassium (contraction and recovery), zinc and B-vitamins (energy metabolism) and vitamin C (collagen synthesis).',
        'Percent Daily Value (% DV) shows how much of a standard daily reference target a meal provides: 20% DV or higher indicates a nutrient-rich source.',
        'Eating a colourful variety of whole foods across the week covers most needs naturally; save targeted supplements for deficiencies confirmed by bloodwork.',
      ],
      example:
          'Pairing eggs or fatty fish (vitamin D, B12), lentils or leafy greens with citrus (iron plus vitamin C to boost absorption) and nuts or seeds (magnesium, zinc) builds strong micronutrient coverage.',
      inApp:
          'In Tools → Nutrition, every plate you build breaks down 10 minerals and 12 vitamins with their exact % Daily Value from USDA data.',
    ),
  ),
  TrainingConcept(
    key: 'mobility_vs_stretching',
    topic: ConceptTopic.progression,
    art: ConceptArtId.mobilityVsStretching,
    related: ['rom', 'warmup_sets', 'active_rest', 'joint_vs_muscle_pain'],
    es: ConceptText(
      title: 'Movilidad articular vs. estiramiento (dinámico y estático)',
      aliases: ['flexibilidad', 'estiramientos antes de entrenar', 'movilidad dinamica', 'elongacion'],
      summary:
          'La flexibilidad pasiva es cuánto puede estirarse un músculo relajado; la movilidad es tu capacidad de controlar activamente una articulación en todo su recorrido con fuerza y estabilidad.',
      body: [
        'Saber cuándo usar cada tipo mejora tu rendimiento y cuida tus articulaciones:',
        '• Antes de entrenar → Movilidad dinámica: movimientos fluidos y controlados sin quedarse quieto largo rato (círculos escapulares, rotaciones torácicas, apertura de caderas, sentadillas profundas suaves, dislocaciones suaves con banda). Lubrica las articulaciones, sube la temperatura y prepara al sistema nervioso para producir fuerza.',
        '• Después de entrenar o en sesiones aparte → Estiramiento estático: mantener una postura de estiramiento suave y cómodo entre 20 y 45 segundos respirando profundo. Hacer estiramientos estáticos largos e intensos justo antes de levantar pesado o esprintar puede reducir temporalmente tu potencia en esa serie.',
      ],
      example:
          'Antes de hacer sentadillas conviene hacer 2 minutos de movilidad dinámica de tobillo y cadera seguidos de series de aproximación; al terminar la rutina o por la noche puedes estirar isquios y flexores de cadera de forma pausada.',
      inApp:
          'Puedes usar el Temporizador de descanso o un circuito corto en el Timer para guiar rutinas rápidas de movilidad o sesiones de estiramiento por tiempo.',
    ),
    en: ConceptText(
      title: 'Joint mobility vs. stretching (dynamic and static)',
      aliases: ['flexibility', 'dynamic warm up', 'static stretching', 'joint mobility'],
      summary:
          'Passive flexibility is how far a relaxed muscle can lengthen; mobility is your ability to actively control a joint through its full range with strength and stability.',
      body: [
        'Matching the right method to the right moment improves both performance and joint health:',
        '• Before training → Dynamic mobility: controlled, active movement through range (hip openers, thoracic rotations, ankle rocks, light band pull-aparts, deep bodyweight squats). It warms tissues, lubricates joints and primes force output.',
        '• After training or in separate sessions → Static stretching: holding a gentle, comfortable stretch for 20–45 seconds with slow breathing. Long, intense static holds right before heavy lifting or sprinting can temporarily dull peak power.',
      ],
      example:
          'Open leg day with 2 minutes of dynamic ankle and hip mobility plus ramp-up sets; save long hamstring and hip-flexor holds for post-workout cool-downs or rest days.',
      inApp:
          'Use Quick Rest or a simple Circuit in the Timer tab to pace timed mobility flows or post-workout stretching.',
    ),
  ),
  TrainingConcept(
    key: 'agonist_synergist',
    topic: ConceptTopic.strength,
    related: ['compound_isolation', 'weekly_volume', 'mind_muscle', 'supersets'],
    es: ConceptText(
      title: 'Músculo principal (agonista), secundario (sinergista) y antagonista',
      aliases: ['musculos primarios y secundarios', 'verde y azul', 'estabilizadores', 'antagonistas'],
      summary:
          'En cada ejercicio hay un músculo protagonista que lleva la mayor carga (agonista), músculos ayudantes que colaboran en el movimiento (sinergistas) y el músculo del lado opuesto que se estira y da control (antagonista).',
      body: [
        '• Agonista (principal): el motor directo del ejercicio. Por ejemplo, el pecho en el press de banca o el dorsal en las dominadas.',
        '• Sinergistas (secundarios): asisten al principal para completar el gesto. En el press de banca ayudan los tríceps y el deltoides frontal; en las dominadas ayudan los bíceps y la espalda alta. Como sí reciben estímulo real pero menor que en un ejercicio propio, en la planificación moderna suelen contarse como media serie (0,5) para su volumen semanal.',
        '• Antagonista: el músculo que hace la acción contraria (bíceps frente a tríceps; pecho frente a espalda alta; cuádriceps frente a isquiotibiales). Entrenar en equilibrio agonistas y antagonistas protege la postura y las articulaciones.',
      ],
      example:
          'Si haces 4 series de press de banca y 4 de remo con barra (antagonistas entre sí), trabajas de forma equilibrada pecho y espalda, mientras tríceps y bíceps ya suman 2 series equivalentes (4 × 0,5) como secundarios.',
      inApp:
          'En todas las figuras anatómicas de AvanzarFIT el músculo principal se pinta en verde y los secundarios en azul; y en Progreso → Series semanales por músculo cada serie hecha suma 1 al verde y 0,5 a los azules.',
    ),
    en: ConceptText(
      title: 'Primary (agonist), secondary (synergist) and antagonist muscles',
      aliases: ['prime mover', 'helper muscles', 'opposing muscles', 'green and blue muscles'],
      summary:
          'Every lift has a prime mover doing most of the work (agonist), helper muscles assisting the joint action (synergists) and opposing muscles across the joint (antagonists).',
      body: [
        '• Agonist (primary): the main target muscle—such as chest in a bench press or lats in a pull-up.',
        '• Synergists (secondary): muscles that assist the lift—triceps and front delts on bench press; biceps and upper back on pull-ups. Because they receive meaningful but partial stimulus, modern volume tracking typically counts them as 0.5 sets.',
        '• Antagonist: the opposing muscle group (biceps vs. triceps, chest vs. upper back, quads vs. hamstrings). Balancing opposing pairs keeps posture and joints healthy.',
      ],
      example:
          'Doing 4 sets of bench press and 4 sets of barbell rows balances opposing upper-body muscles while giving triceps and biceps 2 fractional sets (4 × 0.5) each.',
      inApp:
          'AvanzarFIT colors the primary muscle green and secondary muscles blue on every body figure, and counts 1.0 set for green and 0.5 sets for blue in Weekly sets by muscle.',
    ),
  ),
  TrainingConcept(
    key: 'neat',
    topic: ConceptTopic.nutritionBody,
    related: ['bmr_tdee', 'caloric_balance', 'active_rest', 'body_recomposition'],
    es: ConceptText(
      title: 'NEAT (Actividad diaria fuera del entrenamiento)',
      aliases: ['pasos diarios', 'caminar', 'gasto calorico diario', 'non exercise activity thermogenesis', 'vida activa'],
      summary:
          'Son todas las calorías que gastas moviéndote en tu vida cotidiana fuera del gimnasio o del deporte: caminar, subir escaleras, trabajar de pie, cargar compras o hacer tareas del hogar.',
      body: [
        'Mucha gente se sorprende al saber que 1 hora intensa de pesas quema unas 250 a 400 kcal, mientras que la diferencia de NEAT entre alguien que pasa 14 horas sentado y alguien que camina 8.000–10.000 pasos y se mantiene activo en el día puede superar fácilmente las 500 a 800 kcal diarias.',
        'Además, cuando haces dieta (déficit calórico), el cuerpo tiende de forma inconsciente a ahorrarse energía haciendo que te muevas menos el resto del día; si no cuidas tus pasos diarios, la pérdida de grasa se frena aunque comas poco.',
        'Aumentar tu NEAT caminando más es la herramienta más amable para perder grasa y mejorar la salud cardiovascular porque no genera hambre voraz ni resta recuperación a tus piernas.',
      ],
      example:
          'Bajarte unas cuadras antes, caminar 15 minutos después de almorzar y cenar y usar escaleras puede sumar 4.000 pasos extra al día, equivalentes a más de 1.000–1.500 kcal semanales sin pisar una caminadora.',
      inApp:
          'En Herramientas → Calorías y proteína tu nivel de actividad diaria ajusta el factor del GET/TDEE, y también puedes registrar tus caminatas en Running → Caminata si quieres llevar su distancia.',
    ),
    en: ConceptText(
      title: 'NEAT (Non-exercise activity thermogenesis)',
      aliases: ['daily steps', 'everyday movement', 'walking for fat loss'],
      summary:
          'All the calories you burn through everyday movement outside formal workouts—walking, climbing stairs, standing, errands and household chores.',
      body: [
        'A hard hour of lifting burns roughly 250–400 kcal, whereas the daily NEAT gap between a mostly sedentary desk day and an active 8,000–10,000-step day can easily exceed 500–800 kcal.',
        'During a calorie deficit your body subconsciously tries to conserve energy by moving less; keeping daily steps steady prevents unexpected fat-loss stalls.',
        'Walking more is the gentlest fat-loss multiplier available—it burns energy and aids recovery without spiking appetite or taxing your joints.',
      ],
      example:
          'Adding two 15-minute walks after meals and taking the stairs adds ~3,500–4,000 daily steps—burning well over 1,000 extra kcal per week with zero recovery cost.',
      inApp:
          'Your daily activity level shapes your TDEE multiplier in Tools → Calories and protein, and you can also log dedicated walks under Running → Walk.',
    ),
  ),
  TrainingConcept(
    key: 'plyometrics_power',
    topic: ConceptTopic.strength,
    related: ['movement_phases', 'bilbo_method', 'warmup_sets', 'joint_vs_muscle_pain'],
    es: ConceptText(
      title: 'Pliometría y potencia explosiva',
      aliases: ['saltos al cajon', 'box jump', 'entrenamiento pliometrico', 'ciclo estiramiento acortamiento', 'explosividad'],
      summary:
          'Ejercicios rápidos y reactivos (saltos, rebotes cortos, lanzamientos o flexiones explosivas) que entrenan a tus músculos y tendones para producir mucha fuerza en fracciones de segundo.',
      body: [
        'Aprovechan el "ciclo de estiramiento-acortamiento": igual que un resorte o una banda elástica, cuando un músculo y su tendón se estiran rápido y enseguida se contraen, devuelven energía elástica acumulada produciendo más potencia.',
        'Reglas clave para hacer pliometría bien y sin lesionarse:',
        '• Calidad sobre fatiga: se hacen al principio de la sesión (después de calentar bien), en series cortas de 3 a 6 repeticiones explosivas y con buen descanso. Hacer 30 saltos al cajón agotado aumenta el riesgo de tropezar y deja de entrenar potencia.',
        '• Aterriza suave y silencioso: amortigua con cadera y rodillas alineadas con los pies; para cuidar tendones, en saltos al cajón es mejor subir saltando y bajar dando un paso.',
      ],
      example:
          'Hacer 3 series de 5 saltos al cajón o sentadillas con salto aterrizando con suavidad antes de tu entrenamiento de pierna o de carrera mejora tu reactividad sin agotarte.',
      inApp:
          'En el catálogo encontrarás ejercicios explosivos como salto al cajón, salto horizontal, sentadilla y zancada con salto, flexiones con palmada, dominadas explosivas y lanzamiento de balón medicinal.',
      caution:
          'Si tienes sobrepeso importante o dolor actual en rodillas, tobillos o tendón de Aquiles, construye primero fuerza base sin impacto antes de introducir saltos intensos.',
    ),
    en: ConceptText(
      title: 'Plyometrics and explosive power',
      aliases: ['jump training', 'box jumps', 'stretch shortening cycle', 'explosiveness'],
      summary:
          'Fast, reactive movements—jumps, bounds, throws and clap push-ups—that train muscles and tendons to produce high force in fractions of a second.',
      body: [
        'Plyometrics harness the stretch-shortening cycle: like a coiled spring, a rapid pre-stretch immediately followed by contraction releases stored elastic energy for greater power.',
        'Two rules keep plyometrics safe and effective:',
        '• Quality over exhaustion: place them early in the session right after warming up, using crisp sets of 3–6 explosive reps with full rest—not high-rep fatigue marathons where landings get sloppy.',
        '• Quiet, athletic landings: absorb force softly with knees tracking over toes; on box jumps, jump up explosively and step down one foot at a time to spare your Achilles tendons.',
      ],
      example:
          'Performing 3 sets of 5 crisp box jumps or jump squats with soft landings right after your warm-up builds lower-body power without draining your main squats.',
      inApp:
          'Find explosive options across the catalog including box jumps, broad jumps, jump squats, clap push-ups, explosive pull-ups and medicine ball slams.',
      caution:
          'Build foundational strength first and avoid high-impact jumping if you currently have acute knee, ankle or Achilles tendon pain.',
    ),
  ),
  TrainingConcept(
    key: 'protein_powder',
    topic: ConceptTopic.nutritionBody,
    target: ConceptAppTarget.energy,
    related: ['macronutrients', 'creatine', 'healthy_plate', 'body_recomposition'],
    es: ConceptText(
      title: 'Proteína en polvo (suero / whey, aislada y vegetal)',
      aliases: ['whey protein', 'isolate', 'batido de proteina', 'caseina', 'proteina vegetal', 'suplemento proteina'],
      summary:
          'Es simplemente proteína extraída de alimentos reales (como leche, soya o arveja), filtrada y secada en polvo para ayudarte de forma práctica a completar tu requerimiento diario de proteína.',
      body: [
        'Un mito frecuente es creer que la proteína en polvo es un fármaco, un esteroide o un producto mágico que hace crecer el músculo solo. En realidad es comida concentrada: aporta los mismos aminoácidos que el pollo, los huevos, el pescado o las legumbres. Si ya cubres tu proteína diaria con tus platos, no la necesitas.',
        '¿Cuándo sí aporta valor? Por pura comodidad, digestión rápida o costo por gramo de proteína cuando andas con poco tiempo, desayunas ligero o te cuesta llegar a tu meta masticando más comida sólida.',
        'Tipos más comunes:',
        '• Suero concentrado (Whey Concentrate): ~75 %–80 % de proteína con mínima grasa y lactosa; excelente calidad y la mejor relación precio-beneficio para la mayoría.',
        '• Suero aislado (Whey Isolate): filtrado extra (~90 % de proteína y casi cero lactosa); útil si eres intolerante a la lactosa o estás afinando calorías.',
        '• Vegetal (soya, o mezcla de arveja y arroz): opción completa y efectiva si no consumes lácteos.',
      ],
      example:
          'Si tu meta diaria son 130 g de proteína y con tus tres comidas llegas a 105 g, un batido con agua, leche o avena (1 cazo estándar aporta ~24–25 g de proteína) completa el día en un minuto.',
      inApp:
          'Calcula cuántos gramos totales necesitas al día en Herramientas → Calorías y proteína, y registra tus comidas o batidos en Herramientas → Nutrición (donde la proteína en polvo está incluida en la base de alimentos).',
      caution:
          'Prefiere marcas con registro sanitario claro y tabla nutricional transparente (evita "mezclas propietarias" o amino-spiking). Consulta a tu médico si padeces enfermedad renal.',
    ),
    en: ConceptText(
      title: 'Protein powder (whey, isolate and plant-based)',
      aliases: ['whey protein', 'whey isolate', 'casein', 'plant protein', 'protein shake'],
      summary:
          'Filtered, dried protein extracted from whole foods (milk, soy, peas or rice)—offering a convenient way to hit your daily protein target.',
      body: [
        'A common myth treats protein powder like a drug or magic muscle builder. In reality it is simply convenient food supplying the exact same amino acids found in chicken, eggs, fish, dairy or legumes. If whole meals already hit your target, powder is completely optional.',
        'Where it shines is practicality: busy mornings, post-workout travel or days when chewing another large solid meal feels tough.',
        'Common varieties:',
        '• Whey Concentrate (~75%–80% protein): great amino-acid profile and best value for most people who tolerate dairy.',
        '• Whey Isolate (~90% protein, virtually lactose-free): ideal if lactose bothers your digestion or you want maximum protein per calorie.',
        '• Plant-based (soy isolate or pea + rice blends): effective, complete dairy-free alternatives.',
      ],
      example:
          'If your daily target is 130 g of protein and your meals total 105 g, one standard scoop (~24–25 g protein) mixed with water, milk or oats closes the gap effortlessly.',
      inApp:
          'Find your daily protein target in Tools → Calories and protein, and include protein powder alongside whole foods when building meals or shakes in Tools → Nutrition.',
      caution:
          'Choose reputable brands with transparent nutrition labels, and consult a physician first if you have pre-existing kidney disease.',
    ),
  ),
  TrainingConcept(
    key: 'rom',
    topic: ConceptTopic.strength,
    art: ConceptArtId.rom,
    related: ['technical_failure', 'movement_phases', 'mobility_vs_stretching', 'progressive_overload'],
    es: ConceptText(
      title: 'Rango de movimiento (ROM)',
      aliases: ['recorrido completo', 'range of motion', 'medias repeticiones', 'estiramiento bajo carga'],
      summary:
          'Es la amplitud total del recorrido que hace una articulación durante cada repetición, desde la posición de máximo estiramiento seguro hasta la contracción final.',
      body: [
        'Recortar el recorrido a la mitad para mover más kilos en la barra o en la prensa es uno de los errores más comunes en los gimnasios: infla el ego, sobrecarga tendones y articulaciones con pesos excesivos y deja sin trabajar la parte más valiosa del ejercicio.',
        'La evidencia científica reciente destaca que trabajar el músculo en longitudes largas (la parte donde el músculo se estira bajo control, como abajo en una sentadilla, prensa, press con mancuernas, jalón o curl inclinado) produce un estímulo enorme para la hipertrofia y la flexibilidad funcional.',
        'Recorrido completo siempre significa "tu recorrido completo seguro": tan profundo como tu movilidad actual te permita mantener la columna neutra y las articulaciones sin dolor.',
      ],
      example:
          'Una sentadilla o prensa bajando con control hasta al menos el paralelo con 80 kg desarrolla mucho más los cuádriceps y glúteos —y protege más la espalda— que cargar 140 kg doblando apenas unos centímetros las rodillas.',
      inApp:
          'Las fichas de técnica de AvanzarFIT detallan hasta dónde bajar y extender en cada ejercicio para estandarizar tus repeticiones y que tus récords sean siempre comparables.',
    ),
    en: ConceptText(
      title: 'Range of motion (ROM)',
      aliases: ['full range of motion', 'partial reps', 'stretched position'],
      summary:
          'The full safe path a joint travels during a repetition—from a controlled stretch all the way to full contraction.',
      body: [
        'Cutting reps in half just to load heavier plates is one of the most common training traps: it inflates joint stress while skipping the most growth-producing portion of the lift.',
        'Modern hypertrophy research highlights how training muscles through deep, controlled stretched positions (bottom of squats, Dumbbell presses, pulldowns, RDLs or curls) strongly stimulates muscle growth and active flexibility.',
        '"Full ROM" always means your pain-free, anatomically sound range where spine and joints stay properly aligned.',
      ],
      example:
          'Squatting or leg pressing 80 kg smoothly through full depth builds far more quad and glute muscle—with less joint wear—than quarter-repping 140 kg.',
      inApp:
          'AvanzarFIT technique cards specify clear start and end positions for each lift so your logged reps and personal records always compare apples to apples.',
    ),
  ),
  TrainingConcept(
    key: 'body_recomposition',
    topic: ConceptTopic.nutritionBody,
    target: ConceptAppTarget.body,
    related: ['caloric_balance', 'body_measurements_symmetry', 'bmi_ffmi', 'macronutrients'],
    es: ConceptText(
      title: 'Recomposición corporal',
      aliases: ['ganar musculo y perder grasa a la vez', 'recomp', 'mismo peso menos cintura'],
      summary:
          'Proceso en el que reduces grasa corporal y ganas masa muscular durante el mismo período, cambiando notablemente tu físico y tu fuerza aunque el peso total en la báscula cambie poco.',
      body: [
        'Durante años se repitió que era imposible ganar músculo y perder grasa al mismo tiempo. Hoy está demostrado que sí ocurre, especialmente en cuatro casos: personas que empiezan a entrenar fuerza, quienes retoman tras una pausa larga, personas con reservas de grasa moderadas/altas, o quienes mejoran de golpe su consumo de proteína y su sueño.',
        'Para favorecerla necesitas tres pilares: 1) entrenamiento de fuerza con sobrecarga progresiva real, 2) calorías en mantenimiento o un déficit muy suave (100–300 kcal), y 3) proteína suficiente (alrededor de 1,8 a 2,2 g/kg/día) y buen descanso.',
        'Como un kilo de músculo ocupa bastante menos espacio que un kilo de grasa, en recomposición la ropa te queda más holgada en la cintura y más firme en hombros y piernas aunque peses casi lo mismo.',
      ],
      example:
          'Alguien de 75 kg entrena fuerza 3 veces por semana durante 3 meses comiendo cerca de su mantenimiento: sigue pesando ~74,5 kg, pero bajó 4 cm de cintura, subió todas sus marcas en el gimnasio y se ve mucho más definido.',
      inApp:
          'Por eso AvanzarFIT combina en un mismo lugar gráficas de fuerza, medidas corporales con cinta, fotos comparativas de frente/perfil y % de grasa, en lugar de depender solo de la báscula.',
    ),
    en: ConceptText(
      title: 'Body recomposition',
      aliases: ['recomp', 'lose fat and build muscle', 'same weight leaner'],
      summary:
          'Simultaneously losing body fat and building muscle over the same period—transforming strength, measurements and appearance even while scale weight barely moves.',
      body: [
        'Despite old dogma claiming you can only bulk or cut, body recomposition is well documented—especially in new lifters, people returning after a layoff, those carrying moderate extra body fat, or anyone upgrading protein intake and sleep.',
        'Three pillars drive it: 1) progressive resistance training, 2) eating right around maintenance or a mild 100–300 kcal deficit, and 3) high daily protein (~1.8–2.2 g/kg) with solid sleep.',
        'Because muscle is denser and more compact than fat tissue, your waist shrinks and your lifts climb even when total weight stays flat.',
      ],
      example:
          'After 12 weeks of consistent lifting near maintenance calories, scale weight sits at 74.5 kg instead of 75 kg—yet waist circumference is down 4 cm and every lift is stronger.',
      inApp:
          'Combine Exercise Progress, Body Measurements, Body Composition and side-by-side Progress Photos in AvanzarFIT to see recomposition wins clearly.',
    ),
  ),
  TrainingConcept(
    key: 'band_variable_resistance',
    topic: ConceptTopic.strength,
    related: ['movement_phases', 'weighted_assisted_calisthenics', 'double_progression', 'mind_muscle'],
    es: ConceptText(
      title: 'Resistencia elástica progresiva (bandas)',
      aliases: ['bandas elasticas', 'ligas de resistencia', 'tension variable', 'mini bandas'],
      summary:
          'Propiedad física de las bandas elásticas por la cual la fuerza que oponen aumenta gradualmente a medida que se estiran, a diferencia del peso fijo de una mancuerna o barra.',
      body: [
        'Con pesos libres dependes de la gravedad (siempre vertical hacia abajo). Con una banda puedes crear tensión en cualquier dirección —horizontal para un Press Pallof, un remo de pie o aperturas sin banco, diagonal para leñadores, o lateral con mini bandas para glúteo medio— en casa, de viaje o en el parque.',
        'Además, en muchos empujes y tirones tu cuerpo tiene mejor palanca cerca del final del movimiento: justo ahí la banda está más estirada y ofrece su pico máximo de tensión, cuidando la articulación en la parte más vulnerable y exigiendo un apriete fuerte al final.',
        'Consejo técnico clave: evita que la banda quede floja y colgando al inicio de la repetición. Aléjate medio paso o acorta el agarre para que exista tensión continua desde el primer centímetro y frena siempre el regreso en vez de dejar que la banda te devuelva de golpe.',
      ],
      example:
          'En un remo sentado o en unas aperturas con banda, sostener 1 segundo en el punto de máxima contracción y regresar en 3 segundos multiplica el estímulo muscular con mínimo estrés articular.',
      inApp:
          'En Rutinas → Ejercicios tienes la categoría dedicada Bandas con ejercicios agrupados en los 17 grupos musculares; puedes registrarlos tanto con el peso nominal de tu banda (kg/lb) como solo por repeticiones si tus bandas van por colores.',
      caution:
          'Inspecciona periódicamente que la banda no tenga cortes ni zonas resecas y asegura siempre los anclajes de puerta del lado hacia el que la puerta se cierra.',
    ),
    en: ConceptText(
      title: 'Variable elastic resistance (bands)',
      aliases: ['resistance bands', 'accommodating resistance', 'mini bands', 'loop bands'],
      summary:
          'Unlike free weights whose downward pull is constant, elastic bands produce rising tension the further they stretch—and can load any horizontal, vertical or diagonal angle.',
      body: [
        'Free weights only pull straight down with gravity. Bands let you load horizontal presses, rows, chest flyes, rotational woodchops, Pallof presses and lateral hip work anywhere—at home, outdoors or travelling.',
        'On many lifts your mechanical leverage improves near lockout, right where band tension peaks—making bands remarkably joint-friendly at the bottom while demanding a strong peak contraction.',
        'Key technique rule: eliminate slack at the start of the rep by stepping out slightly or choking up on the band, and always control the return instead of letting the band snap your limbs back.',
      ],
      example:
          'Pausing 1 full second at peak contraction on band rows or pull-aparts and taking 3 seconds on the return creates intense muscular tension with gentle joint loading.',
      inApp:
          'Filter by the dedicated Bands category in Routines → Exercises across all 17 muscle groups; progression hints work whether your bands list kg/lb or you log reps only by band color.',
      caution:
          'Inspect bands regularly for nicks or dry cracks, and always place door anchors on the hinge/closing side of a locked door.',
    ),
  ),
  TrainingConcept(
    key: 'breathing_bracing',
    topic: ConceptTopic.strength,
    related: ['core_stability', 'one_rm', 'technical_failure', 'joint_vs_muscle_pain'],
    es: ConceptText(
      title: 'Respiración y braceo abdominal',
      aliases: ['maniobra de valsalva', 'presion intraabdominal', 'respirar al levantar pesas', 'bracing'],
      summary:
          'Coordinar la respiración con un abdomen firme crea un colchón interno de presión que estabiliza tu columna y te permite transmitir mucha más fuerza con seguridad.',
      body: [
        '• Regla general para la mayoría de series: toma aire antes de iniciar la bajada o la fase previa, activa el abdomen como si fueras a recibir un toque en la barriga (sin meter el ombligo hacia adentro, sino expandiendo firme en 360°) y suelta el aire de forma controlada al superar el punto más difícil de la subida.',
        '• Braceo / Valsalva breve en levantamientos pesados: en series cortas y pesadas de sentadilla o peso muerto, sostener ese aire con el tronco firme durante la subida protege las vértebras lumbares como un cinturón natural, soltando y renovando el aire arriba entre repeticiones.',
        'En ejercicios isométricos (planchas, wall sit) o de cardio, nunca contengas la respiración: mantén respiraciones cortas y rítmicas mientras conservas la tensión abdominal.',
      ],
      example:
          'Antes de bajar en una sentadilla, inhala profundo hacia el abdomen y las costillas bajas, mantén el tronco compacto al bajar y empujar, y exhala al terminar de ponerte de pie.',
      inApp:
          'Encontrarás recordatorios de postura, abdomen firme y respiración en las fichas de técnica de los ejercicios compuestos y de core.',
      caution:
          'Contener el aire con esfuerzo máximo eleva momentáneamente la presión arterial. Si tienes hipertensión, glaucoma, problemas cardiovasculares o estás embarazada, exhala de forma continua durante el esfuerzo sin aguantar la respiración.',
    ),
    en: ConceptText(
      title: 'Breathing and core bracing',
      aliases: ['intra-abdominal pressure', 'valsalva maneuver', 'bracing'],
      summary:
          'Coordinating your breath with 360-degree core tension creates internal pressure that protects your spine and improves force transfer.',
      body: [
        '• Everyday lifting rule: inhale into your belly and lower ribs before lowering the weight, brace your trunk firmly outward in 360 degrees (rather than sucking your stomach in), and exhale smoothly as you drive past the sticking point.',
        '• Brief bracing on heavy compounds: during low-rep squats or deadlifts, holding that braced breath through the ascent acts like a natural internal belt for your lower spine, resetting your breath at the top of each rep.',
        'During isometric holds (planks, wall sits) and cardio, never hold your breath—take steady, shallow breaths behind a braced core.',
      ],
      example:
          'At the top of a squat, take a full belly breath, brace your trunk tight, descend and drive back up, then exhale near lockout before the next rep.',
      inApp:
          'AvanzarFIT technique cards include trunk-bracing and breathing reminders across major compound and core movements.',
      caution:
          'Holding your breath against heavy loads spikes blood pressure briefly. If you have hypertension, cardiovascular conditions, glaucoma or are pregnant, exhale continuously through the effort instead.',
    ),
  ),
  TrainingConcept(
    key: 'rir',
    topic: ConceptTopic.strength,
    art: ConceptArtId.rir,
    target: ConceptAppTarget.settings,
    related: ['technical_failure', 'muscular_failure', 'rpe', 'double_progression'],
    es: ConceptText(
      title: 'RIR (Repeticiones en reserva)',
      aliases: ['reps in reserve', 'repeticiones en recamara', 'margen al fallo', 'esfuerzo por serie'],
      summary:
          'Indica cuántas repeticiones completas y con buena técnica habrías podido hacer antes de llegar al límite cuando decides terminar una serie.',
      body: [
        'Entrenar exigente es indispensable para mejorar, pero llevar cada serie hasta quedar bloqueado acumula demasiada fatiga. El RIR te da un termómetro práctico para quedarte justo en la zona óptima:',
        '• RIR 0: llegaste al límite (al fallo); no salía ni una repetición limpia más.',
        '• RIR 1 a 2: serie muy intensa; te quedaban 1 o 2 repeticiones posibles. Es la zona ideal para la mayoría de tus series efectivas de hipertrofia y fuerza.',
        '• RIR 3: serie firme pero controlada; excelente en básicos pesados o al iniciar un nuevo ciclo.',
        '• RIR 4 o más (4+): quedó bastante margen; útil en semanas de descarga o aprendizaje técnico, pero suele ser liviano si buscas estimular nuevo crecimiento.',
      ],
      example:
          'Terminas 10 repeticiones de press con mancuernas. La décima subió más lenta y sabes con honestidad que podías luchar una 11 y quizá una 12 limpia, pero no una 13: esa serie fue RIR 2.',
      inApp:
          'Actívalo en Ajustes → Entrenamiento → Anotar esfuerzo (RIR). Al marcar una serie con ✓ puedes tocar 0, 1, 2, 3 o 4+; si te sobran 3 o más repeticiones en todas las series, AvanzarFIT te sugerirá subir peso en la siguiente sesión.',
    ),
    en: ConceptText(
      title: 'RIR (Reps in reserve)',
      aliases: ['repetitions in reserve', 'effort per set', 'proximity to failure'],
      summary:
          'How many additional clean-form repetitions you could have completed at the moment you finished a set.',
      body: [
        'Hard effort drives progress, yet going to complete exhaustion on every set racks up unnecessary fatigue. RIR gives you a simple gauge to stay in the productive zone:',
        '• RIR 0: at the limit (failure)—not another clean rep left.',
        '• RIR 1–2: high effort with 1 or 2 reps left in the tank—the prime sweet spot for most hypertrophy and strength working sets.',
        '• RIR 3: solid, controlled effort—great for heavy barbell compounds or week one of a training block.',
        '• RIR 4+: plenty of reserve—useful for technique practice or deload weeks, though usually light for driving maximum growth.',
      ],
      example:
          'You finish 10 dumbbell presses; rep 10 slowed down and you know you had 2 clean reps left before stalling—that set is RIR 2.',
      inApp:
          'Turn on Record effort (RIR) in Settings → Workout. Checking a set prompts a quick 0 to 4+ tap, and logging RIR 3+ across all sets lets AvanzarFIT suggest moving up in weight sooner.',
    ),
  ),
  TrainingConcept(
    key: 'pacing_zones',
    topic: ConceptTopic.timerCardio,
    related: ['css_sendoff', 'hiit_tabata', 'progressive_overload', 'active_rest'],
    es: ConceptText(
      title: 'Ritmo (Pace) y zonas aeróbicas (Zona 2, Umbral y VO₂ máx)',
      aliases: ['min por km', 'zona 2', 'ritmo conversacional', 'carrera tempo', 'umbral anaerobico', 'vo2 max', 'frecuencia cardiaca'],
      summary:
          'El ritmo expresa cuánto tiempo tardas en recorrer una unidad de distancia (ej. min/km o min/100 m, donde un número menor es más rápido), y las zonas aeróbicas definen qué sistema energético entrenas.',
      body: [
        'Un error típico al empezar a correr, pedalear o nadar es salir siempre "fuerte pero no a tope": demasiado duro para recuperarse bien y demasiado lento para ser una serie de velocidad. Dividir tus sesiones en tres zonas claras multiplica tu avance:',
        '• Zona 2 / Base aeróbica (rodaje suave): ritmo al que puedes hablar en frases completas sin jadear. Debería ocupar la mayor parte (70 %–80 %) de tus kilómetros semanales porque construye resistencia, capilares y mitocondrias con poco desgaste.',
        '• Umbral / Tempo: esfuerzo sostenido exigente ("cómodamente duro", apenas puedes decir palabras sueltas) que enseña a sostener ritmos altos durante más tiempo.',
        '• VO₂ máx / Series: intervalos cortos de 1 a 4 minutos muy intensos que elevan tu techo cardiovascular.',
      ],
      example:
          'Si corres 5 km en 30:00, tu ritmo promedio es 6:00 /km. Hacer dos días suaves a 6:30–6:45 /km conversando y un día con series cortas a 5:15 /km te hará mejorar mucho más rápido que salir los tres días a sufrir a 5:55 /km.',
      inApp:
          'En Running, Ciclismo y Natación AvanzarFIT calcula automáticamente tus ritmos (/km, /mi o /100 m), grafica tus mejoras (donde bajar el tiempo cuenta como récord) y limita la sugerencia semanal de distancia para cuidar tus articulaciones.',
    ),
    en: ConceptText(
      title: 'Pace and aerobic zones (Zone 2, Threshold and VO₂ max)',
      aliases: ['min per km', 'zone 2 cardio', 'conversational pace', 'tempo run', 'vo2max', 'heart rate zones'],
      summary:
          'Pace measures time per unit of distance (e.g. min/km or min/100 m, where lower is faster), while aerobic zones target distinct endurance adaptations.',
      body: [
        'Many runners, cyclists and swimmers fall into the "grey zone" trap—going moderately hard every outing, too taxed to recover well yet too fatigued for true speed. Polarizing your week works far better:',
        '• Zone 2 / Aerobic base (easy pace): comfortable effort where you can speak in full sentences. Making 70%–80% of weekly mileage easy builds mitochondrial density and endurance with low injury risk.',
        '• Threshold / Tempo: "comfortably hard" sustained effort (only short phrases possible) that raises the pace you can hold without fatiguing.',
        '• VO₂ max intervals: short, hard 1–4 minute repeats that expand peak aerobic ceiling.',
      ],
      example:
          'With a 30:00 5K (6:00 /km), running two easy days around 6:30–6:45 /km and one interval session at 5:15 /km beats grinding out three identical 5:55 /km runs.',
      inApp:
          'AvanzarFIT computes pace automatically across Running, Cycling and Swimming, treats faster paces as records in Progress charts, and caps weekly distance jumps at safe margins.',
    ),
  ),
  TrainingConcept(
    key: 'rpe',
    topic: ConceptTopic.strength,
    related: ['rir', 'technical_failure', 'pacing_zones', 'deload'],
    es: ConceptText(
      title: 'RPE (Esfuerzo percibido)',
      aliases: ['rate of perceived exertion', 'escala de borg', 'escala 1 al 10', 'rpe vs rir'],
      summary:
          'Escala subjetiva del 1 al 10 que califica qué tan exigente se sintió una serie de fuerza o una sesión completa de cardio.',
      body: [
        'En entrenamiento de fuerza es el espejo directo del RIR: basta restar 10 menos tu RPE para obtener las repeticiones en reserva:',
        '• RPE 10 = RIR 0 (esfuerzo máximo, al fallo).',
        '• RPE 9 = RIR 1 (quedaba 1 repetición posible).',
        '• RPE 8 = RIR 2 (quedaban 2 repeticiones; zona ideal cotidiana).',
        '• RPE 7 = RIR 3 (serie rápida y sólida; quedaban 3 repeticiones).',
        'En cardio (running, ciclismo o natación), donde no cuentas repeticiones al fallo, el RPE del 1 al 10 es muy útil: RPE 3–4 corresponde a un rodaje suave conversacional (Zona 2), RPE 7–8 a ritmo umbral/tempo y RPE 9–10 a sprints máximos.',
      ],
      example:
          'Si un programa externo te pide "3 × 8 a RPE 8", sabes de inmediato que debes elegir un peso con el que termines las 8 repeticiones sintiendo que podías hacer 2 más (RIR 2).',
      inApp:
          'AvanzarFIT usa directamente RIR (0 a 4+) en las series de fuerza porque preguntar "¿cuántas más podías hacer?" resulta más intuitivo al instante de soltar la pesa.',
    ),
    en: ConceptText(
      title: 'RPE (Rate of perceived exertion)',
      aliases: ['borg scale', '1 to 10 effort scale', 'rpe vs rir'],
      summary:
          'A 1-to-10 scale rating how hard a strength set or cardio session felt.',
      body: [
        'In strength training, RPE mirrors RIR directly (10 minus RPE = reps in reserve):',
        '• RPE 10 = RIR 0 (maximum effort, nothing left).',
        '• RPE 9 = RIR 1 (1 rep left in reserve).',
        '• RPE 8 = RIR 2 (2 reps left—the everyday training sweet spot).',
        '• RPE 7 = RIR 3 (fast, controlled set with 3 reps in reserve).',
        'In endurance sports where RIR does not apply, RPE 1–10 guides pacing cleanly: RPE 3–4 is conversational Zone 2, RPE 7–8 is threshold tempo and RPE 9–10 is all-out sprint work.',
      ],
      example:
          'When a program calls for "3 × 8 at RPE 8", pick a load where rep 8 finishes with 2 clean reps still in the tank (RIR 2).',
      inApp:
          'AvanzarFIT uses RIR (0 to 4+) on strength sets because asking "how many more could you do?" is faster and clearer right after finishing a set.',
    ),
  ),
  TrainingConcept(
    key: 'warmup_sets',
    topic: ConceptTopic.strength,
    art: ConceptArtId.warmupSets,
    related: ['mobility_vs_stretching', 'weekly_volume', 'one_rm', 'joint_vs_muscle_pain'],
    es: ConceptText(
      title: 'Series de calentamiento y aproximación',
      aliases: ['series de aproximacion', 'ramp up sets', 'calentar con barra', 'serie c'],
      summary:
          'Son series progresivas con cargas ascendentes y pocas repeticiones que haces antes de tus series pesadas para preparar articulaciones, tendones y coordinación sin cansarte.',
      body: [
        'Saltar directo del vestier a tu peso máximo del día es receta segura para sentir la barra pesadísima y arriesgar una lesión. Pero hacer 3 series de 20 repeticiones con poco peso tampoco es buena aproximación, porque te llena de fatiga antes de empezar lo importante.',
        'La clave de una buena aproximación es subir el peso en 2 o 3 escalones mientras bajas las repeticiones, quedando siempre muy lejos del fallo: ensayas la técnica exacta, activas el sistema nervioso y detectas a tiempo si alguna articulación está rígida.',
        'Normalmente solo necesitas varias series de aproximación en el primer ejercicio grande de cada grupo muscular; cuando luego pasas a un segundo ejercicio del mismo músculo, este ya está caliente y basta a lo sumo con 1 serie ligera para tantear el peso.',
      ],
      example:
          'Si tus series efectivas de sentadilla hoy son con 80 kg: haces 8 reps con la barra vacía (20 kg), luego 5 reps con 45 kg y 2 o 3 reps rápidas con 65 kg. Descansas 2 minutos y entras a los 80 kg activado y sin fatiga.',
      inApp:
          'Toca el número de cualquier serie durante el entrenamiento y márcala como "Calentamiento" (aparece como "C"): queda guardada en tu sesión, pero AvanzarFIT no la suma a tu volumen efectivo ni la confunde en tus sugerencias de progresión.',
    ),
    en: ConceptText(
      title: 'Warm-up and ramp-up sets',
      aliases: ['feeder sets', 'acclimation sets', 'warming up to working weight'],
      summary:
          'Progressive, low-fatigue sets with ascending weights performed before your heavy working sets to groove technique and prime joints and nervous system.',
      body: [
        'Jumping straight into your heaviest working weight cold makes the bar feel crushing and invites injury. Conversely, doing multiple high-rep burn sets beforehand wastes energy you need for your real work.',
        'Smart ramp-up sets climb in 2–3 weight steps while tapering reps down—staying far away from fatigue so you rehearse crisp mechanics and potentiate force output.',
        'You typically only need 2–3 ramp-up sets on the first big compound lift for a muscle group; subsequent exercises for that same muscle already start warm and need at most one quick feeler set.',
      ],
      example:
          'Before squatting 80 kg for working sets: do 8 reps with the empty bar (20 kg), 5 reps at 45 kg and 2–3 crisp reps at 65 kg, rest 2 minutes, then attack 80 kg primed and fresh.',
      inApp:
          'Tap a set number in your workout and mark it as "Warm-up" ("W"): it stays recorded in your log while being excluded from effective weekly volume and progression calculations.',
    ),
  ),
  TrainingConcept(
    key: 'weekly_volume',
    topic: ConceptTopic.progression,
    art: ConceptArtId.weeklyVolume,
    target: ConceptAppTarget.body,
    related: ['rir', 'training_frequency', 'agonist_synergist', 'overtraining_fatigue'],
    es: ConceptText(
      title: 'Series efectivas y volumen semanal',
      aliases: ['series por grupo muscular', '12 a 20 series', 'volumen basura', 'junk volume', 'mev mav mrv'],
      summary:
          'El volumen mide la cantidad total de trabajo que realizas: puede verse como tonelaje (peso × repeticiones) o, de la forma más práctica para planificar hipertrofia, como el número de series efectivas por grupo muscular a la semana.',
      body: [
        'Una "serie efectiva" es aquella serie de trabajo (no de calentamiento) llevada con buena técnica lo bastante cerca del límite (típicamente entre RIR 0 y RIR 3) como para obligar al músculo a adaptarse.',
        '¿Cuántas series semanales por músculo convienen? La literatura científica sitúa para la mayoría de personas un punto óptimo general entre 10 y 20 series semanales por grupo muscular. Con apenas 4 a 8 series semanales intensas ya es posible mantener músculo o progresar si eres principiante o tienes poco tiempo.',
        'Más no siempre es mejor: superar las 20–24 series semanales en un mismo músculo suele caer en "volumen basura" (series hechas sin energía que solo suman desgaste articular e impiden recuperarte para la semana siguiente).',
      ],
      example:
          'Si el lunes haces 4 series de press de banca y 3 de aperturas (7 series de pecho) y el jueves 4 de press inclinado y 3 de fondos (7 series), sumas 14 series semanales: pleno centro del rango óptimo.',
      inApp:
          'En Progreso → Series por grupo ves tus series efectivas de la semana músculo por músculo (contando 1 al principal y 0,5 a los secundarios) frente a tu rango de referencia (12–20 por defecto, ajustable en Ajustes).',
    ),
    en: ConceptText(
      title: 'Working sets and weekly volume',
      aliases: ['weekly sets per muscle', '12 to 20 sets', 'junk volume', 'training tonnage'],
      summary:
          'Volume measures total work performed—tracked either as tonnage (weight × reps) or, most practically for muscle growth, as hard working sets per muscle group each week.',
      body: [
        'An effective "working set" is a non-warmup set taken reasonably close to failure (roughly RIR 0–3) with solid form.',
        'Research places the productive weekly sweet spot for most lifters around 10–20 hard sets per muscle group—while even 4–8 focused weekly sets can build gains in beginners or maintain muscle during busy periods.',
        'More is not endlessly better: piling on 22+ weekly sets for one muscle often turns into "junk volume" that drains recovery and stalls strength.',
      ],
      example:
          'Doing 7 chest sets on Monday and 7 on Thursday totals 14 weekly working sets—right in the middle of the optimal zone with plenty of recovery.',
      inApp:
          'Check Progress → Sets by muscle group to see your weekly tally across every muscle (1.0 for primary, 0.5 for secondary) compared against your customizable target range (12–20 by default).',
    ),
  ),
  TrainingConcept(
    key: 'progressive_overload',
    topic: ConceptTopic.progression,
    art: ConceptArtId.progressiveOverload,
    related: ['double_progression', 'rir', 'rom', 'deload'],
    es: ConceptText(
      title: 'Sobrecarga progresiva',
      aliases: ['progresar en el gimnasio', 'principio de sobrecarga', 'subir cargas'],
      summary:
          'Es la ley fundamental del entrenamiento físico: para que tus músculos, huesos y corazón sigan fortaleciéndose, el estímulo debe volverse gradualmente un poco más exigente a medida que tu cuerpo se adapta.',
      body: [
        'Si durante un año entero haces exactamente 3 × 10 con los mismos 20 kg y el mismo ritmo, tu cuerpo ya resolvió ese reto en el primer mes y no tiene ningún motivo biológico para gastar energía construyendo músculo nuevo.',
        'Un error común es pensar que sobrecarga progresiva significa únicamente meter más kilos a la barra a costa de lo que sea. Existen varias formas legítimas y seguras de progresar:',
        '• Hacer 1 o 2 repeticiones más con el mismo peso y la misma técnica.',
        '• Subir un paso pequeño de peso (o una banda más firme) dentro de tu rango objetivo.',
        '• Mover el mismo peso y repeticiones con mayor control, recorrido más completo o menor esfuerzo (mejor RIR).',
        '• En cardio y natación: cubrir un poco más de distancia gradual o sostener mejor ritmo al mismo esfuerzo.',
      ],
      example:
          'Pasar en un mes de hacer 3 × 8 dominadas sufriendo al final a hacer 3 × 10 dominadas controladas es sobrecarga progresiva pura, sin haber cambiado todavía de ejercicio.',
      inApp:
          'AvanzarFIT gira en torno a este principio: te muestra "Última vez" en cada ejercicio al entrenar, calcula sugerencias graduales en fuerza, isometría, cardio y natación, y resalta tus récords al cerrar cada sesión.',
    ),
    en: ConceptText(
      title: 'Progressive overload',
      aliases: ['overload principle', 'getting stronger over time'],
      summary:
          'The foundational law of fitness: for muscles, bones and cardiovascular capacity to keep improving, training demands must gradually increase as your body adapts.',
      body: [
        'Repeating the exact same 3 × 10 with the same 20 kg all year gives your body zero biological reason to build new strength or muscle after the first few weeks.',
        'Overload does not mean recklessly forcing heavier plates onto the bar every workout. Clean, sustainable ways to progress include:',
        '• Adding 1–2 clean reps at the same weight.',
        '• Increasing load (or band tension) by a small step once you own the top of your rep range.',
        '• Lifting the same weight and reps with fuller range of motion, cleaner control or more reps in reserve.',
        '• Gradually extending distance or improving pace in running, cycling and swimming.',
      ],
      example:
          'Moving from a tough 3 × 8 on pull-ups to a controlled 3 × 10 over four weeks is textbook progressive overload.',
      inApp:
          'AvanzarFIT is built around progressive overload—showing your last performance right on each exercise card, offering live progression hints across all disciplines and celebrating new records.',
    ),
  ),
  TrainingConcept(
    key: 'overtraining_fatigue',
    topic: ConceptTopic.progression,
    related: ['deload', 'supercompensation_sleep', 'weekly_volume', 'rir'],
    es: ConceptText(
      title: 'Sobreentrenamiento y fatiga acumulada',
      aliases: ['sobreesfuerzo', 'fatiga del sistema nervioso', 'agotamiento', 'burnout'],
      summary:
          'Desequilibrio que aparece cuando la suma de entrenamiento intenso, falta de descanso y estrés diario supera durante semanas la capacidad real de recuperación de tu organismo.',
      body: [
        'El síndrome clínico de sobreentrenamiento severo es poco común (se ve en atletas de élite con volúmenes extremos), pero la "fatiga acumulada no recuperada" (overreaching no funcional) sí es muy frecuente en personas entusiastas que entrenan 6 días siempre al fallo, duermen poco o comen muy pocas calorías.',
        'Señales claras a las que debes prestar atención: tus pesos habituales pesan más varias sesiones seguidas, te cuesta conciliar el sueño a pesar del cansancio, sientes molestias difusas en codos/hombros/rodillas, pierdes ganas de ir a entrenar y te resfrías con facilidad.',
        'La solución nunca es "apretar más los dientes": es hacer una semana de descarga, recortar series innecesarias, dejar 1–2 repeticiones en reserva (RIR 1–2) y priorizar el sueño.',
      ],
      example:
          'Si pasaste de entrenar 4 días a 6 días llevando todo al fallo y al mes tus marcas caen y te duelen los hombros, el problema no es falta de esfuerzo sino exceso de volumen sin recuperación.',
      inApp:
          'Revisar en Progreso → Series por grupo que ningún músculo esté disparado muy por encima de tu rango máximo y respetar tus días de descanso programados evita caer en fatiga crónica.',
    ),
    en: ConceptText(
      title: 'Overtraining and cumulative fatigue',
      aliases: ['non-functional overreaching', 'burnout', 'cns fatigue', 'under-recovery'],
      summary:
          'The slump that sets in when weeks of high training stress, insufficient sleep and low fuel outpace your body’s ability to repair and rebound.',
      body: [
        'True clinical overtraining syndrome is rare outside extreme endurance sports, but chronic under-recovery (non-functional overreaching) is very common among dedicated lifters who push every set to failure six days a week on short sleep.',
        'Watch for cluster warning signs: regression in weights/reps across multiple workouts, restless sleep despite exhaustion, nagging joint aches, irritable mood and zero motivation to train.',
        'Pushing harder only digs a deeper hole—the fix is a deload week, trimming junk volume, leaving 1–2 reps in reserve and restoring sleep and calories.',
      ],
      example:
          'Jumping from 4 workouts to 6 all-out sessions a week and watching your bench and squat drop a month later signals excess fatigue, not lack of grit.',
      inApp:
          'Keep an eye on Progress → Sets by muscle group to spot runaway volume early, and schedule dedicated rest days in Routines.',
    ),
  ),
  TrainingConcept(
    key: 'supercompensation_sleep',
    topic: ConceptTopic.progression,
    related: ['deload', 'overtraining_fatigue', 'active_rest', 'macronutrients'],
    es: ConceptText(
      title: 'Supercompensación, sueño y recuperación',
      aliases: ['dormir 7 a 8 horas', 'crecimiento muscular en descanso', 'adaptacion', 'descanso nocturno'],
      summary:
          'Entrenar no te hace más fuerte en ese instante, sino que fatiga temporalmente al cuerpo; la mejora real (supercompensación) ocurre después, mientras duermes, te alimentas y descansas.',
      body: [
        'El proceso tiene tres pasos: 1) Estímulo (entrenas y tu rendimiento baja momentáneamente por fatiga), 2) Recuperación (reparas tejidos y repones glucógeno), y 3) Supercompensación (el cuerpo reconstruye un poco por encima de tu nivel anterior para estar mejor preparado la próxima vez).',
        'Si vuelves a machacar el mismo músculo demasiado pronto sin haber recuperado, interrumpes esa subida; si dejas pasar tres semanas sin entrenar, la mejora vuelve al punto inicial.',
        'El sueño es el recuperador número uno, por encima de cualquier suplemento o masaje: dormir de forma regular entre 7 y 9 horas regula las hormonas anabólicas, consolida la coordinación motora aprendida, reduce antojos y disminuye drásticamente la tasa de lesiones deportivas.',
      ],
      example:
          'Dos personas hacen la misma rutina y comen igual: quien duerme 7,5 a 8 horas constantes pierde significativamente más grasa y conserva o gana más músculo que quien duerme 5 horas por noche.',
      inApp:
          'El calendario de Rutinas y el control de descanso entre sesiones (como las 48 h mínimas en el Método Bilbo) te ayudan a espaciar tus estímulos para aprovechar cada supercompensación.',
    ),
    en: ConceptText(
      title: 'Supercompensation, sleep and recovery',
      aliases: ['7 to 8 hours sleep', 'muscle recovery', 'adaptation curve'],
      summary:
          'Training itself temporarily fatigues you; actual strength and muscle gains (supercompensation) happen afterward while you sleep, eat and recover.',
      body: [
        'Adaptation follows three phases: 1) Stimulus (training creates controlled fatigue), 2) Recovery (tissue repair and glycogen replenishment), and 3) Supercompensation (your body rebuilds slightly stronger than baseline for next time).',
        'Hammering the same muscle daily before recovery finishes blunts gains, while waiting weeks between workouts lets the rebound fade.',
        'Sleep is the undisputed #1 recovery tool—far more powerful than any supplement. Consistently getting 7–9 hours supports hormonal balance, motor skill consolidation, appetite control and lower injury rates.',
      ],
      example:
          'On identical training and nutrition plans, lifters sleeping 7.5–8 hours retain and build noticeably more lean muscle—and lose more fat—than those sleeping 5 hours.',
      inApp:
          'Use the Routines schedule and built-in recovery spacing (like the 48-hour window in Bilbo plans) to time your sessions around full recovery.',
    ),
  ),
  TrainingConcept(
    key: 'supersets',
    topic: ConceptTopic.strength,
    art: ConceptArtId.supersets,
    target: ConceptAppTarget.routines,
    related: ['agonist_synergist', 'rest_between_sets', 'intensity_techniques', 'weekly_volume'],
    es: ConceptText(
      title: 'Superseries y circuitos',
      aliases: ['biseries', 'triseries', 'supersets', 'superseries antagonistas', 'unir ejercicios'],
      summary:
          'Una superserie enlaza dos ejercicios (o tres en una triserie / varios en un circuito) hechos uno enseguida del otro sin descanso intermedio, tomando la pausa completa solo al terminar la ronda.',
      body: [
        'La forma más inteligente y efectiva de usarlas es emparejar músculos que no se estorben entre sí —especialmente músculos opuestos o antagonistas (por ejemplo, pecho con espalda, bíceps con tríceps, cuádriceps con isquiotibiales, o pierna con hombro/abdomen)—.',
        'En una superserie antagonista ahorras casi la mitad del tiempo en el gimnasio sin perder rendimiento: mientras haces tu serie de remo, tu pecho ya lleva un minuto descansando, y luego sumas el descanso al final de la pareja.',
        'También existen superseries del mismo músculo (ej. aperturas seguidas de flexiones) para agotar rápido un grupo al final, aunque ahí sí deberás usar menos peso en el segundo ejercicio.',
      ],
      example:
          'Enlazas A1 Curl de bíceps (12 reps) → pasas directo a A2 Extensión de tríceps (12 reps) → descansas 90 segundos y repites 3 rondas. Hiciste 6 series completas de brazos en apenas 7 minutos.',
      inApp:
          'Tanto al editar una rutina como en mitad de un entrenamiento puedes tocar el menú (⋮) de un ejercicio y elegir "Unir en superserie con el siguiente": AvanzarFIT los etiqueta (A1, A2…) y lanza un único descanso automático al cerrar cada ronda.',
    ),
    en: ConceptText(
      title: 'Supersets and circuits',
      aliases: ['paired sets', 'antagonist supersets', 'tri-sets', 'circuit training'],
      summary:
          'Linking two exercises back-to-back with no pause between them (or three+ in a circuit), taking your full rest period only after completing the round.',
      body: [
        'The highest-return way to superset is pairing non-competing or opposing (antagonist) muscle groups—such as chest + back, biceps + triceps, quads + hamstrings, or an upper-body lift + core.',
        'Antagonist supersets cut workout duration nearly in half without sacrificing strength: while your back rows, your chest is already recovering, followed by a shared rest break.',
        'Same-muscle supersets (e.g. flyes straight into push-ups) work as a fast hypertrophy finisher, though load on the second exercise will naturally drop.',
      ],
      example:
          'Pair A1 Biceps curl (12 reps) → straight into A2 Triceps pushdown (12 reps) → rest 90 seconds and repeat for 3 rounds: 6 quality arm sets finished in 7 minutes.',
      inApp:
          'Open the (⋮) menu on any exercise in a Routine or active Workout and choose "Link with next in superset": AvanzarFIT labels them (A1, A2…) and triggers auto-rest once each full round is checked.',
    ),
  ),
];
