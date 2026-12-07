import 'package:flutter/material.dart';

import 'package:formula_hub/models/formula.dart';

import '../theme/app_colors.dart';
import '../services/bookmark_service.dart';

import 'package:flutter_math_fork/flutter_math.dart';

class FormulaCard extends StatefulWidget {
  final Formula formula;
  final int sequence;

  final String subject;
  final int chapterNumber;

  final VoidCallback onTap;

  final VoidCallback? onBookmarkChanged;

  const FormulaCard({
    super.key,
    required this.formula,
    required this.sequence,
    required this.subject,
    required this.chapterNumber,
    required this.onTap,
    this.onBookmarkChanged,
  });

  @override
  State<FormulaCard> createState() => _FormulaCardState();
}

class _FormulaCardState extends State<FormulaCard> {
  bool isBookmarked = false;

  @override
  void initState() {
    super.initState();

    BookmarkService.changes.addListener(_reloadBookmark);
    loadBookmark();
  }

  void _reloadBookmark() {
    loadBookmark();
  }

  @override
  void dispose() {
    BookmarkService.changes.removeListener(_reloadBookmark);
    super.dispose();
  }

  Future<void> loadBookmark() async {
    final result = await BookmarkService.isBookmarked(
      subject: widget.subject,
      chapterNumber: widget.chapterNumber,
      formulaName: widget.formula.name,
    );

    if (mounted) {
      setState(() {
        isBookmarked = result;
      });
    }
  }

  Future<void> toggleBookmark() async {
    await BookmarkService.toggleBookmark(
      subject: widget.subject,
      chapterNumber: widget.chapterNumber,
      formulaName: widget.formula.name,
    );

    if (mounted) {
      setState(() {
        isBookmarked = !isBookmarked;
      });

      widget.onBookmarkChanged?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.10)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.08),
            offset: const Offset(0, 5),
            blurRadius: 16,
          ),
        ],
      ),
      margin: const EdgeInsets.fromLTRB(16, 9, 16, 7),

      child: Material(
        borderRadius: BorderRadius.circular(18),
        color: Colors.transparent,
        child: InkWell(
          splashColor: AppColors.splashColorlor,
          borderRadius: BorderRadius.circular(18),
          onTap: widget.onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            child: Row(
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.formula.specialCases.isNotEmpty) ...[
                      const Tooltip(
                        message: 'This formula has key information',
                        child: Icon(
                          Icons.info_outline_rounded,
                          color: AppColors.specialCase,
                          size: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                    ],
                    Container(
                      width: 38,
                      height: 38,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.09),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Text(
                        '${widget.sequence}',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.formula.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.text,
                          fontWeight: FontWeight.w700,
                          fontSize: 14.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      SizedBox(
                        width: double.infinity,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Math.tex(
                            widget.formula.expression,
                            textStyle: TextStyle(color: AppColors.subtitle),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.07),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    tooltip: isBookmarked ? 'Remove bookmark' : 'Add bookmark',
                    onPressed: toggleBookmark,
                    icon: Icon(
                      isBookmarked
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      color: AppColors.primary,
                    ),
                    iconSize: 20,
                    padding: EdgeInsets.zero,
                    splashRadius: 20,
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 16,
                  color: AppColors.subtitle,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
