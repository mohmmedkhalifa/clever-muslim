import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;
import 'package:provider/provider.dart';
import '../data/quran_page_data.dart';
import '../models/athkar.dart';
import '../providers/athkar_provider.dart';
import '../providers/counter_provider.dart';
import '../providers/quran_provider.dart';
import 'mushaf_page_view_screen.dart';
import 'athkar_detail_screen.dart';

class IslamicOccasion {
  final String title;
  final String dateText;
  final String virtue;
  final int month;
  final int day;

  IslamicOccasion({
    required this.title,
    required this.dateText,
    required this.virtue,
    required this.month,
    required this.day,
  });
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String _toArabicNumbers(int number) {
    const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const arabic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    String str = number.toString();
    for (int i = 0; i < english.length; i++) {
      str = str.replaceAll(english[i], arabic[i]);
    }
    return str;
  }

  Map<String, dynamic> _getHijriData(DateTime date) {
    int day = date.day;
    int month = date.month;
    int year = date.year;

    if (month < 3) {
      year -= 1;
      month += 12;
    }

    double a = (year / 100).floorToDouble();
    double b = 2 - a + (a / 4).floorToDouble();

    if (year < 1583) b = 0;
    if (year == 1582) {
      if (month > 10) b = -10;
      if (month == 10) {
        b = 0;
        if (day > 4) b = -10;
      }
    }

    double jd = (365.25 * (year + 4716)).floorToDouble() +
        (30.6001 * (month + 1)).floorToDouble() +
        day +
        b -
        1524.5;

    double z = jd + 0.5;
    double i = z.floorToDouble();

    double l = i - 1948440 + 10632;
    double n = ((l - 1) / 10631).floorToDouble();
    l = l - 10631 * n + 354;
    double j = (((10985 - l) / 5316)).floorToDouble() *
            (((50 * l) / 17719)).floorToDouble() +
        ((l / 5670)).floorToDouble() * (((43 * l) / 15238)).floorToDouble();
    l = l -
        (((30 - j) / 15)).floorToDouble() * (((17719 * j) / 50)).floorToDouble() -
        ((j / 16)).floorToDouble() * (((15238 * j) / 43)).floorToDouble() +
        29;

    int hMonth = ((24 * l) / 709).floor();
    int hDay = (l - ((709 * hMonth) / 24).floor()).floor();
    int hYear = (30 * n + j - 30).floor();

    const hijriMonths = [
      'محرم',
      'صفر',
      'ربيع الأول',
      'ربيع الثاني',
      'جمادى الأولى',
      'جمادى الآخرة',
      'رجب',
      'شعبان',
      'رمضان',
      'شوال',
      'ذو القعدة',
      'ذو الحجة'
    ];

    String monthName = (hMonth >= 1 && hMonth <= 12) ? hijriMonths[hMonth - 1] : '';

    return {
      'day': hDay,
      'month': hMonth,
      'year': hYear,
      'monthName': monthName,
      'formatted': '${_toArabicNumbers(hDay)} $monthName ${_toArabicNumbers(hYear)} هـ',
    };
  }

  Map<String, dynamic> _getUpcomingOccasion(int hMonth, int hDay) {
    final occasions = [
      IslamicOccasion(
        title: 'صيام يوم عاشوراء وتاسوعاء',
        dateText: '9 - 10 محرم',
        virtue: 'سُنّة صيام يوم عاشوراء يكفّر السنة الماضية، ويُستحب صيام تاسوعاء معه.',
        month: 1,
        day: 9,
      ),
      IslamicOccasion(
        title: 'أول أيام شهر رمضان المبارك',
        dateText: '1 رمضان',
        virtue: 'شهر الصيام والقرآن، تُفتح فيه أبواب الجنة وتضاعف فيه الحسنات.',
        month: 9,
        day: 1,
      ),
      IslamicOccasion(
        title: 'العشر الأواخر من رمضان وليلة القدر',
        dateText: '21 رمضان',
        virtue: 'فيها ليلة القدر خير من ألف شهر، يُستحب فيها الاعتكاف والقيام والاجتهاد.',
        month: 9,
        day: 21,
      ),
      IslamicOccasion(
        title: 'عيد الفطر المبارك',
        dateText: '1 شوال',
        virtue: 'يوم الجائزة والفرح بالطاعة وإخراج زكاة الفطر وصلاة العيد.',
        month: 10,
        day: 1,
      ),
      IslamicOccasion(
        title: 'عشر ذي الحجة المباركة',
        dateText: '1 ذو الحجة',
        virtue: 'أفضل أيام الدنيا، يُستحب فيها كثرة التكبير والتهليل والعمل الصالح.',
        month: 12,
        day: 1,
      ),
      IslamicOccasion(
        title: 'يوم عرفة المبارك',
        dateText: '9 ذو الحجة',
        virtue: 'خير يوم طلعت فيه الشمس، وصيامه يكفّر السنة الماضية والباقية.',
        month: 12,
        day: 9,
      ),
      IslamicOccasion(
        title: 'عيد الأضحى المبارك',
        dateText: '10 ذو الحجة',
        virtue: 'يوم النحر العظيم، وإقامة سنة الأضحية وصلاة العيد.',
        month: 12,
        day: 10,
      ),
      IslamicOccasion(
        title: 'بداية العام الهجري الجديد',
        dateText: '1 محرم',
        virtue: 'شهر الله المحرم وهو من الأشهر الحرم العظيمة.',
        month: 1,
        day: 1,
      ),
    ];

    int currentAbsoluteDays = (hMonth - 1) * 30 + hDay;
    IslamicOccasion? selectedOccasion;
    int minRemainingDays = 999;

    for (var occ in occasions) {
      int occAbsoluteDays = (occ.month - 1) * 30 + occ.day;
      int diff = occAbsoluteDays - currentAbsoluteDays;
      if (diff < 0) {
        diff += 354; // Next year
      }
      if (diff < minRemainingDays) {
        minRemainingDays = diff;
        selectedOccasion = occ;
      }
    }

    selectedOccasion ??= occasions[1];

    return {
      'occasion': selectedOccasion,
      'remainingDays': minRemainingDays,
    };
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final gregorianStr = intl.DateFormat('EEEE, d MMMM yyyy', 'ar').format(now);
    final hijriData = _getHijriData(now);
    final hijriStr = hijriData['formatted'] as String;

    final upcomingInfo = _getUpcomingOccasion(hijriData['month'], hijriData['day']);
    final IslamicOccasion occasion = upcomingInfo['occasion'];
    final int remainingDays = upcomingInfo['remainingDays'];

    final quranProvider = Provider.of<QuranProvider>(context);
    final athkarProvider = Provider.of<AthkarProvider>(context);
    final counterProvider = Provider.of<CounterProvider>(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final totalCompletedToday = athkarProvider.getTotalCompletedToday();
    final totalAthkarCount = athkarProvider.getTotalAthkarCount();
    final overallRatio = totalAthkarCount > 0 ? (totalCompletedToday / totalAthkarCount) : 0.0;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'المسلم الذكي',
            style: TextStyle(
              fontFamily: 'Amiri',
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          centerTitle: true,
          elevation: 0,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Hero Banner Card with Gregorian and Hijri Dates
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isDark
                        ? [const Color(0xFF4A101D), const Color(0xFF6B1D2F)]
                        : [const Color(0xFF6B1D2F), const Color(0xFF8B263E)],
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF6B1D2F).withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    const Icon(Icons.mosque, size: 44, color: Colors.amberAccent),
                    const SizedBox(height: 10),
                    // Hijri Date
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        hijriStr,
                        style: const TextStyle(
                          fontFamily: 'Amiri',
                          color: Colors.amberAccent,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    // Gregorian Date
                    Text(
                      gregorianStr,
                      style: const TextStyle(
                        fontFamily: 'Amiri',
                        color: Colors.white70,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'أَلا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Amiri',
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Upcoming Religious Occasion Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? Colors.amber.shade900.withOpacity(0.25) : Colors.amber.shade50,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDark ? Colors.amber.shade700 : Colors.amber.shade400,
                    width: 1.5,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.calendar_month,
                              color: isDark ? Colors.amberAccent : Colors.amber.shade900,
                              size: 24,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'أقرب مناسبة مباركة',
                              style: TextStyle(
                                fontFamily: 'Amiri',
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.amberAccent : Colors.amber.shade900,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: isDark ? Colors.amber.shade800 : Colors.amber.shade200,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            remainingDays == 0
                              ? 'اليوم!'
                              : 'متبقي ${_toArabicNumbers(remainingDays)} يوماً',
                            style: TextStyle(
                              fontFamily: 'Amiri',
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : Colors.amber.shade900,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${occasion.title} (${occasion.dateText})',
                      style: TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      occasion.virtue,
                      style: TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: 14,
                        height: 1.6,
                        color: isDark ? Colors.white70 : Colors.grey.shade800,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Today's Athkar Progress Card
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.task_alt, color: Theme.of(context).primaryColor, size: 24),
                              const SizedBox(width: 8),
                              const Text(
                                'إنجاز أذكار اليوم',
                                style: TextStyle(
                                  fontFamily: 'Amiri',
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            '${_toArabicNumbers(totalCompletedToday)} / ${_toArabicNumbers(totalAthkarCount)}',
                            style: TextStyle(
                              fontFamily: 'Amiri',
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).primaryColor,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: overallRatio,
                          minHeight: 10,
                          backgroundColor: const Color(0xFF6B1D2F).withOpacity(0.1),
                          valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).primaryColor),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'نسبة الإنجاز اليومي: ${_toArabicNumbers((overallRatio * 100).round())}%',
                        style: TextStyle(
                          fontFamily: 'Amiri',
                          fontSize: 13,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Resume Reading Quran Card
              const Text(
                'القرآن الكريم',
                style: TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: InkWell(
                  onTap: () {
                    final surahIndex = quranProvider.bookmarkedSurahIndex ?? 1;
                    final ayahIndex = quranProvider.bookmarkedAyahIndex ?? 1;
                    final pageNum = QuranPageData.getPageForAyah(surahIndex, ayahIndex);

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MushafPageViewScreen(initialPageNumber: pageNum),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFF6B1D2F).withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.menu_book, color: Theme.of(context).primaryColor, size: 28),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                quranProvider.bookmarkedSurahIndex != null
                                    ? 'متابعة القراءة: سورة ${quranProvider.bookmarkedSurahName}'
                                    : 'بدء قراءة المصحف الشريف',
                                style: const TextStyle(
                                  fontFamily: 'Amiri',
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                quranProvider.bookmarkedAyahIndex != null
                                    ? 'وصلت للآية ${_toArabicNumbers(quranProvider.bookmarkedAyahIndex!)} (صفحة ${_toArabicNumbers(QuranPageData.getPageForAyah(quranProvider.bookmarkedSurahIndex!, quranProvider.bookmarkedAyahIndex!))})'
                                    : 'انقر للبدء بالصفحة الأولى بالمصحف',
                                style: TextStyle(
                                  fontFamily: 'Amiri',
                                  fontSize: 14,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.arrow_forward_ios, color: Theme.of(context).primaryColor, size: 18),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Quick Access Athkar Section
              const Text(
                'أذكار اليوم والمساء',
                style: TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _buildQuickTile(
                      context,
                      title: 'أذكار الصباح',
                      icon: Icons.wb_sunny,
                      color: Colors.amber.shade700,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AthkarDetailScreen(
                              category: AthkarCategory(
                                title: 'أذكار الصباح',
                                icon: Icons.wb_sunny,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildQuickTile(
                      context,
                      title: 'أذكار المساء',
                      icon: Icons.nights_stay,
                      color: Colors.indigo,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AthkarDetailScreen(
                              category: AthkarCategory(
                                title: 'أذكار المساء',
                                icon: Icons.nights_stay,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Quick Tasbih Counter Widget
              const Text(
                'المسبحة الإلكترونية السريعة',
                style: TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'سبحان الله وبحمده',
                            style: TextStyle(
                              fontFamily: 'Amiri',
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'العداد الحالي: ${_toArabicNumbers(counterProvider.count)}',
                            style: TextStyle(
                              fontFamily: 'Amiri',
                              fontSize: 15,
                              color: Theme.of(context).primaryColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(context).primaryColor,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        ),
                        icon: const Icon(Icons.touch_app),
                        label: const Text(
                          'تسبيح',
                          style: TextStyle(fontFamily: 'Amiri', fontSize: 16),
                        ),
                        onPressed: () => counterProvider.increment(),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickTile(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          child: Column(
            children: [
              Icon(icon, size: 36, color: color),
              const SizedBox(height: 10),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
