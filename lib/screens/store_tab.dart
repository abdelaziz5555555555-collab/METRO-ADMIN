import 'package:flutter/material.dart';
import '../config/library_config.dart';
import '../data/sample_data.dart';
import '../models/app_models.dart';

class StoreTab extends StatefulWidget {
  final void Function(StudyNote note) onAddToCart;

  const StoreTab({super.key, required this.onAddToCart});

  @override
  State<StoreTab> createState() => _StoreTabState();
}

class _StoreTabState extends State<StoreTab> {
  String _selectedGrade = 'الكل';
  String _selectedSubject = 'الكل';
  String _searchQuery = '';

  List<StudyNote> get _filteredNotes {
    return SampleData.notes.where((note) {
      final matchesGrade =
          _selectedGrade == 'الكل' || note.grade == _selectedGrade;
      final matchesSubject =
          _selectedSubject == 'الكل' || note.subject == _selectedSubject;
      final q = _searchQuery.trim().toLowerCase();
      final matchesSearch = q.isEmpty ||
          note.title.toLowerCase().contains(q) ||
          note.teacherName.toLowerCase().contains(q) ||
          note.subject.toLowerCase().contains(q);
      return matchesGrade && matchesSubject && matchesSearch;
    }).toList();
  }

  void _showNoteDetails(BuildContext context, StudyNote note) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: LibraryConfig.warmBeige,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: LibraryConfig.olivePrimary.withAlpha(80),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  _BadgeChip(label: note.subject, color: LibraryConfig.olivePrimary),
                  _BadgeChip(label: note.grade, color: LibraryConfig.orangeAccent),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                note.title,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: LibraryConfig.textDark,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'المدرس: ${note.teacherName}',
                style: const TextStyle(fontSize: 14, color: LibraryConfig.textMuted),
              ),
              const SizedBox(height: 4),
              Text(
                'المواصفات: ${note.pagesInfo}',
                style: const TextStyle(fontSize: 13, color: LibraryConfig.textMuted),
              ),
              const SizedBox(height: 14),
              Text(
                note.description,
                style: const TextStyle(
                  fontSize: 14.5,
                  height: 1.5,
                  color: LibraryConfig.textDark,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'السعر',
                        style: TextStyle(fontSize: 12, color: LibraryConfig.textMuted),
                      ),
                      Text(
                        '${note.price.toStringAsFixed(0)} ج.م',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: LibraryConfig.orangeAccent,
                        ),
                      ),
                    ],
                  ),
                  FilledButton.icon(
                    onPressed: () {
                      widget.onAddToCart(note);
                      Navigator.pop(ctx);
                    },
                    icon: const Icon(Icons.add_shopping_cart_rounded),
                    label: const Text('أضف لسلة الحجز'),
                    style: FilledButton.styleFrom(
                      backgroundColor: LibraryConfig.orangeAccent,
                      foregroundColor: LibraryConfig.pureWhite,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final notes = _filteredNotes;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            style: const TextStyle(color: LibraryConfig.textDark),
            decoration: InputDecoration(
              hintText: 'ابحث باسم المذكرة، المادة، أو المدرس...',
              hintStyle: const TextStyle(color: LibraryConfig.textMuted),
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: LibraryConfig.olivePrimary,
              ),
              filled: true,
              fillColor: LibraryConfig.pureWhite,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
            onChanged: (value) => setState(() => _searchQuery = value),
          ),
        ),
        SizedBox(
          height: 44,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: SampleData.grades.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, index) {
              final grade = SampleData.grades[index];
              final selected = grade == _selectedGrade;
              return ChoiceChip(
                label: Text(grade),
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
                onSelected: (_) => setState(() => _selectedGrade = grade),
              );
            },
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 40,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: SampleData.subjects.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, index) {
              final subject = SampleData.subjects[index];
              final selected = subject == _selectedSubject;
              return FilterChip(
                label: Text(subject),
                selected: selected,
                backgroundColor: LibraryConfig.oliveDark,
                selectedColor: LibraryConfig.warmBeige,
                checkmarkColor: LibraryConfig.olivePrimary,
                side: const BorderSide(color: LibraryConfig.oliveBorder),
                labelStyle: TextStyle(
                  color: selected
                      ? LibraryConfig.oliveDark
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
          child: notes.isEmpty
              ? const Center(
                  child: Text(
                    'مفيش مذكرات مطابقة للبحث دلوقتي.',
                    style: TextStyle(
                      fontSize: 15,
                      color: LibraryConfig.warmBeige,
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
                  itemCount: notes.length,
                  itemBuilder: (ctx, index) {
                    final note = notes[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: LibraryConfig.warmBeige,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(40),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => _showNoteDetails(ctx, note),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 64,
                                height: 78,
                                decoration: BoxDecoration(
                                  color: LibraryConfig.olivePrimary,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.menu_book_rounded,
                                      color: LibraryConfig.warmBeige,
                                      size: 28,
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      'مذكرة',
                                      style: TextStyle(
                                        color: LibraryConfig.warmBeige,
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        _BadgeChip(
                                          label: note.subject,
                                          color: LibraryConfig.olivePrimary,
                                        ),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            note.grade,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 11.5,
                                              color: LibraryConfig.textMuted,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      note.title,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        color: LibraryConfig.textDark,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      note.teacherName,
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        color: LibraryConfig.textMuted,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          '${note.price.toStringAsFixed(0)} ج.م',
                                          style: const TextStyle(
                                            fontSize: 17,
                                            fontWeight: FontWeight.bold,
                                            color: LibraryConfig.oliveDark,
                                          ),
                                        ),
                                        FilledButton.icon(
                                          onPressed: () =>
                                              widget.onAddToCart(note),
                                          icon: const Icon(
                                            Icons.add_shopping_cart_rounded,
                                            size: 17,
                                          ),
                                          label: const Text('احجز'),
                                          style: FilledButton.styleFrom(
                                            backgroundColor:
                                                LibraryConfig.orangeAccent,
                                            foregroundColor:
                                                LibraryConfig.pureWhite,
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 14,
                                              vertical: 8,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _BadgeChip extends StatelessWidget {
  final String label;
  final Color color;

  const _BadgeChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withAlpha(26),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}
