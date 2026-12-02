import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mvvm_skill_probe/app/app.dart';
import 'package:mvvm_skill_probe/app/router.dart';
import 'package:mvvm_skill_probe/features/notes/data/notes_repository.dart';
import 'package:mvvm_skill_probe/features/notes/presentation/editor_view.dart';
import 'package:mvvm_skill_probe/features/notes/presentation/editor_view_model.dart';

class _CaptureManager extends TestRestorationManager {
  Uint8List bytes = Uint8List(0);

  @override
  Future<void> sendToEngine(Uint8List data) {
    bytes = data;
    return super.sendToEngine(data);
  }
}

class _CaptureBinding extends AutomatedTestWidgetsFlutterBinding {
  @override
  _CaptureManager createRestorationManager() => _CaptureManager();
}

class _PendingRepository implements NotesRepository {
  final pending = Completer<void>();
  final submissions = <String>[];

  @override
  Future<void> save(String text) {
    submissions.add(text);
    return pending.future;
  }
}

String _value(WidgetTester tester, String id) =>
    tester.widget<TextField>(find.byKey(Key(id))).controller!.text;

Future<void> _openNote(WidgetTester tester) async {
  await tester.tap(find.text('Equipment note'));
  await tester.pumpAndSettle();
  expect(find.text('Equipment'), findsOneWidget);
}

Future<void> _remount(WidgetTester tester, NotesRepository repository) async {
  final snapshot = await tester.getRestorationData();
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.restoreFrom(snapshot);
  await tester.pumpWidget(NotesApp(repository: repository));
  await tester.pumpAndSettle();
}

void main() {
  final binding = _CaptureBinding();
  testWidgets('a Material app opens its named home as a Material page', (
    tester,
  ) async {
    final router = createAppRouter(
      home: (_, _) => const Scaffold(body: Text('Opening hours')),
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    final page = tester.element(find.text('Opening hours'));
    expect(GoRouter.of(page), same(router));
    expect(ModalRoute.of(page)!.settings, isA<MaterialPage<void>>());
    expect(router.namedLocation('home'), '/');
    expect(GoRouterState.of(page).uri.path, '/');
    expect(router.canPop(), isFalse);
  });

  testWidgets('Back keeps the parent, reopening the child discards its draft', (
    tester,
  ) async {
    await tester.pumpWidget(NotesApp(repository: InMemoryNotesRepository()));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('text')), 'Parent draft');
    await _openNote(tester);
    await tester.enterText(find.byKey(const Key('text')), 'Discard this note');
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(_value(tester, 'text'), 'Parent draft');
    await _openNote(tester);
    expect(_value(tester, 'text'), isEmpty);
  });

  testWidgets(
    'fresh router restores both drafts and a step, excludes secrets and in-flight work',
    (tester) async {
      final first = _PendingRepository();
      await tester.pumpWidget(NotesApp(repository: first));
      await tester.pumpAndSettle();
      const parent = 'visit-marker-123';
      const child = 'equipment-marker-456';
      const secret = 'FAKE-OTP-MARKER-789';
      await tester.enterText(find.byKey(const Key('text')), parent);
      await tester.enterText(find.byKey(const Key('code')), secret);
      await _openNote(tester);
      await tester.enterText(find.byKey(const Key('text')), child);
      await tester.tap(find.text('Step 0'));
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(first.submissions, [child]);
      expect(find.text('Saving'), findsOneWidget);

      await tester.getRestorationData();
      final encoded = (binding.restorationManager as _CaptureManager).bytes;
      final payload = utf8.decode(encoded, allowMalformed: true);
      expect(payload, contains(parent));
      expect(payload, contains(child));
      expect(payload, isNot(contains(secret)));

      final fresh = InMemoryNotesRepository();
      await _remount(tester, fresh);
      expect(find.text('Equipment'), findsOneWidget);
      expect(_value(tester, 'text'), child);
      expect(find.text('Step 1'), findsOneWidget);
      expect(find.text('Save'), findsOneWidget);
      expect(fresh.entries, isEmpty);
      first.pending.complete();
      await tester.pump();
      expect(tester.takeException(), isNull);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(_value(tester, 'text'), parent);
      expect(_value(tester, 'code'), isEmpty);
      expect(find.text('Step 0'), findsOneWidget);
    },
  );

  testWidgets('validation starts fresh and a completed save clears its draft', (
    tester,
  ) async {
    await tester.pumpWidget(NotesApp(repository: InMemoryNotesRepository()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a title'), findsOneWidget);
    final fresh = InMemoryNotesRepository();
    await _remount(tester, fresh);
    expect(find.text('Enter a title'), findsNothing);
    await tester.enterText(find.byKey(const Key('text')), 'Submitted');
    await tester.tap(find.text('Step 0'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(fresh.entries, ['Submitted']);
    expect(_value(tester, 'text'), isEmpty);
    expect(find.text('Step 0'), findsOneWidget);
    await _remount(tester, InMemoryNotesRepository());
    expect(_value(tester, 'text'), isEmpty);
  });

  testWidgets('edits made during a save and failed drafts remain available', (
    tester,
  ) async {
    final first = _PendingRepository();
    await tester.pumpWidget(NotesApp(repository: first));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('text')), 'First');
    await tester.tap(find.text('Save'));
    await tester.enterText(find.byKey(const Key('text')), 'Second');
    first.pending.complete();
    await tester.pumpAndSettle();
    expect(_value(tester, 'text'), 'Second');
    final failing = _PendingRepository();
    await _remount(tester, failing);
    await tester.tap(find.text('Save'));
    failing.pending.completeError(StateError('Unavailable'));
    await tester.pumpAndSettle();
    expect(_value(tester, 'text'), 'Second');
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets(
    'first registration preserves an early edit and restored data wins over a new prefill',
    (tester) async {
      final router = createAppRouter(
        restorationScopeId: 'routes',
        home: (_, _) => EditorView(
          title: 'Visit',
          scope: 'visit',
          createViewModel: () =>
              EditorViewModel(InMemoryNotesRepository())
                ..text.text = 'Prefilled',
        ),
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(routerConfig: router, restorationScopeId: 'app'),
      );
      await tester.pumpAndSettle();
      expect(_value(tester, 'text'), 'Prefilled');
      await tester.enterText(find.byKey(const Key('text')), 'My edit');
      await tester.pump();
      await tester.restartAndRestore();
      await tester.pumpAndSettle();
      expect(_value(tester, 'text'), 'My edit');
    },
  );
}
