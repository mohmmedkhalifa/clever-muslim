import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/quran_page_data.dart';
import '../providers/quran_provider.dart';

class MushafPageViewScreen extends StatefulWidget {
  final int initialPageNumber; // 1..604

  const MushafPageViewScreen({
    super.key,
    this.initialPageNumber = 1,
  });

  @override
  State<MushafPageViewScreen> createState() => _MushafPageViewScreenState();
}

class _MushafPageViewScreenState extends State<MushafPageViewScreen> {
  late PageController _pageController;
  late int _currentPageNumber;

  String _toArabicNumbers(int number) {
    const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const arabic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    String str = number.toString();
    for (int i = 0; i < english.length; i++) {
      str = str.replaceAll(english[i], arabic[i]);
    }
    return str;
  }

  @override
  void initState() {
    super.initState();
    _currentPageNumber = widget.initialPageNumber.clamp(1, 604);
    _pageController = PageController(initialPage: _currentPageNumber - 1);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final quranProvider = Provider.of<QuranProvider>(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (quranProvider.isLoading || quranProvider.surahs.isEmpty) {
      return Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          appBar: AppBar(title: const Text('جاري تحميل المصحف...')),
          body: Center(child: CircularProgressIndicator(color: Theme.of(context).primaryColor)),
        ),
      );
    }

    final currentJuz = QuranPageData.getJuzForPage(_currentPageNumber);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: isDark ? Colors.black : const Color(0xFFFAF7F0),
        appBar: AppBar(
          title: Text(
            'صفحة ${_toArabicNumbers(_currentPageNumber)} - الجزء ${_toArabicNumbers(currentJuz)}',
            style: const TextStyle(
              fontFamily: 'Amiri',
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          centerTitle: true,
          elevation: 0,
          actions: [
            IconButton(
              icon: const Icon(Icons.bookmark_add_outlined),
              tooltip: 'حفظ علامة مرجعية لهذه الصفحة',
              onPressed: () {
                final ayahs = quranProvider.getAyahsForPage(_currentPageNumber);
                if (ayahs.isNotEmpty) {
                  final firstAyah = ayahs.first;
                  quranProvider.saveBookmark(
                    firstAyah.surahIndex,
                    firstAyah.ayahIndex,
                    firstAyah.surahName,
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                          'تم حفظ العلامة عند الصفحة ${_toArabicNumbers(_currentPageNumber)} (سورة ${firstAyah.surahName})'),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                }
              },
            ),
            IconButton(
              icon: const Icon(Icons.find_in_page_outlined),
              tooltip: 'الانتقال لصفحة محددة',
              onPressed: () => _showJumpToPageDialog(context, quranProvider),
            ),
            IconButton(
              icon: const Icon(Icons.text_fields),
              tooltip: 'إعدادات الخط والتركيز',
              onPressed: () => _showFontSettingsDialog(context, quranProvider),
            ),
          ],
        ),
        body: PageView.builder(
          controller: _pageController,
          itemCount: 604,
          onPageChanged: (index) {
            setState(() {
              _currentPageNumber = index + 1;
            });
          },
          itemBuilder: (context, index) {
            final pageNum = index + 1;
            final ayahs = quranProvider.getAyahsForPage(pageNum);

            if (ayahs.isEmpty) {
              return const Center(child: Text('صفحة فارغة'));
            }

            final surahNamesOnPage = ayahs.map((a) => a.surahName).toSet().join(' - ');
            final juzForThisPage = QuranPageData.getJuzForPage(pageNum);

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
              child: Container(
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E1E1E) : const Color(0xFFFFFDF7),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.12),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                  border: Border.all(
                    color: isDark ? const Color(0xFF6B1D2F) : const Color(0xFF6B1D2F),
                    width: 2.5,
                  ),
                ),
                child: Container(
                  margin: const EdgeInsets.all(4.0),
                  padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isDark
                          ? const Color(0xFFE89AB0).withOpacity(0.3)
                          : Colors.amber.shade700.withOpacity(0.4),
                      width: 1.2,
                    ),
                  ),
                  child: Column(
                    children: [
                      // Header Bar: Surah Name & Juz Number (Official Madina Mushaf Layout)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF4A101D).withOpacity(0.5)
                              : const Color(0xFF6B1D2F).withOpacity(0.08),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFF6B1D2F).withOpacity(0.2)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'سورة $surahNamesOnPage',
                              style: TextStyle(
                                fontFamily: 'Amiri',
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: isDark ? const Color(0xFFE89AB0) : const Color(0xFF6B1D2F),
                              ),
                            ),
                            Text(
                              'الجزء ${_toArabicNumbers(juzForThisPage)}',
                              style: TextStyle(
                                fontFamily: 'Amiri',
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: isDark ? const Color(0xFFE89AB0) : const Color(0xFF6B1D2F),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Page Content Text (15-line Uthmani Standard Spacing)
                      Expanded(
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              ..._buildPageTextWidgets(context, ayahs, quranProvider),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 6),

                      // Footer Bar: Page Number
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 24),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF4A101D).withOpacity(0.4)
                              : Colors.amber.shade50.withOpacity(0.6),
                          border: Border.all(color: const Color(0xFF6B1D2F).withOpacity(0.3)),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '- ${_toArabicNumbers(pageNum)} -',
                          style: TextStyle(
                            fontFamily: 'Amiri',
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: isDark ? const Color(0xFFE89AB0) : const Color(0xFF6B1D2F),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  List<Widget> _buildPageTextWidgets(
      BuildContext context, List<QuranPageRef> ayahs, QuranProvider provider) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    List<Widget> widgets = [];
    List<QuranPageRef> currentGroup = [];

    for (var ayah in ayahs) {
      // Show Surah Banner & Bismillah ONLY at the START of a Surah (ayahIndex == 1)
      if (ayah.ayahIndex == 1) {
        if (currentGroup.isNotEmpty) {
          widgets.add(_buildSurahParagraph(context, currentGroup, provider));
          currentGroup = [];
        }

        // Surah Banner Frame
        widgets.add(
          Container(
            margin: const EdgeInsets.symmetric(vertical: 10),
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [const Color(0xFF4A101D), Colors.grey.shade900]
                    : [const Color(0xFF6B1D2F).withOpacity(0.15), const Color(0xFF6B1D2F).withOpacity(0.05)],
              ),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF6B1D2F).withOpacity(0.3)),
            ),
            child: Text(
              'سورة ${ayah.surahName}',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Amiri',
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.amberAccent : const Color(0xFF6B1D2F),
              ),
            ),
          ),
        );

        // Bismillah Header (except Al-Fatiha #1 & At-Tawbah #9)
        final isFatiha = ayah.surahIndex == 1;
        final isTawbah = ayah.surahIndex == 9;

        if (!isTawbah && !isFatiha) {
          widgets.add(
            Padding(
              padding: const EdgeInsets.only(bottom: 10.0),
              child: Text(
                'بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: provider.quranFontFamily,
                  fontSize: provider.fontSize + 1,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.amber.shade300 : const Color(0xFF6B1D2F),
                ),
              ),
            ),
          );
        }
      }

      currentGroup.add(ayah);
    }

    if (currentGroup.isNotEmpty) {
      widgets.add(_buildSurahParagraph(context, currentGroup, provider));
    }

    return widgets;
  }

  Widget _buildSurahParagraph(
      BuildContext context, List<QuranPageRef> ayahs, QuranProvider provider) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SelectableText.rich(
      TextSpan(
        children: ayahs.map((ayah) {
          final isBookmarked = provider.bookmarkedSurahIndex == ayah.surahIndex &&
              provider.bookmarkedAyahIndex == ayah.ayahIndex;

          return TextSpan(
            children: [
              TextSpan(
                text: '${ayah.text} ',
                style: TextStyle(
                  fontFamily: provider.quranFontFamily,
                  fontSize: provider.fontSize,
                  height: 2.3,
                  color: isBookmarked
                      ? (isDark ? Colors.amberAccent : const Color(0xFF6B1D2F))
                      : (isDark ? Colors.white : Colors.black87),
                  backgroundColor: isBookmarked ? const Color(0xFF6B1D2F).withOpacity(0.25) : null,
                ),
              ),
              TextSpan(
                text: ' ﴿${_toArabicNumbers(ayah.ayahIndex)}﴾ ',
                style: TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: provider.fontSize * 0.75,
                  color: Theme.of(context).primaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          );
        }).toList(),
      ),
      textAlign: TextAlign.justify,
    );
  }

  void _showJumpToPageDialog(BuildContext context, QuranProvider provider) {
    final controller = TextEditingController(text: _currentPageNumber.toString());

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text(
            'الانتقال إلى صفحة بالمصحف',
            textAlign: TextAlign.center,
            style: TextStyle(fontFamily: 'Amiri', fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'أدخل رقم الصفحة من 1 إلى 604:',
                style: TextStyle(fontFamily: 'Amiri'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                decoration: InputDecoration(
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Theme.of(context).primaryColor, width: 2),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء', style: TextStyle(fontFamily: 'Amiri')),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Theme.of(context).primaryColor),
              onPressed: () {
                final page = int.tryParse(controller.text.trim());
                if (page != null && page >= 1 && page <= 604) {
                  Navigator.pop(context);
                  _pageController.jumpToPage(page - 1);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('الرجاء إدخال رقم صفحة صحيح بين 1 و 604')),
                  );
                }
              },
              child: const Text('انتقال', style: TextStyle(fontFamily: 'Amiri', color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  void _showFontSettingsDialog(BuildContext context, QuranProvider provider) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setBottomSheetState) {
            return Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'إعدادات خط المصحف الشريف',
                    style: TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF6B1D2F).withOpacity(0.08),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: provider.quranFontFamily,
                        fontSize: provider.fontSize,
                        color: const Color(0xFF6B1D2F),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Font Family Switcher
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('الخط العثماني (Othmani)', style: TextStyle(fontFamily: 'Amiri')),
                        selected: provider.quranFontFamily == 'Othmani',
                        selectedColor: Theme.of(context).primaryColor,
                        labelStyle: TextStyle(
                          color: provider.quranFontFamily == 'Othmani' ? Colors.white : Colors.black87,
                        ),
                        onSelected: (selected) {
                          if (selected) {
                            provider.setQuranFontFamily('Othmani');
                            setBottomSheetState(() {});
                          }
                        },
                      ),
                      ChoiceChip(
                        label: const Text('خط الأميري (Amiri)', style: TextStyle(fontFamily: 'Amiri')),
                        selected: provider.quranFontFamily == 'Amiri',
                        selectedColor: Theme.of(context).primaryColor,
                        labelStyle: TextStyle(
                          color: provider.quranFontFamily == 'Amiri' ? Colors.white : Colors.black87,
                        ),
                        onSelected: (selected) {
                          if (selected) {
                            provider.setQuranFontFamily('Amiri');
                            setBottomSheetState(() {});
                          }
                        },
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Icon(Icons.text_fields, size: 18),
                      Expanded(
                        child: Slider(
                          value: provider.fontSize,
                          min: 18,
                          max: 42,
                          divisions: 12,
                          label: provider.fontSize.toInt().toString(),
                          activeColor: Theme.of(context).primaryColor,
                          onChanged: (value) {
                            provider.setFontSize(value);
                            setBottomSheetState(() {});
                          },
                        ),
                      ),
                      const Icon(Icons.text_fields, size: 30),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
