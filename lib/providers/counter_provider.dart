import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vibration/vibration.dart';

class TasbihItem {
  final String id;
  final String title;
  int count;
  final int targetCount;
  final bool isCustom;

  TasbihItem({
    required this.id,
    required this.title,
    this.count = 0,
    this.targetCount = 33,
    this.isCustom = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'count': count,
        'targetCount': targetCount,
        'isCustom': isCustom,
      };

  factory TasbihItem.fromJson(Map<String, dynamic> json) => TasbihItem(
        id: json['id'],
        title: json['title'],
        count: json['count'] ?? 0,
        targetCount: json['targetCount'] ?? 33,
        isCustom: json['isCustom'] ?? false,
      );
}

class CounterProvider extends ChangeNotifier {
  List<TasbihItem> _tasbihList = [];
  int _selectedIndex = 0;

  List<TasbihItem> get tasbihList => _tasbihList;
  int get selectedIndex => _selectedIndex;

  TasbihItem? get selectedTasbih =>
      _tasbihList.isNotEmpty && _selectedIndex < _tasbihList.length
          ? _tasbihList[_selectedIndex]
          : null;

  int get count => selectedTasbih?.count ?? 0;

  static const String _storageKey = 'tasbih_list_data';
  static const String _selectedIndexKey = 'tasbih_selected_index';

  CounterProvider() {
    loadTasbihData();
  }

  final List<TasbihItem> _defaultTasbihs = [
    TasbihItem(id: '1', title: 'سبحان الله وبحمده، سبحان الله العظيم', targetCount: 33),
    TasbihItem(id: '2', title: 'أستغفر الله وأتوب إليه', targetCount: 100),
    TasbihItem(id: '3', title: 'لا إله إلا الله وحده لا شريك له', targetCount: 100),
    TasbihItem(id: '4', title: 'اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ', targetCount: 10),
    TasbihItem(id: '5', title: 'الحمد لله رب العالمين', targetCount: 33),
    TasbihItem(id: '6', title: 'الله أكبر كبيراً والحمد لله كثيراً', targetCount: 33),
    TasbihItem(id: '7', title: 'لا حول ولا قوة إلا بالله العلي العظيم', targetCount: 33),
  ];

  Future<void> loadTasbihData() async {
    final prefs = await SharedPreferences.getInstance();
    _selectedIndex = prefs.getInt(_selectedIndexKey) ?? 0;

    final jsonString = prefs.getString(_storageKey);
    if (jsonString != null && jsonString.isNotEmpty) {
      try {
        final List decoded = json.decode(jsonString);
        _tasbihList = decoded.map((item) => TasbihItem.fromJson(item)).toList();
      } catch (e) {
        _tasbihList = List.from(_defaultTasbihs);
      }
    } else {
      _tasbihList = List.from(_defaultTasbihs);
    }

    if (_selectedIndex >= _tasbihList.length) {
      _selectedIndex = 0;
    }

    notifyListeners();
  }

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = json.encode(_tasbihList.map((e) => e.toJson()).toList());
    await prefs.setString(_storageKey, jsonString);
    await prefs.setInt(_selectedIndexKey, _selectedIndex);
  }

  void selectTasbih(int index) {
    if (index >= 0 && index < _tasbihList.length) {
      _selectedIndex = index;
      _saveData();
      notifyListeners();
    }
  }

  void increment() {
    if (selectedTasbih == null) return;

    selectedTasbih!.count++;
    _saveData();
    _vibrateTap();

    if (selectedTasbih!.count == selectedTasbih!.targetCount) {
      _vibrateCompletion();
    }

    notifyListeners();
  }

  void resetCounter() {
    if (selectedTasbih == null) return;

    selectedTasbih!.count = 0;
    _saveData();
    notifyListeners();
  }

  void addCustomTasbih(String title, int targetCount) {
    if (title.trim().isEmpty) return;

    final newItem = TasbihItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title.trim(),
      targetCount: targetCount > 0 ? targetCount : 33,
      isCustom: true,
    );

    _tasbihList.add(newItem);
    _selectedIndex = _tasbihList.length - 1;
    _saveData();
    notifyListeners();
  }

  void removeCustomTasbih(int index) {
    if (index >= 0 && index < _tasbihList.length && _tasbihList[index].isCustom) {
      _tasbihList.removeAt(index);
      if (_selectedIndex >= _tasbihList.length) {
        _selectedIndex = (_tasbihList.length - 1).clamp(0, 999);
      }
      _saveData();
      notifyListeners();
    }
  }

  void _vibrateTap() async {
    if (await Vibration.hasVibrator() == true) {
      Vibration.vibrate(duration: 45);
    }
  }

  void _vibrateCompletion() async {
    if (await Vibration.hasVibrator() == true) {
      Vibration.vibrate(pattern: [0, 120, 80, 120]);
    }
  }
}
