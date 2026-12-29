<p align="center">
  <img src="assets/logo/geometric-icon-dark.svg" alt="GeoMetric Logo" width="120" />
</p>

<h1 align="center">GeoMetric</h1>

<p align="center">
  Mobile GIS & Land Measurement Application
</p>

## Overview

GeoMetric is a Flutter mobile application intended for field surveys, geotagged documentation, and land measurement.

The project is in early development. The application foundation, an interactive map, one-time positioning, manual land drawing with live measurement, geotagged photos, and local storage are in place.

## Features

- Native launch screen on Android and iOS.
- In-app splash screen with a progress bar tied to startup tasks.
- Error message with a retry action when a startup task fails.
- Home screen with an interactive OpenStreetMap map that supports pan and pinch zoom.
- Map page with a dynamic scale bar.
- One-time device location shared by the home and map pages, with a marker, an accuracy circle, and WGS84 coordinates.
- Map loading, location, and error messages with a retry action.

- Manual land drawing: tap the map to place numbered corners, drag or type a position, delete, and undo.
- Land from photo points: tap saved photo markers in boundary order to form a parcel. The corners keep their own copy of the coordinates, so deleting a photo does not change the parcel.
- Live area and perimeter, with a message when the boundary is invalid, and a review screen.
- Geotagged photos: take several photos in a row, each saved with the device position and stamped with its coordinates, accuracy, and time.
- Photo points on the map and in the history, with a detail screen, full-screen view, rename, delete, and a button that hides the markers.
- Parcels saved on the device, with a history list, a detail screen, a map overlay, rename, and delete. All of these work offline.

A drawing that has not been saved is lost when its screen or the application is closed. Saved parcels and photos exist only in the private storage of the application: there is no export, photos are not copied to the gallery, and nothing is encrypted by the application. Device backups may still include this data. Areas are estimates from the map, not an official land survey.

A geotagged photo records the position of the device, not the position of the object in the picture. Object position estimates and reports are not available yet.

## Supported Platforms

| Platform | Status |
|---|---|
| Android | Supported on Android 7.0 (API 24) and later. Tested on an emulator with a virtual camera. |
| iOS | Supported on iOS 15.0 and later. Tested on a simulator, which has no camera. |

The application has not been tested on physical devices.

## Tech Stack

| Technology | Purpose |
|---|---|
| Flutter 3.47.0 | Application framework |
| Dart 3.13.0 | Programming language |
| FVM | Flutter version management |
| flutter_map | Interactive map |
| latlong2 | Geographic coordinates |
| geolocator | Device location and permission |
| camera | Camera preview and capture |
| image | JPEG encoding |
| flutter_riverpod | Shared state and dependency injection |
| drift | Typed SQL, transactions, and reactive queries |
| sqlite3 | Bundled SQLite engine |
| path_provider | Private storage location |
| drift_dev, build_runner | Database code generation |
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

Tap the location button on the home or map page to request permission and show the current position. Location is requested only after that tap or when a geotagged photo is started, and only while the application is in use. Camera permission is requested when the camera opens. Microphone and gallery access are never requested.

OpenStreetMap is the only available basemap. Satellite imagery is not available yet.

## Project Structure

```text
geo-metric/
├── android/              Android project
├── assets/
│   ├── fonts/poppins/    Poppins, weights 100 to 900
│   └── logo/             Application logo
├── ios/                  iOS project
├── drift_schemas/        Recorded database schema versions
├── lib/
│   ├── app/              Root widget, tab shell, and startup tasks
│   ├── core/database/    SQLite tables, queries, and connection
│   ├── core/geospatial/  TM-3 projection and polygon computation
│   ├── core/map/         Shared map, basemaps, and map scale
│   ├── core/platform/    Location, camera, image, and photo file adapters
│   ├── core/providers/   Application-wide providers
│   ├── core/theme/       Shared color tokens
│   ├── features/
│   │   ├── geotag/       Camera, geotagged photos, and photo details
│   │   ├── history/      Saved survey list
│   │   ├── home/         Home screen with an interactive map
│   │   ├── map/          Map page with survey and position panels
│   │   ├── parcel/       Land drawing, measurement, and saved parcels
│   │   └── splash/       Splash screen
│   └── main.dart         Entry point
└── test/                 Widget tests
```

## Architecture & Conventions

The code is organized by feature. No formal layered architecture is in place yet.

- **App:** `lib/app` configures the root widget, theme, tab shell, and startup tasks.
- **Core:** `lib/core` holds code shared across features.
- **Features:** each folder in `lib/features` owns its screens and widgets. Features import each other only where the dependency tests allow it.
- **State management:** Riverpod for shared state and dependency injection, `StatefulWidget` for state used by one widget.
- **Device location:** use `LocationSource` through `locationSourceProvider`. Only its adapter may import geolocator.
- **Camera and photos:** only the adapter in `lib/core/platform/camera` may import camera, and only the one in `lib/core/platform/photo_image` may import image. Photo files are written through `PhotoRepository`, never from a screen.
- **Spatial computation:** `lib/core/geospatial` is pure Dart and may only import `dart:math`. Coordinates are projected to one TM-3 zone per polygon, and only a polygon that passes `SimplePolygon.check` can be measured.
- **Startup tasks:** add tasks to `startupSteps` in `lib/app/startup.dart`. They run in order before the home screen is built, and must not wait for a network or GPS signal.
- **Colors:** use `AppColors` instead of hard-coded values.

- **Feature domain:** `lib/features/*/domain` is pure Dart and may only import `lib/core/geospatial` or another domain.

- **Local storage:** only `lib/core/database` may import drift, sqlite3, or path_provider. Screens read and write through a repository provider, never through SQL.

Run code generation after changing a `.drift` file. Raise `schemaVersion` and record the new schema whenever a table changes. Generated `*.g.dart` files are committed.

Routing is not implemented yet.

## Development Commands

| Command | Purpose |
|---|---|
| `fvm flutter analyze` | Run static analysis |
| `fvm dart format lib test` | Format source code |
| `fvm dart run build_runner build` | Regenerate database code |
| `fvm dart run drift_dev make-migrations` | Record a new schema version |
| `fvm flutter clean` | Remove build output |

## Testing

```bash
fvm flutter test
```

The tests cover the startup flow, shared components, the tab shell, the home and map screens, manual drawing, land from photo points, saving and history, the database, device location, spatial computation, and dependency rules. Projection results are compared with reference values from PROJ. Database tests run a real SQLite engine in memory or in temporary files. The tests use fake tiles and a fake location source, and never contact a tile server or a GPS receiver.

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
