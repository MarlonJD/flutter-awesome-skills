import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:mvvm_skill_probe/core/restoration/app_restorable_text_editing_controller.dart';
import 'package:mvvm_skill_probe/core/restoration/restorable_view_model.dart';
import 'package:mvvm_skill_probe/features/notes/data/notes_repository.dart';

enum SaveStatus { idle, invalid, saving, failed }

final class EditorViewModel implements RestorableViewModel {
  EditorViewModel(this._repository);

  final NotesRepository _repository;
  final _text = AppRestorableTextEditingController();
  final _step = RestorableInt(0);
  final _status = ValueNotifier(SaveStatus.idle);
  final code = TextEditingController();
  bool _disposed = false;

  TextEditingController get text => _text.value;
  int get step => _step.value;
  Listenable get stepChanges => _step;
  void nextStep() => _step.value++;
  ValueListenable<SaveStatus> get status => _status;

  @override
  void registerRestorableProperties(RestorationRegistrar registrar) {
    registrar.register(_text, 'text');
    registrar.register(_step, 'step');
  }

  Future<void> save() async {
    if (_status.value == SaveStatus.saving) return;
    final draft = text.text;
    final submitted = draft.trim();
    if (submitted.isEmpty) {
      _status.value = SaveStatus.invalid;
      return;
    }
    final submittedStep = step;
    _status.value = SaveStatus.saving;
    try {
      await _repository.save(submitted);
      if (_disposed) return;
      if (text.text == draft && step == submittedStep) {
        text.clear();
        _step.value = 0;
        code.clear();
      }
      _status.value = SaveStatus.idle;
    } catch (_) {
      if (!_disposed) _status.value = SaveStatus.failed;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _text.dispose();
    _step.dispose();
    code.dispose();
    _status.dispose();
  }
}
