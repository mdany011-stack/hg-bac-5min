import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/models.dart';

class ContentRepository {
  ContentRepository._();
  static final ContentRepository instance = ContentRepository._();

  List<Unit>? _units;

  Future<List<Unit>> units() async {
    if (_units != null) return _units!;
    final catalogRaw = await rootBundle.loadString('assets/content/catalog.json');
    final catalog = jsonDecode(catalogRaw) as Map<String, dynamic>;
    final files = (catalog['units'] as List).cast<Map<String, dynamic>>();
    final out = <Unit>[];
    for (final u in files) {
      final path = 'assets/content/${u['file']}';
      final raw = await rootBundle.loadString(path);
      out.add(Unit.fromJson(jsonDecode(raw) as Map<String, dynamic>));
    }
    _units = out;
    return out;
  }

  Future<Unit> byId(String id) async {
    final all = await units();
    return all.firstWhere((u) => u.id == id);
  }

  Future<Unit> forSubject(Subject s) async {
    final all = await units();
    return all.firstWhere((u) => u.subject == s);
  }
}
