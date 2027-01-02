import 'package:flutter/foundation.dart';

/// Política de privacidad que se muestra en Acerca de, sin necesidad de
/// internet. Es el mismo texto de `docs/privacidad.html` y, en iPhone y iPad, de
/// `docs/privacidad-iphone.html` (lo comprueba una prueba): si cambia uno, hay
/// que cambiar el otro.
///
/// Cada línea es un bloque: `## ` subtítulo, `> ` resumen, `- ` viñeta y el
/// resto, párrafos. Lo que va entre `**` se muestra en negrita.
String privacyPolicy(String languageCode, {bool? ios}) {
  final en = languageCode == 'en';
  return (ios ?? defaultTargetPlatform == TargetPlatform.iOS) ? (en ? _enIos : _esIos) : (en ? _en : _es);
}

const _es = r'''
Vigente desde el 31 de diciembre de 2026
> **En resumen:** el desarrollador no recibe ni guarda tus datos. AvanzarFIT no pide cuenta ni correo, y no tiene anuncios ni herramientas de seguimiento. Lo que anotas se guarda en tu dispositivo.
## Quién es el responsable
AvanzarFIT, para Android, Windows y Linux, es una app de Jose Luis Montero Laguado (Colombia). Para cualquier pregunta sobre privacidad escribe a jlmonterol@outlook.com.
## Qué datos guarda la app en tu dispositivo
Solo los que tú escribes o eliges, y todos se usan para mostrarte tus registros, cálculos y progreso:
- **Perfil:** nombre, fecha de nacimiento, estatura, sexo, objetivo, disciplinas y foto.
- **Cuerpo:** peso, composición corporal, medidas y fotos de progreso.
- **Entrenamiento:** rutinas, sesiones, series, notas, metas y temporizadores.
- **Alimentación:** los platos que guardas, lo que comes cada día y los alimentos que creas.
- **Ajustes** de la app.
Lo que marcas en la calculadora de creatina, como embarazo o enfermedad de los riñones, se usa solo para el cálculo y no se guarda.
## Qué datos recibe el desarrollador
La app no envía ninguno. La versión de Android ni siquiera tiene permiso para usar internet. Tus datos no se venden ni se comparten con terceros. Si escribes un correo, tu dirección y tu mensaje se usan solo para responderte.
La tienda donde descargas la app, como Google Play o GitHub, trata sus propios datos según su política y puede mostrar al desarrollador estadísticas de descargas o informes de fallos.
## Cuándo pueden salir tus datos del dispositivo
- **Cuando tú los exportas o compartes:** copias de seguridad, informes, registros de comida, archivos de Excel o rutinas. Tú eliges el destino. Estos archivos no están cifrados y la copia de seguridad incluye tus fotos, así que guárdalos en un lugar seguro.
- **Con la copia automática, si la activas:** la app guarda el mismo archivo en el lugar que elegiste. Si es una nube, como Google Drive, lo sube la aplicación de ese servicio, según su política.
- **Con la copia de seguridad de Android:** si la tienes activada en tu teléfono, Android puede incluir los datos de AvanzarFIT en tu cuenta de Google o al pasar a un teléfono nuevo. Lo hace el sistema, no la app, y el desarrollador no tiene acceso. Puedes apagarla en los ajustes de tu teléfono.
## Permisos
- **Notificaciones:** para avisarte de que tienes un entrenamiento en curso, de que terminó el descanso y, si lo activas, de que es día de entrenar. Es opcional.
- **Alarmas:** para avisarte a tiempo del fin del descanso con la pantalla apagada y del recordatorio. Es opcional.
- **Inicio con el teléfono:** para que el recordatorio siga programado después de reiniciarlo. La app no se abre sola.
- **Vibración:** para los avisos.
- **Cámara y fotos:** solo cuando eliges tomar una foto o seleccionar una imagen. La app recibe únicamente esa imagen y guarda una copia sin los datos de ubicación.
## Seguridad
En Android, los datos quedan en el espacio privado de la app, al que otras apps no pueden entrar. En Windows y Linux quedan en tu carpeta de usuario, sin cifrado propio: protégelos con la contraseña de tu equipo.
## Cuánto tiempo se guardan y cómo borrarlos
Se guardan hasta que tú los borras. Puedes eliminar registros dentro de la app. Para borrarlo todo:
- **Android:** borra los datos de AvanzarFIT en los ajustes del teléfono o desinstala la app.
- **Windows:** borra la carpeta %LOCALAPPDATA%\JLMLSoft\AvanzarFIT. Si usaste una versión anterior, borra también %APPDATA%\AvanzarFIT\AvanzarFIT.
- **Linux:** borra la carpeta ~/JLMLSoft/AvanzarFIT. Si usaste una versión anterior, borra también ~/.local/share/com.jlavanzarfit.app.
Los archivos que hayas exportado y las copias de tu cuenta de Google se borran por separado.
## Menores de edad
AvanzarFIT no está dirigida a menores de 13 años.
## Cambios
Si esta política cambia, la nueva versión se publicará en la página web de la política y en la app, con su fecha.
''';

const _en = r'''
Effective December 31, 2026
> **In short:** the developer does not receive or store your data. AvanzarFIT asks for no account or email, and has no ads or tracking tools. What you log is stored on your device.
## Who is responsible
AvanzarFIT, for Android, Windows and Linux, is an app by Jose Luis Montero Laguado (Colombia). For any privacy question, write to jlmonterol@outlook.com.
## What data the app stores on your device
Only what you type or choose, all of it used to show you your logs, calculations and progress:
- **Profile:** name, birth date, height, sex, goal, disciplines and photo.
- **Body:** weight, body composition, measurements and progress photos.
- **Training:** routines, sessions, sets, notes, goals and timers.
- **Food:** the plates you save, what you eat each day and the foods you create.
- **App settings.**
What you check in the creatine calculator, such as pregnancy or kidney disease, is used only for the calculation and is not stored.
## What data the developer receives
The app sends none. The Android version does not even have permission to use the internet. Your data is not sold or shared with third parties. If you send an email, your address and message are used only to reply to you.
The store where you download the app, such as Google Play or GitHub, handles its own data under its own policy and may show the developer download statistics or crash reports.
## When your data can leave the device
- **When you export or share it:** backups, reports, food logs, Excel files or routines. You choose where they go. These files are not encrypted and the backup includes your photos, so keep them somewhere safe.
- **With automatic backup, if you turn it on:** the app saves the same file in the place you chose. If it is a cloud, such as Google Drive, that service's app uploads it, under its own policy.
- **Through Android backup:** if it is turned on in your phone, Android may include AvanzarFIT data in your Google account or when you move to a new phone. The system does this, not the app, and the developer has no access. You can turn it off in your phone settings.
## Permissions
- **Notifications:** to show that you have a workout in progress, that your rest is over and, if you turn it on, that it is a training day. Optional.
- **Alarms:** to alert you on time when your rest ends with the screen off and for the reminder. Optional.
- **Start with the phone:** to keep the reminder scheduled after a restart. The app does not open by itself.
- **Vibration:** for alerts.
- **Camera and photos:** only when you choose to take a photo or pick an image. The app receives only that image and stores a copy without location data.
## Security
On Android, data stays in the app's private storage, which other apps cannot access. On Windows and Linux it stays in your user folder, with no encryption of its own: protect it with your computer password.
## How long data is kept and how to delete it
It is kept until you delete it. You can delete records inside the app. To delete everything:
- **Android:** clear AvanzarFIT's data in your phone settings or uninstall the app.
- **Windows:** delete the %LOCALAPPDATA%\JLMLSoft\AvanzarFIT folder. If you used an earlier version, also delete %APPDATA%\AvanzarFIT\AvanzarFIT.
- **Linux:** delete the ~/JLMLSoft/AvanzarFIT folder. If you used an earlier version, also delete ~/.local/share/com.jlavanzarfit.app.
Files you exported and copies in your Google account are deleted separately.
## Children
AvanzarFIT is not directed to children under 13.
## Changes
If this policy changes, the new version will be posted on the policy web page and in the app, with its date.
''';

const _esIos = r'''
Vigente desde el 2 de enero de 2027
> **En resumen:** el desarrollador no recibe ni guarda tus datos. AvanzarFIT no pide cuenta ni correo, y no tiene anuncios ni herramientas de seguimiento. Lo que anotas se guarda en tu dispositivo.
## Quién es el responsable
AvanzarFIT, para iPhone y iPad, es una app de Jose Luis Montero Laguado (Colombia). Para cualquier pregunta sobre privacidad escribe a jlmonterol@outlook.com.
## Qué datos guarda la app en tu dispositivo
Solo los que tú escribes o eliges, y todos se usan para mostrarte tus registros, cálculos y progreso:
- **Perfil:** nombre, fecha de nacimiento, estatura, sexo, objetivo, disciplinas y foto.
- **Cuerpo:** peso, composición corporal, medidas y fotos de progreso.
- **Entrenamiento:** rutinas, sesiones, series, notas, metas y temporizadores.
- **Alimentación:** los platos que guardas, lo que comes cada día y los alimentos que creas.
- **Ajustes** de la app.
Lo que marcas en la calculadora de creatina, como embarazo o enfermedad de los riñones, se usa solo para el cálculo y no se guarda.
## Qué datos recibe el desarrollador
La app no envía ninguno. Funciona sin internet. Tus datos no se venden ni se comparten con terceros. Si escribes un correo, tu dirección y tu mensaje se usan solo para responderte.
La App Store y TestFlight, de Apple, tratan sus propios datos según la política de Apple y pueden mostrar al desarrollador estadísticas de descargas, informes de fallos y los comentarios que envíes desde TestFlight.
## Cuándo pueden salir tus datos del dispositivo
- **Cuando tú los exportas o compartes:** copias de seguridad, informes, registros de comida, archivos de Excel o rutinas. Tú eliges el destino. Estos archivos no están cifrados y la copia de seguridad incluye tus fotos, así que guárdalos en un lugar seguro.
- **Con las copias del iPhone o iPad:** si tienes activada la copia en iCloud o guardas una en un computador, el sistema puede incluir los datos de AvanzarFIT. Lo hace el sistema, no la app, y el desarrollador no tiene acceso. Puedes excluir la app en los ajustes de iCloud.
## Permisos
- **Notificaciones:** para avisarte de que terminó el descanso y, si lo activas, de que es día de entrenar. Es opcional.
- **Cámara y fotos:** solo cuando eliges tomar una foto o seleccionar una imagen. La app recibe únicamente esa imagen y guarda una copia sin los datos de ubicación.
## Seguridad
Los datos quedan en el espacio privado de la app, al que otras apps no pueden entrar. Protege tu iPhone o iPad con un código.
## Cuánto tiempo se guardan y cómo borrarlos
Se guardan hasta que tú los borras. Puedes eliminar registros dentro de la app. Para borrarlo todo, elimina AvanzarFIT de tu iPhone o iPad.
Los archivos que hayas exportado y las copias de iCloud o de un computador se borran por separado.
## Menores de edad
AvanzarFIT no está dirigida a menores de 13 años.
## Cambios
Si esta política cambia, la nueva versión se publicará en la página web de la política y en la app, con su fecha.
''';

const _enIos = r'''
Effective January 2, 2027
> **In short:** the developer does not receive or store your data. AvanzarFIT asks for no account or email, and has no ads or tracking tools. What you log is stored on your device.
## Who is responsible
AvanzarFIT, for iPhone and iPad, is an app by Jose Luis Montero Laguado (Colombia). For any privacy question, write to jlmonterol@outlook.com.
## What data the app stores on your device
Only what you type or choose, all of it used to show you your logs, calculations and progress:
- **Profile:** name, birth date, height, sex, goal, disciplines and photo.
- **Body:** weight, body composition, measurements and progress photos.
- **Training:** routines, sessions, sets, notes, goals and timers.
- **Food:** the plates you save, what you eat each day and the foods you create.
- **App settings.**
What you check in the creatine calculator, such as pregnancy or kidney disease, is used only for the calculation and is not stored.
## What data the developer receives
The app sends none. It works offline. Your data is not sold or shared with third parties. If you send an email, your address and message are used only to reply to you.
The App Store and TestFlight, by Apple, handle their own data under Apple's policy and may show the developer download statistics, crash reports and the feedback you send from TestFlight.
## When your data can leave the device
- **When you export or share it:** backups, reports, food logs, Excel files or routines. You choose where they go. These files are not encrypted and the backup includes your photos, so keep them somewhere safe.
- **Through iPhone or iPad backups:** if iCloud Backup is on, or you save a backup to a computer, the system may include AvanzarFIT data. The system does this, not the app, and the developer has no access. You can exclude the app in your iCloud settings.
## Permissions
- **Notifications:** to let you know that your rest is over and, if you turn it on, that it is a training day. Optional.
- **Camera and photos:** only when you choose to take a photo or pick an image. The app receives only that image and stores a copy without location data.
## Security
Data stays in the app's private storage, which other apps cannot access. Protect your iPhone or iPad with a passcode.
## How long data is kept and how to delete it
It is kept until you delete it. You can delete records inside the app. To delete everything, delete AvanzarFIT from your iPhone or iPad.
Files you exported and copies in iCloud or on a computer are deleted separately.
## Children
AvanzarFIT is not directed to children under 13.
## Changes
If this policy changes, the new version will be posted on the policy web page and in the app, with its date.
''';
