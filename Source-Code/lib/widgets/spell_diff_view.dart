import 'package:flutter/material.dart';
import '../models/practice_models.dart';
import '../theme/app_theme.dart';

class SpellDiffView extends StatelessWidget {
  final List<DiffChar> diff;

  const SpellDiffView({super.key, required this.diff});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final matchColor =
        isDark ? SpelloraColors.successDark : SpelloraColors.success;
    final errorColor =
        isDark ? SpelloraColors.dangerDark : SpelloraColors.danger;
    final missingBg = isDark
        ? SpelloraColors.accentAmberDark.withValues(alpha: 0.2)
        : SpelloraColors.accentAmber.withValues(alpha: 0.14);
    final missingFg =
        isDark ? SpelloraColors.accentAmberDark : SpelloraColors.accentAmber;

    return Wrap(
      spacing: 5,
      runSpacing: 6,
      alignment: WrapAlignment.center,
      children: diff.map((item) {
        Color bg;
        Color fg;
        TextDecoration? decoration;

        switch (item.status) {
          case DiffStatus.match:
            bg = matchColor.withValues(alpha: isDark ? 0.22 : 0.13);
            fg = matchColor;
            decoration = null;
            break;
          case DiffStatus.missing:
            bg = missingBg;
            fg = missingFg;
            decoration = null;
            break;
          case DiffStatus.wrong:
          case DiffStatus.extra:
            bg = errorColor.withValues(alpha: isDark ? 0.22 : 0.13);
            fg = errorColor;
            decoration = TextDecoration.lineThrough;
            break;
        }

        return Container(
          constraints: const BoxConstraints(minWidth: 28, minHeight: 34),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: fg.withValues(alpha: 0.35),
              width: 1,
            ),
          ),
          child: Text(
            item.char == ' ' ? '␣' : item.char.toUpperCase(),
            style: TextStyle(
              color: fg,
              fontSize: 16,
              fontWeight: FontWeight.w800,
              decoration: decoration,
              decorationThickness: 2.2,
            ),
          ),
        );
      }).toList(),
    );
  }
}

class DiffLegend extends StatelessWidget {
  const DiffLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final match = isDark ? SpelloraColors.successDark : SpelloraColors.success;
    final missing =
        isDark ? SpelloraColors.accentAmberDark : SpelloraColors.accentAmber;
    final extra = isDark ? SpelloraColors.dangerDark : SpelloraColors.danger;

    Widget dot(Color color, String label) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12),
          ),
        ],
      );
    }

    return Wrap(
      spacing: 14,
      runSpacing: 4,
      alignment: WrapAlignment.center,
      children: [
        dot(match, 'Correct'),
        dot(missing, 'Missing'),
        dot(extra, 'Extra / wrong'),
      ],
    );
  }
}
