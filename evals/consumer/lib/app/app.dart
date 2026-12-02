import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:mvvm_skill_probe/app/di.dart';
import 'package:mvvm_skill_probe/features/notes/data/notes_repository.dart';
import 'package:mvvm_skill_probe/features/notes/presentation/editor_view.dart';

class NotesApp extends StatefulWidget {
  const NotesApp({super.key, required this.repository});
  final NotesRepository repository;

  @override
  State<NotesApp> createState() => _NotesAppState();
}

class _NotesAppState extends State<NotesApp> {
  late final _dependencies = AppDependencies(widget.repository);
  late final _router = GoRouter(
    restorationScopeId: 'routes',
    routes: [
      GoRoute(
        path: '/',
        name: 'visit',
        builder: (_, _) => EditorView(
          title: 'Visit',
          scope: 'visit',
          createViewModel: _dependencies.createEditor,
          openNote: (context) => context.pushNamed('equipment'),
        ),
      ),
      GoRoute(
        path: '/equipment',
        name: 'equipment',
        builder: (_, _) => EditorView(
          title: 'Equipment',
          scope: 'equipment',
          createViewModel: _dependencies.createEditor,
        ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) =>
      MaterialApp.router(restorationScopeId: 'app', routerConfig: _router);

  @override
  void dispose() {
    _router.dispose();
    unawaited(_dependencies.dispose());
    super.dispose();
  }
}
