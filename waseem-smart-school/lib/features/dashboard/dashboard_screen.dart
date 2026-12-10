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
  String selectedGrade = 'التاسع';

  static const titles = ['الرئيسية', 'المكتبة المدرسية', 'المعلم الذكي', 'الإعدادات'];
  static const icons = [
    Icons.home_rounded,
    Icons.menu_book_rounded,
    Icons.auto_awesome,
    Icons.settings_rounded,
  ];

  void _openTab(int index) => setState(() => selectedIndex = index);

  void _openLibraryFor(String grade) {
    setState(() {
      selectedGrade = grade;
      selectedIndex = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 760;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Row(
            children: [
              const Icon(Icons.school_rounded, color: AppTheme.gold),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  'مدرسة وسيم الذكية · ${titles[selectedIndex]}',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        body: Row(
          children: [
            if (wide)
              NavigationRail(
                selectedIndex: selectedIndex,
                onDestinationSelected: _openTab,
                labelType: NavigationRailLabelType.all,
                destinations: [
                  for (var i = 0; i < titles.length; i++)
                    NavigationRailDestination(
                      icon: Icon(icons[i]),
                      label: Text(titles[i]),
                    ),
                ],
              ),
            Expanded(
              child: IndexedStack(
                index: selectedIndex,
                children: [
                  _HomeContent(
                    onSelectGrade: _openLibraryFor,
                    onOpenLibrary: () => _openTab(1),
                    onOpenTutor: () => _openTab(2),
                    onOpenSettings: () => _openTab(3),
                  ),
                  LibraryScreen(initialGrade: selectedGrade),
                  const TutorScreen(),
                  const SettingsScreen(),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: wide
            ? null
            : NavigationBar(
                selectedIndex: selectedIndex,
                onDestinationSelected: _openTab,
                destinations: [
                  for (var i = 0; i < titles.length; i++)
                    NavigationDestination(
                      icon: Icon(icons[i]),
                      label: titles[i],
                    ),
                ],
              ),
      ),
    );
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent({
    required this.onSelectGrade,
    required this.onOpenLibrary,
    required this.onOpenTutor,
    required this.onOpenSettings,
  });

  final ValueChanged<String> onSelectGrade;
  final VoidCallback onOpenLibrary;
  final VoidCallback onOpenTutor;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final grades = [
      ('الثالث', 'المرحلة الأساسية', Icons.looks_3_rounded),
      ('السادس', 'المرحلة الأساسية', Icons.looks_6_rounded),
      ('التاسع', 'شهادة التعليم الأساسي', Icons.school_rounded),
      ('الحادي عشر العلمي', 'الفرع العلمي', Icons.science_rounded),
    ];

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Card(
          color: AppTheme.navy,
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'نتعلم · نفهم · نتفوق',
                  style: TextStyle(
                    color: AppTheme.gold,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'أهلاً بك في مدرستك الذكية',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'اختر صفك لعرض المواد والكتب المتاحة.',
                  style: TextStyle(color: Colors.white.withValues(alpha: .88)),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        const Text('الصفوف الدراسية', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, constraints) {
            final count = constraints.maxWidth > 850
                ? 4
                : constraints.maxWidth > 480
                    ? 2
                    : 1;
            return GridView.count(
              crossAxisCount: count,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: count == 1 ? 3.1 : 1.8,
              children: [
                for (final grade in grades)
                  _GradeCard(
                    title: 'الصف ${grade.$1}',
                    subtitle: grade.$2,
                    icon: grade.$3,
                    onTap: () => onSelectGrade(grade.$1),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 20),
        const Text('اختصارات سريعة', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        _ActionCard(
          icon: Icons.menu_book_rounded,
          title: 'المكتبة المدرسية',
          subtitle: 'اختر الصف والمادة وتصفح الكتب المتاحة.',
          onTap: onOpenLibrary,
        ),
        _ActionCard(
          icon: Icons.auto_awesome,
          title: 'المعلم الذكي',
          subtitle: 'افتح شاشة طرح الأسئلة والتواصل مع المعلم.',
          onTap: onOpenTutor,
        ),
        _ActionCard(
          icon: Icons.record_voice_over,
          title: 'اختيار صوت المدرس',
          subtitle: 'إعداد صوت القراءة العربية على هذا الجهاز.',
          onTap: onOpenSettings,
        ),
        const SizedBox(height: 12),
        const Text(
          'ملاحظة: محتوى الكتب والشرح المرتبط بصفحات المنهاج سيظهر بعد إضافة ملفات الكتب وربط خدمة المعلم.',
          style: TextStyle(color: Colors.black54, fontSize: 12),
        ),
      ],
    );
  }
}

class _GradeCard extends StatelessWidget {
  const _GradeCard({required this.title, required this.subtitle, required this.icon, required this.onTap});
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Row(
              children: [
                Icon(icon, color: AppTheme.navy, size: 30),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.navy)),
                      Text(subtitle, style: const TextStyle(color: Colors.black54, fontSize: 12)),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios_rounded, size: 15),
              ],
            ),
          ),
        ),
      );
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({required this.icon, required this.title, required this.subtitle, required this.onTap});
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
        child: ListTile(
          onTap: onTap,
          leading: Icon(icon, color: AppTheme.navy, size: 30),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(subtitle),
          trailing: const Icon(Icons.chevron_left),
        ),
      );
}
