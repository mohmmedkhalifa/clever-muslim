import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xml/xml.dart';
import '../models/quran_models.dart';
import '../data/quran_page_data.dart';

class QuranSearchResult {
  final int surahIndex;
  final String surahName;
  final int ayahIndex;
  final String ayahText;
  final int pageNumber;

  QuranSearchResult({
    required this.surahIndex,
    required this.surahName,
    required this.ayahIndex,
    required this.ayahText,
    required this.pageNumber,
  });
}

class QuranProvider with ChangeNotifier {
  List<Surah> _surahs = [];
  bool _isLoading = true;
  String _searchQuery = '';
  double _fontSize = 24.0;
  String _quranFontFamily = 'Othmani';

  int? _bookmarkedSurahIndex;
  int? _bookmarkedAyahIndex;
  String? _bookmarkedSurahName;

  List<Surah> get surahs => _surahs;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  double get fontSize => _fontSize;
  String get quranFontFamily => _quranFontFamily;

  int? get bookmarkedSurahIndex => _bookmarkedSurahIndex;
  int? get bookmarkedAyahIndex => _bookmarkedAyahIndex;
  String? get bookmarkedSurahName => _bookmarkedSurahName;

  List<Surah> get filteredSurahs {
    if (_searchQuery.trim().isEmpty) {
      return _surahs;
    }
    final query = _normalizeArabic(_searchQuery.trim());
    return _surahs.where((s) {
      final nameMatches = _normalizeArabic(s.name).contains(query);
      final indexMatches = s.index.toString() == query;
      return nameMatches || indexMatches;
    }).toList();
  }

  List<QuranSearchResult> get searchAyahResults {
    if (_searchQuery.trim().isEmpty) return [];

    final normalizedQuery = _normalizeArabic(_searchQuery.trim());
    if (normalizedQuery.length < 2) return []; // Ignore single character searches

    List<QuranSearchResult> results = [];

    for (var surah in _surahs) {
      for (var ayah in surah.ayahs) {
        final normalizedAyah = _normalizeArabic(ayah.text);
        if (normalizedAyah.contains(normalizedQuery)) {
          final pageNum = QuranPageData.getPageForAyah(surah.index, ayah.index);
          results.add(QuranSearchResult(
            surahIndex: surah.index,
            surahName: surah.name,
            ayahIndex: ayah.index,
            ayahText: ayah.text,
            pageNumber: pageNum,
          ));
        }
      }
    }

    return results;
  }

  static String _normalizeArabic(String text) {
    // Remove Arabic diacritics (tashkeel)
    final diacritics = RegExp(r'[\u064B-\u0652\u0670\u06D6-\u06ED]');
    String result = text.replaceAll(diacritics, '');
    // Unify Alefs and Alifs
    result = result
        .replaceAll('أ', 'ا')
        .replaceAll('إ', 'ا')
        .replaceAll('آ', 'ا')
        .replaceAll('ٱ', 'ا')
        .replaceAll('ى', 'ي');
    return result.toLowerCase();
  }

  final Map<int, List<QuranPageRef>> _pageCache = {};

  Future<void> loadQuranData() async {
    if (_surahs.isNotEmpty) return; // Already loaded

    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      _fontSize = prefs.getDouble('quran_font_size') ?? 24.0;
      _quranFontFamily = prefs.getString('quran_font_family') ?? 'Othmani';
      _bookmarkedSurahIndex = prefs.getInt('quran_bookmark_surah');
      _bookmarkedAyahIndex = prefs.getInt('quran_bookmark_ayah');
      _bookmarkedSurahName = prefs.getString('quran_bookmark_surah_name');

      final xmlString = await rootBundle.loadString('assets/quran-uthmani.xml');
      final document = XmlDocument.parse(xmlString);
      final suraElements = document.findAllElements('sura');

      List<Surah> loadedSurahs = [];
      for (var suraXml in suraElements) {
        final suraIndex = int.parse(suraXml.getAttribute('index') ?? '0');
        final suraName = suraXml.getAttribute('name') ?? '';

        List<Ayah> ayahs = [];
        for (var ayaXml in suraXml.findElements('aya')) {
          final ayaIndex = int.parse(ayaXml.getAttribute('index') ?? '0');
          final text = ayaXml.getAttribute('text') ?? '';
          final bismillah = ayaXml.getAttribute('bismillah');

          ayahs.add(Ayah(
            index: ayaIndex,
            text: text,
            bismillah: bismillah,
          ));
        }

        loadedSurahs.add(Surah(
          index: suraIndex,
          name: suraName,
          ayahs: ayahs,
        ));
      }

      _surahs = loadedSurahs;
      _buildPageCache();
    } catch (e) {
      debugPrint('Error loading Quran XML: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _buildPageCache() {
    _pageCache.clear();
    for (int pageNumber = 1; pageNumber <= 604; pageNumber++) {
      final pageIndex = pageNumber - 1;
      final startSpec = QuranPageData.quranPageStarts[pageIndex];
      final endSpec = pageIndex < 603 ? QuranPageData.quranPageStarts[pageIndex + 1] : null;

      final startSurah = startSpec[0];
      final startAyah = startSpec[1];

      final endSurah = endSpec != null ? endSpec[0] : 115;
      final endAyah = endSpec != null ? endSpec[1] : 999;

      List<QuranPageRef> result = [];

      for (var surah in _surahs) {
        if (surah.index < startSurah || surah.index > endSurah) continue;

        for (var ayah in surah.ayahs) {
          bool isAfterStart = (surah.index > startSurah) || (surah.index == startSurah && ayah.index >= startAyah);
          bool isBeforeEnd = (surah.index < endSurah) || (surah.index == endSurah && ayah.index < endAyah);

          if (isAfterStart && isBeforeEnd) {
            result.add(QuranPageRef(
              surahIndex: surah.index,
              surahName: surah.name,
              ayahIndex: ayah.index,
              text: ayah.text,
              bismillah: ayah.bismillah,
              pageNumber: pageNumber,
            ));
          }
        }
      }
      _pageCache[pageNumber] = result;
    }
  }

  List<QuranPageRef> getAyahsForPage(int pageNumber) {
    if (pageNumber < 1 || pageNumber > 604) return [];
    return _pageCache[pageNumber] ?? [];
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> setFontSize(double newSize) async {
    if (newSize < 16 || newSize > 48) return;
    _fontSize = newSize;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('quran_font_size', newSize);
  }

  Future<void> setQuranFontFamily(String fontFamily) async {
    _quranFontFamily = fontFamily;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('quran_font_family', fontFamily);
  }

  void toggleQuranFontFamily() {
    if (_quranFontFamily == 'Othmani') {
      setQuranFontFamily('Amiri');
    } else {
      setQuranFontFamily('Othmani');
    }
  }

  Future<void> saveBookmark(int surahIndex, int ayahIndex, String surahName) async {
    _bookmarkedSurahIndex = surahIndex;
    _bookmarkedAyahIndex = ayahIndex;
    _bookmarkedSurahName = surahName;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('quran_bookmark_surah', surahIndex);
    await prefs.setInt('quran_bookmark_ayah', ayahIndex);
    await prefs.setString('quran_bookmark_surah_name', surahName);
  }

  Future<void> clearBookmark() async {
    _bookmarkedSurahIndex = null;
    _bookmarkedAyahIndex = null;
    _bookmarkedSurahName = null;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('quran_bookmark_surah');
    await prefs.remove('quran_bookmark_ayah');
    await prefs.remove('quran_bookmark_surah_name');
  }
}
