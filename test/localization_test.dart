import 'dart:io';

import 'package:booklet_exam/l10n/strings_en.dart';
import 'package:booklet_exam/l10n/strings_kk.dart';
import 'package:booklet_exam/l10n/strings_ru.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('all languages contain the same keys', () {
    expect(stringsRu.keys.toSet(), stringsEn.keys.toSet());
    expect(stringsKk.keys.toSet(), stringsEn.keys.toSet());
  });

  test('no translation is empty and placeholders match English', () {
    final ph = RegExp(r'\{(\w+)\}');
    for (final e in stringsEn.entries) {
      for (final map in [stringsRu, stringsKk]) {
        final v = map[e.key]!;
        expect(v.trim(), isNotEmpty, reason: e.key);
        expect(ph.allMatches(v).map((m) => m.group(1)).toSet(),
            ph.allMatches(e.value).map((m) => m.group(1)).toSet(),
            reason: 'placeholders of ${e.key}');
      }
    }
  });

  test('every key used in source code exists in the dictionaries', () {
    final used = <String>{};
    final re = RegExp(r"""tr\(\s*'([a-zA-Z0-9_]+)'|(?:titleKey|subtitleKey|errorKey|infoKey)\s*[:=]\s*'([a-zA-Z0-9_]+)'|showSnack\(\s*context,\s*'([a-zA-Z0-9_]+)'|'((?:err|val)_[a-zA-Z0-9_]+)'""");
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>()) {
      if (!f.path.endsWith('.dart') || f.path.contains('strings_')) continue;
      for (final m in re.allMatches(f.readAsStringSync())) {
        used.add(m.group(1) ?? m.group(2) ?? m.group(3) ?? m.group(4)!);
      }
    }
    expect(used, isNotEmpty);
    expect(used.where((k) => !stringsEn.containsKey(k)), isEmpty);
  });
}
