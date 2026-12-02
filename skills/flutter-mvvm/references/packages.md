# Package choices and import boundaries

Install `go_router` in every new app. Choose the other packages when a product capability needs them. The [original starter manifest](https://github.com/MarlonJD/mvvm_starter/blob/dc798573d974e74575ab31c5150886d8b7903549/pubspec.yaml) records the dependencies of that revision.

## Choose versions for the target app

Run `flutter pub add <package>` or `flutter pub add dev:<package>` without a version, or use the official MCP server's equivalent `pub` tool. Pub selects the latest stable release compatible with the project's Dart and Flutter SDK and its other dependencies. Use the generated constraint in `pubspec.yaml` and commit the application's `pubspec.lock` so teammates and CI resolve the same versions. The skill's own test and tool lockfiles belong to this repository. [Dart pub add](https://dart.dev/tools/pub/cmd/pub-add)

For an existing app or an explicit upgrade, run `flutter pub outdated`. Compare **Current** (locked), **Upgradable** (allowed by the manifest), **Resolvable** (compatible if constraints are updated) and **Latest** (published). Check the changelog and native platform requirements when raising a major version. Verify the resolved APIs with analysis, feature tests and any affected host build. If the SDK limits a package, record the compatible version and the limiting constraint. Use `flutter pub get --enforce-lockfile` to verify a committed application lockfile. [Dart pub outdated](https://dart.dev/tools/pub/cmd/pub-outdated)

## Package ownership

| Capability | Package | Consumer and decision |
| --- | --- | --- |
| Observable UI, controllers, restoration, unit/widget or device tests | Flutter SDK, `flutter_test`, `integration_test` | Use SDK listenables and restoration primitives. The two SDK test packages belong in dev dependencies when used. |
| Application navigation | [go_router](https://pub.dev/packages/go_router) | Required from the first screen. Define the named root route, redirects and scopes in `app/`. Views navigate through named routes. |
| Design system | SDK `widgets.dart`, optional [material_ui](https://pub.dev/packages/material_ui) or [cupertino_ui](https://pub.dev/packages/cupertino_ui) | Start with `WidgetsApp.router` and SDK widgets. When the product selects a design library, import its widgets, pages and localization delegates consistently in presentation and app composition. Keep these imports out of ViewModels and data. [Flutter design library migration](https://docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui) |
| Composition | [get_it](https://pub.dev/packages/get_it) | Register and resolve in app composition. Features accept constructor dependencies. Simple direct construction can serve a small app. |
| Localization | [easy_localization](https://pub.dev/packages/easy_localization) | Initialize at bootstrap, wire delegates/locales and assets, translate at the View. Supply all requested locales. |
| HTTP and simple GraphQL | [http](https://pub.dev/packages/http) | Inject `http.Client` into a transport or remote data source. Serialize GraphQL documents and parse DTOs there. The repository chooses cache/error policy. |
| Durable relational state | [drift](https://pub.dev/packages/drift), [drift_flutter](https://pub.dev/packages/drift_flutter) | Use a database and local data sources for saved records or an explicit persistent cache. Define the connection in infrastructure. For web verify the worker and WASM setup for the resolved versions. |
| Native OIDC | [flutter_appauth](https://pub.dev/packages/flutter_appauth) | Add for native OAuth 2.0 or OpenID Connect sign-in through an external identity provider. Keep browser authorization, PKCE and callbacks in the adapter. A local sign-in form or a router guard can use its own session source. The plugin supports Android, iOS and macOS. |
| Token storage | [flutter_secure_storage](https://pub.dev/packages/flutter_secure_storage) | A token-store adapter owns secret reads, writes and deletion. Session state in the UI contains safe status/identity only. |
| IDs, filesystem paths and platform directories | [uuid](https://pub.dev/packages/uuid), [path](https://pub.dev/packages/path), [path_provider](https://pub.dev/packages/path_provider) | Add for actual ID generation, portable path operations or platform-directory lookup. Put path access in storage or tooling. |
| Cupertino icon font | [cupertino_icons](https://pub.dev/packages/cupertino_icons) | Add for UI that references the font. |
| Development | [flutter_lints](https://pub.dev/packages/flutter_lints), [build_runner](https://pub.dev/packages/build_runner), [drift_dev](https://pub.dev/packages/drift_dev), [crypto](https://pub.dev/packages/crypto) | Lints belong in development. Add generators for an actual schema/code generator. The starter uses crypto in tools/tests for asset checksums. |

For a new capability outside this set, check the existing SDK and dependencies first. If a package fills a real gap, explain the reason, choose a compatible constraint and isolate its API at the consuming layer. This applies to an additional HTTP client, router, state management library or database just as it does to smaller plugins. User-chosen stacks take precedence.

Choose persistence from the data contract. A small, bounded native list can use an app-owned file behind a repository, with platform-directory lookup confined to the storage adapter. Complete writes safely and test reopening the actual file. Use Drift when queries, relationships, transactions or persistent snapshots justify it. Keep a remote-only read remote-only. If offline access is requested, tie the cache key to the query and identity that produced it, and test network failure and account changes. For GraphQL, inspect the response's errors as well as its HTTP status.

For provider sign-in, configure the real issuer, client ID and platform redirect. Restore the secure session before the router evaluates protected routes. Coordinate token refresh in the session service. Retry only where repeating the operation is safe.

Declare packages imported by runtime code as direct dependencies. Packages imported only by generators, analysis tools or tests belong in `dev_dependencies`. [Dart package dependencies](https://dart.dev/tools/pub/dependencies)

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
