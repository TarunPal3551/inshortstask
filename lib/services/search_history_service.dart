/**
 * Created by TARUN PAL
 */

import 'package:shared_preferences/shared_preferences.dart';

class SearchHistoryService {
  static const _historyKey = 'search_history';
  static const _maxEntries = 10;

  final SharedPreferences _preferences;

  SearchHistoryService._(this._preferences);

  static Future<SearchHistoryService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return SearchHistoryService._(prefs);
  }

  List<String> getHistory() {
    return List<String>.from(_preferences.getStringList(_historyKey) ?? const []);
  }

  Future<void> addQuery(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;

    final history = getHistory();
    history.removeWhere((element) => element.toLowerCase() == trimmed.toLowerCase());
    history.insert(0, trimmed);

    if (history.length > _maxEntries) {
      history.removeRange(_maxEntries, history.length);
    }

    await _preferences.setStringList(_historyKey, history);
  }

  Future<void> removeQuery(String query) async {
    final trimmed = query.trim();
    final history = getHistory()
      ..removeWhere((item) => item.toLowerCase() == trimmed.toLowerCase());
    await _preferences.setStringList(_historyKey, history);
  }

  Future<void> clearHistory() async {
    await _preferences.remove(_historyKey);
  }
}


