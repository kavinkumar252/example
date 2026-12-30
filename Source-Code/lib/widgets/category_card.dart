import 'package:flutter/material.dart';
import '../models/word_entry.dart';

IconData categoryIcon(WordCategory category) {
  switch (category) {
    case WordCategory.everyday:
      return Icons.wb_sunny_outlined;
    case WordCategory.tricky:
      return Icons.psychology_outlined;
    case WordCategory.academic:
      return Icons.school_outlined;
    case WordCategory.business:
      return Icons.work_outline_rounded;
    case WordCategory.science:
      return Icons.science_outlined;
    case WordCategory.literature:
      return Icons.menu_book_outlined;
  }
}

Color categoryAccent(WordCategory category, bool isDark) {
  switch (category) {
    case WordCategory.everyday:
      return isDark ? const Color(0xFF4AC0AD) : const Color(0xFF1A7F72);
    case WordCategory.tricky:
      return isDark ? const Color(0xFFF09A5E) : const Color(0xFFD97736);
    case WordCategory.academic:
      return isDark ? const Color(0xFF8396DE) : const Color(0xFF475B9E);
    case WordCategory.business:
      return isDark ? const Color(0xFF7CB7CE) : const Color(0xFF2B6B84);
    case WordCategory.science:
      return isDark ? const Color(0xFF6BC79C) : const Color(0xFF227A54);
    case WordCategory.literature:
      return isDark ? const Color(0xFFC98B9E) : const Color(0xFF8F4961);
  }
}

class CategoryCard extends StatelessWidget {
  final WordCategory category;
  final int totalWords;
  final int masteredWords;
  final VoidCallback onTap;

  const CategoryCard({
    super.key,
    required this.category,
    required this.totalWords,
    required this.masteredWords,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = categoryAccent(category, isDark);
    final ratio = totalWords == 0 ? 0.0 : masteredWords / totalWords;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: isDark ? 0.2 : 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(categoryIcon(category), color: accent, size: 22),
                  ),
                  Text(
                    '$masteredWords/$totalWords',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurfaceVariant,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Text(
                category.label,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                category.subtitle,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 11.5,
                    ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: ratio,
                  minHeight: 5,
                  backgroundColor: accent.withValues(alpha: 0.16),
                  valueColor: AlwaysStoppedAnimation<Color>(accent),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
