/// Consejos de entrenamiento de Inicio (se muestran al azar).
///
/// Fuente: ConsejosAvanzarFIT.txt (español, del autor); el inglés es una
/// traducción. Para agregar uno, súmalo al final en los dos idiomas.
library;

class Tip {
  const Tip(this.es, this.en);
  final String es, en;

  String text(String lang) => lang == 'es' ? es : en;
}

const tips = <Tip>[
  Tip(
    'Llevar un registro de tus rutinas (series, pesos, repeticiones o distancias) te hará avanzar más rápido. Recuerda que lo que no se mide, no se puede mejorar.',
    'Keeping a log of your workouts (sets, weights, reps or distances) will help you progress faster. Remember: what isn\'t measured can\'t be improved.',
  ),
  Tip(
    'Si apenas comienzas en el entrenamiento de fuerza, una rutina Full Body tres veces por semana es ideal para aprovechar los nuevos estímulos y construir una base sólida antes de pasar a ejercicios más avanzados.',
    'If you\'re just starting strength training, a Full Body routine three times a week is ideal to make the most of new stimuli and build a solid base before moving on to more advanced exercises.',
  ),
  Tip(
    'Para lograr excelentes resultados, la disciplina no es negociable, pero siempre debe apoyarse en tres pilares fundamentales: alimentación, entrenamiento y descanso.',
    'To get great results, discipline is non-negotiable, but it must always rest on three fundamental pillars: nutrition, training and rest.',
  ),
  Tip(
    'Prioriza la técnica sobre el peso. Levantar una carga que no puedes controlar frena tu progreso y aumenta el riesgo de lesión.',
    'Put technique before weight. Lifting a load you can\'t control slows your progress and increases the risk of injury.',
  ),
  Tip(
    'Aplica la sobrecarga progresiva. Busca mejorar un poco cada semana, ya sea añadiendo algo de peso, sumando una repetición extra, una serie más o ejecutando el movimiento con mayor control.',
    'Apply progressive overload. Aim to improve a little each week, whether by adding some weight, an extra rep, one more set or performing the movement with more control.',
  ),
  Tip(
    'No te saltes el calentamiento ni las series de aproximación. Dedicar de 5 a 10 minutos antes de empezar prepara tus articulaciones, activa tu sistema nervioso y mejora tu rendimiento en las series efectivas.',
    'Don\'t skip the warm-up or ramp-up sets. Spending 5 to 10 minutes before you start prepares your joints, activates your nervous system and improves your performance in your working sets.',
  ),
  Tip(
    'El músculo crece cuando descansas. Dormir entre 7 y 8 horas diarias es tan importante para tu progreso como la rutina que realizas.',
    'Muscle grows while you rest. Sleeping 7 to 8 hours a day is as important for your progress as the routine you follow.',
  ),
  Tip(
    'Mantente hidratado. Bebe agua antes, durante y después de entrenar; incluso una deshidratación leve reduce tu fuerza, resistencia y concentración.',
    'Stay hydrated. Drink water before, during and after training; even mild dehydration reduces your strength, endurance and focus.',
  ),
  Tip(
    'Cuida tu consumo de proteína. Asegura un buen aporte diario de proteína: es el material esencial que tu cuerpo utiliza para reparar y fortalecer las fibras musculares.',
    'Watch your protein intake. Get a good daily supply of protein: it\'s the essential material your body uses to repair and strengthen muscle fibers.',
  ),
  Tip(
    'La constancia vence a la perfección. Un entrenamiento regular en el que cumples vale mucho más que una semana sin entrenar por esperar el momento ideal.',
    'Consistency beats perfection. A regular workout you actually do is worth far more than a week without training while waiting for the perfect moment.',
  ),
  Tip(
    'Respeta tus descansos entre series. En ejercicios pesados y demandantes, descansar de 2 a 5 minutos te permitirá mantener la calidad y la fuerza en la siguiente serie.',
    'Respect your rest between sets. In heavy, demanding exercises, resting 2 to 5 minutes lets you keep quality and strength in the next set.',
  ),
  Tip(
    'Controla la bajada del peso. No dejes caer la carga por gravedad; frenar la fase excéntrica aumenta la tensión muscular y potencia los resultados.',
    'Control the lowering of the weight. Don\'t let gravity drop the load; slowing the eccentric phase increases muscle tension and boosts results.',
  ),
  Tip(
    'Usa un rango de movimiento completo. Ejecutar los ejercicios en todo su recorrido seguro estimula mejor el músculo y mantiene tus articulaciones sanas.',
    'Use a full range of motion. Performing exercises through their full safe range stimulates the muscle better and keeps your joints healthy.',
  ),
  Tip(
    'Aprende a escuchar a tu cuerpo. Diferencia entre la fatiga normal del esfuerzo y el dolor agudo. Si sientes una molestia punzante o articular, detente y revisa tu técnica.',
    'Learn to listen to your body. Tell the normal fatigue of effort apart from sharp pain. If you feel a stabbing or joint pain, stop and check your technique.',
  ),
  Tip(
    'Usa la respiración a tu favor. Inhala para estabilizar el abdomen antes de iniciar el esfuerzo y exhala al superar el punto más difícil del movimiento.',
    'Use your breathing to your advantage. Inhale to brace your core before the effort and exhale once you pass the hardest point of the movement.',
  ),
  Tip(
    'Los días de descanso son parte del plan. Recuperarte evita el sobreentrenamiento; si quieres mantenerte activo, opta por una caminata suave o movilidad articular.',
    'Rest days are part of the plan. Recovering prevents overtraining; if you want to stay active, go for an easy walk or joint mobility work.',
  ),
  Tip(
    'Tu única competencia eres tú. Evita compararte con los demás; cada cuerpo tiene un ritmo, una genética y un punto de partida distintos.',
    'Your only competition is you. Avoid comparing yourself with others; every body has its own pace, genetics and starting point.',
  ),
  Tip(
    'Apóyate en ejercicios compuestos. Movimientos como sentadillas, remos, empujes o dominadas trabajan varios grupos musculares a la vez y hacen tu rutina más eficiente.',
    'Rely on compound exercises. Movements like squats, rows, presses or pull-ups work several muscle groups at once and make your routine more efficient.',
  ),
  Tip(
    'Llega a entrenar con energía. Una comida ligera con carbohidratos entre 60 y 90 minutos antes de tu sesión puede marcar una gran diferencia en tu rendimiento.',
    'Arrive at training with energy. A light meal with carbohydrates 60 to 90 minutes before your session can make a big difference in your performance.',
  ),
  Tip(
    'Ten paciencia con el proceso. Los cambios físicos duraderos toman semanas y meses, no días. Celebra también tus mejoras en fuerza, postura y energía diaria.',
    'Be patient with the process. Lasting physical changes take weeks and months, not days. Celebrate your improvements in strength, posture and daily energy too.',
  ),
  Tip(
    'Incluye trabajo de movilidad. Dedicar unos minutos a la semana a la movilidad articular mejora tu técnica, te permite levantar mejor y previene lesiones a largo plazo.',
    'Include mobility work. Spending a few minutes a week on joint mobility improves your technique, helps you lift better and prevents injuries in the long run.',
  ),
  Tip(
    'El cardio también ayuda a tu fuerza. Bien dosificado, fortalece tu corazón y mejora tu capacidad de recuperación entre series pesadas.',
    'Cardio helps your strength too. Well dosed, it strengthens your heart and improves your recovery between heavy sets.',
  ),
  Tip(
    'Hazlo fácil para tu yo del mañana. Deja lista tu ropa, tu botella de agua y tu rutina desde la noche anterior para reducir la fricción y asegurar el hábito.',
    'Make it easy for tomorrow\'s you. Get your clothes, water bottle and routine ready the night before to reduce friction and lock in the habit.',
  ),
  Tip(
    'Entrena cerca del fallo muscular. Dejar entre 1 y 3 repeticiones en reserva en tus series efectivas suele ofrecer el mejor equilibrio entre estímulo y recuperación.',
    'Train close to muscular failure. Leaving 1 to 3 reps in reserve in your working sets usually offers the best balance between stimulus and recovery.',
  ),
  Tip(
    'Mantén tu rutina el tiempo suficiente. Conservar los mismos ejercicios durante varias semanas te permite dominar la técnica y comprobar si realmente estás progresando.',
    'Stick with your routine long enough. Keeping the same exercises for several weeks lets you master the technique and see whether you\'re really progressing.',
  ),
  Tip(
    'Haz series de aproximación. Antes de cargar tu peso efectivo en un ejercicio principal, realiza 1 o 2 series ligeras para afinar el movimiento y preparar tus articulaciones.',
    'Do ramp-up sets. Before loading your working weight on a main exercise, do 1 or 2 light sets to refine the movement and prepare your joints.',
  ),
  Tip(
    'No descuides el entrenamiento de piernas. Trabajar el tren inferior fortalece la base de tu cuerpo, mejora tu estabilidad y genera un gran estímulo general.',
    'Don\'t neglect leg training. Working your lower body strengthens your body\'s foundation, improves your stability and creates a great overall stimulus.',
  ),
  Tip(
    'Fortalece tu zona media (core). Un abdomen y una zona lumbar fuertes transfieren mejor la fuerza y protegen tu columna en casi cualquier levantamiento.',
    'Strengthen your midsection (core). Strong abs and lower back transfer force better and protect your spine in almost any lift.',
  ),
  Tip(
    'Aprovecha el entrenamiento con peso corporal. Ejercicios como flexiones, fondos y dominadas desarrollan fuerza funcional, control corporal y salud articular en cualquier lugar.',
    'Make use of bodyweight training. Exercises like push-ups, dips and pull-ups build functional strength, body control and joint health anywhere.',
  ),
  Tip(
    'Incluye ejercicios unilaterales. Trabajar una pierna o un brazo a la vez ayuda a corregir desequilibrios de fuerza y mejora tu estabilidad.',
    'Include unilateral exercises. Working one leg or one arm at a time helps correct strength imbalances and improves your stability.',
  ),
  Tip(
    'Cuida la conexión mente-músculo. Concéntrate en contraer el músculo que estás trabajando en cada repetición en lugar de mover el peso por inercia.',
    'Mind the mind-muscle connection. Focus on contracting the muscle you\'re working on every rep instead of moving the weight with momentum.',
  ),
  Tip(
    'Programa semanas de descarga. Cada 6 a 10 semanas de entrenamiento intenso, reducir temporalmente el volumen o la carga ayuda a disipar la fatiga acumulada.',
    'Schedule deload weeks. Every 6 to 10 weeks of hard training, temporarily reducing volume or load helps clear accumulated fatigue.',
  ),
  Tip(
    'Respeta la recuperación de cada músculo. Evita entrenar el mismo grupo muscular al máximo dos días seguidos; normalmente necesita entre 48 y 72 horas para recuperarse bien.',
    'Respect each muscle\'s recovery. Avoid training the same muscle group to the max two days in a row; it usually needs 48 to 72 hours to recover well.',
  ),
  Tip(
    'Elige el calzado adecuado. Para levantamientos de pie como sentadillas o peso muerto, usa calzado plano y estable; reserva las zapatillas con amortiguación para correr.',
    'Choose the right footwear. For standing lifts like squats or deadlifts, wear flat, stable shoes; save cushioned sneakers for running.',
  ),
  Tip(
    'Ajusta las máquinas a tu estatura. Dedica unos segundos a regular el asiento y los apoyos antes de empezar para alinear correctamente tus articulaciones.',
    'Adjust machines to your height. Take a few seconds to set the seat and pads before you start so your joints line up correctly.',
  ),
  Tip(
    'Mantén la espalda en posición neutra. Evita encorvar o arquear en exceso la zona lumbar al cargar peso; una columna alineada reparte la tensión de forma segura.',
    'Keep your back in a neutral position. Avoid rounding or over-arching your lower back when lifting; an aligned spine spreads the load safely.',
  ),
  Tip(
    'Entrena los músculos que no ves en el espejo. Fortalecer la espalda alta, los glúteos y los isquiotibiales equilibra tu postura y previene molestias en hombros y rodillas.',
    'Train the muscles you don\'t see in the mirror. Strengthening your upper back, glutes and hamstrings balances your posture and prevents shoulder and knee discomfort.',
  ),
  Tip(
    'Aumenta el volumen de forma gradual. Tanto al levantar pesas como al correr, incrementa la carga total poco a poco para que tus tendones se adapten al mismo ritmo que tus músculos.',
    'Increase volume gradually. Whether lifting weights or running, raise your total load little by little so your tendons adapt at the same pace as your muscles.',
  ),
  Tip(
    'El dolor del día siguiente no mide tu progreso. Puedes ganar fuerza y masa muscular sin terminar adolorido después de cada sesión.',
    'Next-day soreness doesn\'t measure your progress. You can gain strength and muscle without ending up sore after every session.',
  ),
  Tip(
    'Sudar más no significa quemar más grasa. El sudor es solo la forma en que tu cuerpo regula su temperatura; enfócate en la calidad del esfuerzo y la constancia.',
    'Sweating more doesn\'t mean burning more fat. Sweat is just how your body regulates its temperature; focus on the quality of the effort and consistency.',
  ),
  Tip(
    'Mantente activo fuera del entrenamiento. Caminar más durante el día aumenta tu gasto energético y favorece la recuperación sin sobrecargar tu cuerpo.',
    'Stay active outside training. Walking more during the day raises your energy expenditure and supports recovery without overloading your body.',
  ),
  Tip(
    'Combina cardio suave con sesiones intensas. La mayor parte de tu trabajo cardiovascular debería hacerse a un ritmo cómodo que te permita hablar, reservando la alta intensidad para días puntuales.',
    'Combine easy cardio with intense sessions. Most of your cardio should be done at a comfortable pace that lets you talk, saving high intensity for specific days.',
  ),
  Tip(
    'Ajusta la exigencia según tu energía diaria. Si dormiste mal o tuviste una jornada agotadora, reduce ligeramente la carga en lugar de forzar una lesión o abandonar la sesión.',
    'Adjust the effort to your daily energy. If you slept badly or had an exhausting day, slightly lower the load rather than risking an injury or skipping the session.',
  ),
  Tip(
    'Evita distracciones con el teléfono entre series. Alargar demasiado los descansos por revisar pantallas enfría tu cuerpo y resta ritmo al entrenamiento.',
    'Avoid phone distractions between sets. Stretching your rests by checking screens cools your body down and takes rhythm out of your workout.',
  ),
  Tip(
    'Come lo suficiente para sostener tu rendimiento. Restringir en exceso las calorías disminuye tu fuerza, frena la recuperación y hace difícil mantener el hábito.',
    'Eat enough to fuel your performance. Cutting calories too hard lowers your strength, slows recovery and makes the habit hard to keep.',
  ),
  Tip(
    'Prioriza la comida real sobre los suplementos. Ningún suplemento reemplaza una buena alimentación; úsalos solo como un complemento práctico cuando tus bases estén cubiertas.',
    'Put real food before supplements. No supplement replaces a good diet; use them only as a practical add-on once your basics are covered.',
  ),
  Tip(
    'No descuides las frutas y verduras. Sus vitaminas, minerales y fibra son clave para la contracción muscular, la digestión y tu energía diaria.',
    'Don\'t neglect fruits and vegetables. Their vitamins, minerals and fiber are key for muscle contraction, digestion and your daily energy.',
  ),
  Tip(
    'Gestiona tu estrés diario. El estrés crónico eleva la fatiga mental y física, afecta el sueño y frena la recuperación entre entrenamientos.',
    'Manage your daily stress. Chronic stress raises mental and physical fatigue, affects your sleep and slows recovery between workouts.',
  ),
  Tip(
    'Adapta los ejercicios a tu anatomía. Ajustar ligeramente el ancho del agarre o la posición de los pies puede hacer un movimiento más cómodo, seguro y efectivo para tu cuerpo.',
    'Adapt exercises to your anatomy. Slightly adjusting your grip width or foot position can make a movement more comfortable, safe and effective for your body.',
  ),
  Tip(
    'Usa una técnica constante para medir tu avance. Sumar una repetición acortando el recorrido o usando impulso no representa una mejora real de fuerza.',
    'Use consistent technique to measure your progress. Adding a rep by shortening the range or using momentum isn\'t a real strength improvement.',
  ),
  Tip(
    'Apóyate en correas (straps) cuando el agarre te limite. Si tus antebrazos fallan antes que tu espalda en series pesadas de remo o peso muerto, usarlas te permite seguir estimulando el músculo principal.',
    'Use straps when your grip limits you. If your forearms give out before your back on heavy rows or deadlifts, straps let you keep working the main muscle.',
  ),
  Tip(
    'Entrena tu fuerza de agarre por separado. Colgarte de una barra o sostener cargas pesadas sin asistencia en series moderadas fortalece tus manos y antebrazos.',
    'Train your grip strength separately. Hanging from a bar or holding heavy loads unassisted in moderate sets strengthens your hands and forearms.',
  ),
  Tip(
    'Fija metas concretas a corto plazo. Objetivos medibles, como lograr tu primera dominada o mejorar tu marca en 5 km, mantienen tu enfoque mucho más claro que una meta genérica.',
    'Set concrete short-term goals. Measurable targets, like getting your first pull-up or improving your 5 km time, keep your focus much clearer than a generic goal.',
  ),
  Tip(
    'Adapta el plan a tu rutina real. El mejor programa no es el más exigente en papel, sino el que realmente puedes sostener semana tras semana.',
    'Fit the plan to your real routine. The best program isn\'t the hardest on paper, but the one you can actually sustain week after week.',
  ),
  Tip(
    'Graba tu técnica de vez en cuando. Verte desde un ángulo lateral o frontal te ayuda a detectar fallos de postura que no siempre percibes mientras entrenas.',
    'Record your technique now and then. Seeing yourself from the side or the front helps you spot posture errors you don\'t always notice while training.',
  ),
  Tip(
    'Usa pausas breves para ganar control. Detenerte un segundo en el punto más exigente de una sentadilla o una flexión elimina el rebote y construye fuerza sólida.',
    'Use short pauses to gain control. Stopping for a second at the hardest point of a squat or push-up removes the bounce and builds solid strength.',
  ),
  Tip(
    'Prepara tus hombros antes de empujar. Incluir rotaciones externas suaves y control escapular en el calentamiento protege tus articulaciones en ejercicios de pecho y hombro.',
    'Prepare your shoulders before pressing. Including gentle external rotations and scapular control in your warm-up protects your joints in chest and shoulder exercises.',
  ),
  Tip(
    'Sube el peso en incrementos pequeños. Aumentar entre 1 y 2,5 kg a la vez es más sostenible que dar saltos bruscos que comprometan tu técnica.',
    'Add weight in small increments. Increasing 1 to 2.5 kg at a time is more sustainable than big jumps that compromise your technique.',
  ),
  Tip(
    'No copies rutinas de atletas de élite. Sus planes están diseñados para años de adaptación, un volumen muy alto y condiciones de recuperación que no aplican a la mayoría.',
    'Don\'t copy elite athletes\' routines. Their plans are designed for years of adaptation, very high volume and recovery conditions that don\'t apply to most people.',
  ),
  Tip(
    'Dedica unos minutos a bajar el ritmo al terminar. Caminar despacio o respirar de forma controlada al cerrar tu sesión ayuda a que tu cuerpo inicie antes la recuperación.',
    'Spend a few minutes winding down at the end. Walking slowly or breathing in a controlled way as you finish helps your body start recovering sooner.',
  ),
  Tip(
    'Entrena pensando en el largo plazo. El ejercicio no es solo un reto pasajero: es una inversión diaria en tu fuerza, autonomía y salud futura.',
    'Train with the long term in mind. Exercise isn\'t just a passing challenge: it\'s a daily investment in your strength, independence and future health.',
  ),
  Tip(
    'Comprende cómo funciona tu cuerpo. Respetar la ergonomía y la mecánica natural de tus articulaciones te permite progresar de forma eficiente y evitar lesiones causadas por movimientos forzados.',
    'Understand how your body works. Respecting the ergonomics and natural mechanics of your joints lets you progress efficiently and avoid injuries caused by forced movements.',
  ),
  Tip(
    'Basa tu entrenamiento en patrones de movimiento cotidianos. Conocer gestos naturales como empujar, jalar, agacharte o cargar peso te ayudará a elegir ejercicios más lógicos y seguros para desarrollar fuerza y masa muscular.',
    'Base your training on everyday movement patterns. Knowing natural actions like pushing, pulling, squatting or carrying will help you choose more logical, safer exercises to build strength and muscle.',
  ),
  Tip(
    'Cuida el ángulo de tus codos al empujar. En flexiones y empujes de pecho, mantener los codos ligeramente cerrados (alrededor de 45°) en lugar de abrirlos por completo protege tus hombros y te permite aplicar más fuerza.',
    'Watch your elbow angle when pressing. In push-ups and chest presses, keeping your elbows slightly tucked (around 45°) instead of fully flared protects your shoulders and lets you apply more force.',
  ),
  Tip(
    'Respeta el plano escapular al trabajar hombros. En elevaciones laterales, llevar los brazos ligeramente hacia adelante y detenerte a la altura de los hombros —sin subir por encima de la cabeza ni llevarlos hacia atrás— reduce el estrés articular y enfoca mejor el estímulo.',
    'Respect the scapular plane when training shoulders. In lateral raises, bringing your arms slightly forward and stopping at shoulder height, without going overhead or back, reduces joint stress and better targets the stimulus.',
  ),
  Tip(
    'Domina la bisagra de cadera. Aprender a flexionar desde la cadera manteniendo la espalda firme, en lugar de doblar la zona lumbar, es esencial para levantar cargas con seguridad tanto en el gimnasio como en tu vida diaria.',
    'Master the hip hinge. Learning to bend from the hips while keeping your back firm, instead of rounding your lower back, is essential for lifting loads safely both in the gym and in daily life.',
  ),
  Tip(
    'Alinea tus rodillas con la punta de los pies. Al hacer sentadillas, zancadas o prensa, evita que las rodillas colapsen hacia adentro; mantener esa trayectoria protege tus articulaciones y mejora tu estabilidad.',
    'Line up your knees with your toes. In squats, lunges or leg presses, don\'t let your knees cave in; keeping that path protects your joints and improves your stability.',
  ),
  Tip(
    'Construye una base sólida desde los pies. En ejercicios de pie, distribuye tu peso de manera firme entre el talón y la parte delantera del pie; una pisada estable mejora el equilibrio y la transferencia de fuerza en todo el cuerpo.',
    'Build a solid base from your feet. In standing exercises, spread your weight firmly between heel and forefoot; a stable footing improves balance and force transfer throughout your body.',
  ),
  Tip(
    'Toma las cifras de volumen como punto de partida. Realizar entre 12 y 20 series semanales por grupo muscular es una referencia general útil, pero no una regla rígida: si te recuperas bien y sigues progresando con más —o con menos—, ajusta el volumen a tu capacidad real.',
    'Treat volume figures as a starting point. Doing 12 to 20 weekly sets per muscle group is a useful general reference, not a rigid rule: if you recover well and keep progressing with more, or with less, adjust the volume to your real capacity.',
  ),
  Tip(
    'Deja que tu recuperación guíe la carga semanal. Aumentar series solo suma resultados cuando tu cuerpo logra asimilarlas; evalúa tu rendimiento semana a semana para saber si un músculo tolera más trabajo o necesita bajar el ritmo.',
    'Let your recovery guide your weekly load. Adding sets only pays off when your body can absorb them; check your performance week by week to know whether a muscle can handle more work or needs to slow down.',
  ),
  Tip(
    'No fuerces ejercicios que chocan con tu anatomía. La proporción de tus extremidades y la estructura de tus articulaciones influyen en tu mecánica; si un movimiento te resulta incómodo pese a aplicar buena técnica, cámbialo por una variante más amigable para tu cuerpo.',
    'Don\'t force exercises that clash with your anatomy. Your limb proportions and joint structure affect your mechanics; if a movement feels uncomfortable despite good technique, swap it for a variation that suits your body better.',
  ),
  Tip(
    'Prioriza los ejercicios que mejor se adapten a ti. Lo que funciona de maravilla para otra persona no siempre será ideal para tu cuerpo; elige variantes que te permitan moverte con estabilidad, comodidad y un buen estímulo muscular.',
    'Prioritize the exercises that suit you best. What works wonders for someone else won\'t always be ideal for your body; choose variations that let you move with stability, comfort and a good muscle stimulus.',
  ),
  Tip(
    'No existen ejercicios obligatorios. Ningún levantamiento específico es indispensable para desarrollar fuerza o masa muscular; siempre hay alternativas efectivas para estimular el mismo grupo muscular sin comprometer tus articulaciones.',
    'No exercise is mandatory. No specific lift is essential to build strength or muscle; there are always effective alternatives to work the same muscle group without compromising your joints.',
  ),
  Tip(
    'Conserva en tu rutina los ejercicios que disfrutas. Si hay movimientos que te motivan y te hacen esperar con ganas la sesión, mantenlos: disfrutar lo que entrenas es una de las mejores herramientas para sostener la constancia.',
    'Keep the exercises you enjoy in your routine. If some movements motivate you and make you look forward to your session, keep them: enjoying your training is one of the best tools for staying consistent.',
  ),
  Tip(
    'Equilibra eficiencia y disfrute al diseñar tu plan. Combinar ejercicios efectivos con aquellos que realmente te gustan convierte el entrenamiento en un hábito duradero y reduce el abandono.',
    'Balance efficiency and enjoyment when designing your plan. Combining effective exercises with ones you truly like turns training into a lasting habit and makes you less likely to quit.',
  ),
  Tip(
    'Reconoce tus fortalezas y puntos débiles genéticos. Cada cuerpo tiene una predisposición distinta para desarrollar ciertos músculos más rápido que otros; entenderlo te permite repartir mejor tu esfuerzo y enfocarte en lo que más necesita atención.',
    'Recognize your genetic strengths and weak points. Every body is predisposed to develop some muscles faster than others; understanding this lets you distribute your effort better and focus on what needs the most attention.',
  ),
  Tip(
    'Evita comparar tu desarrollo con la genética de otros. Dos personas con la misma rutina y disciplina obtendrán respuestas visuales diferentes; medirte contra tu propio avance es la única comparación justa y productiva.',
    'Avoid comparing your development with other people\'s genetics. Two people with the same routine and discipline will see different visual results; measuring yourself against your own progress is the only fair and productive comparison.',
  ),
  Tip(
    'Usa accesorios cuando mejoren tu concentración y técnica. Herramientas como correas (straps), cinturón de halterofilia o rodilleras no son trampa: están diseñadas para ayudarte a entrenar de forma más óptima y segura.',
    'Use accessories when they improve your focus and technique. Tools like lifting straps, a weightlifting belt or knee sleeves aren\'t cheating: they\'re designed to help you train more effectively and safely.',
  ),
  Tip(
    'Aprovecha el cinturón para estabilizar tus levantamientos pesados. Bien utilizado, un cinturón de fuerza te ayuda a generar mejor presión abdominal, darte mayor estabilidad y concentrarte por completo en la ejecución del movimiento.',
    'Use a belt to stabilize your heavy lifts. Used well, a lifting belt helps you build better abdominal pressure, gives you more stability and lets you focus fully on executing the movement.',
  ),
  Tip(
    'Elimina molestias que te distraigan del músculo objetivo. Si usar rodilleras, correas o cinturones de sujeción en máquinas te da mayor firmeza y te permite enfocar toda tu energía en empujar o jalar mejor, utilízalos sin dudarlo.',
    'Remove discomforts that distract you from the target muscle. If knee sleeves, straps or machine seat belts give you a firmer hold and let you put all your energy into pushing or pulling better, use them without hesitation.',
  ),
];
