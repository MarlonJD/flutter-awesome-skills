---
name: flutter-awesome-skills
description: Build Flutter apps and features using MarlonJD's MVVM starter conventions. Use when scaffolding a Flutter project, wiring a feature, selecting pub.dev dependencies, or deciding which screen state should survive process recreation.
---

# Flutter Awesome Skills

For every new Flutter app, generate the requested hosts and add `go_router` immediately. Open the first real screen on a named `/` route, even in single-screen apps. Default to the SDK's `WidgetsApp.router` so the app can choose its own design system. Select a Material or Cupertino host only when the product uses that design library. Keep ViewModels, repositories and restoration helpers independent of that choice. Use the official Dart and Flutter MCP server for scaffolding, packages, analysis and tests when available. The [project creation guide](references/start-a-project.md) includes the equivalent CLI workflow. For an existing app, inspect its entry point, packages and routes first.

- **Wire the feature.** A View renders and forwards actions. Its ViewModel owns screen state and commands. A repository owns data policy, and data sources talk to external systems. Construct dependencies in `lib/app/`. Give a resource-owning route a factory and let its mounted `State` create and dispose one ViewModel. See the [feature wiring guide](references/architecture.md).
- **Select packages by capability.** Beyond `go_router`, add packages as their features need them. Let pub select the latest stable release compatible with the app's SDK and dependencies. Native provider sign-in is the use case for `flutter_appauth`. The [package guide](references/packages.md) covers resolution, host setup and import boundaries.
- **Choose lifetimes per field.** Restore small, non-sensitive input that someone would expect to find after an interruption. Keep requests, progress and validation feedback in memory. Load saved records from their repository. Keep credentials in their session or input boundary. A read-only screen often has zero restorable fields. See [restoration and ownership](references/restoration.md) for form, router and platform wiring.
- **Prove the journey.** Run the feature through its real router and dependencies with test doubles at external boundaries. Check ordinary Back, process recreation and the state that should start fresh. For data-only work, exercise the relevant repository or adapter. Use the [verification guide](references/verification.md) to choose checks.

The starter's [source snapshot](https://github.com/MarlonJD/mvvm_starter/tree/dc798573d974e74575ab31c5150886d8b7903549) is an optional reference. Implement the requested product in the target app.
