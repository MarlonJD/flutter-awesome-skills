import 'package:flutter/widgets.dart';
import 'package:mvvm_skill_probe/app/app.dart';
import 'package:mvvm_skill_probe/features/notes/data/notes_repository.dart';

void main() => runApp(NotesApp(repository: InMemoryNotesRepository()));
