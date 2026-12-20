// Checks the dependency rules in tools/dependency_rules.yaml against every
// workspace member's pubspec and imports, and (white-label) that no client
// value from apps/<app>/clients/<id>/client.json appears in Dart code.
// Exits with code 1 on any violation.
//
// Run from the repo root:  dart run melos run check:deps
//                     or:  dart run tools/check_dependencies.dart
import 'dart:convert';
import 'dart:io';

import 'package:yaml/yaml.dart';

void main() {
  final rootPubspec = _loadYaml('pubspec.yaml');
  final rules = _loadYaml('tools/dependency_rules.yaml');

  final layers = <_Layer>[
    for (final entry in (rules['layers'] as YamlMap).entries)
      _Layer(
        name: entry.key as String,
        path: (entry.value as YamlMap)['path'] as String,
        mayUse: _strings((entry.value as YamlMap)['may_use']),
        pureDart: (entry.value as YamlMap)['pure_dart'] == true,
      ),
  ];
  final devMayUse = <String, Set<String>>{
    for (final e in ((rules['dev_may_use'] as YamlMap?) ?? YamlMap()).entries)
      e.key as String: _strings(e.value),
  };
  final restricted = <String, Set<String>>{
    for (final e in ((rules['restricted'] as YamlMap?) ?? YamlMap()).entries)
      e.key as String: _strings(e.value),
  };

  final errors = <String>[];

  // Load every workspace member.
  final members = <String, _Member>{};
  for (final path in _strings(rootPubspec['workspace'])) {
    final pubspec = _loadYaml('$path/pubspec.yaml');
    final name = pubspec['name'] as String;
    final layer = layers
        .where((l) => path.startsWith('${l.path}/'))
        .firstOrNull;
    if (layer == null) {
      errors.add(
        '$name ($path) is not inside any layer path in dependency_rules.yaml',
      );
      continue;
    }
    members[name] = _Member(
      name: name,
      path: path,
      layer: layer,
      deps: _keys(pubspec['dependencies']),
      devDeps: _keys(pubspec['dev_dependencies']),
    );
  }

  for (final m in members.values) {
    // Layer direction (rules 1, 2, 4, 11).
    for (final dep in m.deps.where(members.containsKey)) {
      final target = members[dep]!.layer;
      if (!m.layer.mayUse.contains(target.name)) {
        errors.add(
          '${m.name} (${m.layer.name}) depends on $dep (${target.name}): '
          '${m.layer.name} may only use ${m.layer.mayUse.join(', ')}',
        );
      }
    }
    for (final dep in m.devDeps.where(members.containsKey)) {
      final target = members[dep]!.layer;
      final allowed = {...m.layer.mayUse, ...?devMayUse[m.layer.name]};
      if (!allowed.contains(target.name)) {
        errors.add(
          '${m.name} (${m.layer.name}) has dev dependency $dep (${target.name}), which is not allowed',
        );
      }
    }

    // Rule 3: pure Dart layers must not use Flutter.
    if (m.layer.pureDart && m.deps.contains('flutter')) {
      errors.add(
        '${m.name} (${m.layer.name}) must be pure Dart but depends on flutter',
      );
    }

    // Rule 8: import other workspace packages only through their public file.
    for (final file in _dartFiles(m.path)) {
      final source = File(file).readAsStringSync();
      for (final match in _srcImport.allMatches(source)) {
        final pkg = match.group(1)!;
        if (pkg != m.name && members.containsKey(pkg)) {
          errors.add(
            '$file imports package:$pkg/src/... (use package:$pkg/$pkg.dart)',
          );
        }
      }
    }
  }

  // Rule 6: restricted packages, followed through every app's dependency tree.
  for (final app in members.values.where((m) => m.layer.name == 'app')) {
    final reachable = _reachable(app.name, members);
    for (final entry in restricted.entries) {
      if (reachable.contains(entry.key) && !entry.value.contains(app.name)) {
        errors.add(
          '${app.name} includes ${entry.key}, which is only allowed in ${entry.value.join(', ')}',
        );
      }
    }
  }

  // White-label: client values live only in apps/<app>/clients/<id>/client.json.
  // No client id, name or tenant may appear in any Dart code.
  final clients = _loadClients(errors);
  for (final m in members.values) {
    for (final file in _dartFiles(m.path)) {
      final source = File(file).readAsStringSync().toLowerCase();
      for (final client in clients) {
        for (final value in client.values) {
          if (source.contains(value.toLowerCase())) {
            errors.add(
              '$file mentions "$value" from ${client.path}: '
              'client values belong in client.json only',
            );
          }
        }
      }
    }
  }

  if (errors.isEmpty) {
    stdout.writeln(
      'Dependency rules OK: ${members.length} packages, '
      '${clients.length} clients checked.',
    );
    return;
  }
  stderr.writeln('Dependency rule violations (${errors.length}):');
  for (final e in errors) {
    stderr.writeln('  - $e');
  }
  exitCode = 1;
}

final _srcImport = RegExp(r'''import\s+['"]package:([a-z0-9_]+)/src/''');

class _Layer {
  _Layer({
    required this.name,
    required this.path,
    required this.mayUse,
    required this.pureDart,
  });
  final String name;
  final String path;
  final Set<String> mayUse;
  final bool pureDart;
}

class _Member {
  _Member({
    required this.name,
    required this.path,
    required this.layer,
    required this.deps,
    required this.devDeps,
  });
  final String name;
  final String path;
  final _Layer layer;
  final Set<String> deps;
  final Set<String> devDeps;
}

YamlMap _loadYaml(String path) =>
    loadYaml(File(path).readAsStringSync()) as YamlMap;

Set<String> _strings(Object? list) => {
  for (final v in (list as YamlList?) ?? YamlList()) v as String,
};

Set<String> _keys(Object? map) => {
  for (final k in ((map as YamlMap?) ?? YamlMap()).keys) k as String,
};

/// Every workspace package reachable from [start] through `dependencies`.
Set<String> _reachable(String start, Map<String, _Member> members) {
  final seen = <String>{};
  final queue = [start];
  while (queue.isNotEmpty) {
    for (final dep in members[queue.removeLast()]!.deps.where(
      members.containsKey,
    )) {
      if (seen.add(dep)) queue.add(dep);
    }
  }
  return seen;
}

class _Client {
  _Client(this.path, this.values);
  final String path;

  /// CLIENT_ID, CLIENT_NAME and TENANT_ID: the values no Dart code may mention.
  final List<String> values;
}

/// Every `apps/<app>/clients/<id>/client.json`. Also checks that CLIENT_ID
/// matches the folder name.
List<_Client> _loadClients(List<String> errors) {
  final clients = <_Client>[];
  final apps = Directory('apps');
  if (!apps.existsSync()) return clients;
  for (final app in apps.listSync().whereType<Directory>()) {
    final dir = Directory('${app.path}/clients');
    if (!dir.existsSync()) continue;
    for (final folder in dir.listSync().whereType<Directory>()) {
      final path = '${folder.path}/client.json'.replaceAll(r'\', '/');
      final file = File(path);
      if (!file.existsSync()) {
        errors.add('$path is missing');
        continue;
      }
      final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      final id = json['CLIENT_ID'] as String? ?? '';
      final folderName = folder.uri.pathSegments.lastWhere((s) => s.isNotEmpty);
      if (id != folderName) {
        errors.add(
          '$path: CLIENT_ID "$id" must match its folder "$folderName"',
        );
      }
      clients.add(
        _Client(path, [
          for (final key in ['CLIENT_ID', 'CLIENT_NAME', 'TENANT_ID'])
            if ((json[key] as String? ?? '').isNotEmpty) json[key] as String,
        ]),
      );
    }
  }
  return clients;
}

Iterable<String> _dartFiles(String packagePath) sync* {
  for (final folder in ['lib', 'test', 'bin']) {
    final dir = Directory('$packagePath/$folder');
    if (!dir.existsSync()) continue;
    for (final entity in dir.listSync(recursive: true)) {
      if (entity is File && entity.path.endsWith('.dart')) {
        yield entity.path.replaceAll(r'\', '/');
      }
    }
  }
}
