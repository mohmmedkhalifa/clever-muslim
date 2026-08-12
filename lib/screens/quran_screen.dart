import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/quran_page_data.dart';
import '../providers/quran_provider.dart';
import 'mushaf_page_view_screen.dart';

class QuranScreen extends StatefulWidget {
  const QuranScreen({super.key});

  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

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
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final quranProvider = Provider.of<QuranProvider>(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'القرآن الكريم',
            style: TextStyle(
              fontFamily: 'Amiri',
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          centerTitle: true,
          elevation: 0,
          bottom: TabBar(
            controller: _tabController,
            indicatorColor: Colors.amberAccent,
            indicatorWeight: 3,
            labelColor: Colors.amberAccent,
            unselectedLabelColor: Colors.white,
            labelStyle: const TextStyle(
              fontFamily: 'Amiri',
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
            unselectedLabelStyle: const TextStyle(
              fontFamily: 'Amiri',
              fontSize: 15,
            ),
            tabs: const [
              Tab(text: 'فهرس السور'),
              Tab(text: 'صفحات المصحف'),
              Tab(text: 'الأجزاء الثلاثون'),
            ],
          ),
        ),
        body: quranProvider.isLoading
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: Theme.of(context).primaryColor),
                    const SizedBox(height: 16),
                    const Text(
                      'جاري تحميل المصحف الشريف...',
                      style: TextStyle(fontFamily: 'Amiri', fontSize: 18),
                    ),
                  ],
                ),
              )
            : TabBarView(
                controller: _tabController,
                children: [
                  // Tab 1: Surah & Ayah Search Index List
                  _buildSurahTab(context, quranProvider, isDark),

                  // Tab 2: Pages Index Grid (604 Pages)
                  _buildPagesTab(context, quranProvider, isDark),

                  // Tab 3: Juz Index List (30 Juzs)
                  _buildJuzTab(context, quranProvider, isDark),
                ],
              ),
      ),
    );
  }

  Widget _buildSurahTab(BuildContext context, QuranProvider quranProvider, bool isDark) {
    final isSearching = quranProvider.searchQuery.trim().isNotEmpty;
    final ayahResults = isSearching ? quranProvider.searchAyahResults : <QuranSearchResult>[];

    return Column(
      children: [
        // Search Bar & Bookmark Header
        Container(
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: isDark ? Colors.grey.shade900 : const Color(0xFF6B1D2F).withOpacity(0.08),
            borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
          ),
          child: Column(
            children: [
              TextField(
                onChanged: (value) => quranProvider.setSearchQuery(value),
                decoration: InputDecoration(
                  hintText: 'ابحث عن سورة أو كلمة في الآيات...',
                  hintStyle: const TextStyle(fontFamily: 'Amiri'),
                  prefixIcon: Icon(Icons.search, color: Theme.of(context).primaryColor),
                  suffixIcon: isSearching
                      ? IconButton(
                          icon: const Icon(Icons.clear, color: Colors.grey),
                          onPressed: () => quranProvider.setSearchQuery(''),
                        )
                      : null,
                  filled: true,
                  fillColor: isDark ? Colors.grey.shade800 : Colors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide(color: const Color(0xFF6B1D2F).withOpacity(0.2)),
                  ),
                ),
              ),

              // Saved Bookmark Quick Access
              if (!isSearching && quranProvider.bookmarkedSurahIndex != null) ...[
                const SizedBox(height: 12),
                InkWell(
                  onTap: () {
                    final surahIndex = quranProvider.bookmarkedSurahIndex!;
                    final ayahIndex = quranProvider.bookmarkedAyahIndex ?? 1;
                    final pageNum = QuranPageData.getPageForAyah(surahIndex, ayahIndex);

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MushafPageViewScreen(initialPageNumber: pageNum),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isDark
                            ? [const Color(0xFF4A101D), const Color(0xFF6B1D2F)]
                            : [const Color(0xFF6B1D2F), const Color(0xFF8B263E)],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF6B1D2F).withOpacity(0.3),
                          blurRadius: 6,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.bookmark, color: Colors.amberAccent, size: 24),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'آخر قراءة محفوظة',
                                style: TextStyle(
                                  fontFamily: 'Amiri',
                                  color: Colors.white70,
                                  fontSize: 13,
                                ),
                              ),
                              Text(
                                'سورة ${quranProvider.bookmarkedSurahName} - الآية ${_toArabicNumbers(quranProvider.bookmarkedAyahIndex ?? 1)}',
                                style: const TextStyle(
                                  fontFamily: 'Amiri',
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 16),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),

        // Search Results Section
        Expanded(
          child: isSearching
              ? _buildSearchResultsList(context, quranProvider, ayahResults, isDark)
              : _buildDefaultSurahsList(context, quranProvider),
        ),
      ],
    );
  }

  Widget _buildSearchResultsList(
    BuildContext context,
    QuranProvider quranProvider,
    List<QuranSearchResult> ayahResults,
    bool isDark,
  ) {
    final surahResults = quranProvider.filteredSurahs;

    if (surahResults.isEmpty && ayahResults.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24.0),
          child: Text(
            'لم يتم العثور على أي نتائج تطابق البحث',
            style: TextStyle(fontFamily: 'Amiri', fontSize: 18),
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        // Matching Surahs Header & Items
        if (surahResults.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            child: Text(
              'السور المطابقة (${_toArabicNumbers(surahResults.length)}):',
              style: TextStyle(
                fontFamily: 'Amiri',
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: isDark ? const Color(0xFFE89AB0) : const Color(0xFF6B1D2F),
              ),
            ),
          ),
          ...surahResults.map((surah) {
            final startPage = QuranPageData.getPageForAyah(surah.index, 1);
            return Card(
              elevation: 1.5,
              margin: const EdgeInsets.only(bottom: 6),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                leading: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF6B1D2F).withOpacity(0.1),
                    border: Border.all(color: const Color(0xFF6B1D2F), width: 1.5),
                  ),
                  child: Center(
                    child: Text(
                      _toArabicNumbers(surah.index),
                      style: const TextStyle(
                        fontFamily: 'Amiri',
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF6B1D2F),
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                title: Text(
                  'سورة ${surah.name}',
                  style: const TextStyle(
                    fontFamily: 'Amiri',
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text(
                  'عدد آياتها: ${_toArabicNumbers(surah.totalAyahs)} آية | صفحة ${_toArabicNumbers(startPage)}',
                  style: TextStyle(fontFamily: 'Amiri', fontSize: 13, color: Colors.grey.shade600),
                ),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MushafPageViewScreen(initialPageNumber: startPage),
                    ),
                  );
                },
              ),
            );
          }),
        ],

        // Matching Ayahs Header & Items
        if (ayahResults.isNotEmpty) ...[
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            child: Text(
              'الآيات المطابقة (${_toArabicNumbers(ayahResults.length)} آية):',
              style: TextStyle(
                fontFamily: 'Amiri',
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: isDark ? const Color(0xFFE89AB0) : const Color(0xFF6B1D2F),
              ),
            ),
          ),
          ...ayahResults.map((result) {
            return Card(
              elevation: 2,
              margin: const EdgeInsets.only(bottom: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MushafPageViewScreen(initialPageNumber: result.pageNumber),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header: Surah Name, Ayah Num, Page Num
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFF6B1D2F).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'سورة ${result.surahName} - الآية ${_toArabicNumbers(result.ayahIndex)}',
                              style: const TextStyle(
                                fontFamily: 'Amiri',
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF6B1D2F),
                              ),
                            ),
                          ),
                          Text(
                            'صفحة ${_toArabicNumbers(result.pageNumber)}',
                            style: TextStyle(
                              fontFamily: 'Amiri',
                              fontSize: 13,
                              color: Colors.grey.shade600,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Ayah Text
                      Text(
                        '${result.ayahText} ﴿${_toArabicNumbers(result.ayahIndex)}﴾',
                        style: TextStyle(
                          fontFamily: 'Amiri',
                          fontSize: 17,
                          height: 1.8,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ],
    );
  }

  Widget _buildDefaultSurahsList(BuildContext context, QuranProvider quranProvider) {
    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: quranProvider.surahs.length,
      separatorBuilder: (_, __) => const SizedBox(height: 6),
      itemBuilder: (context, index) {
        final surah = quranProvider.surahs[index];
        final isBookmarkedSurah = quranProvider.bookmarkedSurahIndex == surah.index;
        final startPage = QuranPageData.getPageForAyah(surah.index, 1);

        return Card(
          elevation: 1.5,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            leading: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF6B1D2F).withOpacity(0.1),
                border: Border.all(color: const Color(0xFF6B1D2F), width: 1.5),
              ),
              child: Center(
                child: Text(
                  _toArabicNumbers(surah.index),
                  style: const TextStyle(
                    fontFamily: 'Amiri',
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF6B1D2F),
                    fontSize: 15,
                  ),
                ),
              ),
            ),
            title: Text(
              'سورة ${surah.name}',
              style: const TextStyle(
                fontFamily: 'Amiri',
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Text(
              'عدد آياتها: ${_toArabicNumbers(surah.totalAyahs)} آية  |  صفحة ${_toArabicNumbers(startPage)}',
              style: TextStyle(
                fontFamily: 'Amiri',
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isBookmarkedSurah)
                  Padding(
                    padding: const EdgeInsets.only(left: 8.0),
                    child: Icon(Icons.bookmark, color: Theme.of(context).primaryColor),
                  ),
                const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
              ],
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => MushafPageViewScreen(initialPageNumber: startPage),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildPagesTab(BuildContext context, QuranProvider quranProvider, bool isDark) {
    return Column(
      children: [
        // Quick Jump Bar
        Container(
          padding: const EdgeInsets.all(12),
          color: isDark ? Colors.grey.shade900 : const Color(0xFF6B1D2F).withOpacity(0.08),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'صفحات المصحف الشريف (604 صفحة)',
                  style: TextStyle(
                    fontFamily: 'Amiri',
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.menu_book, size: 18),
                label: const Text('قراءة المصحف', style: TextStyle(fontFamily: 'Amiri')),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const MushafPageViewScreen(initialPageNumber: 1),
                    ),
                  );
                },
              ),
            ],
          ),
        ),

        // Grid of 604 pages
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 1.3,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemCount: 604,
            itemBuilder: (context, index) {
              final pageNum = index + 1;
              final startSpec = QuranPageData.quranPageStarts[index];
              final surahName = quranProvider.surahs.isNotEmpty && startSpec[0] <= quranProvider.surahs.length
                  ? quranProvider.surahs[startSpec[0] - 1].name
                  : '';

              return InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MushafPageViewScreen(initialPageNumber: pageNum),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  decoration: BoxDecoration(
                    color: isDark ? Colors.grey.shade800 : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF6B1D2F).withOpacity(0.3)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'صفحة ${_toArabicNumbers(pageNum)}',
                        style: TextStyle(
                          fontFamily: 'Amiri',
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).primaryColor,
                        ),
                      ),
                      if (surahName.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          'سورة $surahName',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Amiri',
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildJuzTab(BuildContext context, QuranProvider quranProvider, bool isDark) {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: 30,
      itemBuilder: (context, index) {
        final juzNum = index + 1;
        final startPage = juzNum == 1 ? 1 : ((juzNum - 2) * 20) + 22;

        return Card(
          elevation: 1.5,
          margin: const EdgeInsets.only(bottom: 8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            leading: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Theme.of(context).primaryColor,
              ),
              child: Center(
                child: Text(
                  _toArabicNumbers(juzNum),
                  style: const TextStyle(
                    fontFamily: 'Amiri',
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
            title: Text(
              'الجزء ${_toArabicNumbers(juzNum)}',
              style: const TextStyle(
                fontFamily: 'Amiri',
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Text(
              'يبدأ من الصفحة ${_toArabicNumbers(startPage)} بالمصحف',
              style: TextStyle(
                fontFamily: 'Amiri',
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => MushafPageViewScreen(initialPageNumber: startPage),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
