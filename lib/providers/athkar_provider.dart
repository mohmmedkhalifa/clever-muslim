import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/athkar.dart';

class AthkarProvider extends ChangeNotifier {
  Map<String, List<AthkarItem>> _data = {};
  Map<String, Map<int, int>> _todayProgress = {}; // categoryTitle -> { zikrIndex: count }

  Map<String, List<AthkarItem>> get data => _data;

  String _getTodayKey() {
    final now = DateTime.now();
    return '${now.year}_${now.month}_${now.day}';
  }

  Future<void> loadData() async {
    try {
      final jsonString = await rootBundle.loadString('assets/athkar_data.json');
      final Map<String, dynamic> jsonData = json.decode(jsonString);
      final List categories = jsonData['categories'];
      _data = {};
      for (var cat in categories) {
        final String title = cat['title'];
        final List adhkar = cat['adhkar'];
        _data[title] = adhkar
            .map((z) => AthkarItem(text: z['text'], count: z['count']))
            .toList();
      }

      await _loadTodayProgress();
    } catch (e) {
      debugPrint('Error loading Athkar data: $e');
    }
    notifyListeners();
  }

  Future<void> _loadTodayProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final todayKey = _getTodayKey();
    final jsonStr = prefs.getString('athkar_progress_$todayKey');
    if (jsonStr != null) {
      try {
        final Map<String, dynamic> map = json.decode(jsonStr);
        _todayProgress = {};
        map.forEach((catTitle, zikrsMap) {
          _todayProgress[catTitle] = {};
          (zikrsMap as Map<String, dynamic>).forEach((zIdx, count) {
            _todayProgress[catTitle]![int.parse(zIdx)] = count as int;
          });
        });
      } catch (e) {
        _todayProgress = {};
      }
    } else {
      _todayProgress = {};
    }
  }

  Future<void> saveZikrProgress(String categoryTitle, int zikrIndex, int count) async {
    if (!_todayProgress.containsKey(categoryTitle)) {
      _todayProgress[categoryTitle] = {};
    }
    _todayProgress[categoryTitle]![zikrIndex] = count;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    final todayKey = _getTodayKey();
    final Map<String, dynamic> serializableMap = {};
    _todayProgress.forEach((cat, zMap) {
      final Map<String, int> stringKeyMap = {};
      zMap.forEach((zIdx, c) {
        stringKeyMap[zIdx.toString()] = c;
      });
      serializableMap[cat] = stringKeyMap;
    });

    await prefs.setString('athkar_progress_$todayKey', json.encode(serializableMap));
  }

  int getZikrCount(String categoryTitle, int zikrIndex) {
    return _todayProgress[categoryTitle]?[zikrIndex] ?? 0;
  }

  List<AthkarItem> getAthkarForCategory(String title) {
    return _data[title] ?? [];
  }

  int getCompletedCountForCategory(String categoryTitle) {
    final list = _data[categoryTitle] ?? [];
    if (list.isEmpty) return 0;
    int completed = 0;
    for (int i = 0; i < list.length; i++) {
      final target = list[i].count;
      final done = getZikrCount(categoryTitle, i);
      if (done >= target) {
        completed++;
      }
    }
    return completed;
  }

  double getCategoryProgressRatio(String categoryTitle) {
    final list = _data[categoryTitle] ?? [];
    if (list.isEmpty) return 0.0;
    final doneCount = getCompletedCountForCategory(categoryTitle);
    return doneCount / list.length;
  }

  int getTotalCompletedToday() {
    int total = 0;
    _data.keys.forEach((catTitle) {
      total += getCompletedCountForCategory(catTitle);
    });
    return total;
  }

  int getTotalAthkarCount() {
    int total = 0;
    _data.values.forEach((list) {
      total += list.length;
    });
    return total;
  }
}
