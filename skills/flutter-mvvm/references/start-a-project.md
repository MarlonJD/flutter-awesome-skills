# From an empty directory to a running feature

Use the installed Flutter SDK and the product's requested targets. For an Android/iOS app named `field_notes`, run this from its parent directory.

```sh
flutter create --empty --platforms=android,ios --project-name=field_notes field_notes
cd field_notes
```

Use `--org` if the project has an agreed organization ID. Omit `--platforms` to accept the SDK defaults when no target restriction was requested. Inspect the destination first. If it already contains a Flutter app, open its `pubspec.yaml` and build on its existing entry point. Use a new directory for a new app.

For example, a visit form and an equipment note need two pages. Add `go_router` for their navigation. If using the starter's service locator, add `get_it` and register factories in `lib/app/di.dart`. Use the generated `lib/main.dart` as the entry point, delegate composition to `lib/app/` and implement the two product screens in `lib/features/visits/presentation/`. Both forms can use the two portable restoration files when they have drafts. Supply real route names and the user's requested first feature. A one-screen informational app can render its first View directly.

Run `flutter analyze`, the new feature tests with `flutter test`, and `flutter run -d <device-id>` when an appropriate target is available. Only claim platforms actually exercised. The app owns its source and dependencies. Using the skill introduces no runtime dependency on this repository.
