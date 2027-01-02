# AvanzarFIT

[Leer en español](README.es.md)

Current version: **1.2.0** · [Downloads](https://github.com/jlmonterol/avanzarfit/releases)

AvanzarFIT is a personal training log built with Flutter for **Windows, Linux and Android**. It works fully offline: all data stays on the device in a local SQLite database. [Privacy policy](docs/privacidad.html#en).

## Features

- Short first-time guide with a quick profile, or start by importing a backup.
- Workout logging for gym, calisthenics, resistance bands, running, cycling and swimming (sets, weight, reps, hold time, distance segments, swim sets), with optional effort per set (reps in reserve, RIR).
- Catalog of 520 exercises (including 97 band exercises across all 17 muscle groups) and technique cards for 320 exercises: steps, common mistakes, a safety tip and figures showing the main and secondary muscles.
- Progression hints: each exercise suggests what to try today based on your last sessions. You decide whether to apply it.
- Supersets, with a single rest after each round.
- Routines, 20 preset programs filterable by discipline (gym, calisthenics by level, bands, running by level, cycling and swimming) and training splits (upper/lower, full body, PPL, PHUL…) with a weekly schedule, rest days and a training calendar.
- Stopwatch, rest timer and interval timer (HIIT, EMOM, AMRAP, chains and sequence repeats), with beeps, an optional voice in Spanish or English and 10 color schemes, 5 of them high visibility.
- Home screen with today's workout first: scheduled or suggested routine, workout in progress or rest day. You choose what else it shows.
- Optional workout reminder (Android), on the days and at the time you choose. It isn't sent if you already trained.
- Goals for strength, reps or time, distance, body and consistency, tracked from what you log.
- Achievements: up to 75 medals for consistency, strength, records and distance, with weights set for men and women, six levels and a history, with an optional celebration.
- Nine app colors, in light and dark mode.
- Weekly balance: the sets per muscle your planned routines add up to, before you train them.
- Progress: per-exercise charts, session comparison, weekly sets per muscle group, body weight and composition, and body measurements on a silhouette.
- Progress report (full report, shareable card and per-set detail, also for a single routine) exported as PNG image or Excel (.xlsx).
- Food log with two views (detail and summary), your own foods, estimated real expenditure, and sharing as an image or Excel with your coach or nutritionist.
- Tools: 1RM, calories, nutrition (592 foods, liquids in milliliters, saved plates), lean mass index (FFMI), creatine dose with its sources, training concepts (60 illustrated guides with search and A–Z index), Bilbo method (by Jesús María Varela) and swim paces (CSS). Training tips on the Home screen.
- Automatic backup (Google Drive or a folder) or by hand, routine sharing, archived items you can restore, Spanish and English interface.

## User manual

The manual is inside the app, in **Settings → User manual**, with search and no internet needed. It is also here: [English](docs/manual_en.html) and [Spanish](docs/manual.html). GitHub does not display it as a page: download the file and open it in your browser.

## Requirements

| Tool | Version used |
|---|---|
| Flutter (stable channel) | 3.50.3 |
| Dart | 3.14.3 (bundled with Flutter) |

Check your setup with:

```bash
flutter doctor
```

### Windows

- Windows 10 or 11 (64-bit).
- Visual Studio 2022 (Community or Build Tools) with the **Desktop development with C++** workload **and the "C++ ATL for latest v143 build tools (x86 & x64)" component**. The Windows notifications plugin needs ATL (`atlbase.h`); without it the build fails with `error C1083: Cannot open include file: 'atlbase.h'`. Add it in the Visual Studio Installer under *Modify → Individual components*, in the same Visual Studio instance that `flutter doctor -v` reports.
- Internet access on the first build: the sound plugin downloads a NuGet package (`NuGet.Config` already points to nuget.org).

### Linux

- Ubuntu 22.04 or newer (or WSL2 with Ubuntu on Windows).
- Build packages:

```bash
sudo apt update
sudo apt install -y clang cmake ninja-build pkg-config libgtk-3-dev liblzma-dev \
  libstdc++-12-dev libgstreamer1.0-dev libgstreamer-plugins-base1.0-dev
```

### Android

- Android SDK (via Android Studio or the command-line tools), with platform 37 and the build tools.
- JDK 17.
- Accept the licenses: `flutter doctor --android-licenses`.

## Getting started

```bash
git clone https://github.com/jlmonterol/avanzarfit.git AvanzarFIT
cd AvanzarFIT
flutter pub get
```

Generated code (database and translations) is already included, so the project builds right after `flutter pub get`.

## Run in development

```bash
flutter run -d windows   # Windows
flutter run -d linux     # Linux
flutter run              # connected Android phone or emulator
```

## Build releases

### Windows

```powershell
flutter build windows --release
```

Output: `build\windows\x64\runner\Release\avanzarfit.exe` (keep the whole `Release` folder together).

To create a ready-to-share zip:

```powershell
powershell -ExecutionPolicy Bypass -File tool\package_windows.ps1
```

Output: `dist\AvanzarFIT-<version>-windows-x64.zip`.

### Linux

On a Linux machine:

```bash
flutter build linux --release
```

Output: `build/linux/x64/release/bundle/avanzarfit` (keep the whole `bundle` folder together).

From Windows with WSL (Ubuntu), these scripts copy the project to `~/dev/AvanzarFIT` inside Linux (installing Flutter in `~/dev/flutter` the first time) and build there:

```powershell
wsl -e bash tool/linux_build.sh           # debug build and run
wsl -e bash tool/package_linux.sh         # release build packaged as tar.gz
```

The package goes to `dist/AvanzarFIT-<version>-linux-x64.tar.gz`. To install it on a Linux computer, extract it and run `./install.sh` (no sudo needed; it installs to `~/.local` and adds a menu shortcut).

### Android

```bash
flutter build apk --release
```

Output: `build/app/outputs/flutter-apk/app-release.apk`.

#### Signing

Without a key, the release APK is signed with the debug key, which is fine for personal use. To sign with your own key:

1. Create a keystore (keep it private and backed up):

   ```bash
   keytool -genkey -v -keystore avanzarfit.jks -keyalg RSA -keysize 2048 -validity 10000 -alias avanzarfit
   ```

2. Create `android/key.properties` (it is ignored by git):

   ```properties
   storePassword=<your password>
   keyPassword=<your password>
   keyAlias=avanzarfit
   storeFile=<absolute path to>/avanzarfit.jks
   ```

3. Build again with `flutter build apk --release`.

Never commit the keystore or `key.properties`. Keep the same key and the application id `com.jlavanzarfit.app` for every update, or Android will refuse to install it over the previous version.

### iPhone and iPad (in development)

It lives in the `ios` branch and there is no version to install yet. Building for iOS requires a Mac with Xcode 26, so GitHub does it: every time that branch is pushed, `.github/workflows/ios.yml` builds the app, tests it on iPhone and iPad simulators, and saves the screenshots in the **Actions** tab.

With a Mac:

```bash
flutter build ios --release --no-codesign   # checks that it compiles; it can't be installed unsigned
```

## Tests and analysis

```bash
flutter test
flutter analyze
```

## Regenerating code

Only needed after changing these files:

| You changed | Run |
|---|---|
| Database tables (`lib/data/db/tables.dart`) | `dart run build_runner build -d` |
| Texts (`lib/l10n/app_es.arb`, `lib/l10n/app_en.arb`) | `flutter gen-l10n` |
| Timer voices (16-bit WAV recordings in `assets/Audio/es` and `assets/Audio/en`, not included) | `python tool/prepare_voices.py` |
| App icon (`assets/images/AvanzarFIT_1024x1024.jpeg`) | `dart run tool/make_icons.dart` |

When the database schema changes, raise `schemaVersion` in `lib/data/db/database.dart` and add the migration step there.

## Project structure

```
lib/
  app/          app shell, router and theme
  core/         shared utilities and widgets
  data/         database (drift), seed catalog and backups
  features/     one folder per area (workout, routines, goals, progress, report, tools…)
  l10n/         translations (Spanish and English)
assets/         catalog, technique cards, food data, images, sounds and voices
android/ linux/ windows/   platform projects
test/           automated tests
tool/           build and packaging scripts, and the source of the concept drawings
docs/           user manual, calculation logic and exercise catalog
```

## Where the data lives

- Windows: `%LOCALAPPDATA%\JLMLSoft\AvanzarFIT\avanzarfit.sqlite`
- Linux: `~/JLMLSoft/AvanzarFIT/avanzarfit.sqlite`
- Android: the app's private storage.

To move data between devices, use **Settings → Backup** (a ZIP file with all data and photos). A backup made in a newer version does not open in an older one, so keep the same version on all your devices.

## License

From version 1.2.0, the source code is available under the [PolyForm Noncommercial License 1.0.0](LICENSE). It is *source-available*, not open source.

| Use | Allowed? |
|---|---|
| View, study, modify and share the code for noncommercial purposes | Yes, keeping the license and the author's notice |
| Use the official AvanzarFIT app, including coaches and gyms in their work | Yes, free of charge |
| Sell the code or a version based on it, or use it in a commercial product or service | Only with a paid commercial license |

**Commercial license:** open an [issue](https://github.com/jlmonterol/avanzarfit/issues) saying what you want to use it for, and we'll agree on the terms. Issues are public, so don't include private information.

This summary doesn't replace the text of the [license](LICENSE). Third-party material keeps its own license: see [THIRD_PARTY_NOTICES.txt](THIRD_PARTY_NOTICES.txt) and, in the app, **Settings → About → Open source licenses**.
