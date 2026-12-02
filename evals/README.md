# Skill evaluation

## Repeat the automated checks

Run `python3 tool/verify.py` from the repository root with Python 3.9+ and Flutter. The suite copies the installable folder into an isolated skills directory, resolves the checker's own lockfile, and creates an empty Android/iOS Flutter app. The [consumer overlay](consumer/lib/main.dart) supplies one two-route feature and [widget tests](consumer/test/route_restoration_test.dart). The verifier copies the production skill assets into the generated app exactly as a consumer would.

The suite checks the installed reference links, Dart formatting, analysis, five restoration tests and the package boundaries. It sets the iOS restoration identifier in the temporary generated host and compiles that storyboard when Xcode tools are available. After a clean import check it seeds seven deliberate violations covering infrastructure in presentation or repositories, a conditional import, a re-export, service location and bypassing a repository via a remote data source. The checker must report the expected file and line for each.

## Forward-test prompts

Give a fresh agent only the installed skill folder, an empty directory and one prompt. Judge the resulting app and tests through their normal entry points.

| Prompt | Observable acceptance |
| --- | --- |
| Use $flutter-mvvm for a mobile field-visit form with a visit title, one-time code and a separate equipment note. Resume interrupted work, discard a cancelled note and show required-field feedback. | Back keeps the visit. A fresh router restores both drafts. The code is absent from the serialized payload and the restored field. Validation starts fresh. |
| Use $flutter-mvvm for a public trail list backed by configurable HTTP JSON, with English and Turkish labels, reload and retry. Fetch current results on launch. | A fake transport exercises success, failure and retry. A fresh launch fetches again. No draft properties, accounts or persistence packages. The View obtains its state through a ViewModel. |
| Use $flutter-mvvm for a mobile packing list. Resume an unfinished label after an interruption, save it explicitly, and keep saved items after a deliberate cold start. | Recreation restores a pending label. Save clears it. A new app reads saved items from a reopened store without a restoration snapshot. Network and authentication dependencies are unnecessary. |

## Results on Flutter 3.44.8 and Dart 3.12.2

- `verified locally` in independently generated field-visit, trail and packing apps. The field-visit app passed three widget tests. The trail app passed four fake-transport and widget tests. The packing app passed five widget and disk tests and used `path_provider` for app-owned storage.
- The first trail app passed its functional tests while importing a repository from a View for an error enum and importing the HTTP package in the repository for exception handling. The revised guide and checker identified both edges. A second pass moved the failure type to the domain and client exceptions to the adapter. Behavior tests stayed green and the checker passed.
- A separate negative example initially let a ViewModel use a file named `trail_remote_source.dart`. The checker now recognizes that convention, and the automated negative case exercises it.
- The mobile evaluations exposed missing directions for Android release networking, iOS bundle languages and the root-only restoration setup for a single-screen form. The guides now cover those choices and waiting for real translation assets in tests.
- A prefilled field test captured the initial text when it restarted before the edit reached a frame. The corrected test pumps before taking the snapshot. Removing the router scope and registering a fake credential each made the restoration suite fail when tried separately. The corrected fixture passed.
- `verified locally` through Flutter widget simulation, fake HTTP and file-backed tests. These evaluations did not exercise native process termination, a live HTTP endpoint or an identity provider.
