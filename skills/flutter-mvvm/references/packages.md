# Package choices and import boundaries

The table records the direct constraints of the [reference starter](https://github.com/MarlonJD/mvvm_starter/blob/dc798573d974e74575ab31c5150886d8b7903549/pubspec.yaml). Choose the subset that implements the product. In an existing project preserve its compatible choices. In a new one check the target Dart/Flutter SDK, publisher documentation, supported platforms and the resolved APIs. The version column describes that starter snapshot.

| Capability | Starter constraint | Consumer and decision |
| --- | --- | --- |
| Observable UI, controllers, restoration, unit/widget or device tests | Flutter SDK, `flutter_test`, `integration_test` | Use SDK listenables and restoration primitives. The two SDK test packages belong in dev dependencies when used. |
| Application navigation | [go_router](https://pub.dev/packages/go_router) `^17.3.0` | Define routes, redirects and scopes in `app/`. Views navigate through named routes. For one static page a plain app root suffices. |
| Composition | [get_it](https://pub.dev/packages/get_it) `^9.2.1` | Register and resolve in app composition. Features accept constructor dependencies. Simple direct construction can serve a small app. |
| Localization | [easy_localization](https://pub.dev/packages/easy_localization) `^3.0.8` | Initialize at bootstrap, wire delegates/locales and assets, translate at the View. Supply all requested locales. |
| HTTP and simple GraphQL | [http](https://pub.dev/packages/http) `^1.6.0` | Inject `http.Client` into a transport or remote data source. Serialize GraphQL documents and parse DTOs there. The repository chooses cache/error policy. |
| Durable relational state | [drift](https://pub.dev/packages/drift) `^2.34.1`, [drift_flutter](https://pub.dev/packages/drift_flutter) `^0.3.1` | Use a database and local data sources for saved records or an explicit persistent cache. Define the connection in infrastructure. For web verify the worker and WASM setup for the resolved versions. |
| Native OIDC | [flutter_appauth](https://pub.dev/packages/flutter_appauth) `^12.0.2` | Isolate in an OIDC adapter. Configure actual issuer, redirects and platform callbacks if sign-in is requested. The starter targets Android, iOS and macOS for interactive sign-in. |
| Token storage | [flutter_secure_storage](https://pub.dev/packages/flutter_secure_storage) `^10.3.1` | A token-store adapter owns secret reads, writes and deletion. Session state in the UI contains safe status/identity only. |
| IDs, filesystem paths and platform directories | [uuid](https://pub.dev/packages/uuid) `^4.5.3`, [path](https://pub.dev/packages/path) `^1.9.1`, [path_provider](https://pub.dev/packages/path_provider) `^2.1.6` | Add for actual ID generation, portable path operations or platform-directory lookup. Put path access in storage or tooling. |
| Cupertino icon font | [cupertino_icons](https://pub.dev/packages/cupertino_icons) `^1.0.9` | Add for UI that references the font. |
| Development | [flutter_lints](https://pub.dev/packages/flutter_lints) `^6.0.0`, [build_runner](https://pub.dev/packages/build_runner) `^2.15.1`, [drift_dev](https://pub.dev/packages/drift_dev) `^2.34.3`, [crypto](https://pub.dev/packages/crypto) `^3.0.7` | Lints belong in development. Add generators for an actual schema/code generator. The starter uses crypto in tools/tests for asset checksums. |

For a new capability outside this set, check the existing SDK and dependencies first. If a package fills a real gap, explain the reason, choose a compatible constraint and isolate its API at the consuming layer. This applies to an additional HTTP client, router, state management library or database just as it does to smaller plugins. User-chosen stacks take precedence.

Choose persistence from the data contract. A small, bounded native list can use an app-owned file behind a repository, with platform-directory lookup confined to the storage adapter. Complete writes safely and test reopening the actual file. Use Drift when queries, relationships, transactions or persistent snapshots justify it. Keep a remote-only read remote-only. If offline access is requested, tie the cache key to the query and identity that produced it, and test network failure and account changes. For GraphQL, inspect the response's errors as well as its HTTP status.

For native sign-in, initialize secure session restoration before redirects use its result. Keep PKCE and platform calls in the AppAuth adapter. Coordinate token refresh in the session service. Retry only where repeating the operation is safe.

Declare packages imported by runtime code as direct dependencies. Packages imported only by generators, analysis tools or tests belong in `dev_dependencies`. Resolve with `flutter pub add <package>` or `flutter pub add dev:<package>`, inspect the app's generated lockfile and commit it with its manifest changes. On a fresh clone verify a committed lock with `flutter pub get --enforce-lockfile`. [Dart package dependencies](https://dart.dev/tools/pub/dependencies)

## Check the generated hosts

For a networked Android app, declare `android.permission.INTERNET` in `android/app/src/main/AndroidManifest.xml` so it reaches release builds. The generated debug and profile manifests can make development networking succeed on their own. On sandboxed macOS targets, enable the network client entitlement in the applicable build configurations. [Flutter platform networking](https://docs.flutter.dev/data-and-backend/networking)

For a localized iOS app, list the supported language identifiers under `CFBundleLocalizations` in `ios/Runner/Info.plist`. Keep the bundle declaration, Flutter locales and the translation assets aligned. [easy_localization iOS setup](https://pub.dev/packages/easy_localization)

## Check direct imports

For apps using the feature layout in this skill, run the [Dart boundary checker](../scripts/boundaries/bin/check.dart) from its own `scripts/boundaries/` directory. It checks imports, exports and conditional imports of the mapped packages and recognized app layers. It prints the source location of each violation. Review the behavior, any new packages, and indirect dependencies separately.

```sh
dart pub get --enforce-lockfile
dart run bin/check.dart /path/to/flutter_app
```

The checker uses Dart 3.12.2 or a compatible Dart 3 release. Run it with that SDK, independently of the target app's constraints. Its dependencies belong to the skill tooling. The consuming app keeps its own manifest and lockfile.
