---
name: flutter-mvvm
description: Build Flutter apps and features using MarlonJD's MVVM starter conventions. Use when scaffolding a Flutter project, wiring a feature, selecting pub.dev dependencies, or deciding which screen state should survive process recreation.
---

# Flutter MVVM

Start with the user's first real screen. For a new app, follow the [project creation example](references/start-a-project.md) to generate the requested hosts with `flutter create --empty` and build a working first journey. For an existing app, read its package constraints, entry point, route configuration and nearby feature before making changes.

- **Wire the feature.** A View renders and forwards actions. Its ViewModel owns screen state and commands. A repository owns data policy, and data sources talk to external systems. Construct dependencies in `lib/app/`. Give a resource-owning route a factory and let its mounted `State` create and dispose one ViewModel. See the [feature wiring guide](references/architecture.md).
- **Select packages by capability.** Start with Flutter primitives. For each direct dependency, identify its consumer, owning layer and target platforms. The [starter package map](references/packages.md) covers host setup and includes a read-only import checker. Run it for a new feature or a dependency-boundary change.
- **Choose lifetimes per field.** Restore small, non-sensitive input that someone would expect to find after an interruption. Keep requests, progress and validation feedback in memory. Load saved records from their repository. Keep credentials in their session or input boundary. A read-only screen often has zero restorable fields. See [restoration and ownership](references/restoration.md) for form, router and platform wiring.
- **Prove the journey.** Run the feature through its real router and dependencies with test doubles at external boundaries. Check ordinary Back, process recreation and the state that should start fresh. For data-only work, exercise the relevant repository or adapter. Use the [verification guide](references/verification.md) to choose checks.

The starter's [source snapshot](https://github.com/MarlonJD/mvvm_starter/tree/dc798573d974e74575ab31c5150886d8b7903549) is an optional reference. Implement the requested product in the target app.
