# Atlas

A project hub for students — solo or group school projects. One responsive
Flutter codebase for Android and Web.

**Current phase: Phase 1 — offline solo version with local sample data.**

All UI text is in English.

---

## What is included in Phase 1

- All screens: Login/Sign up, Home, New project, Profile, Project detail
  (Overview / Tasks / Notes / Members).
- Responsive layouts: bottom nav + bottom sheets on phones (<720px), left
  sidebar + dialogs + centred content on desktop (>=720px).
- Local sample data for projects, tasks, notes and members.
- Offline persistence via `shared_preferences`: new projects, tasks, notes,
  edits and profile details survive an app/browser refresh. (Firestore sync
  replaces this in Phase 2.)
- Rules implemented: progress = done / total; late = past due date and not
  done; only a note's author sees Edit; edited notes show "Edited"; only the
  owner can delete a project / remove members (UI comes in Phase 3).
- Unit tests for progress and late logic.

Firebase Auth, Firestore sync, invite codes and reminders come in later phases.

---

## Requirements

- Flutter SDK 3.50.3 (Dart 3.14.3)
- Git (Flutter uses it internally)
- For Android builds: Android SDK (API 36) + Java JDK 17
- For Web builds: Chrome (or Edge)

### Installed locations on this machine

| Tool | Path | Env var |
| --- | --- | --- |
| Flutter | `C:\src\flutter\flutter\bin` | added to PATH |
| Git | `C:\src\git\cmd` | added to PATH |
| JDK 17 | `C:\src\jdk-17.0.21.1+2` | `JAVA_HOME` |
| Android SDK | `C:\src\android-sdk` | `ANDROID_HOME` / `ANDROID_SDK_ROOT` |

`JAVA_HOME`, `ANDROID_HOME` and `ANDROID_SDK_ROOT` were set permanently with
`setx`. Open a **new** PowerShell window so they take effect, then:

```powershell
$env:PATH = "C:\src\flutter\flutter\bin;C:\src\git\cmd;$env:JAVA_HOME\bin;$env:ANDROID_HOME\cmdline-tools\latest\bin;$env:ANDROID_HOME\platform-tools;$env:PATH"
```

Android Studio is not required — the command-line tools are enough. The only
remaining `flutter doctor` warning is Visual Studio, which is only needed for
Windows desktop builds (we target Android + Web).

---

## How to run

Open PowerShell in this folder (`C:\Users\MyPC\Desktop\Atlas`) and set the PATH
as above, then:

### Install packages (first time, and after changing pubspec.yaml)

```powershell
flutter pub get
```

### Run on a connected device / emulator / Chrome

```powershell
flutter run
```

- On Android: start an emulator first or connect a phone with USB debugging,
  then press the letter for the Android device when Flutter asks.
- On Web: press the letter for Chrome (or run `flutter run -d chrome`).

**Important for web testing:** Flutter normally opens Chrome with a new
temporary profile each run, which erases local storage (your saved account
and projects). Use a fixed profile so data survives restarts:

```powershell
New-Item -ItemType Directory -Force -Path "C:\src\atlas-chrome-profile"
flutter run -d chrome --web-port=8080 --web-browser-flag="--user-data-dir=C:\src\atlas-chrome-profile"
```

Alternatively, open your own Chrome manually at `http://localhost:8080`.
A normal Chrome profile keeps local storage between restarts.

### Run the tests

```powershell
flutter test
```

### Check for code issues

```powershell
flutter analyze
```

### Build a Web release

```powershell
flutter build web
```

Output: `build\web`

### Build an Android APK (release)

```powershell
flutter build apk --release
```

Output: `build\app\outputs\flutter-apk\app-release.apk`

If the Android SDK/JDK is not installed yet, `flutter doctor -v` will tell you
what is missing. Web builds work without the Android SDK.

---

## Project structure

```
lib/
  main.dart                  entry point
  app.dart                   root widget + simple screen switching
  core/
    theme.dart               one theme file (colours + text styles)
    constants.dart           spacing, breakpoints, tap targets
    project_math.dart        progress + late rules (unit tested)
    date_utils.dart          date formatting helpers
  models/                    Project, Task, Note, AppUser, enums
  data/sample_data.dart      local sample data for Phase 1
  providers/app_providers.dart   Riverpod state
  widgets/                   reusable widgets (cards, chips, avatars, nav…)
  screens/                   all screens and the four detail tabs
test/                        unit tests
assets/fonts/                Fraunces + Inter fonts (bundled, offline)
assets/images/               launcher icon source images (added later)
```

---

## Design tokens

| Token | Colour |
| --- | --- |
| Sand background | `#F0E5DB` |
| Mocha green (primary) | `#474329` |
| Watermelon pink (accent) | `#FC75BA` |
| Card | `#FBF7F3` |
| Card border | `#DCCBBA` |
| Text | `#2B2815` |
| Late red | `#B3261E` |

Fonts: **Fraunces** (headings + numbers), **Inter** (body). All tap targets
are at least 44px. Status chips always include a text label.
