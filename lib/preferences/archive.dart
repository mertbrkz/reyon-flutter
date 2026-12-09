import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'storage.dart';

class ArchiveSettings extends ChangeNotifier {
  ThemeMode mode = ThemeMode.system;
  final saved = <int>{};
  Future<void> _pending = Future<void>.value();
  Future<void> restore() async {
    try {
      final value = await readSettings();
      if (value == null) return;
      final data = jsonDecode(value) as Map<String, dynamic>;
      mode = ThemeMode.values.firstWhere(
        (v) => v.name == data['theme'],
        orElse: () => ThemeMode.system,
      );
      saved.addAll((data['saved'] as List? ?? []).whereType<int>());
    } on MissingPluginException {
      return;
    } catch (_) {
      return;
    }
  }

  void choose(ThemeMode next) {
    if (mode == next) return;
    mode = next;
    _save();
  }

  void toggle(int id) {
    if (!saved.remove(id)) saved.add(id);
    _save();
  }

  void _save() {
    final value = jsonEncode({'theme': mode.name, 'saved': saved.toList()});
    _pending = _pending
        .then((_) => writeSettings(value))
        .catchError((Object _) {});
    notifyListeners();
  }
}

class ArchiveScope extends InheritedNotifier<ArchiveSettings> {
  const ArchiveScope({
    required ArchiveSettings settings,
    required super.child,
    super.key,
  }) : super(notifier: settings);
  static ArchiveSettings of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ArchiveScope>()!.notifier!;
}
