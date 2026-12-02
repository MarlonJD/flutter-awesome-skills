import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

const _dataPackages = {
  'http',
  'drift',
  'drift_flutter',
  'flutter_appauth',
  'flutter_secure_storage',
  'path_provider',
};

const _sourceSuffixes = {
  '_data_source.dart',
  '_datasource.dart',
  '_remote_source.dart',
  '_local_source.dart',
};

void main(List<String> args) {
  if (args.length != 1) {
    stderr.writeln('Usage: dart run bin/check.dart <flutter-app-directory>');
    exitCode = 64;
    return;
  }
  final app = p.absolute(args.single);
  final manifest = File(p.join(app, 'pubspec.yaml'));
  final lib = Directory(p.join(app, 'lib'));
  if (!manifest.existsSync() || !lib.existsSync()) {
    stderr.writeln('Expected pubspec.yaml and lib/ in ${args.single}.');
    exitCode = 64;
    return;
  }
  final metadata = loadYaml(manifest.readAsStringSync());
  if (metadata is! YamlMap || metadata['name'] is! String) {
    stderr.writeln('Expected an application name in pubspec.yaml.');
    exitCode = 64;
    return;
  }
  final package = metadata['name'] as String;
  final files =
      lib
          .listSync(recursive: true, followLinks: false)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  if (files.isEmpty) {
    stderr.writeln('No Dart source in lib/.');
    exitCode = 64;
    return;
  }
  var count = 0;
  for (final file in files) {
    final source = p.split(p.relative(file.path, from: lib.path)).join('/');
    final parsed = parseString(
      content: file.readAsStringSync(),
      path: file.path,
      throwIfDiagnostics: false,
    );
    for (final directive
        in parsed.unit.directives.whereType<NamespaceDirective>()) {
      for (final literal in [
        directive.uri,
        ...directive.configurations.map((c) => c.uri),
      ]) {
        final uri = literal.stringValue;
        if (uri == null) continue;
        final rule = _violation(source, uri, package);
        if (rule == null) continue;
        final line = parsed.lineInfo.getLocation(literal.offset).lineNumber;
        stderr.writeln('lib/$source:$line: $rule ($uri)');
        count++;
      }
    }
  }
  stdout.writeln(
    'Checked ${files.length} Dart files, $count import boundary violations.',
  );
  if (count > 0) exitCode = 1;
}

String? _violation(String source, String value, String appPackage) {
  final uri = Uri.tryParse(value);
  if (uri == null || (uri.scheme == 'package' && uri.pathSegments.isEmpty)) {
    return 'Use a valid Dart library URI';
  }
  final external =
      uri.scheme == 'package' && uri.pathSegments.first != appPackage
      ? uri.pathSegments.first
      : null;
  String? target;
  if (uri.scheme == 'package' && external == null) {
    target = uri.pathSegments.skip(1).join('/');
  } else if (uri.scheme.isEmpty) {
    target = p.posix.normalize(p.posix.join(p.posix.dirname(source), uri.path));
  }

  final inApp = source.startsWith('app/');
  final feature = source.startsWith('features/');
  final viewModel = source.endsWith('_view_model.dart');
  final presentation = source.contains('/presentation/');
  final domain = source.contains('/domain/');
  final restoration = source.startsWith('core/restoration/');
  final repository = source.endsWith('_repository.dart');
  final designLibrary =
      external == 'material_ui' ||
      external == 'cupertino_ui' ||
      value == 'package:flutter/material.dart' ||
      value == 'package:flutter/cupertino.dart';
  if (designLibrary &&
      (viewModel || domain || source.contains('/data/') || restoration)) {
    return 'Keep design libraries in views and app composition';
  }
  if (external == 'get_it' && !inApp) return 'Compose dependencies in app/';
  if (feature && (target == 'app/di.dart' || target == 'core/locator.dart')) {
    return 'Inject dependencies into features';
  }
  if (external == 'go_router' || external == 'easy_localization') {
    if (viewModel || domain || source.contains('/data/') || restoration) {
      return 'Keep navigation and localization in app or view code';
    }
  }
  if (_dataPackages.contains(external) &&
      (presentation || viewModel || domain || restoration || repository)) {
    return 'Access infrastructure through a repository or adapter';
  }
  if (target != null) {
    final data = target.startsWith('features/') && target.contains('/data/');
    final infrastructure =
        target.startsWith('core/database/') ||
        target.startsWith('core/network/');
    if (restoration && (infrastructure || target.startsWith('features/'))) {
      return 'Keep restoration independent of feature and data policy';
    }
    if ((presentation && !viewModel || domain) && (data || infrastructure)) {
      return 'Use a ViewModel or domain contract at this boundary';
    }
    final directSource =
        data &&
        (_sourceSuffixes.any(target.endsWith) ||
            target.contains('/data/sources/') ||
            target.contains('/data/data_sources/'));
    if (viewModel && (infrastructure || directSource)) {
      return 'Inject the repository into the ViewModel';
    }
  }
  return null;
}
