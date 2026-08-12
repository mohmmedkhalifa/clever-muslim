import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/quran_models.dart';
import '../providers/quran_provider.dart';

class SurahDetailScreen extends StatefulWidget {
  final int initialSurahIndex; // 1-based surah index (1..114)
  final int? initialAyahIndex;

  const SurahDetailScreen({
    super.key,
    required this.initialSurahIndex,
    this.initialAyahIndex,
  });

  @override
  State<SurahDetailScreen> createState() => _SurahDetailScreenState();
}

class _SurahDetailScreenState extends State<SurahDetailScreen> {
  late PageController _pageController;
  late int _currentSurahIndex; // 1-based (1..114)
  bool _isContinuousMode = true;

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
    _currentSurahIndex = widget.initialSurahIndex;
    _pageController = PageController(initialPage: _currentSurahIndex - 1);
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
          appBar: AppBar(title: const Text('جاري التحميل...')),
          body: Center(child: CircularProgressIndicator(color: Theme.of(context).primaryColor)),
        ),
      );
    }

    final currentSurah = quranProvider.surahs.firstWhere(
      (s) => s.index == _currentSurahIndex,
      orElse: () => quranProvider.surahs.first,
    );

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'سورة ${currentSurah.name}',
            style: const TextStyle(
              fontFamily: 'Amiri',
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          centerTitle: true,
          actions: [
            IconButton(
              icon: Icon(_isContinuousMode ? Icons.format_list_bulleted : Icons.menu_book),
              tooltip: _isContinuousMode ? 'عرض كقائمة آيات' : 'عرض كمصحف متصل',
              onPressed: () {
                setState(() {
                  _isContinuousMode = !_isContinuousMode;
                });
              },
            ),
            IconButton(
              icon: const Icon(Icons.text_fields),
              tooltip: 'إعدادات الخط والنوع',
              onPressed: () => _showFontSettingsDialog(context, quranProvider),
            ),
          ],
        ),
        body: Column(
          children: [
            // Top info bar (Surah index & Ayahs count)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: isDark ? const Color(0xFF4A101D).withOpacity(0.3) : const Color(0xFF6B1D2F).withOpacity(0.08),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'ترتيبها: ${_toArabicNumbers(currentSurah.index)}',
                    style: TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: 16,
                      color: isDark ? const Color(0xFFE89AB0) : const Color(0xFF6B1D2F),
                    ),
                  ),
                  Text(
                    'اسحب لليمين/اليسار للتنقل بين السور',
                    style: TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: 13,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  Text(
                    'عدد آياتها: ${_toArabicNumbers(currentSurah.totalAyahs)}',
                    style: TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: 16,
                      color: isDark ? const Color(0xFFE89AB0) : const Color(0xFF6B1D2F),
                    ),
                  ),
                ],
              ),
            ),

            // PageView for continuous swiping between Surahs
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: quranProvider.surahs.length,
                onPageChanged: (pageIndex) {
                  setState(() {
                    _currentSurahIndex = pageIndex + 1;
                  });
                },
                itemBuilder: (context, pageIndex) {
                  final surah = quranProvider.surahs[pageIndex];
                  final isFatiha = surah.index == 1;
                  final isTawbah = surah.index == 9;
                  final showBismillahHeader = !isTawbah && !isFatiha;

                  final nextSurahName = pageIndex < quranProvider.surahs.length - 1
                      ? quranProvider.surahs[pageIndex + 1].name
                      : null;
                  final prevSurahName = pageIndex > 0
                      ? quranProvider.surahs[pageIndex - 1].name
                      : null;

                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        // Bismillah Banner
                        if (showBismillahHeader)
                          Container(
                            margin: const EdgeInsets.only(bottom: 20),
                            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF4A101D).withOpacity(0.4) : const Color(0xFF6B1D2F).withOpacity(0.08),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFF6B1D2F).withOpacity(0.3),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              'بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: quranProvider.quranFontFamily,
                                fontSize: quranProvider.fontSize + 2,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.amber.shade300 : const Color(0xFF6B1D2F),
                              ),
                            ),
                          ),

                        // Quran Content
                        if (_isContinuousMode)
                          _buildContinuousMushafView(context, quranProvider, surah)
                        else
                          _buildAyahListView(context, quranProvider, surah),

                        const SizedBox(height: 30),

                        // Bottom Transition Card to Next/Previous Surah
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                          decoration: BoxDecoration(
                            color: isDark ? Colors.grey.shade900 : const Color(0xFF6B1D2F).withOpacity(0.08),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFF6B1D2F).withOpacity(0.3)),
                          ),
                          child: Column(
                            children: [
                              Text(
                                'نهاية سورة ${surah.name}',
                                style: TextStyle(
                                  fontFamily: 'Amiri',
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).primaryColor,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  if (prevSurahName != null)
                                    Expanded(
                                      child: InkWell(
                                        onTap: () {
                                          _pageController.previousPage(
                                            duration: const Duration(milliseconds: 400),
                                            curve: Curves.easeInOut,
                                          );
                                        },
                                        child: Row(
                                          children: [
                                            Icon(Icons.arrow_back_ios, size: 16, color: Theme.of(context).primaryColor),
                                            const SizedBox(width: 4),
                                            Expanded(
                                              child: Text(
                                                'السابقة: $prevSurahName',
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontFamily: 'Amiri',
                                                  fontSize: 14,
                                                  color: Theme.of(context).primaryColor,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    )
                                  else
                                    const Spacer(),
                                  if (nextSurahName != null)
                                    Expanded(
                                      child: InkWell(
                                        onTap: () {
                                          _pageController.nextPage(
                                            duration: const Duration(milliseconds: 400),
                                            curve: Curves.easeInOut,
                                          );
                                        },
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.end,
                                          children: [
                                            Expanded(
                                              child: Text(
                                                'التالية: $nextSurahName',
                                                textAlign: TextAlign.left,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontFamily: 'Amiri',
                                                  fontSize: 14,
                                                  color: Theme.of(context).primaryColor,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 4),
                                            Icon(Icons.arrow_forward_ios, size: 16, color: Theme.of(context).primaryColor),
                                          ],
                                        ),
                                      ),
                                    )
                                  else
                                    const Spacer(),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContinuousMushafView(BuildContext context, QuranProvider provider, Surah surah) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isBookmarkedSurah = provider.bookmarkedSurahIndex == surah.index;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey.shade900 : Colors.amber.shade50.withOpacity(0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF6B1D2F).withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: SelectableText.rich(
        TextSpan(
          children: surah.ayahs.map((ayah) {
            final isBookmarkedAyah = isBookmarkedSurah && provider.bookmarkedAyahIndex == ayah.index;

            return TextSpan(
              children: [
                TextSpan(
                  text: '${ayah.text} ',
                  style: TextStyle(
                    fontFamily: provider.quranFontFamily,
                    fontSize: provider.fontSize,
                    height: 2.2,
                    color: isBookmarkedAyah
                        ? (isDark ? Colors.amberAccent : const Color(0xFF6B1D2F))
                        : (isDark ? Colors.white : Colors.black87),
                    backgroundColor: isBookmarkedAyah
                        ? const Color(0xFF6B1D2F).withOpacity(0.2)
                        : null,
                  ),
                ),
                TextSpan(
                  text: ' ﴿${_toArabicNumbers(ayah.index)}﴾ ',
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
      ),
    );
  }

  Widget _buildAyahListView(BuildContext context, QuranProvider provider, Surah surah) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isBookmarkedSurah = provider.bookmarkedSurahIndex == surah.index;

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: surah.ayahs.length,
      itemBuilder: (context, index) {
        final ayah = surah.ayahs[index];
        final isBookmarked = isBookmarkedSurah && provider.bookmarkedAyahIndex == ayah.index;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isBookmarked
                ? (isDark ? const Color(0xFF4A101D).withOpacity(0.5) : const Color(0xFF6B1D2F).withOpacity(0.08))
                : (isDark ? Colors.grey.shade900 : Colors.white),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isBookmarked ? Theme.of(context).primaryColor : Colors.grey.withOpacity(0.2),
              width: isBookmarked ? 1.5 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header line: Ayah number & action buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'آية ${_toArabicNumbers(ayah.index)}',
                      style: const TextStyle(
                        fontFamily: 'Amiri',
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: Icon(
                          isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                          color: isBookmarked ? Theme.of(context).primaryColor : Colors.grey,
                        ),
                        tooltip: isBookmarked ? 'إزالة العلامة' : 'حفظ علامة المرجعية',
                        onPressed: () {
                          if (isBookmarked) {
                            provider.clearBookmark();
                          } else {
                            provider.saveBookmark(
                              surah.index,
                              ayah.index,
                              surah.name,
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('تم حفظ العلامة عند الآية ${_toArabicNumbers(ayah.index)} من سورة ${surah.name}'),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          }
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.copy_outlined, size: 20, color: Colors.grey),
                        tooltip: 'نسخ الآية',
                        onPressed: () {
                          Clipboard.setData(ClipboardData(
                            text: '${ayah.text} ﴿${_toArabicNumbers(ayah.index)}﴾ [سورة ${surah.name}]',
                          ));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('تم نسخ الآية إلى الحافظة'),
                              duration: Duration(seconds: 2),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Ayah text
              SelectableText(
                ayah.text,
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontFamily: provider.quranFontFamily,
                  fontSize: provider.fontSize,
                  height: 2.0,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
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
                      const SizedBox(width: 12),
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
