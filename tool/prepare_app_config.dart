// Writes the git-ignored files a build needs on a CI machine:
//   env_staging.env, env_production.env, lib/firebase_options.dart
//
//   dart tool/prepare_app_config.dart --flavor=staging
//       The env file of that flavor, from ENV_STAGING_BASE64 (or
//       ENV_PRODUCTION_BASE64). The other one is left empty, so a build never
//       carries the credentials of the environment it does not use.
//   … --allow-firebase-placeholder
//       For Windows, where the app never starts Firebase: a stand-in is written
//       when FIREBASE_OPTIONS_DART_BASE64 is not set.
//   dart tool/prepare_app_config.dart --placeholders
//       Stand-ins for all of them, to analyze and test without any secret.
//
// On a developer's machine existing files are never touched.
import 'dart:convert';
import 'dart:io';

const String _firebaseTarget = 'lib/firebase_options.dart';
const List<String> _flavors = <String>['staging', 'production'];

/// The same as AppEnvironment.requiredKeys: without them the app cannot start.
const List<String> _requiredKeys = <String>['API_URL', 'SECURE_API_TOKEN'];

final bool _isCi = Platform.environment['CI'] == 'true';

void main(List<String> args) {
  final bool placeholders = args.contains('--placeholders');
  final String? flavor = args
      .where((String a) => a.startsWith('--flavor='))
      .map((String a) => a.substring('--flavor='.length))
      .firstOrNull;
  if (!placeholders && !_flavors.contains(flavor)) {
    _fail('Pass --flavor=staging, --flavor=production or --placeholders.');
  }

  for (final String name in _flavors) {
    _write('env_$name.env', name == flavor ? _envFor(name) : '');
  }

  final String? firebase = placeholders
      ? null
      : _secret('FIREBASE_OPTIONS_DART_BASE64');
  if (firebase != null) {
    if (!firebase.contains('class DefaultFirebaseOptions')) {
      _fail('FIREBASE_OPTIONS_DART_BASE64 is not lib/firebase_options.dart.');
    }
    _write(_firebaseTarget, firebase);
  } else if (placeholders || args.contains('--allow-firebase-placeholder')) {
    _write(_firebaseTarget, _firebasePlaceholder);
  } else if (!File(_firebaseTarget).existsSync()) {
    _fail(
      'Secret FIREBASE_OPTIONS_DART_BASE64 is not set. '
      'Add base64 of lib/firebase_options.dart.',
    );
  }

  if (_isCi && !placeholders) _followBuildFlag();
}

String _envFor(String flavor) {
  final String secret = 'ENV_${flavor.toUpperCase()}_BASE64';
  final String? contents = _secret(secret);
  final String target = 'env_$flavor.env';
  if (contents == null) {
    if (!_isCi && File(target).existsSync()) return '';
    _fail('Secret $secret is not set. Add base64 of $target.');
  }
  for (final String key in _requiredKeys) {
    if (!RegExp('^\\s*$key\\s*=\\s*\\S', multiLine: true).hasMatch(contents)) {
      _fail('$secret has no value for $key.');
    }
  }
  return contents;
}

/// kAppFlavor in main.dart beats --dart-define=ENV. Left on one environment it
/// would make every CI build use that one, whatever the workflow asked for.
void _followBuildFlag() {
  final File main = File('lib/main.dart');
  final String source = main.readAsStringSync();
  final RegExp line = RegExp(
    r'const\s+AppFlavor\??\s+kAppFlavor\s*=\s*[\w.]+\s*;',
  );
  if (!line.hasMatch(source)) _fail('kAppFlavor not found in lib/main.dart.');
  main.writeAsStringSync(
    source.replaceFirst(line, 'const AppFlavor? kAppFlavor = null;'),
  );
  stdout.writeln('kAppFlavor set to null: --dart-define=ENV decides.');
}

String? _secret(String name) {
  final String value = (Platform.environment[name] ?? '').replaceAll(
    RegExp(r'\s+'),
    '',
  );
  if (value.isEmpty) return null;
  try {
    return utf8.decode(base64.decode(value));
  } on FormatException {
    _fail('$name is not valid base64.');
  }
}

void _write(String target, String contents) {
  final File file = File(target);
  if (!_isCi && file.existsSync()) {
    stdout.writeln('Kept existing $target.');
    return;
  }
  file.writeAsStringSync(contents);
  stdout.writeln('Wrote $target${contents.isEmpty ? ' (empty)' : ''}.');
}

Never _fail(String message) {
  stdout.writeln(_isCi ? '::error::$message' : message);
  exit(1);
}

const String _firebasePlaceholder = '''
import 'package:firebase_core/firebase_core.dart';

/// Stand-in written by tool/prepare_app_config.dart.
abstract final class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform =>
      throw UnsupportedError('Firebase is not configured in this build.');
}
''';
