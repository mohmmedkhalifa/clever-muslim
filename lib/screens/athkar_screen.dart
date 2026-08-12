import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/athkar.dart';
import '../providers/athkar_provider.dart';
import 'athkar_detail_screen.dart';

class AthkarScreen extends StatelessWidget {
  AthkarScreen({super.key});

  final List<AthkarCategory> categories = [
    AthkarCategory(title: 'أذكار الصباح', icon: Icons.wb_sunny),
    AthkarCategory(title: 'أذكار المساء', icon: Icons.nightlight_round),
    AthkarCategory(title: 'أذكار النوم', icon: Icons.bed),
    AthkarCategory(title: 'أذكار الاستيقاظ', icon: Icons.alarm),
    AthkarCategory(title: 'أذكار ما بعد الصلاة', icon: Icons.mosque),
  ];

  @override
  Widget build(BuildContext context) {
    final athkarProvider = Provider.of<AthkarProvider>(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'الأذكار',
            style: TextStyle(
              fontFamily: 'Amiri',
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          centerTitle: true,
          elevation: 0,
        ),
        body: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: categories.length,
          itemBuilder: (_, index) {
            final cat = categories[index];
            final list = athkarProvider.getAthkarForCategory(cat.title);

            return Card(
              elevation: 2,
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF4A101D).withOpacity(0.4) : const Color(0xFF6B1D2F).withOpacity(0.08),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(cat.icon, color: Theme.of(context).primaryColor, size: 28),
                ),
                title: Text(
                  cat.title,
                  style: const TextStyle(
                    fontFamily: 'Amiri',
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text(
                  'عدد الأذكار: ${list.length}',
                  style: TextStyle(
                    fontFamily: 'Amiri',
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
                trailing: Icon(Icons.arrow_forward_ios, size: 18, color: Theme.of(context).primaryColor),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AthkarDetailScreen(category: cat),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
