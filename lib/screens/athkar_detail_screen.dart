import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vibration/vibration.dart';
import '../models/athkar.dart';
import '../providers/athkar_provider.dart';

class AthkarDetailScreen extends StatelessWidget {
  final AthkarCategory category;

  const AthkarDetailScreen({super.key, required this.category});

  String _toArabicNumbers(int number) {
    const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const arabic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    String str = number.toString();
    for (int i = 0; i < english.length; i++) {
      str = str.replaceAll(english[i], arabic[i]);
    }
    return str;
  }

  void _vibrateTap() async {
    if (await Vibration.hasVibrator() == true) {
      Vibration.vibrate(duration: 45);
    }
  }

  void _vibrateCompletion() async {
    if (await Vibration.hasVibrator() == true) {
      Vibration.vibrate(pattern: [0, 150, 100, 150]);
    }
  }

  @override
  Widget build(BuildContext context) {
    final athkarProvider = context.watch<AthkarProvider>();
    final adhkarList = athkarProvider.getAthkarForCategory(category.title);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final completedInCategory = athkarProvider.getCompletedCountForCategory(category.title);
    final totalInCategory = adhkarList.length;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            children: [
              Text(
                category.title,
                style: const TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (totalInCategory > 0)
                Text(
                  'تم إنجاز ${_toArabicNumbers(completedInCategory)} من ${_toArabicNumbers(totalInCategory)}',
                  style: const TextStyle(
                    fontFamily: 'Amiri',
                    fontSize: 12,
                    color: Colors.white70,
                  ),
                ),
            ],
          ),
          centerTitle: true,
          elevation: 0,
        ),
        body: adhkarList.isEmpty
            ? const Center(
                child: Text(
                  'لا توجد أذكار حالياً',
                  style: TextStyle(fontFamily: 'Amiri', fontSize: 18),
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: adhkarList.length,
                itemBuilder: (_, index) {
                  final zikr = adhkarList[index];
                  final currentCount = athkarProvider.getZikrCount(category.title, index);
                  final isFinished = currentCount >= zikr.count;

                  return Card(
                    elevation: 2,
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: isFinished
                            ? Theme.of(context).primaryColor
                            : (isDark ? const Color(0xFF4A101D) : const Color(0xFF6B1D2F).withOpacity(0.2)),
                        width: isFinished ? 2 : 1,
                      ),
                    ),
                    color: isFinished
                        ? (isDark ? const Color(0xFF4A101D).withOpacity(0.3) : const Color(0xFF6B1D2F).withOpacity(0.08))
                        : (isDark ? Colors.grey.shade900 : Colors.white),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Zikr Text
                          Text(
                            zikr.text,
                            style: TextStyle(
                              fontFamily: 'Amiri',
                              fontSize: 20,
                              height: 1.9,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 14),
                          // Counter Action Row
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                decoration: BoxDecoration(
                                  color: isDark ? const Color(0xFF4A101D).withOpacity(0.4) : const Color(0xFF6B1D2F).withOpacity(0.08),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  'التكرار: ${_toArabicNumbers(currentCount)} / ${_toArabicNumbers(zikr.count)}',
                                  style: TextStyle(
                                    fontFamily: 'Amiri',
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFF6B1D2F),
                                  ),
                                ),
                              ),
                              ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: isFinished ? Colors.grey : Theme.of(context).primaryColor,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                ),
                                icon: Icon(isFinished ? Icons.check_circle : Icons.touch_app, size: 20),
                                label: Text(
                                  isFinished ? 'تم' : 'تسبيح',
                                  style: const TextStyle(fontFamily: 'Amiri', fontSize: 16),
                                ),
                                onPressed: isFinished
                                    ? null
                                    : () {
                                        final newCount = currentCount + 1;
                                        athkarProvider.saveZikrProgress(category.title, index, newCount);

                                        if (newCount >= zikr.count) {
                                          _vibrateCompletion();
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(
                                              content: Text('تم الانتهاء من هذا الذكر بنجاح!'),
                                              duration: Duration(seconds: 1),
                                            ),
                                          );
                                        } else {
                                          _vibrateTap();
                                        }
                                      },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
