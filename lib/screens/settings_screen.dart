import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/quran_provider.dart';
import '../providers/counter_provider.dart';
import '../providers/theme_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _vibrationEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _vibrationEnabled = prefs.getBool('vibration_enabled') ?? true;
    });
  }

  Future<void> _toggleVibration(bool value) async {
    setState(() {
      _vibrationEnabled = value;
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('vibration_enabled', value);
  }

  @override
  Widget build(BuildContext context) {
    final quranProvider = context.watch<QuranProvider>();
    final counterProvider = context.watch<CounterProvider>();
    final themeProvider = context.watch<ThemeProvider>();

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'الإعدادات',
            style: TextStyle(
              fontFamily: 'Amiri',
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          centerTitle: true,
          elevation: 0,
        ),
        body: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            // App Header Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark
                      ? [const Color(0xFF4A101D), const Color(0xFF6B1D2F)]
                      : [const Color(0xFF6B1D2F), const Color(0xFF8B263E)],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF6B1D2F).withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Column(
                children: [
                  Icon(Icons.mosque, size: 50, color: Colors.amberAccent),
                  SizedBox(height: 10),
                  Text(
                    'تطبيق المسلم الذكي',
                    style: TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'الإصدار 1.0.0 (نصوص عثمانية معتمدة)',
                    style: TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: 14,
                      color: Colors.white70,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'تطوير وإعداد: م. محمد خليفة',
                    style: TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.amberAccent,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Section 1: Visual & General Settings
            _buildSectionHeader(context, 'مظهر التطبيق والنمط'),
            Card(
              elevation: 1.5,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.palette,
                            color: Theme.of(context).primaryColor),
                        const SizedBox(width: 8),
                        const Text(
                          'مظهر التطبيق (النمط)',
                          style: TextStyle(
                            fontFamily: 'Amiri',
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildThemeChoiceChip(
                            context,
                            title: 'الوضع النهاري',
                            icon: Icons.wb_sunny,
                            isSelected:
                                themeProvider.themeMode == ThemeMode.light,
                            onTap: () =>
                                themeProvider.setThemeMode(ThemeMode.light),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildThemeChoiceChip(
                            context,
                            title: 'الوضع الليلي',
                            icon: Icons.nights_stay,
                            isSelected:
                                themeProvider.themeMode == ThemeMode.dark,
                            onTap: () =>
                                themeProvider.setThemeMode(ThemeMode.dark),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildThemeChoiceChip(
                            context,
                            title: 'تلقائي',
                            icon: Icons.brightness_auto,
                            isSelected:
                                themeProvider.themeMode == ThemeMode.system,
                            onTap: () =>
                                themeProvider.setThemeMode(ThemeMode.system),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Section 1.5: Quran Font Settings
            _buildSectionHeader(context, 'إعدادات قراءة القرآن الكريم'),
            Card(
              elevation: 1.5,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: Column(
                children: [
                  // Quran Font Family Selector Tile
                  ListTile(
                    leading: Icon(Icons.font_download_outlined,
                        color: Theme.of(context).primaryColor),
                    title: const Text(
                      'نوع خط القرآن الكريم (خاص بالقراءة)',
                      style: TextStyle(
                          fontFamily: 'Amiri',
                          fontSize: 17,
                          fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      'الخط الحالي: ${quranProvider.quranFontFamily == 'Othmani' ? 'الخط العثماني (Othmani.ttf)' : 'الخط الأميري (Amiri)'}',
                      style: const TextStyle(fontFamily: 'Amiri'),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16.0, vertical: 4.0),
                    child: Row(
                      children: [
                        Expanded(
                          child: ChoiceChip(
                            label: const Text('الخط العثماني (Othmani)',
                                style: TextStyle(fontFamily: 'Amiri')),
                            selected:
                                quranProvider.quranFontFamily == 'Othmani',
                            selectedColor: Theme.of(context).primaryColor,
                            labelStyle: TextStyle(
                              color: quranProvider.quranFontFamily == 'Othmani'
                                  ? Colors.white
                                  : Colors.black87,
                            ),
                            onSelected: (selected) {
                              if (selected)
                                quranProvider.setQuranFontFamily('Othmani');
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ChoiceChip(
                            label: const Text('خط الأميري (Amiri)',
                                style: TextStyle(fontFamily: 'Amiri')),
                            selected: quranProvider.quranFontFamily == 'Amiri',
                            selectedColor: Theme.of(context).primaryColor,
                            labelStyle: TextStyle(
                              color: quranProvider.quranFontFamily == 'Amiri'
                                  ? Colors.white
                                  : Colors.black87,
                            ),
                            onSelected: (selected) {
                              if (selected)
                                quranProvider.setQuranFontFamily('Amiri');
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Font Preview Box
                  Container(
                    margin:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.grey.shade900
                          : const Color(0xFF6B1D2F).withOpacity(0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: const Color(0xFF6B1D2F).withOpacity(0.2)),
                    ),
                    child: Center(
                      child: Text(
                        'بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ',
                        style: TextStyle(
                          fontFamily: quranProvider.quranFontFamily,
                          fontSize: quranProvider.fontSize,
                          color: isDark
                              ? Colors.amberAccent
                              : const Color(0xFF6B1D2F),
                        ),
                      ),
                    ),
                  ),
                  const Divider(height: 1),
                  // Quran Font Size Slider Tile
                  ListTile(
                    leading: Icon(Icons.format_size,
                        color: Theme.of(context).primaryColor),
                    title: const Text(
                      'حجم خط القرآن الكريم',
                      style: TextStyle(
                          fontFamily: 'Amiri',
                          fontSize: 17,
                          fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      'الحجم الحالي: ${quranProvider.fontSize.toInt()}',
                      style: const TextStyle(fontFamily: 'Amiri'),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: Slider(
                      value: quranProvider.fontSize,
                      min: 18,
                      max: 42,
                      divisions: 12,
                      label: quranProvider.fontSize.toInt().toString(),
                      activeColor: Theme.of(context).primaryColor,
                      onChanged: (val) => quranProvider.setFontSize(val),
                    ),
                  ),
                  const Divider(height: 1),
                  // Vibration Toggle Tile
                  SwitchListTile(
                    secondary: Icon(Icons.vibration,
                        color: Theme.of(context).primaryColor),
                    title: const Text(
                      'الاهتزاز عند التسبيح والذكر',
                      style: TextStyle(
                          fontFamily: 'Amiri',
                          fontSize: 17,
                          fontWeight: FontWeight.bold),
                    ),
                    subtitle: const Text(
                      'تفعيل التنبيه الهزاز عند الضغط وإكمال الأذكار',
                      style: TextStyle(fontFamily: 'Amiri'),
                    ),
                    value: _vibrationEnabled,
                    activeColor: Theme.of(context).primaryColor,
                    onChanged: _toggleVibration,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Section 2: Data Management
            _buildSectionHeader(context, 'إدارة البيانات والمحفوظات'),
            Card(
              elevation: 1.5,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: Column(
                children: [
                  ListTile(
                    leading:
                        const Icon(Icons.bookmark_remove, color: Colors.amber),
                    title: const Text(
                      'حذف العلامة المرجعية في القرآن',
                      style: TextStyle(
                          fontFamily: 'Amiri',
                          fontSize: 16,
                          fontWeight: FontWeight.bold),
                    ),
                    onTap: () async {
                      await quranProvider.clearBookmark();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('تم حذف العلامة المرجعية')),
                        );
                      }
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading:
                        const Icon(Icons.restart_alt, color: Colors.redAccent),
                    title: const Text(
                      'تصفير عداد التسبيح الحالي',
                      style: TextStyle(
                          fontFamily: 'Amiri',
                          fontSize: 16,
                          fontWeight: FontWeight.bold),
                    ),
                    onTap: () {
                      counterProvider.resetCounter();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('تم تصفير عداد التسبيح')),
                      );
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Section 3: Policies & Copyrights
            _buildSectionHeader(context, 'السياسات والحقوق المعتمَدة'),
            Card(
              elevation: 1.5,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(Icons.privacy_tip_outlined,
                        color: Theme.of(context).primaryColor),
                    title: const Text(
                      'سياسة الخصوصية والأمان',
                      style: TextStyle(
                          fontFamily: 'Amiri',
                          fontSize: 16,
                          fontWeight: FontWeight.bold),
                    ),
                    subtitle: const Text(
                      'التطبيق يعمل محلياً ولا يجمع بياناتك',
                      style: TextStyle(fontFamily: 'Amiri'),
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => _showPrivacyPolicyDialog(context),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: Icon(Icons.gavel_outlined,
                        color: Theme.of(context).primaryColor),
                    title: const Text(
                      'الحقوق والمصادر الشرعية',
                      style: TextStyle(
                          fontFamily: 'Amiri',
                          fontSize: 16,
                          fontWeight: FontWeight.bold),
                    ),
                    subtitle: const Text(
                      'المصحف العثماني وحصن المسلم',
                      style: TextStyle(fontFamily: 'Amiri'),
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => _showCopyrightsDialog(context),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Section 4: About & Sharing
            _buildSectionHeader(context, 'عن التطبيق'),
            Card(
              elevation: 1.5,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(Icons.share_outlined,
                        color: Theme.of(context).primaryColor),
                    title: const Text(
                      'مشاركة التطبيق مع الأهل والأصدقاء',
                      style: TextStyle(
                          fontFamily: 'Amiri',
                          fontSize: 16,
                          fontWeight: FontWeight.bold),
                    ),
                    subtitle: const Text(
                      'الدال على الخير كفاعله',
                      style: TextStyle(fontFamily: 'Amiri'),
                    ),
                    onTap: () => _showShareDialog(context),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: Icon(Icons.info_outline,
                        color: Theme.of(context).primaryColor),
                    title: const Text(
                      'معلومات التطبيق',
                      style: TextStyle(
                          fontFamily: 'Amiri',
                          fontSize: 16,
                          fontWeight: FontWeight.bold),
                    ),
                    subtitle: const Text(
                      'تطبيق إسلامي شامل مجاني بدون إعلانات',
                      style: TextStyle(fontFamily: 'Amiri'),
                    ),
                    onTap: () => _showAboutAppDialog(context),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            const Center(
              child: Text(
                'وَتَعَاوَنُوا عَلَى الْبِرِّ وَالتَّقْوَى',
                style: TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildThemeChoiceChip(
    BuildContext context, {
    required String title,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? Theme.of(context).primaryColor
              : (Theme.of(context).brightness == Brightness.dark
                  ? Colors.grey.shade800
                  : Colors.grey.shade200),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? Theme.of(context).primaryColor
                : Colors.transparent,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 22,
              color: isSelected
                  ? Colors.white
                  : (Theme.of(context).brightness == Brightness.dark
                      ? Colors.white70
                      : Colors.black87),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Amiri',
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected
                    ? Colors.white
                    : (Theme.of(context).brightness == Brightness.dark
                        ? Colors.white70
                        : Colors.black87),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(right: 4, bottom: 8),
      child: Text(
        title,
        style: TextStyle(
          fontFamily: 'Amiri',
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: isDark ? const Color(0xFFE89AB0) : const Color(0xFF6B1D2F),
        ),
      ),
    );
  }

  void _showPrivacyPolicyDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Row(
            children: [
              Icon(Icons.privacy_tip, color: Color(0xFF6B1D2F)),
              SizedBox(width: 8),
              Text(
                'سياسة الخصوصية',
                style:
                    TextStyle(fontFamily: 'Amiri', fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: const SingleChildScrollView(
            child: Text(
              '1. الخصوصية التامة: هذا التطبيق صُمم لخدمة المسلمين دون جمع أي بيانات شخصية أو معلومات عن موقعك الجغرافي.\n\n'
              '2. العمل بدون إنترنت: كافة البيانات والنصوص والأذكار والقرآن الكريم مخزنة محلياً بالكامل داخل جهازك.\n\n'
              '3. حفظ التفضيلات: يتم حفظ علامات القراءة وحجم الخط وإنجاز الأذكار على الذاكرة الداخلية لجهازك فقط، ولا يتم إرسال أي بيانات لأي خوادم خارجية.\n\n'
              '4. خالي من الإعلانات والتتبع: لا يحتوي التطبيق على أي برمجيات تتبع أو إعلانات تجارية.',
              style: TextStyle(fontFamily: 'Amiri', fontSize: 16, height: 1.8),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إغلاق',
                  style: TextStyle(fontFamily: 'Amiri', fontSize: 16)),
            ),
          ],
        );
      },
    );
  }

  void _showCopyrightsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Row(
            children: [
              Icon(Icons.gavel, color: Color(0xFF6B1D2F)),
              SizedBox(width: 8),
              Text(
                'الحقوق والمصادر',
                style:
                    TextStyle(fontFamily: 'Amiri', fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: const SingleChildScrollView(
            child: Text(
              '• القرآن الكريم: يعتمد التطبيق نص المصحف العثماني المعتمد المطابق لمصحف المدينة النبوية الصادر عن مجمع الملك فهد لطباعة المصحف الشريف.\n\n'
              '• الخط العربي: تم استخدام خط "الأميري" (Amiri Font) الأصيل المخصص لنصوص القرآن الكريم وخط "Othmani".\n\n'
              '• الأذكار والأدعية: مستخرجة وموثقة من كتب السنة المطهرة مثل صحيح البخاري، صحيح مسلم، وحصن المسلم.\n\n'
              '• حقوق الاستخدام: هذا التطبيق وقف لله تعالى وم متاح مجاناً لكافة المسلمين.',
              style: TextStyle(fontFamily: 'Amiri', fontSize: 16, height: 1.8),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إغلاق',
                  style: TextStyle(fontFamily: 'Amiri', fontSize: 16)),
            ),
          ],
        );
      },
    );
  }

  void _showShareDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text(
            'مشاركة التطبيق',
            textAlign: TextAlign.center,
            style: TextStyle(fontFamily: 'Amiri', fontWeight: FontWeight.bold),
          ),
          content: const Text(
            'قال رسول الله ﷺ: "مَنْ دَلَّ عَلَى خَيْرٍ فَلَهُ مِثْلُ أَجْرِ فَاعِلِهِ".\n\n'
            'شارك تطبيق المسلم الذكي مع الأهل والأصدقاء ليكون لك صدقة جارية.',
            textAlign: TextAlign.center,
            style: TextStyle(fontFamily: 'Amiri', fontSize: 16, height: 1.7),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('تم',
                  style: TextStyle(fontFamily: 'Amiri', fontSize: 16)),
            ),
          ],
        );
      },
    );
  }

  void _showAboutAppDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'المسلم الذكي',
      applicationVersion: '1.0.0+1',
      applicationIcon:
          const Icon(Icons.mosque, size: 40, color: Color(0xFF6B1D2F)),
      children: [
        const SizedBox(height: 12),
        const Text(
          'تطوير وإعداد: م. محمد خليفة\n\n'
          'تطبيق إسلامي متكامل يشمل القرآن الكريم كاملاً برسم المصحف العثماني (604 صفحة)، أذكار الصباح والمساء والمسبحة الإلكترونية الذكية.\n\nنسأل الله أن يتقبل منا ومنكم صالح الأعمال.',
          style: TextStyle(fontFamily: 'Amiri', fontSize: 15, height: 1.7),
        ),
      ],
    );
  }
}
