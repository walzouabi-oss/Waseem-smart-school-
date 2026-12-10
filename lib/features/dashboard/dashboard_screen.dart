import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../library/library_screen.dart';
import '../tutor/tutor_screen.dart';
import '../settings/settings_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int selectedIndex = 0;
  final pages = const [
    _HomeContent(),
    LibraryScreen(),
    TutorScreen(),
    SettingsScreen(),
  ];
  final titles = const ['الرئيسية', 'المكتبة المدرسية', 'المعلم الذكي', 'الإعدادات'];
  final icons = const [Icons.home_rounded, Icons.menu_book_rounded, Icons.auto_awesome, Icons.settings_rounded];

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 760;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Row(children: [
            const Icon(Icons.school_rounded, color: AppTheme.gold),
            const SizedBox(width: 10),
            Text('مدرسة وسيم الذكية · ${titles[selectedIndex]}'),
          ]),
        ),
        body: Row(children: [
          if (wide)
            NavigationRail(
              selectedIndex: selectedIndex,
              onDestinationSelected: (i) => setState(() => selectedIndex = i),
              labelType: NavigationRailLabelType.all,
              destinations: [
                for (var i = 0; i < titles.length; i++)
                  NavigationRailDestination(icon: Icon(icons[i]), label: Text(titles[i])),
              ],
            ),
          Expanded(child: pages[selectedIndex]),
        ]),
        bottomNavigationBar: wide ? null : NavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected: (i) => setState(() => selectedIndex = i),
          destinations: [
            for (var i = 0; i < titles.length; i++)
              NavigationDestination(icon: Icon(icons[i]), label: titles[i]),
          ],
        ),
      ),
    );
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent();

  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.all(20), children: [
      Card(
        color: AppTheme.navy,
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('نتعلم · نفهم · نتفوق', style: TextStyle(color: AppTheme.gold, fontSize: 17, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            const Text('أهلاً بك في مدرستك الذكية', style: TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('اختر صفك وابدأ رحلتك التعليمية.', style: TextStyle(color: Colors.white.withValues(alpha: .85))),
          ]),
        ),
      ),
      const SizedBox(height: 18),
      const Text('الصفوف الدراسية', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      const SizedBox(height: 10),
      LayoutBuilder(builder: (context, constraints) {
        final count = constraints.maxWidth > 850 ? 4 : constraints.maxWidth > 480 ? 2 : 1;
        return GridView.count(
          crossAxisCount: count,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 2.2,
          children: const [
            _GradeCard(title: 'الصف الثالث', subtitle: 'المرحلة الأساسية'),
            _GradeCard(title: 'الصف السادس', subtitle: 'المرحلة الأساسية'),
            _GradeCard(title: 'الصف التاسع', subtitle: 'شهادة التعليم الأساسي'),
            _GradeCard(title: 'الصف الحادي عشر', subtitle: 'الفرع العلمي'),
          ],
        );
      }),
      const SizedBox(height: 18),
      const Text('اختصارات سريعة', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      const SizedBox(height: 10),
      const _QuickAction(icon: Icons.menu_book, title: 'تابع شرح الكتاب صفحة بصفحة', subtitle: 'تحتاج إلى إضافة نسخ الكتب المعتمدة قبل تفعيل الشرح المطابق للمنهاج.'),
      const _QuickAction(icon: Icons.quiz_outlined, title: 'اختبر معلوماتك', subtitle: 'قسم الاختبارات قيد التجهيز.'),
    ]);
  }
}

class _GradeCard extends StatelessWidget {
  const _GradeCard({required this.title, required this.subtitle});
  final String title;
  final String subtitle;
  @override
  Widget build(BuildContext context) => Card(child: Padding(
    padding: const EdgeInsets.all(15),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
      Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: AppTheme.navy)),
      Text(subtitle, style: const TextStyle(color: Colors.black54, fontSize: 12)),
    ]),
  ));
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({required this.icon, required this.title, required this.subtitle});
  final IconData icon;
  final String title;
  final String subtitle;
  @override
  Widget build(BuildContext context) => Card(child: ListTile(
    leading: Icon(icon, color: AppTheme.navy, size: 30),
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
    subtitle: Text(subtitle),
  ));
}
