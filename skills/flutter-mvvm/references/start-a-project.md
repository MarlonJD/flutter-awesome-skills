# From an empty directory to a running feature

Use the project's Flutter SDK and requested targets. Inspect the destination first. For an existing app, open its manifest and entry point. For a new app, start in its parent directory.

Use the official Dart and Flutter MCP server when connected. Select the workspace root and inspect the advertised tools. For example, `create_project` takes the parent `root` as a file URI, a relative `directory`, `projectType: "flutter"`, `template: "app"`, `empty: true` and `platform: ["android", "ios"]`. In the generated app root, use `pub` with `command: "add"` and `packageNames: ["go_router"]`. Use `analyze_files` and `run_tests` there. For a running app, use device, hot-reload or runtime-error tools as needed. When a tool or required option is unavailable, use the equivalent SDK command. [Flutter tooling](https://docs.flutter.dev/ai/tools#dart-and-flutter-mcp-server)

For example, these commands create an Android/iOS app called `field_notes`.

```sh
flutter create --empty --platforms=android,ios --project-name=field_notes field_notes
cd field_notes
flutter pub add go_router
```

Use `--org` for an agreed organization ID. Omit `--platforms` to accept the SDK defaults when no target restriction was requested.

Copy the [first-screen router](../assets/routing/router.dart) to `lib/app/router.dart`. It declares the named `home` route at `/`. Wire it to the requested first View, including for an informational app with a single page. For a read-only `VisitView`, the entry point can be this small.

```dart
import 'package:field_notes/app/router.dart';
import 'package:field_notes/features/visits/presentation/visit_view.dart';
import 'package:flutter/widgets.dart';

void main() {
  final router = createAppRouter(home: (_, _) => const VisitView());
  runApp(WidgetsApp.router(color: const Color(0xFF17212B), routerConfig: router));
}
```

Build the default View from `package:flutter/widgets.dart` or the product's own widgets. After replacing the generated sample and its tests, inspect `pubspec.yaml`. Use `flutter pub remove material_ui` if the template declares it directly and the app has no Material UI. Apply the same rule to unused Cupertino packages. Omit `uses-material-design` when the app does not use the Material icon font. The minimal app directly depends on the Flutter SDK and `go_router`. The router itself can bring design packages in transitively.

For a product that explicitly chooses Material or Cupertino, use its matching `MaterialApp.router` or `CupertinoApp.router`, widgets and pages in presentation. Keep the same router and MVVM layers. When adding an equipment note, define its named route in `lib/app/router.dart`. Keep one router for the app's lifetime and pass ViewModel factories from composition to stateful screens. For an interrupted draft or navigation stack, configure the [restoration scopes and fields](restoration.md). Add `get_it` only when the app uses the service locator.

Run `flutter analyze`, the new feature tests with `flutter test`, and `flutter run -d <device-id>` when an appropriate target is available. Only claim platforms actually exercised. The app owns its source and dependencies. Using the skill introduces no runtime dependency on this repository.
