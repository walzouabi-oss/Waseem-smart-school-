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
  String? selectedGrade;

  final titles = const ['الرئيسية', 'المكتبة المدرسية', 'المعلم الذكي', 'الإعدادات'];
  final icons = const [
    Icons.home_rounded,
    Icons.menu_book_rounded,
    Icons.auto_awesome,
    Icons.settings_rounded
  ];

  void openGrade(String grade) {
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
                _HomeContent(onGradeSelected: openGrade),
                LibraryScreen(
                  selectedGrade: selectedGrade,
                  onGradeChanged: (grade) =>
                      setState(() => selectedGrade = grade),
                  onBackToGrades: () =>
                      setState(() => selectedGrade = null),
                ),
                const TutorScreen(),
                const SettingsScreen(),
              ],
            ),
          ),
        ]),
        bottomNavigationBar: wide
            ? null
            : NavigationBar(
                selectedIndex: selectedIndex,
                onDestinationSelected: (i) =>
                    setState(() => selectedIndex = i),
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
  const _HomeContent({required this.onGradeSelected});

  final ValueChanged<String> onGradeSelected;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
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
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'اختر صفك وابدأ رحلتك التعليمية.',
                  style: TextStyle(color: Colors.white.withValues(alpha: .85)),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'الصفوف الدراسية',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, constraints) {
            final count = constraints.maxWidth > 850
                ? 4
                : constraints.maxWidth > 480
                    ? 2
                    : 1;

            final grades = [
              ('الصف الثالث', 'المرحلة الأساسية'),
              ('الصف السادس', 'المرحلة الأساسية'),
              ('الصف التاسع', 'شهادة التعليم الأساسي'),
              ('الصف الحادي عشر العلمي', 'الفرع العلمي'),
            ];

            return GridView.count(
              crossAxisCount: count,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 2.2,
              children: [
                for (final grade in grades)
                  InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => onGradeSelected(grade.$1),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(15),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              grade.$1,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 17,
                                color: AppTheme.navy,
                              ),
                            ),
                            Text(
                              grade.$2,
                              style: const TextStyle(
                                color: Colors.black54,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 5),
                            const Text(
                              'اضغط للدخول',
                              style: TextStyle(color: AppTheme.navy),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 18),
        const Text(
          'اختصارات سريعة',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        const Card(
          child: ListTile(
            leading: Icon(Icons.menu_book, color: AppTheme.navy, size: 30),
            title: Text('شرح الكتاب صفحة بصفحة'),
            subtitle: Text('ستتم إضافة الكتب المعتمدة لتفعيل الشرح.'),
          ),
        ),
        const Card(
          child: ListTile(
            leading: Icon(Icons.quiz_outlined, color: AppTheme.navy, size: 30),
            title: Text('اختبر معلوماتك'),
            subtitle: Text('قسم الاختبارات قيد التجهيز.'),
          ),
        ),
      ],
    );
  }
}
