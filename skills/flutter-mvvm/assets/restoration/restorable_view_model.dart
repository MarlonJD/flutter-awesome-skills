import 'package:flutter/widgets.dart';

/// Owned by the State that calls registerForRestoration.
final class RestorationRegistrar {
  const RestorationRegistrar(this.register);

  final void Function(RestorableProperty<Object?> property, String id) register;
}

abstract interface class RestorableViewModel {
  void registerRestorableProperties(RestorationRegistrar registrar);
  void dispose();
}
