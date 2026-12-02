import 'package:material_ui/material_ui.dart';
import 'package:mvvm_skill_probe/core/restoration/restorable_view_model.dart';
import 'package:mvvm_skill_probe/features/notes/presentation/editor_view_model.dart';

class EditorView extends StatefulWidget {
  const EditorView({
    super.key,
    required this.title,
    required this.scope,
    required this.createViewModel,
    this.openNote,
  });

  final String title;
  final String scope;
  final EditorViewModel Function() createViewModel;
  final void Function(BuildContext)? openNote;

  @override
  State<EditorView> createState() => _EditorViewState();
}

class _EditorViewState extends State<EditorView> with RestorationMixin {
  late final _viewModel = widget.createViewModel();

  @override
  String get restorationId => widget.scope;

  @override
  void restoreState(RestorationBucket? oldBucket, bool initialRestore) =>
      _viewModel.registerRestorableProperties(
        RestorationRegistrar(registerForRestoration),
      );

  @override
  Widget build(BuildContext context) {
    final open = widget.openNote;
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: ListView(
        children: [
          TextField(key: const Key('text'), controller: _viewModel.text),
          ListenableBuilder(
            listenable: _viewModel.stepChanges,
            builder: (_, _) => TextButton(
              onPressed: _viewModel.nextStep,
              child: Text('Step ${_viewModel.step}'),
            ),
          ),
          if (open != null) ...[
            TextField(
              key: const Key('code'),
              controller: _viewModel.code,
              obscureText: true,
            ),
            TextButton(
              onPressed: () => open(context),
              child: const Text('Equipment note'),
            ),
          ],
          ValueListenableBuilder<SaveStatus>(
            valueListenable: _viewModel.status,
            builder: (context, status, _) => Column(
              children: [
                if (status == SaveStatus.invalid) const Text('Enter a title'),
                if (status == SaveStatus.failed) const Text('Try again'),
                TextButton(
                  onPressed: status == SaveStatus.saving
                      ? null
                      : _viewModel.save,
                  child: Text(status == SaveStatus.saving ? 'Saving' : 'Save'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }
}
