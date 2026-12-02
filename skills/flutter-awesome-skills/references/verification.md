# Verify the behavior that matters

- **First route.** Launch a new app through its real entry point. Check that its first View opens on the named `/` route through `GoRouter`, even with a single screen.
- **Stateful route.** Through the product router, type different values on two routes. Back preserves the covered route. Reopen the popped route and expect a fresh form.
- **Process recreation.** After the last edit, pump a frame so Flutter sends the updated restoration data. Obtain `tester.getRestorationData()`, remove the whole app, dispose its router and composition, call `tester.restoreFrom(saved)` and mount a fresh composition/router/app. Assert the top route and its value, then Back and the earlier route's value. Give the new composition fresh in-memory collaborators where appropriate. A field-level `tester.restartAndRestore()` is a useful focused check.
- **Negative cases.** Exercise transient feedback or in-flight work before saving. An interrupted submit should return idle with zero submissions on the fresh repository. Enter a distinctive fake secret and verify it is absent from both the saved payload and the restored form when credentials are in scope.
- **Durable state.** Save via the repository, close the actual store, reopen it and read the record. A memory-only fake can test commands and mapping. It cannot demonstrate disk persistence.
- **Service integration.** Exercise success, failure and any product-required fallback with injected fakes or `http/testing.dart`. Check a failed validation or request leaves valid editable input intact. If input changes or the screen disappears during a request, test the selected stale-completion behavior.
- **Delivery.** Resolve packages, format changed Dart files, run `flutter analyze` and focused `flutter test` cases through the application entry point. Run platform checks for changes to plugins, callbacks or host configuration. Report widget simulation and device lifecycle evidence separately.

For a sensitive field, a test binding can override `createRestorationManager()` and return a `TestRestorationManager` that records the bytes in `sendToEngine(Uint8List data)` before calling `super.sendToEngine(data)`. Use distinctive fake ASCII markers for an allowed field and a secret. Verify that the payload contains the allowed marker and omits the secret, then check the restored UI. This uses the test binding's extension points.

For localized widgets, load the actual registered asset paths with `rootBundle.loadString` in an async `setUpAll`, or inject a deterministic asset loader for the widget test and exercise the real assets separately. Pump after the load resolves and compare visible translated text in each requested locale. `pumpAndSettle()` alone can complete before asset I/O produces a frame.

On a dedicated Android emulator, enter a different draft on each of two routes and a fake one-time code on the first. Use Home to background the app and reopen the existing task from Recents or its launcher entry. Check the top draft, then press Back and check the first draft and empty code field. Repeat this journey with each lifecycle condition.

- Enable **Developer options → Don't keep activities**. Leaving the app destroys its Activity. The process can stay alive. Restore the original setting after the check.
- With that setting off, background the app, run `adb shell am kill <package>`, and verify that `adb shell pidof <package>` loses the old PID. Reopen the same task and check the route and fields with the new PID. Force-stop or removing the task from Recents starts a different lifecycle.

On iOS follow the OS restoration testing steps for the build mode and device used. [Android restoration](https://docs.flutter.dev/platform-integration/android/restore-state-android) · [Android developer options](https://developer.android.com/studio/debug/dev-options#apps) · [iOS restoration](https://api.flutter.dev/flutter/services/RestorationManager-class.html)
