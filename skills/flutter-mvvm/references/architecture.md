# Feature wiring

For a new project put bootstrap, dependency composition, route names and the router in `lib/app/`. Under `lib/features/<feature>/`, keep `presentation/<feature>_view.dart` and its ViewModel together. Add `domain/` for product types and `data/` when the feature has data to obtain or store. Put shared database, network, error or restoration infrastructure in `lib/core/` when first used. An informational screen can be a widget.

| Owner | Responsibility |
| --- | --- |
| View | Render observable state, collect user input, localize visible messages, navigate on an outcome. After an await, check `context.mounted` before using the context. |
| ViewModel | Receive dependencies in its constructor, expose commands and read-only state, handle validation and request lifecycle. Use an ordinary `ValueNotifier`, `ChangeNotifier` or immutable state with typed loading/error/success as needed. |
| Repository | Return domain values or typed results. Choose remote-only, persisted or offline behavior. Map transport and database failures into product errors. |
| Data source / adapter | Validate response DTOs, issue network requests or local queries, and isolate platform APIs. |
| App composition | Construct the real dependencies and router. Dispose shared clients, subscriptions and stores at their actual owner. |

With GetIt, register data services as shared instances when appropriate and use a factory for a resource-owning screen. Pass the constructor or tear-off through the router.

```dart
// In app composition.
getIt.registerFactory<EditorViewModel>(() => EditorViewModel(getIt<NotesRepository>()));
// In the GoRoute builder.
builder: (_, _) => EditorView(createViewModel: getIt.get<EditorViewModel>),
```

The screen's `State` holds `late final viewModel = widget.createViewModel();` and disposes it once. Router builders and widget builds may run again while that State remains mounted. A stateless View can receive a shared read-only façade if its lifetime and data already belong to a repository. Keep `BuildContext`, navigation and service lookups outside the ViewModel.

For async commands, publish only while the ViewModel is alive. If requests can overlap, select the intended concurrency behavior and test stale completions. Closing a screen must release its controllers and subscriptions. Tie identity-scoped requests and cached writes to the account that started the operation. For a localized app, surface a stable error kind or message key and translate in presentation.

If a widget needs to distinguish a retryable failure from invalid configuration, put the shared failure type in the domain or expose that decision in the ViewModel's presentation state. Importing a repository file just to display its enum still couples the widget to data infrastructure. A remote adapter catches concrete SDK exceptions such as `http.ClientException` and exposes a typed failure the repository can map without importing the client package.
