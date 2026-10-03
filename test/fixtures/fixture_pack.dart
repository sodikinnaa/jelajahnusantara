// Test helpers for building content packs in memory from the on-disk
// fixtures, so individual tests can mutate one file to exercise a rule.
import 'dart:convert';
import 'dart:io';

import 'package:eduquest/data/content/content_pack_loader.dart';

const miniHistoryDir = 'test/fixtures/content/mini_history';
const cookingDemoDir = 'test/fixtures/content/cooking_demo';

const packFiles = [
  'config.json',
  'chapters.json',
  'levels.json',
  'lessons.json',
  'questions.json',
  'achievements.json',
];

/// Mutable decoded copy of a fixture pack.
class FixturePack {
  FixturePack._(this.json);

  factory FixturePack.fromDir(String dir) {
    final json = <String, dynamic>{};
    for (final f in packFiles) {
      json[f] = jsonDecode(File('$dir/$f').readAsStringSync());
    }
    return FixturePack._(json);
  }

  factory FixturePack.miniHistory() => FixturePack.fromDir(miniHistoryDir);
  factory FixturePack.cookingDemo() => FixturePack.fromDir(cookingDemoDir);

  final Map<String, dynamic> json;

  /// Raw string overrides (e.g. malformed JSON) win over [json].
  final Map<String, String> rawOverrides = {};

  Map<String, dynamic> get config =>
      json['config.json'] as Map<String, dynamic>;
  Map<String, dynamic> get policy => config['policy'] as Map<String, dynamic>;
  Map<String, dynamic> get features =>
      config['features'] as Map<String, dynamic>;
  List<dynamic> get chapters => json['chapters.json'] as List<dynamic>;
  List<dynamic> get levels => json['levels.json'] as List<dynamic>;
  List<dynamic> get lessons => json['lessons.json'] as List<dynamic>;
  List<dynamic> get questions => json['questions.json'] as List<dynamic>;
  List<dynamic> get achievements => json['achievements.json'] as List<dynamic>;

  Map<String, dynamic> level(String id) =>
      levels.cast<Map<String, dynamic>>().firstWhere((l) => l['id'] == id);
  Map<String, dynamic> question(String id) =>
      questions.cast<Map<String, dynamic>>().firstWhere((q) => q['id'] == id);

  MapContentSource source({String packDir = 'pack'}) {
    final files = <String, String>{};
    for (final f in packFiles) {
      files['$packDir/$f'] = rawOverrides[f] ?? jsonEncode(json[f]);
    }
    return MapContentSource(files);
  }

  Future<LoadedContent> load({bool strict = false}) =>
      ContentPackLoader(source()).load('pack', strict: strict);
}
