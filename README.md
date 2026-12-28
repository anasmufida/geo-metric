<p align="center">
  <img src="assets/logo/geometric-icon-dark.svg" alt="GeoMetric Logo" width="120" />
</p>

<h1 align="center">GeoMetric</h1>

<p align="center">
  Mobile GIS & Land Measurement Application
</p>

## Overview

GeoMetric is a Flutter mobile application intended for field surveys, geotagged documentation, and land measurement.

The project is in early development. The application foundation and an interactive basemap are in place; the survey and measurement features are not implemented yet.

## Features

- Native launch screen on Android and iOS.
- In-app splash screen with a progress bar tied to startup tasks.
- Error message with a retry action when a startup task fails.
- Home screen with an interactive OpenStreetMap map that supports pan and pinch zoom.
- Map loading and error messages with a retry action.

Geotagging, land measurement, the map page, and history are not available yet. Their buttons show a notice.

## Supported Platforms

| Platform | Status |
|---|---|
| Android | Supported on Android 7.0 (API 24) and later. Tested on an emulator. |
| iOS | Supported on iOS 15.0 and later. Tested on a simulator. |

The application has not been tested on physical devices.

## Tech Stack

| Technology | Purpose |
|---|---|
| Flutter 3.47.0 | Application framework |
| Dart 3.13.0 | Programming language |
| FVM | Flutter version management |
| flutter_map | Interactive map |
| latlong2 | Geographic coordinates |
| flutter_test | Widget testing |
| flutter_lints | Static analysis rules |
| Poppins | Application typeface |

## Requirements

| Tool | Version |
|---|---|
| FVM | 4.x |
| Flutter SDK | 3.47.0, pinned in `.fvmrc` |
| Android SDK | Platform 36 |
| JDK | 17 or later |
| Xcode | Required for iOS builds; verified with 27.3 |

## Getting Started

### Clone Repository

```bash
git clone git@github.com:anasmufida/geo-metric.git
cd geo-metric
```

### Install Flutter SDK

```bash
fvm install
```

### Install Dependencies

```bash
fvm flutter pub get
```

### Run Application

List the available devices, then run on one of them:

```bash
fvm flutter devices
fvm flutter run -d <device-id>
```

### Verify Application

The splash screen should appear, fill its progress bar, and fade into the home screen. The map needs an internet connection.

OpenStreetMap is the only available basemap. Satellite imagery is not available yet.

## Project Structure

```text
geo-metric/
├── android/              Android project
├── assets/
│   ├── fonts/poppins/    Poppins, weights 100 to 900
│   └── logo/             Application logo
├── ios/                  iOS project
├── lib/
│   ├── app/              Root widget and startup tasks
│   ├── core/map/         Basemap definitions and map settings
│   ├── core/theme/       Shared color tokens
│   ├── features/
│   │   ├── home/         Home screen with an interactive map
│   │   └── splash/       Splash screen
│   └── main.dart         Entry point
└── test/                 Widget tests
```

## Architecture & Conventions

The code is organized by feature. No formal layered architecture is in place yet.

- **App:** `lib/app` configures the root widget, theme, and startup tasks.
- **Core:** `lib/core` holds code shared across features.
- **Features:** each folder in `lib/features` owns its screens and widgets.
- **State management:** local widget state with `StatefulWidget`.
- **Startup tasks:** add tasks to `startupSteps` in `lib/app/startup.dart`. They run in order before the home screen is built, and must not wait for a network or GPS signal.
- **Colors:** use `AppColors` instead of hard-coded values.

Routing, dependency injection, local storage, and spatial computation are not implemented yet.

## Development Commands

| Command | Purpose |
|---|---|
| `fvm flutter analyze` | Run static analysis |
| `fvm dart format lib test` | Format source code |
| `fvm flutter clean` | Remove build output |

## Testing

```bash
fvm flutter test
```

The tests cover the startup flow, shared components, the home screen, and dependency rules. Map tests use fake tiles and never contact a tile server.

## Build & Release

### Android

```bash
fvm flutter build apk --release
```

Output: `build/app/outputs/flutter-apk/app-release.apk`

Release builds are currently signed with the debug key. Configure a release key before distribution.

### iOS

```bash
fvm flutter build ios --release --no-codesign
```

Output: `build/ios/iphoneos/Runner.app`

Select a development team in Xcode before installing on a device or distributing the application.

The application identifiers still use the `com.example` prefix and must be changed before publishing.

## Troubleshooting

| Issue | Solution |
|---|---|
| iOS simulator build reports missing architectures `arm64 x86_64` | Flutter 3.44.1 is incompatible with Xcode 27.3. Use the pinned version through `fvm flutter`. |
| Xcode rejects the iOS deployment target | Keep `IPHONEOS_DEPLOYMENT_TARGET` at 15.0 or later. |
| Flutter or Dart version mismatch | Run `fvm install`, then `fvm flutter pub get`. |
| Launch screen still shows an old or blank logo | Uninstall the application, restart the device, and install it again. |
