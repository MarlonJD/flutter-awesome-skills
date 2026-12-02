import 'package:get_it/get_it.dart';
import 'package:mvvm_skill_probe/features/notes/data/notes_repository.dart';
import 'package:mvvm_skill_probe/features/notes/presentation/editor_view_model.dart';

final class AppDependencies {
  AppDependencies(NotesRepository repository) {
    _services.registerSingleton<NotesRepository>(repository);
    _services.registerFactory<EditorViewModel>(
      () => EditorViewModel(_services<NotesRepository>()),
    );
  }

  final _services = GetIt.asNewInstance();
  EditorViewModel createEditor() => _services<EditorViewModel>();
  Future<void> dispose() => _services.reset();
}
