import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/counter_provider.dart';

class TasbihScreen extends StatefulWidget {
  const TasbihScreen({super.key});

  @override
  State<TasbihScreen> createState() => _TasbihScreenState();
}

class _TasbihScreenState extends State<TasbihScreen> {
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
  Widget build(BuildContext context) {
    final counterProvider = context.watch<CounterProvider>();
    final tasbihList = counterProvider.tasbihList;
    final selectedTasbih = counterProvider.selectedTasbih;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (selectedTasbih == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final isTargetReached = selectedTasbih.count >= selectedTasbih.targetCount;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'المسبحة الإلكترونية',
            style: TextStyle(
              fontFamily: 'Amiri',
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          centerTitle: true,
          elevation: 0,
          actions: [
            IconButton(
              icon: const Icon(Icons.add_circle_outline),
              tooltip: 'إضافة تسبيح خاص',
              onPressed: () => _showAddCustomTasbihDialog(context, counterProvider),
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Tasbih Selection Selector Card
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey.shade900 : const Color(0xFF6B1D2F).withOpacity(0.08),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFF6B1D2F).withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.list_alt, color: Theme.of(context).primaryColor),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<int>(
                          value: counterProvider.selectedIndex,
                          isExpanded: true,
                          icon: Icon(Icons.arrow_drop_down, color: Theme.of(context).primaryColor),
                          dropdownColor: isDark ? Colors.grey.shade900 : Colors.white,
                          items: List.generate(tasbihList.length, (index) {
                            final item = tasbihList[index];
                            return DropdownMenuItem<int>(
                              value: index,
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      item.title,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontFamily: 'Amiri',
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: isDark ? Colors.white : Colors.black87,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '(${_toArabicNumbers(item.targetCount)})',
                                    style: TextStyle(
                                      fontFamily: 'Amiri',
                                      fontSize: 13,
                                      color: Theme.of(context).primaryColor,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                          onChanged: (newIndex) {
                            if (newIndex != null) {
                              counterProvider.selectTasbih(newIndex);
                            }
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Selected Tasbih Title Frame
              Container(
                padding: const EdgeInsets.all(16),
                width: double.infinity,
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey.shade900 : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                  border: Border.all(
                    color: isTargetReached ? Colors.amber : const Color(0xFF6B1D2F).withOpacity(0.3),
                    width: 2,
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      selectedTasbih.title,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.amberAccent : const Color(0xFF6B1D2F),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'الهدف: ${_toArabicNumbers(selectedTasbih.targetCount)} مرة',
                      style: TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: 15,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // Big Circular Counter Display Button
              GestureDetector(
                onTap: () => counterProvider.increment(),
                child: Container(
                  width: 210,
                  height: 210,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: isTargetReached
                          ? [Colors.amber.shade700, Colors.amber.shade500]
                          : [const Color(0xFF4A101D), const Color(0xFF8B263E)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: (isTargetReached ? Colors.amber : const Color(0xFF6B1D2F)).withOpacity(0.4),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _toArabicNumbers(selectedTasbih.count),
                        style: const TextStyle(
                          fontFamily: 'Amiri',
                          fontSize: 64,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isTargetReached ? 'تم إكمال الهدف!' : 'اضغط للتسبيح',
                        style: const TextStyle(
                          fontFamily: 'Amiri',
                          fontSize: 16,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // Action Buttons Row (Reset & Delete custom)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      side: BorderSide(color: Theme.of(context).primaryColor),
                    ),
                    icon: Icon(Icons.refresh, color: Theme.of(context).primaryColor),
                    label: Text(
                      'تصفير العداد',
                      style: TextStyle(fontFamily: 'Amiri', fontSize: 16, color: Theme.of(context).primaryColor),
                    ),
                    onPressed: () => counterProvider.resetCounter(),
                  ),
                  if (selectedTasbih.isCustom) ...[
                    const SizedBox(width: 16),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      tooltip: 'حذف هذا التسبيح الخاص',
                      onPressed: () {
                        counterProvider.removeCustomTasbih(counterProvider.selectedIndex);
                      },
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: Theme.of(context).primaryColor,
          icon: const Icon(Icons.add, color: Colors.white),
          label: const Text('إضافة تسبيح', style: TextStyle(fontFamily: 'Amiri', color: Colors.white)),
          onPressed: () => _showAddCustomTasbihDialog(context, counterProvider),
        ),
      ),
    );
  }

  void _showAddCustomTasbihDialog(BuildContext context, CounterProvider provider) {
    final titleController = TextEditingController();
    final countController = TextEditingController(text: '33');

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text(
            'إضافة تسبيح خاص جديد',
            textAlign: TextAlign.center,
            style: TextStyle(fontFamily: 'Amiri', fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                textAlign: TextAlign.right,
                decoration: InputDecoration(
                  labelText: 'نص التسبيح (مثال: سبحان الله وبحمده)',
                  labelStyle: const TextStyle(fontFamily: 'Amiri'),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: countController,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                decoration: InputDecoration(
                  labelText: 'العدد المستهدف (مثال: 33 أو 100)',
                  labelStyle: const TextStyle(fontFamily: 'Amiri'),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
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
                final title = titleController.text.trim();
                final target = int.tryParse(countController.text.trim()) ?? 33;
                if (title.isNotEmpty) {
                  provider.addCustomTasbih(title, target);
                  Navigator.pop(context);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('الرجاء إدخال نص التسبيح')),
                  );
                }
              },
              child: const Text('إضافة', style: TextStyle(fontFamily: 'Amiri', color: Colors.white)),
            ),
          ],
        );
      },
    );
  }
}
