import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

typedef Saved = ({Object? data, DateTime at});

/// What the app keeps on the phone: the last answer to each request, so pages
/// open at once and work without a connection, and the favorite teams.
class Store {
  Store._(this._pages, this._settings);

  final Box<String> _pages;
  final Box<List<dynamic>> _settings;

  static const _keepPages = 300;

  static Future<Store> open() async {
    await Hive.initFlutter('iqs');
    final store = Store._(await Hive.openBox('pages'), await Hive.openBox('settings'));
    await store._dropOldPages();
    return store;
  }

  /// Keeps nothing on disk, for tests.
  @visibleForTesting
  static Future<Store> inMemory() async => Store._(
        await Hive.openBox('pages', bytes: Uint8List(0)),
        await Hive.openBox('settings', bytes: Uint8List(0)),
      );

  Saved? page(String path) {
    final raw = _pages.get(path);
    if (raw == null) return null;
    try {
      final saved = jsonDecode(raw) as Map<String, dynamic>;
      return (data: saved['data'], at: DateTime.fromMillisecondsSinceEpoch(saved['at'] as int));
    } catch (_) {
      return null; // Written by another version of the app.
    }
  }

  Future<void> savePage(String path, String body, DateTime at) =>
      _pages.put(path, '{"at":${at.millisecondsSinceEpoch},"data":$body}');

  Future<void> _dropOldPages() async {
    if (_pages.length <= _keepPages) return;
    final byAge = _pages.keys.cast<String>().toList()
      ..sort((a, b) => (page(b)?.at ?? DateTime(0)).compareTo(page(a)?.at ?? DateTime(0)));
    await _pages.deleteAll(byAge.skip(_keepPages));
  }

  Set<int> get favorites => {...?_settings.get('favorites')?.cast<int>()};

  Future<void> saveFavorites(Set<int> teams) => _settings.put('favorites', teams.toList());
}

/// Set in main(), once the store is open.
final storeProvider = Provider<Store>((ref) => throw UnimplementedError());

class Favorites extends Notifier<Set<int>> {
  @override
  Set<int> build() => ref.watch(storeProvider).favorites;

  void toggle(int team) {
    state = state.contains(team) ? ({...state}..remove(team)) : {...state, team};
    ref.read(storeProvider).saveFavorites(state);
  }
}

final favoritesProvider = NotifierProvider<Favorites, Set<int>>(Favorites.new);
