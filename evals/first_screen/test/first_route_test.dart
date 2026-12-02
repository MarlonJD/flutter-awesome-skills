import 'package:field_guide/features/guide/presentation/trail_guide_view.dart';
import 'package:field_guide/main.dart' as app;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('the app opens its trail guide at the named root', (
    tester,
  ) async {
    app.main();
    await tester.pumpAndSettle();
    final view = find.byType(TrailGuideView);
    expect(view, findsOneWidget);
    expect(find.text('Trail guide'), findsOneWidget);

    final context = tester.element(view);
    final router = GoRouter.of(context);
    final route = GoRouterState.of(context);
    final widgetsApp = tester.widget<WidgetsApp>(find.byType(WidgetsApp));
    expect(widgetsApp.routerConfig, same(router));
    expect(widgetsApp.restorationScopeId, isNull);
    expect(route.name, 'home');
    expect(route.uri.path, '/');
    expect(router.namedLocation('home'), '/');
    expect(router.canPop(), isFalse);

    await tester.pumpWidget(const SizedBox.shrink());
    router.dispose();
  });

  testWidgets('WidgetsApp restores an edited draft and Back', (tester) async {
    GoRouter newRouter() => GoRouter(
      restorationScopeId: 'routes',
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Text('Guide'),
          routes: [
            GoRoute(path: 'note', builder: (_, _) => const _TrailNoteView()),
          ],
        ),
      ],
    );
    Widget host(GoRouter router) => WidgetsApp.router(
      color: const Color(0xFFF8F7F3),
      restorationScopeId: 'app',
      routerConfig: router,
    );
    final original = newRouter();
    await tester.pumpWidget(host(original));
    await tester.pumpAndSettle();
    original.go('/note');
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'Take the east trail');
    await tester.pump();
    final snapshot = await tester.getRestorationData();
    await tester.pumpWidget(const SizedBox.shrink());
    original.dispose();

    await tester.restoreFrom(snapshot);
    final restored = newRouter();
    await tester.pumpWidget(host(restored));
    await tester.pumpAndSettle();
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).controller.text,
      'Take the east trail',
    );
    expect(restored.canPop(), isTrue);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Guide'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    restored.dispose();
  });
}

class _TrailNoteViewModel {
  final draft = RestorableTextEditingController();

  void dispose() => draft.dispose();
}

class _TrailNoteView extends StatefulWidget {
  const _TrailNoteView();

  @override
  State<_TrailNoteView> createState() => _TrailNoteState();
}

class _TrailNoteState extends State<_TrailNoteView> with RestorationMixin {
  final viewModel = _TrailNoteViewModel();
  final focus = FocusNode();

  @override
  String get restorationId => 'trail_note';

  @override
  void restoreState(RestorationBucket? oldBucket, bool initialRestore) {
    registerForRestoration(viewModel.draft, 'draft');
  }

  @override
  Widget build(BuildContext context) => EditableText(
    controller: viewModel.draft.value,
    focusNode: focus,
    style: const TextStyle(fontSize: 18, color: Color(0xFF202824)),
    cursorColor: const Color(0xFF202824),
    backgroundCursorColor: const Color(0xFFF8F7F3),
  );

  @override
  void dispose() {
    focus.dispose();
    viewModel.dispose();
    super.dispose();
  }
}
