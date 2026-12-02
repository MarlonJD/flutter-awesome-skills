# Decide what comes back

| State and product intent | Owner and behavior |
| --- | --- |
| Short non-sensitive text in an unfinished form, a wizard step or a deliberate local filter | A single restorable property in the screen's ViewModel. Use a stable field ID. |
| Request, loading spinner, validation feedback, retry timer, focus or a one-shot effect | Ordinary screen state. Recreate idle, validate on user input and let the user initiate a submit. |
| Saved document, durable draft, favorite or setting expected across deliberate cold starts | A repository and its appropriate store. Pass a small stable record ID in navigation and reload. |
| Server response or large payload | Fetch via the repository. Use disk only for an explicit offline requirement. |
| Password, PIN, one-time code, payment secret or tokens | Keep credential input transient. Session services store long-lived tokens with the secure-storage adapter. Keep secrets out of routes, restoration buckets and logs. |
| Scroll position or other state already owned by a widget | When continuity improves the journey, give the supported widget its own stable restoration ID. Keep a single owner. |

**Register the same field you edit.** The screen's State uses `RestorationMixin`, owns one ViewModel, and forwards `registerForRestoration` on every `restoreState` call. The ViewModel owns and disposes its properties. Each ID is stable and unique within its parent bucket. The same local ID can be reused in separate route buckets.

Copy the small [registration contract](../assets/restoration/restorable_view_model.dart) into the app's `lib/core/restoration/` when the first ViewModel needs it. Flutter's `RestorableTextEditingController(text: initialText)` works when first accessed after registration. Use the [early-access text controller](../assets/restoration/app_restorable_text_editing_controller.dart) if a factory or ViewModel test edits the value before registration. Fresh forms retain the initial value and saved data takes precedence. Let the form and command read the same controller.

```dart
// Inside the ViewModel.
final _title = AppRestorableTextEditingController();
TextEditingController get titleController => _title.value;

@override
void registerRestorableProperties(RestorationRegistrar registrar) {
  registrar.register(_title, 'title');
}

@override
void dispose() => _title.dispose();
```

```dart
// Inside State<EditorView> with RestorationMixin.
late final viewModel = widget.createViewModel();

@override
String get restorationId => 'editor';

@override
void restoreState(RestorationBucket? oldBucket, bool initialRestore) {
  viewModel.registerRestorableProperties(
    RestorationRegistrar(registerForRestoration),
  );
}

@override
void dispose() {
  viewModel.dispose();
  super.dispose();
}
```

For a numeric step, keep a private `RestorableInt(0)`, return its value in a getter and expose it as a `Listenable` for `ListenableBuilder`. ViewModel commands write to its `.value`. Read a framework property's restored value after registration. Register only the fields selected above. Bind an externally controlled `TextField` through `controller: viewModel.titleController`. A successful commit ends the draft. A failed submit preserves editable input.

Use an ordinary controller for a password or one-time code. `obscureText` changes what appears on screen. Check that neither the containing widget nor a route argument serializes its value. For large drafts or attachments, keep a durable record when the product requires it and restore only its small identifier.

**Restore the route stack and the selected fields.** When the OS reclaims a backgrounded app, returning to the existing task can recreate the open routes and their registered fields. If the app stays in memory, its existing state continues. For work that must also survive an explicit close or a new task, save it through a repository. [Flutter restoration](https://docs.flutter.dev/platform-integration/android/restore-state-android)

For a restorable journey, give the app host and `GoRouter` stable `restorationScopeId` values from the first route. The [first-screen router](../assets/routing/router.dart) works with Flutter's design-neutral host.

```dart
final router = createAppRouter(
  home: (_, _) => VisitView(createViewModel: createVisitViewModel),
  restorationScopeId: 'routes',
);
runApp(WidgetsApp.router(
  color: const Color(0xFF17212B),
  routerConfig: router,
  restorationScopeId: 'app',
));
```

The same two scope IDs work with `MaterialApp.router` or `CupertinoApp.router` when the product chooses one. A regular `GoRoute.builder` handles its page scope. A read-only View needs no restorable properties just to participate in a restored stack. For a custom `pageBuilder`, set both `key: state.pageKey` and `restorationId: state.pageKey.value` on its Page. With `ShellRoute` or `StatefulShellRoute`, configure the shell scope and return an identified Page from its `pageBuilder`. Give each stateful branch its own scope as well. [go_router restoration](https://pub.dev/documentation/go_router/latest/topics/State%20restoration-topic.html)

For iOS targets set a restoration identifier on the actual `FlutterViewController`. In a standard storyboard app this is `ios/Runner/Base.lproj/Main.storyboard`. Android uses the Flutter restoration hierarchy. Exercise the platform lifecycle when making a native process-recreation claim. [Flutter restoration manager](https://api.flutter.dev/flutter/services/RestorationManager-class.html)
