import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../config/library_config.dart';
import '../data/sample_data.dart';
import '../models/app_models.dart';

class TeachersTab extends StatefulWidget {
  const TeachersTab({super.key});

  @override
  State<TeachersTab> createState() => _TeachersTabState();
}

class _TeachersTabState extends State<TeachersTab> {
  String _selectedSubject = 'الكل';

  List<Teacher> get _filteredTeachers {
    if (_selectedSubject == 'الكل') return SampleData.teachers;
    return SampleData.teachers
        .where((t) => t.subject == _selectedSubject)
        .toList();
  }

  Future<void> _openWhatsApp(BuildContext context, Teacher teacher) async {
    final msg = Uri.encodeComponent(
      'السلام عليكم ${teacher.name}، أنا طالب من تطبيق مكتبة مترو وكنت حابب أستفسر عن مواعيد ${teacher.subject}.',
    );
    final url = Uri.parse('https://wa.me/${teacher.whatsappNumber}?text=$msg');
    final launched = await launchUrl(url, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تعذّر فتح واتساب. تأكد من تثبيت التطبيق على جهازك.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final teachers = _filteredTeachers;

    return Column(
      children: [
        const SizedBox(height: 10),
        SizedBox(
          height: 42,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: SampleData.subjects.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, index) {
              final subject = SampleData.subjects[index];
              final selected = subject == _selectedSubject;
              return ChoiceChip(
                label: Text(subject),
                selected: selected,
                backgroundColor: LibraryConfig.oliveSurface,
                selectedColor: LibraryConfig.orangeAccent,
                side: BorderSide(
                  color: selected
                      ? LibraryConfig.orangeAccent
                      : LibraryConfig.oliveBorder,
                ),
                labelStyle: TextStyle(
                  color: selected
                      ? LibraryConfig.pureWhite
                      : LibraryConfig.warmBeige,
                  fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                  fontSize: 12.5,
                ),
                onSelected: (_) => setState(() => _selectedSubject = subject),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            itemCount: teachers.length,
            itemBuilder: (ctx, index) {
              final teacher = teachers[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: LibraryConfig.warmBeige,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(36),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: LibraryConfig.olivePrimary,
                          child: Text(
                            teacher.subject.characters.first,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: LibraryConfig.warmBeige,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                teacher.name,
                                style: const TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.bold,
                                  color: LibraryConfig.textDark,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${teacher.subject} • ${teacher.grade}',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: LibraryConfig.olivePrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(
                          Icons.schedule_rounded,
                          size: 17,
                          color: LibraryConfig.olivePrimary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'المواعيد: ${teacher.schedule}',
                            style: const TextStyle(
                              fontSize: 13,
                              color: LibraryConfig.textDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 17,
                          color: LibraryConfig.olivePrimary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'المكان: ${teacher.center}',
                            style: const TextStyle(
                              fontSize: 13,
                              color: LibraryConfig.textDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () => _openWhatsApp(ctx, teacher),
                        icon: const Icon(Icons.chat_rounded, size: 18),
                        label: const Text('تواصل واتساب مباشر'),
                        style: FilledButton.styleFrom(
                          backgroundColor: LibraryConfig.orangeAccent,
                          foregroundColor: LibraryConfig.pureWhite,
                          padding: const EdgeInsets.symmetric(vertical: 11),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
