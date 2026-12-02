# Skill evaluation

## Repeat the automated checks

Run `python3 tool/verify.py` with Python 3.9+ and Flutter. The suite copies the installable folder into an isolated skills directory and generates two Android/iOS apps. The [first screen](first_screen/lib/main.dart) uses only the Flutter SDK and `go_router` as direct runtime dependencies. Its tests open the named root and restore an edited SDK `EditableText` on a nested page through a fresh `WidgetsApp.router`, then navigate Back. The [Material example](consumer/lib/main.dart) adds two forms and [restoration tests](consumer/test/route_restoration_test.dart). Both apps consume the installed skill assets. Run `--fresh` to resolve dependencies against the current SDK's generated manifest.

The suite checks the installed reference links, Dart formatting, analysis and package boundaries. The Material example checks the actual page type and five restoration scenarios. It sets the iOS restoration identifier in its generated host and compiles the storyboard when Xcode tools are available. After a clean import check the verifier seeds nine illegal imports or exports, including design dependencies in a ViewModel and a repository, and checks each diagnostic's file and line.

## Forward-test prompts

Give a fresh agent only the installed skill folder, an empty directory and one prompt. Judge the resulting app and tests through their normal entry points.

| Prompt | Observable acceptance |
| --- | --- |
| Use $flutter-awesome-skills for a new app that shows opening hours on one screen. | The entry point opens the named `/` route through `WidgetsApp.router`. The only direct runtime dependencies are Flutter and `go_router`. The screen needs no restorable fields. |
| Use $flutter-awesome-skills for a mobile field-visit form with a visit title, one-time code and a separate equipment note. Resume interrupted work, discard a cancelled note and show required-field feedback. | Back keeps the visit. A fresh router restores both drafts. The code is absent from the serialized payload and the restored field. Validation starts fresh. |
| Use $flutter-awesome-skills for a public trail list backed by configurable HTTP JSON, with English and Turkish labels, reload and retry. Fetch current results on launch. | A fake transport exercises success, failure and retry. A fresh launch fetches again. No draft properties, accounts or persistence packages. The View obtains its state through a ViewModel. |
| Use $flutter-awesome-skills for a mobile packing list. Resume an unfinished label after an interruption, save it explicitly, and keep saved items after a deliberate cold start. | Recreation restores a pending label. Save clears it. A new app reads saved items from a reopened store without a restoration snapshot. Network and authentication dependencies are unnecessary. |

## Results on Flutter 3.44.8 and Dart 3.12.2

- A fresh single-screen app used the official Dart and Flutter MCP server for scaffolding, unversioned package resolution, analysis and a widget test through the real entry point. Its only direct runtime dependencies were Flutter and `go_router`.
- `verified locally` in independently generated field-visit, trail and packing apps. The field-visit app passed three widget tests. The trail app passed four fake-transport and widget tests. The packing app passed five widget and disk tests and used `path_provider` for app-owned storage.
- The first trail app passed its functional tests while importing a repository from a View for an error enum and importing the HTTP package in the repository for exception handling. The revised guide and checker identified both edges. A second pass moved the failure type to the domain and client exceptions to the adapter. Behavior tests stayed green and the checker passed.
- A separate negative example initially let a ViewModel use a file named `trail_remote_source.dart`. The checker now recognizes that convention, and the automated negative case exercises it.
- The mobile evaluations exposed missing directions for Android release networking, iOS bundle languages and waiting for real translation assets in tests. The single-screen form now exercises the same router setup as a new app.
- A prefilled field test captured the initial text when it restarted before the edit reached a frame. The corrected test pumps before taking the snapshot. Removing the router scope and registering a fake credential each made the restoration suite fail when tried separately. The corrected fixture passed.
- On an Android 16 (API 36) ARM64 emulator, the Material form example restored the child draft, then the parent draft on Back, and cleared a previously entered PIN. The journey passed both with **Don't keep activities** (Activity destroyed and recreated in the same process) and after a background `am kill` (old PID exited and a new process resumed the same task). This run used `go_router` 18.1.5.
- The HTTP cases used a fake transport. iOS checks covered the storyboard and Flutter widget tests.
