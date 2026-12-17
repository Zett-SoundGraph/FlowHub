# FlowHub KDS

FlowHub KDS is a Flutter application built with Clean Architecture, Cubit for state management, and WebSocket communication for real-time pickup table updates.

## 1. Project Goals

- Display order cards on the KDS screen.
- Handle key actions:
  - Cooking completed.
  - Pickup completed.
- Send ORDER_READY events over WebSocket.
- Track socket connection status in real time.

## 2. Environment and Requirements

### 2.1 SDK

- Flutter: 3.32.8 (locked in `.fvmrc`)
- Dart SDK: >= 3.8.0 < 4.0.0 (from pubspec)

### 2.2 Required Toolchain Versions

- FVM: recommended (for team-wide Flutter version consistency)
- Java (JDK): 17+ (JDK 17 LTS recommended)
- Gradle Wrapper: 8.12 (`android/gradle/wrapper/gradle-wrapper.properties`)
- Android Gradle Plugin (AGP): 8.7.3 (`android/settings.gradle.kts`)
- Kotlin Android Plugin: 2.1.0 (`android/settings.gradle.kts`)

### 2.3 Verify Local Environment

Run these commands before first build:

```bash
fvm use 3.32.8
fvm flutter --version
fvm dart --version
java -version
```

Optional Android checks:

```bash
cd android
./gradlew -version
```

Expected result:

- Flutter 3.32.8
- Dart 3.8.x
- Java 17+ and Gradle 8.12

### 2.4 Core Packages

- flutter_bloc
- get_it + injectable
- freezed + json_serializable
- dio + retrofit
- fpdart
- flow_updater_sdk (FlowUpdater IPC, see [8.1](#81-flowupdater-link))

`flow_updater_sdk` comes from the FlowUpdater repository over SSH, through
the host alias `soundgraph` (same source and ref as FlowKioskApp). Define it
once in `~/.ssh/config` with your own GitHub key, or `flutter pub get` fails:

```text
Host soundgraph
  HostName github.com
  User git
  IdentityFile ~/.ssh/<your-github-key>
```

## 3. Quick Setup

### 3.1 Install dependencies

```bash
flutter pub get
```

If you use FVM in this repository, select the expected Flutter version first:

```bash
fvm use
```

### 3.2 Generate code (freezed/json/retrofit/injectable)

```bash
flutter pub run build_runner build
```

If regeneration is needed due to conflicting outputs:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### 3.3 Run static analysis

```bash
flutter analyze --no-fatal-infos
```

### 3.4 Recommended startup flow

```bash
flutter pub get
flutter pub run build_runner build
flutter run -t lib/main_dev.dart
```

### 3.5 Env and signing files

These files hold secrets and are **not committed** (they're gitignored). Ask the
team lead for them.

| File | Put it in | What it's for |
|---|---|---|
| `env.json` | project root | Dev flavor: MQTT credentials and Flow Cloud settings, passed to the app at build time |
| `env.prod.json` | project root | Prod flavor: the same keys, for the production Flow Cloud |
| `key.properties` | `android/` | Signing config: keystore path, alias, passwords |
| `sg-flow-hub-upload-key.jks` | `android/` | FlowHub's own release keystore (alias `upload`) |

```
FlowHub/
├── android/
│   ├── app/
│   ├── key.properties               ← not committed
│   └── sg-flow-hub-upload-key.jks   ← not committed
├── env.json                         ← not committed (dev)
└── env.prod.json                    ← not committed (prod)
```

Copy the files in as they are; don't edit or rename them. `key.properties`
points at the keystore as `storeFile=../sg-flow-hub-upload-key.jks`, a path relative to
`android/app/`, so the two must sit side by side in `android/`.

**Env.** Each flavor has its own file because dev and prod use different Flow
Cloud servers. Both have the keys of `env.example.json`, which the app reads
with `String.fromEnvironment`:

| Key | What it's for |
|---|---|
| `MQTT_USERNAME`, `MQTT_PASSWORD` | The store's local broker (Message Hub) |
| `CLOUD_MQTT_HOST`, `CLOUD_MQTT_PORT`, `CLOUD_MQTT_USERNAME`, `CLOUD_MQTT_PASSWORD` | Flow Cloud broker. Give the host without `mqtts://`. Port `8883` connects over TLS, any other port in plain TCP |
| `FLOW_MANAGER_API_URL`, `FLOW_MANAGER_API_KEY` | Flow Cloud REST API. Give the URL without `/api/...` |

`scripts/build_apk.sh` picks the file for the flavor (`env.json` for dev,
`env.prod.json` for prod), passes it to Flutter and stops if it's missing. With
a plain `flutter run` or `flutter build`, add `--dart-define-from-file=<file>`
yourself, or the app is built with empty credentials and can't connect.

The production broker only accepts TLS. The app trusts the system's root
certificates plus Let's Encrypt's ISRG Root X1 and X2, bundled in
`assets/certs/mqtt_trusted_roots.pem` because older Android versions lack them.

**Signing.** `android/app/build.gradle.kts` reads `android/key.properties`. Release and debug
builds both sign with FlowHub's key, so a debug build installs over a release
build and the other way round. Without `key.properties`, every build (debug
included) stops with `Missing …/key.properties`; nothing falls back to the
Android debug key.

- Every CafeBeta app has its **own** key. Never copy another app's
  `key.properties` or keystore into this project.
- Android won't update an installed app with an APK signed by a different
  key. A device that has FlowHub signed with the old shared key or the debug
  key needs it uninstalled first.
- To check the keystore, run
  `keytool -list -v -keystore android/sg-flow-hub-upload-key.jks`. It must show alias `upload`
  with SHA-256
  `42:DD:D1:61:F2:2C:33:00:8B:8C:96:BC:58:3D:F3:2A:B6:61:12:1C:21:FF:12:15:9A:F1:9B:6D:08:24:A2:59`.

## 4. Running by Environment

The project has two main entrypoints:

- Dev: lib/main_dev.dart
- Prod: lib/main_prod.dart

`lib/main.dart` currently acts as a plain app entry and does not initialize DI/environment setup. For normal development and QA runs, use `main_dev.dart` or `main_prod.dart`.

Run dev:

```bash
flutter run --flavor dev -t lib/main_dev.dart --dart-define-from-file=env.json
```

Run prod:

```bash
flutter run --flavor prod -t lib/main_prod.dart --dart-define-from-file=env.prod.json
```

Notes:

- setupLocator(Env.dev()) and setupLocator(Env.prod()) are called in each entrypoint.
- Env currently has empty default apiUrl values, so pass proper values when HTTP API integration is needed.
- WebSocket connection settings are currently hardcoded inside the remote socket datasource.
- Android product flavors are configured in `android/app/build.gradle.kts`.

Build APK by flavor:

```bash
flutter build apk --flavor dev -t lib/main_dev.dart --dart-define-from-file=env.json
flutter build apk --flavor prod -t lib/main_prod.dart --dart-define-from-file=env.prod.json
```

## 5. Folder Structure

```text
lib/
  core/
    constants/         # shared constants (network timeout, etc.)
    di/                # get_it + injectable config
    env/               # environment model
    exceptions/        # shared exception area (for future expansion)
  data/
    exceptions/        # exception handler implementation
    mappers/           # SDK model -> domain entity mappers (device info)
    models/            # DTO/raw model + mapper
    network/           # dio, interceptor, retrofit client
    platform/          # platform SDK wrappers (FlowUpdaterService)
    repositories/      # repository implementations
    sources/
      remote/          # websocket/api datasource
      local/           # local datasource (reserved)
  domain/
    entities/          # business entities
    enums/             # business enums
    exception/         # base exception/failure types for domain
    repositories/      # repository contracts
    usecases/          # business use cases
  presentation/
    cubit/             # state management (Cubit + State)
    screens/           # UI screens
    routes/            # router (if expanded)
    widgets/           # reusable widgets
```

## 6. Project Rules

### 6.1 Clean Architecture

- Presentation should call use cases, not data sources directly.
- Cubit should not access data layer classes directly.
- Domain should not depend on Flutter widgets.
- Data layer must implement contracts defined in domain.

### 6.2 State Management

- Prefer one Cubit + one State per feature screen.
- KdsState uses Freezed for immutable state and safe copyWith.

### 6.3 Error Handling

- UseCase returns Either<BaseException, T>.
- Exception mapping is handled through BaseExceptionHandler.

### 6.4 Generated Files

- Do not edit generated files directly:
  - *.freezed.dart
  - *.g.dart
  - di.config.dart
- Edit source files only, then run build_runner again.

### 6.5 Hardcoded UI Text

- KDS screen text is extracted into:
  - lib/presentation/screens/kds_screen/kds_main_texts.dart

### 6.6 index.dart Barrel Export Rule

- For each feature/layer folder, expose public files through `index.dart`.
- Prefer importing from folder `index.dart` instead of importing deep file paths in many places.
- Whenever a new public file is added, update that folder's `index.dart` in the same change.
- Keep `index.dart` for exports only. Do not place business logic there.

Example:

```dart
// lib/domain/usecases/index.dart
export 'complete_cooking_usecase.dart';
export 'complete_pickup_usecase.dart';
```

### 6.7 Version Naming Rule

- Keep the `pubspec.yaml` version in this format:
  - `version: MAJOR.MINOR.YYMMDD+YYMMDDBUILD`
- Current team convention:
  - `MAJOR`: breaking release line (for example `0`, `1`)
  - `MINOR`: feature milestone line (for example `1`, `2`)
  - `YYMMDD`: release date (for example `261027` for 2026-10-27) — appears in the version name, and repeated at the start of the build number
  - `BUILD`: same-day build count (`01`, `02`, ...), appended after `YYMMDD` in the build number

Valid examples:

```yaml
version: 0.10.261027+26102701
version: 0.10.261027+26102702
version: 0.10.261028+26102801
```

Rules:

- Increase `BUILD` for repeated builds on the same release date.
- Change `DATE` when you cut a new release day.
- Increase `MINOR` for the next milestone stream.
- Increase `MAJOR` only for major/breaking release lines.

APK script note:

- `scripts/build_apk.sh` auto-computes today's `YYMMDD` + same-day build
  count and passes them to `flutter build apk` as `--build-name`/
  `--build-number` — `pubspec.yaml`'s own `version:` line only supplies
  `MAJOR.MINOR` and otherwise stays untouched (only bump it by hand for a
  genuine `MAJOR`/`MINOR` change). Pass `--version <value>` to the script to
  override auto-versioning for a one-off build.
- Example: `./scripts/build_apk.sh dev` on 2026-10-27's 1st build of the day
  → `CafeBeta_FlowHub_dev_0.10.261027.26102701.apk`

Flavor note:

- The dev flavor has no `versionNameSuffix`: its version name is the same
  plain `A.BC.YYMMDD` as prod (e.g. `0.10.261027`). The `.dev` applicationId
  already tells the flavors apart, and FlowUpdater DEV only tracks `.dev`
  apps, so the version it reports stays in the shared format.

## 7. KDS Usage Flow

### 7.1 Main Flow

1. App starts and KdsCubit is injected.
2. KdsCubit subscribes to connectionStream through ObserveOrderConnectionUseCase.
3. KdsCubit triggers ConnectOrderSocketUseCase to open socket connection.
4. User taps Cooking completed:
   - Cubit calls CompleteCookingUseCase.
   - Repository calls KdsSocketDataSource.sendOrderReady(...).
   - State updates order.status to ready.
5. User taps Pickup completed:
   - Cubit calls CompletePickupUseCase.
   - State moves order to the end and resets status to pending.

### 7.1.1 Current transport details

- Socket datasource: `lib/data/sources/remote/kds_socket_data_source.dart`
- Current protocol: WebSocket
- Current payload type for cooking completion: `ORDER_READY`
- Current server host/port are hardcoded in the datasource and should be moved to environment/config if they need to vary by build.

### 7.2 Data Flow Overview

```mermaid
flowchart LR
  UI[KdsMainScreen] --> Cubit[KdsCubit]
  Cubit --> UC1[CompleteCookingUseCase]
  Cubit --> UC2[CompletePickupUseCase]
  Cubit --> UC3[ObserveOrderConnectionUseCase]
  Cubit --> UC4[ConnectOrderSocketUseCase]
  UC1 --> Repo[OrderRepository]
  UC2 --> Repo
  UC3 --> Repo
  UC4 --> Repo
  Repo --> DS[KdsSocketDataSource]
  DS --> WS[(WebSocket Server)]
  DS --> Stream[(connectionStream)]
  Stream --> Cubit
```

## 8. DI and Lifecycle

- DataSource: singleton
- Repository: singleton
- UseCase: injectable (stateless)
- Cubit: injectable with screen lifecycle

DI setup location:

- lib/core/di/di.dart

### 8.1 FlowUpdater link

FlowUpdater is the on-device agent that installs and updates Flow Apps
(FlowManager → MQTT → FlowUpdater). FlowHub talks to it over Android IPC
through `flow_updater_sdk`; `FlowUpdaterService`
(`lib/data/platform/flow_updater_service.dart`) is the only class that
touches the SDK.

- **Connect**: `main_dev.dart` / `main_prod.dart` call `connect()` without
  awaiting it, so startup never waits for FlowUpdater. The SDK keeps
  reconnecting in the background when FlowUpdater is missing.
- **Ready**: `markReady()` runs after the first frame, for FlowUpdater's
  post-update health check (`IPC_READY`).
- **Device info**: `FlowHubCubit` loads the device record from
  `DeviceRepository` at startup and again on every `device.changed`
  (`deviceInfoChanges`). The domain `Device` keeps only the fields the app
  uses (`deviceId`, `deviceName`, `storeId`, `storeName`, `storeCode`,
  `isRegistered`); add one to `Device` and `device_info_mapper.dart` when
  needed. It is only logged for now (tag `FlowHub`); nothing in the UI uses
  it yet.
- **Update timing** (`update.imminent`): the leader registers a busy check
  (`SetUpdateBusyCheckUseCase`). It answers BUSY while any order is not DONE
  or the manufacturing queue holds work; otherwise it saves the live orders
  and answers ACK. FlowUpdater retries a BUSY device later. Followers
  register nothing and always answer ACK.
- Non-Android platforms: the service reports FlowUpdater as unavailable and
  does nothing.

## 9. Available Scripts

In scripts/:

- build_apk.sh: build/export apk by flavor (`dev|prod`) and mode (`debug|profile|release`)
- gen_code.sh: run build_runner code generation
- gen_all.sh: run build_runner + fluttergen
- get_asset.sh: run fluttergen

Current script notes:

- `gen_all.sh` requires `fluttergen` to be installed and available in PATH.
- If `fluttergen` is not installed, use `gen_code.sh` or run `flutter pub run build_runner build` directly.

Build APK via script (auto-versions by date + same-day build count — see
section 6.7):

```bash
./scripts/build_apk.sh dev
./scripts/build_apk.sh prod --mode release
./scripts/build_apk.sh dev --mode debug --output ~/Documents/CafeBeta_FlowHub
```

Output format:

```text
CafeBeta_FlowHub_<flavor>_<version>.apk
```

If a script fails with command not found:

- Ensure required commands are installed, or run equivalent flutter/dart commands directly.

## 10. Common Troubleshooting

### 10.1 Missing implementation for custom Freezed methods

If your Freezed model has custom methods (for example, toEntity), add a private constructor:

```dart
const ModelName._();
```

### 10.2 retrofit_generator parser-related errors

Keep retrofit and retrofit_generator versions aligned and compatible with the current Dart SDK.

### 10.3 Duplicate injectable registrations

Make sure there are no duplicate classes registered as the same abstract type under the same environment/scope.

### 10.4 App starts but DI is missing

If you run the app from `lib/main.dart`, DI is not initialized. Run with one of the environment entrypoints instead:

```bash
flutter run -t lib/main_dev.dart
```

## 11. References

- Flutter docs: https://docs.flutter.dev/
- Bloc library: https://bloclibrary.dev/
- Freezed: https://pub.dev/packages/freezed
- Json Serializable: https://pub.dev/packages/json_serializable
- Injectable: https://pub.dev/packages/injectable
- GetIt: https://pub.dev/packages/get_it
- Retrofit Dart: https://pub.dev/packages/retrofit
- Dio: https://pub.dev/packages/dio
- fpdart (Either): https://pub.dev/packages/fpdart
