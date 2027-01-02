# AvanzarFIT

[Read in English](README.md)

Versión actual: **1.2.0** · [Descargas](https://github.com/jlmonterol/avanzarfit/releases)

AvanzarFIT es una app personal para registrar entrenamientos, hecha con Flutter para **Windows, Linux y Android**. Funciona sin internet: todos los datos quedan en el dispositivo, en una base de datos SQLite local. [Política de privacidad](docs/privacidad.html).

## Funciones

- Guía corta la primera vez, con un perfil rápido, o empezar importando una copia de seguridad.
- Registro de entrenamientos de gimnasio, calistenia, bandas elásticas, running, ciclismo y natación (series, peso, repeticiones, tiempo sostenido, tramos de distancia y series de natación), con esfuerzo por serie opcional (repeticiones en reserva, RIR).
- Catálogo de 520 ejercicios (incluidos 97 con bandas en los 17 grupos musculares) y fichas de técnica de 320 ejercicios: pasos, errores comunes, un consejo de seguridad y figuras con el músculo principal y los secundarios.
- Sugerencia de progresión: cada ejercicio propone qué intentar hoy según tus últimas sesiones. Tú decides si la aplicas.
- Superseries, con un solo descanso al completar cada ronda.
- Rutinas, 20 programas preestablecidos filtrables por disciplina (gimnasio, calistenia por niveles, bandas, running por niveles, ciclismo y natación) y divisiones (Torso-Pierna, Full Body, PPL, PHUL…) con programación semanal, días de descanso y calendario de entrenamientos.
- Cronómetro, temporizador de descanso y temporizador de intervalos (HIIT, EMOM, AMRAP, cadenas y repeticiones de la secuencia), con pitidos, voz opcional en español o inglés y 10 esquemas de colores, 5 de máxima visibilidad.
- Inicio con lo de hoy primero: rutina programada o sugerida, entrenamiento en curso o día de descanso. Tú eliges qué más muestra.
- Recordatorio opcional para entrenar (Android), en los días y a la hora que elijas. No llega si ya entrenaste.
- Metas de fuerza, repeticiones o tiempo, distancia, cuerpo y constancia, calculadas con lo que registras.
- Logros: hasta 75 medallas por constancia, fuerza, récords y distancia, con pesos para hombres y mujeres, seis niveles e historial, con una celebración opcional.
- Nueve colores para la app, en modo claro y oscuro.
- Progreso: gráficas por ejercicio, comparación de sesiones, series semanales por grupo muscular, peso y composición corporal, y medidas corporales sobre una silueta.
- Informe de progreso (informe, tarjeta para compartir y detalle serie por serie, también de una sola rutina), exportable como imagen PNG o Excel (.xlsx).
- Registro de comida con dos vistas (detalle y resumen), alimentos propios, gasto real estimado y envío en imagen o Excel a tu entrenador o nutricionista.
- Herramientas: 1RM, calorías, nutrición (592 alimentos, líquidos en mililitros y platos guardados), índice de masa magra (FFMI), dosis de creatina con sus fuentes, conceptos de entrenamiento (60 fichas ilustradas con buscador e índice A–Z), método Bilbo (de Jesús María Varela) y ritmos de natación (CSS). Consejos de entrenamiento en Inicio.
- Equilibrio semanal: las series por músculo que suman tus rutinas planeadas, antes de entrenarlas.
- Copia de seguridad automática (Google Drive o una carpeta) o a mano, compartir rutinas, archivados que puedes restaurar e interfaz en español e inglés.

## Manual de uso

El manual está dentro de la app, en **Ajustes → Manual de uso**, con buscador y sin internet. También está aquí: [español](docs/manual.html) e [inglés](docs/manual_en.html). GitHub no lo muestra como página: descarga el archivo y ábrelo en tu navegador.

## Requisitos

| Herramienta | Versión usada |
|---|---|
| Flutter (canal estable) | 3.50.3 |
| Dart | 3.14.3 (incluido con Flutter) |

Revisa tu instalación con:

```bash
flutter doctor
```

### Windows

- Windows 10 u 11 (64 bits).
- Visual Studio 2022 (Community o Build Tools) con la carga de trabajo **Desarrollo para el escritorio con C++** **y el componente "ATL de C++ para las herramientas de compilación v143 más recientes (x86 y x64)"**. El complemento de notificaciones de Windows necesita ATL (`atlbase.h`); sin él la compilación falla con `error C1083: No se puede abrir el archivo incluir: 'atlbase.h'`. Agrégalo en el Instalador de Visual Studio, en *Modificar → Componentes individuales*, en la misma instalación de Visual Studio que muestra `flutter doctor -v`.
- Internet en la primera compilación: el complemento de sonido descarga un paquete de NuGet (`NuGet.Config` ya apunta a nuget.org).

### Linux

- Ubuntu 22.04 o posterior (o WSL2 con Ubuntu en Windows).
- Paquetes para compilar:

```bash
sudo apt update
sudo apt install -y clang cmake ninja-build pkg-config libgtk-3-dev liblzma-dev \
  libstdc++-12-dev libgstreamer1.0-dev libgstreamer-plugins-base1.0-dev
```

### Android

- Android SDK (con Android Studio o las herramientas de línea de comandos), con la plataforma 37 y las build tools.
- JDK 17.
- Acepta las licencias: `flutter doctor --android-licenses`.

## Primeros pasos

```bash
git clone https://github.com/jlmonterol/avanzarfit.git AvanzarFIT
cd AvanzarFIT
flutter pub get
```

El código generado (base de datos y traducciones) ya viene incluido, así que el proyecto compila justo después de `flutter pub get`.

## Ejecutar en desarrollo

```bash
flutter run -d windows   # Windows
flutter run -d linux     # Linux
flutter run              # celular Android conectado o emulador
```

## Compilar versiones finales

### Windows

```powershell
flutter build windows --release
```

Resultado: `build\windows\x64\runner\Release\avanzarfit.exe` (copia la carpeta `Release` completa, no solo el .exe).

Para crear un zip listo para compartir:

```powershell
powershell -ExecutionPolicy Bypass -File tool\package_windows.ps1
```

Resultado: `dist\AvanzarFIT-<versión>-windows-x64.zip`.

### Linux

En un equipo con Linux:

```bash
flutter build linux --release
```

Resultado: `build/linux/x64/release/bundle/avanzarfit` (copia la carpeta `bundle` completa).

Desde Windows con WSL (Ubuntu), estos scripts copian el proyecto a `~/dev/AvanzarFIT` dentro de Linux (y la primera vez instalan Flutter en `~/dev/flutter`) y compilan allí:

```powershell
wsl -e bash tool/linux_build.sh           # compila en debug y abre la app
wsl -e bash tool/package_linux.sh         # compila en release y empaqueta en tar.gz
```

El paquete queda en `dist/AvanzarFIT-<versión>-linux-x64.tar.gz`. Para instalarlo en un equipo con Linux, descomprímelo y ejecuta `./install.sh` (no necesita sudo: se instala en `~/.local` y agrega un acceso directo al menú).

### Android

```bash
flutter build apk --release
```

Resultado: `build/app/outputs/flutter-apk/app-release.apk`.

#### Firma

Sin llave propia, el APK release se firma con la llave de depuración, lo cual sirve para uso personal. Para firmarlo con tu propia llave:

1. Crea un almacén de llaves (guárdalo en privado y con copia de seguridad):

   ```bash
   keytool -genkey -v -keystore avanzarfit.jks -keyalg RSA -keysize 2048 -validity 10000 -alias avanzarfit
   ```

2. Crea `android/key.properties` (git lo ignora):

   ```properties
   storePassword=<tu contraseña>
   keyPassword=<tu contraseña>
   keyAlias=avanzarfit
   storeFile=<ruta completa a>/avanzarfit.jks
   ```

3. Vuelve a compilar con `flutter build apk --release`.

Nunca subas el almacén de llaves ni `key.properties` al repositorio. Usa siempre la misma llave y el mismo identificador `com.jlavanzarfit.app` en cada actualización; si no, Android no deja instalarla encima de la versión anterior.

### iPhone y iPad (en desarrollo)

Está en la rama `ios` y todavía no hay una versión para instalar. Compilar para iOS exige un Mac con Xcode 26, así que lo hace GitHub: cada vez que se sube esa rama, `.github/workflows/ios.yml` compila la app, la prueba en simuladores de iPhone y iPad, y guarda las capturas en la pestaña **Actions**.

Con un Mac:

```bash
flutter build ios --release --no-codesign   # comprueba que compila; no se puede instalar sin firma
```

## Pruebas y análisis

```bash
flutter test
flutter analyze
```

## Regenerar código

Solo hace falta después de cambiar estos archivos:

| Si cambiaste | Ejecuta |
|---|---|
| Tablas de la base (`lib/data/db/tables.dart`) | `dart run build_runner build -d` |
| Textos (`lib/l10n/app_es.arb`, `lib/l10n/app_en.arb`) | `flutter gen-l10n` |
| Voces del Timer (grabaciones WAV de 16 bits en `assets/Audio/es` y `assets/Audio/en`, no incluidas) | `python tool/prepare_voices.py` |
| Ícono de la app (`assets/images/AvanzarFIT_1024x1024.jpeg`) | `dart run tool/make_icons.dart` |

Si cambias el esquema de la base, sube `schemaVersion` en `lib/data/db/database.dart` y agrega allí el paso de migración.

## Estructura del proyecto

```
lib/
  app/          estructura de la app, rutas y tema
  core/         utilidades y widgets compartidos
  data/         base de datos (drift), catálogo inicial y copias de seguridad
  features/     una carpeta por área (entrenamiento, rutinas, metas, progreso, informe, herramientas…)
  l10n/         traducciones (español e inglés)
assets/         catálogo, fichas de técnica, datos de alimentos, imágenes, sonidos y voces
android/ linux/ windows/   proyectos de cada plataforma
test/           pruebas automáticas
tool/           scripts de compilación y empaquetado
docs/           manual de uso, lógica de las calculadoras y catálogo de ejercicios
```

## Dónde quedan los datos

- Windows: `%LOCALAPPDATA%\JLMLSoft\AvanzarFIT\avanzarfit.sqlite`
- Linux: `~/JLMLSoft/AvanzarFIT/avanzarfit.sqlite`
- Android: el almacenamiento privado de la app.

Para pasar los datos de un equipo a otro, usa **Ajustes → Copia de seguridad** (un archivo ZIP con todos los datos y fotos). Una copia hecha en una versión más nueva no se abre en una anterior: usa la misma versión en todos tus equipos.

## Licencia

Desde la versión 1.2.0, el código está disponible bajo la [licencia PolyForm Noncommercial 1.0.0](LICENSE) (texto oficial en inglés). Es *código disponible*, no código abierto.

| Uso | ¿Se permite? |
|---|---|
| Ver, estudiar, modificar y compartir el código sin fines comerciales | Sí, conservando la licencia y el aviso del autor |
| Usar la app oficial de AvanzarFIT, también entrenadores y gimnasios en su trabajo | Sí, gratis |
| Vender el código o una versión basada en él, o usarlo en un producto o servicio comercial | Solo con una licencia comercial pagada |

**Licencia comercial:** abre un [issue](https://github.com/jlmonterol/avanzarfit/issues) contando para qué lo quieres usar, y acordamos las condiciones. Los issues son públicos: no incluyas información privada.

Este resumen no reemplaza el texto de la [licencia](LICENSE). El material de terceros conserva su propia licencia: mira [THIRD_PARTY_NOTICES.txt](THIRD_PARTY_NOTICES.txt) y, en la app, **Ajustes → Acerca de → Licencias de código abierto**.
