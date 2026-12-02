abstract interface class NotesRepository {
  Future<void> save(String text);
}

final class InMemoryNotesRepository implements NotesRepository {
  final entries = <String>[];

  @override
  Future<void> save(String text) async => entries.add(text);
}
