// Copies the content of the Android app (../khmer_calture) into this Flutter app, so both stay
// the same without retyping anything:
//
//   * cultural items, Khmer texts and Khmer details  -> test/fixtures/items.json (test data only:
//     the app loads its items from the Khmer Culture API; the Android copy is in its unit tests)
//   * English and Khmer UI strings (strings.xml)      -> lib/l10n/strings.dart
//   * the Khmer icon set (KhmerIcons.kt)              -> assets/icons/*.svg
//   * the logo and map pin (vector drawables)         -> assets/images/*.svg
//
// Run from this folder after changing the Android content:
//   dart run tool/import_android.dart [path-to-android-project]
import 'dart:convert';
import 'dart:io';

late String android;

void main(List<String> args) {
  android = args.isNotEmpty ? args.first : '../khmer_calture';
  final src = '$android/app/src/main';
  if (!Directory(src).existsSync()) {
    stderr.writeln('Android project not found at $android');
    exit(1);
  }
  importItems('$android/app/src/test/java/com/eangly/khmer_calture/data/repository');
  importStrings('$src/res');
  importIcons('$src/java/com/eangly/khmer_calture/ui/icons/KhmerIcons.kt');
  importDrawables('$src/res/drawable');
}

// ---------------------------------------------------------------------------------------------
// Items

void importItems(String dir) {
  final english = _parseAfter(File('$dir/KhmerCultureSampleData.kt').readAsStringSync(),
      'private val englishItems: List<CulturalItem> =') as List;
  final texts = _parseAfter(File('$dir/KhmerTranslations.kt').readAsStringSync(),
      'val texts: Map<String, KhmerText> =') as Map;
  final details = _parseAfter(File('$dir/KhmerDetailTranslations.kt').readAsStringSync(),
      'val details: Map<String, KhmerDetail> =') as Map;

  // The same merge as KhmerCultureSampleData.items on Android.
  final items = english.map((raw) {
    final item = Map<String, Object?>.from(raw as Map);
    final text = texts[item['id']] as Map?;
    final detail = details[item['id']] as Map?;
    if (text != null) {
      item['khmer'] = {
        ...text,
        'historicalEra': detail?['era'],
        'details': detail?['details'],
      };
    }
    return item;
  }).toList();

  final out = File('test/fixtures/items.json')..createSync(recursive: true);
  out.writeAsStringSync(const JsonEncoder.withIndent('  ').convert(items));
  stdout.writeln('items.json: ${items.length} items');
}

Object? _parseAfter(String source, String marker) {
  final at = source.indexOf(marker);
  if (at < 0) throw StateError('Not found: $marker');
  final parser = _KotlinParser(source, at + marker.length);
  return parser.expression();
}

/// Constructor parameter order, for the few places the Kotlin code passes arguments by position.
const _paramOrder = {
  'PhotoCredit': ['author', 'license', 'sourceUrl'],
  'CulturalLocation': ['name', 'province', 'latitude', 'longitude', 'addressDetail'],
  'KhmerDetail': ['era', 'details'],
};

/// Reads the small part of Kotlin the content files use: string and number literals, lists,
/// maps (`a to b`), enum constants, and constructor calls with named or positional arguments.
class _KotlinParser {
  _KotlinParser(this.s, this.i);
  final String s;
  int i;

  void _skip() {
    while (i < s.length) {
      if (s.startsWith('//', i)) {
        i = s.indexOf('\n', i);
        if (i < 0) i = s.length;
      } else if (s.startsWith('/*', i)) {
        i = s.indexOf('*/', i) + 2;
      } else if (' \t\r\n'.contains(s[i])) {
        i++;
      } else {
        break;
      }
    }
  }

  bool _peek(String t) {
    _skip();
    return s.startsWith(t, i);
  }

  void _expect(String t) {
    _skip();
    if (!s.startsWith(t, i)) {
      throw FormatException('Expected "$t" near: ${s.substring(i, (i + 60).clamp(0, s.length))}');
    }
    i += t.length;
  }

  Object? expression() {
    final left = _primary();
    _skip();
    if (RegExp(r'to\b').matchAsPrefix(s, i) != null) {
      i += 2;
      return _Pair(left, expression());
    }
    return left;
  }

  Object? _primary() {
    _skip();
    final c = s[i];
    if (c == '"') return _string();
    if (RegExp(r'[-\d]').hasMatch(c)) return _number();
    final name = _qualifiedName();
    if (name == 'null') return null;
    if (name == 'true') return true;
    if (name == 'false') return false;
    if (_peek('(')) return _call(name);
    // Enum constant such as CultureCategory.ARCHITECTURE.
    return name.split('.').last;
  }

  String _qualifiedName() {
    final m = RegExp(r'[A-Za-z_][\w]*(\.[A-Za-z_][\w]*)*').matchAsPrefix(s, i);
    if (m == null) throw FormatException('Unexpected text: ${s.substring(i, i + 40)}');
    i = m.end;
    return m[0]!;
  }

  num _number() {
    final m = RegExp(r'-?\d+(\.\d+)?[fFL]?').matchAsPrefix(s, i)!;
    i = m.end;
    final text = m[0]!.replaceAll(RegExp(r'[fFL]$'), '');
    return text.contains('.') ? double.parse(text) : int.parse(text);
  }

  String _string() {
    i++; // opening quote
    final b = StringBuffer();
    while (s[i] != '"') {
      if (s[i] == '\\') {
        final e = s[i + 1];
        i += 2;
        switch (e) {
          case 'n':
            b.write('\n');
          case 't':
            b.write('\t');
          case 'u':
            b.writeCharCode(int.parse(s.substring(i, i + 4), radix: 16));
            i += 4;
          default:
            b.write(e);
        }
      } else {
        b.write(s[i++]);
      }
    }
    i++;
    return b.toString();
  }

  Object? _call(String name) {
    _expect('(');
    final named = <String, Object?>{};
    final positional = <Object?>[];
    while (!_peek(')')) {
      _skip();
      final m = RegExp(r'([A-Za-z_]\w*)\s*=(?!=)').matchAsPrefix(s, i);
      if (m != null) {
        i = m.end;
        named[m[1]!] = expression();
      } else {
        positional.add(expression());
      }
      if (_peek(',')) _expect(',');
    }
    _expect(')');

    final simple = name.split('.').last;
    switch (simple) {
      case 'listOf':
        return positional;
      case 'emptyList':
        return <Object?>[];
      case 'mapOf':
        return {for (final p in positional.cast<_Pair>()) p.key as String: p.value};
      case 't': // KhmerTranslations.t(short, description, significance, vararg facts)
        return {
          'shortDescription': positional[0],
          'description': positional[1],
          'significance': positional[2],
          'funFacts': positional.sublist(3),
        };
    }
    final order = _paramOrder[simple];
    for (var k = 0; k < positional.length; k++) {
      if (order == null) throw FormatException('Positional arguments for $simple');
      named[order[k]] = positional[k];
    }
    // Detail kinds keep their name so the app knows which one it is.
    if (name.startsWith('CategoryDetails.')) return {'type': simple, ...named};
    return named;
  }
}

class _Pair {
  _Pair(this.key, this.value);
  final Object? key;
  final Object? value;
}

// ---------------------------------------------------------------------------------------------
// Strings

class _Res {
  String? text;
  Map<String, String>? plural;
  List<String>? array;
}

Map<String, _Res> _readStrings(String path) {
  final xml = File(path).readAsStringSync().replaceAll(RegExp(r'<!--.*?-->', dotAll: true), '');
  final out = <String, _Res>{};
  for (final m in RegExp(r'<string name="(\w+)"[^>]*>(.*?)</string>', dotAll: true).allMatches(xml)) {
    out[m[1]!] = _Res()..text = _unescape(m[2]!);
  }
  for (final m in RegExp(r'<plurals name="(\w+)">(.*?)</plurals>', dotAll: true).allMatches(xml)) {
    out[m[1]!] = _Res()
      ..plural = {
        for (final q in RegExp(r'<item quantity="(\w+)">(.*?)</item>', dotAll: true).allMatches(m[2]!))
          q[1]!: _unescape(q[2]!),
      };
  }
  for (final m in RegExp(r'<string-array name="(\w+)">(.*?)</string-array>', dotAll: true).allMatches(xml)) {
    out[m[1]!] = _Res()
      ..array = [
        for (final q in RegExp(r'<item>(.*?)</item>', dotAll: true).allMatches(m[2]!)) _unescape(q[1]!),
      ];
  }
  return out;
}

String _unescape(String v) {
  var t = v.trim();
  if (t.length >= 2 && t.startsWith('"') && t.endsWith('"')) t = t.substring(1, t.length - 1);
  return t
      .replaceAll(r"\'", "'")
      .replaceAll(r'\"', '"')
      .replaceAll(r'\n', '\n')
      .replaceAll(r'\@', '@')
      .replaceAll(r'\?', '?')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&apos;', "'")
      .replaceAll('&amp;', '&');
}

String _camel(String snake) {
  final parts = snake.split('_');
  return parts.first + parts.skip(1).map((p) => p.isEmpty ? '' : p[0].toUpperCase() + p.substring(1)).join();
}

final _formatArg = RegExp(r'%(?:(\d+)\$)?([sd])');

/// Number of arguments a string takes, and their types (int for %d).
List<String> _argTypes(String text) {
  final types = <int, String>{};
  var next = 1;
  for (final m in _formatArg.allMatches(text)) {
    final n = m[1] != null ? int.parse(m[1]!) : next++;
    types[n] = m[2] == 'd' ? 'int' : 'Object';
  }
  return [for (var k = 1; k <= types.length; k++) types[k] ?? 'Object'];
}

/// A Dart string literal for [text], with %1$s etc. replaced by the arguments a1, a2...
String _literal(String text, {String? countArg}) {
  var next = 1;
  final b = StringBuffer("'");
  var last = 0;
  for (final m in _formatArg.allMatches(text)) {
    b.write(_escape(text.substring(last, m.start)));
    final n = m[1] != null ? int.parse(m[1]!) : next++;
    b.write('\${${countArg ?? 'a$n'}}');
    last = m.end;
  }
  b.write(_escape(text.substring(last)));
  b.write("'");
  return b.toString();
}

String _escape(String t) =>
    t.replaceAll(r'\', r'\\').replaceAll("'", r"\'").replaceAll(r'$', r'\$').replaceAll('\n', r'\n');

void importStrings(String res) {
  final en = _readStrings('$res/values/strings.xml');
  final km = _readStrings('$res/values-km/strings.xml');
  final b = StringBuffer()
    ..writeln('// GENERATED by tool/import_android.dart from the Android strings.xml files. Do not edit;')
    ..writeln('// change the Android strings and run the tool again.')
    ..writeln('// ignore_for_file: lines_longer_than_80_chars, unnecessary_brace_in_string_interps')
    ..writeln()
    ..writeln('/// The app\'s UI text in English or Khmer. Missing Khmer strings fall back to English.')
    ..writeln('class S {')
    ..writeln('  const S(this.km);')
    ..writeln()
    ..writeln('  /// True for Khmer.')
    ..writeln('  final bool km;')
    ..writeln();

  for (final entry in en.entries) {
    final name = _camel(entry.key);
    final e = entry.value;
    final k = km[entry.key];
    if (e.text != null) {
      final types = _argTypes(e.text!);
      final kmText = k?.text ?? e.text!;
      if (types.isEmpty) {
        b.writeln('  String get $name => km ? ${_literal(kmText)} : ${_literal(e.text!)};');
      } else {
        final params = [for (var n = 0; n < types.length; n++) '${types[n]} a${n + 1}'].join(', ');
        b.writeln('  String $name($params) => km ? ${_literal(kmText)} : ${_literal(e.text!)};');
      }
    } else if (e.plural != null) {
      String forms(Map<String, String> p) {
        final other = _literal(p['other'] ?? p.values.last, countArg: 'count');
        final one = p['one'];
        return one == null ? other : '(count == 1 ? ${_literal(one, countArg: 'count')} : $other)';
      }

      final kmForms = k?.plural ?? e.plural!;
      b.writeln('  String $name(int count) => km ? ${forms(kmForms)} : ${forms(e.plural!)};');
    } else if (e.array != null) {
      final kmArray = k?.array ?? e.array!;
      b.writeln('  List<String> get $name => km');
      b.writeln('      ? const [${kmArray.map(_literal).join(', ')}]');
      b.writeln('      : const [${e.array!.map(_literal).join(', ')}];');
    }
  }
  b.writeln('}');
  File('lib/l10n/strings.dart')
    ..createSync(recursive: true)
    ..writeAsStringSync(b.toString());
  stdout.writeln('strings.dart: ${en.length} strings');
}

// ---------------------------------------------------------------------------------------------
// Icons

void importIcons(String path) {
  final source = File(path).readAsStringSync();
  final iconStart = RegExp(r'val (\w+): ImageVector by lazy \{');
  final shape = RegExp(r'Shape\("([^"]+)"(?:,\s*evenOdd\s*=\s*(true|false))?(?:,\s*stroke\s*=\s*([\d.]+)f)?\)');
  final starts = iconStart.allMatches(source).toList();
  Directory('assets/icons').createSync(recursive: true);
  for (var n = 0; n < starts.length; n++) {
    final end = n + 1 < starts.length ? starts[n + 1].start : source.length;
    final body = source.substring(starts[n].end, end);
    final svg = StringBuffer('<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24">\n');
    for (final m in shape.allMatches(body)) {
      final stroke = m[3];
      if (stroke != null) {
        svg.writeln('  <path d="${m[1]}" fill="none" stroke="#000" stroke-width="$stroke" '
            'stroke-linecap="round" stroke-linejoin="round"/>');
      } else {
        final rule = m[2] == 'true' ? ' fill-rule="evenodd"' : '';
        svg.writeln('  <path d="${m[1]}" fill="#000"$rule/>');
      }
    }
    svg.writeln('</svg>');
    final file = _snake(starts[n][1]!);
    File('assets/icons/$file.svg').writeAsStringSync(svg.toString());
  }
  stdout.writeln('icons: ${starts.length}');
}

String _snake(String camel) =>
    camel.replaceAllMapped(RegExp(r'(?<=[a-z0-9])([A-Z])'), (m) => '_${m[1]}').toLowerCase();

// ---------------------------------------------------------------------------------------------
// Logo and map pin

void importDrawables(String dir) {
  Directory('assets/images').createSync(recursive: true);
  // The launcher icon is a gradient background under the Angkor Wat art.
  final fg = _vectorPaths(File('$dir/ic_launcher_foreground.xml').readAsStringSync());
  final bg = RegExp(r'startColor="(#\w+)"[\s\S]*?endColor="(#\w+)"')
      .firstMatch(File('$dir/ic_launcher_background.xml').readAsStringSync())!;
  File('assets/images/logo.svg').writeAsStringSync('''
<svg xmlns="http://www.w3.org/2000/svg" width="108" height="108" viewBox="0 0 108 108">
  <defs>
    <linearGradient id="bg" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0" stop-color="${bg[1]}"/>
      <stop offset="1" stop-color="${bg[2]}"/>
    </linearGradient>
  </defs>
  <rect width="108" height="108" fill="url(#bg)"/>
$fg</svg>
''');
  // Only the middle part of an adaptive icon shows; this version is cropped to it, for the app logo.
  File('assets/images/logo_round.svg').writeAsStringSync('''
<svg xmlns="http://www.w3.org/2000/svg" width="108" height="108" viewBox="15.4 15.4 77.2 77.2">
  <defs>
    <linearGradient id="bg" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0" stop-color="${bg[1]}"/>
      <stop offset="1" stop-color="${bg[2]}"/>
    </linearGradient>
  </defs>
  <rect x="0" y="0" width="108" height="108" fill="url(#bg)"/>
$fg</svg>
''');
  File('assets/images/map_pin.svg').writeAsStringSync('''
<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24">
${_vectorPaths(File('$dir/ic_map_pin.xml').readAsStringSync())}</svg>
''');
  stdout.writeln('logo and map pin');
}

String _vectorPaths(String xml) {
  final b = StringBuffer();
  for (final m in RegExp(r'<path([^>]*)/>', dotAll: true).allMatches(xml)) {
    String? attr(String name) => RegExp('android:$name="([^"]*)"').firstMatch(m[1]!)?[1];
    var color = attr('fillColor') ?? '#000000';
    if (color.length == 9) color = '#${color.substring(3)}'; // #AARRGGBB -> #RRGGBB
    final alpha = attr('fillAlpha');
    b.writeln('  <path d="${attr('pathData')}" fill="$color"${alpha != null ? ' fill-opacity="$alpha"' : ''}/>');
  }
  return b.toString();
}
