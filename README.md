# Room Planner

A Flutter mobile application for designing 2D/3D room layouts, arranging furniture with collision detection, and estimating furnishing costs with live IKEA product pricing.

## Features

- **2D Floor Plan Editor**: Drag-and-drop furniture placement, 90° rotation, automatic free-spot search, and real-time boundary & collision detection.
- **3D Room Preview**: Interactive Three.js WebView scene rendering `.glb` furniture models, with optional gyroscope/accelerometer camera control.
- **Undo / Redo History**: Up to 100 history steps per project with automatic local saving.
- **Furniture Pricing & IKEA Integration**: Fetch live product offers and prices from IKEA (with offline fallback prices and custom manual price entry) and view total room cost.
- **Offline-First Storage**: Local SQLite persistence (`sqflite`) so projects and 3D models work without an internet connection.
- **Optional User Account**: Email/password sign-in, registration, and password reset via Firebase Auth.

## Tech Stack

- **Framework**: Flutter (Material 3, Dart 3)
- **3D Rendering**: Three.js inside `webview_flutter` + `.glb` assets
- **Local Database**: `sqflite` + `synchronized`
- **Sensors**: `sensors_plus` (accelerometer & gyroscope)
- **Networking**: `http`, `url_launcher`
- **Auth**: `firebase_core`, `firebase_auth`

## Project Structure

```text
lib/
├── account/     # Firebase Auth session & login/register UI
├── commerce/    # IKEA catalog client, offline fallback offers, price formatting
├── editor/      # 2D canvas, layout, furniture catalog sheet, undo/redo history
├── model/       # RoomProject, Furniture, catalog items, geometry & collision checks
├── projects/    # Saved projects list & controller
├── shared/      # Reusable dialogs & snackbars
├── storage/     # SQLite persistence
└── visual/      # 3D WebView preview & motion sensor controls
```

## Getting Started

```bash
flutter pub get
flutter run
```
