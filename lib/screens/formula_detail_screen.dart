import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_math_fork/flutter_math.dart';

import '../models/formula.dart';
import '../services/bookmark_service.dart';
import '../services/mixed_text_refiner.dart';
import '../theme/app_colors.dart';

class FormulaDetailScreen extends StatefulWidget {
  final Formula formula;
  final String? subject;
  final int? chapterNumber;
  final String? chapterName;

  const FormulaDetailScreen({
    super.key,
    required this.formula,
    this.subject,
    this.chapterNumber,
    this.chapterName,
  });

  @override
  State<FormulaDetailScreen> createState() => _FormulaDetailScreenState();
}

class _FormulaDetailScreenState extends State<FormulaDetailScreen> {
  final Set<int> _formulaPointers = {};
  bool _isBookmarked = false;

  bool get _canBookmark =>
      widget.subject != null && widget.chapterNumber != null;

  String? get _subtitle {
    final parts = <String>[];
    if (widget.subject != null && widget.subject!.isNotEmpty) {
      parts.add(widget.subject!);
    }
    if (widget.chapterNumber != null) {
      final chapter = widget.chapterName == null || widget.chapterName!.isEmpty
          ? 'Chapter ${widget.chapterNumber}'
          : 'Ch ${widget.chapterNumber} · ${widget.chapterName}';
      parts.add(chapter);
    }
    if (parts.isEmpty) return null;
    return parts.join('  •  ');
  }

  @override
  void initState() {
    super.initState();
    BookmarkService.changes.addListener(_reloadBookmark);
    _loadBookmark();
  }

  @override
  void dispose() {
    BookmarkService.changes.removeListener(_reloadBookmark);
    super.dispose();
  }

  void _reloadBookmark() {
    _loadBookmark();
  }

  Future<void> _loadBookmark() async {
    if (!_canBookmark) return;
    final result = await BookmarkService.isBookmarked(
      subject: widget.subject!,
      chapterNumber: widget.chapterNumber!,
      formulaName: widget.formula.name,
    );
    if (mounted) {
      setState(() => _isBookmarked = result);
    }
  }

  Future<void> _toggleBookmark() async {
    if (!_canBookmark) return;
    await BookmarkService.toggleBookmark(
      subject: widget.subject!,
      chapterNumber: widget.chapterNumber!,
      formulaName: widget.formula.name,
    );
    if (mounted) {
      setState(() => _isBookmarked = !_isBookmarked);
    }
  }

  void _onFormulaPointerDown(PointerDownEvent event) {
    if (_formulaPointers.add(event.pointer)) {
      setState(() {});
    }
  }

  void _onFormulaPointerEnd(PointerEvent event) {
    if (_formulaPointers.remove(event.pointer)) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final formula = widget.formula;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: const Color(0xFFF4F7FB),
        body: ListView(
          padding: EdgeInsets.zero,
          physics: _formulaPointers.isEmpty
              ? const BouncingScrollPhysics()
              : const NeverScrollableScrollPhysics(),
          children: [
            _DetailHeader(
              title: formula.name,
              subtitle: _subtitle,
              isBookmarked: _isBookmarked,
              showBookmark: _canBookmark,
              hasSpecialCases: formula.specialCases.isNotEmpty,
              onBack: () => Navigator.of(context).maybePop(),
              onBookmark: _toggleBookmark,
            ),
            Transform.translate(
              offset: const Offset(0, -36),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ExpressionCard(
                    expression: formula.expression,
                    onPointerDown: _onFormulaPointerDown,
                    onPointerUp: _onFormulaPointerEnd,
                    onPointerCancel: _onFormulaPointerEnd,
                  ),
                  const SizedBox(height: 10),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 28),
                    child: Row(
                      children: [
                        Icon(Icons.pinch, size: 16, color: AppColors.subtitle),
                        SizedBox(width: 6),
                        Text(
                          'Pinch to zoom the expression',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: AppColors.subtitle,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  _SectionHeading(icon: Icons.tune_rounded, title: 'Where'),
                  const SizedBox(height: 12),
                  ...formula.variables.entries.map(
                    (entry) => _VariableCard(
                      symbol: entry.key,
                      description: entry.value,
                    ),
                  ),
                  if (formula.specialCases.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _SectionHeading(
                      icon: Icons.info_outline_rounded,
                      title: 'Key Information/ Special Case',
                    ),
                    const SizedBox(height: 12),
                    _SpecialCasesCard(cases: formula.specialCases),
                  ],
                  const SizedBox(height: 16),
                  _SectionHeading(
                    icon: Icons.straighten_rounded,
                    title: 'SI unit',
                  ),
                  const SizedBox(height: 12),
                  _SiUnitCard(unit: formula.siUnit),
                  const SizedBox(height: 48),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool isBookmarked;
  final bool showBookmark;
  final bool hasSpecialCases;
  final VoidCallback onBack;
  final VoidCallback onBookmark;

  const _DetailHeader({
    required this.title,
    required this.subtitle,
    required this.isBookmarked,
    required this.showBookmark,
    required this.hasSpecialCases,
    required this.onBack,
    required this.onBookmark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1565C0), Color(0xFF0D47A1), Color(0xFF0277BD)],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -40,
            right: -30,
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
          ),
          Positioned(
            bottom: 20,
            left: -50,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.06),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(6, 4, 6, 52),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: onBack,
                        icon: const Icon(Icons.arrow_back_rounded),
                        color: Colors.white,
                      ),
                      const Spacer(),
                      if (showBookmark)
                        IconButton(
                          onPressed: onBookmark,
                          icon: Icon(
                            isBookmarked
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_border_rounded,
                          ),
                          color: Colors.white,
                        ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                'FORMULA',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 1.4,
                                ),
                              ),
                            ),
                            if (hasSpecialCases) ...[
                              const SizedBox(width: 8),
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.specialCaseBackground,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.info_outline_rounded,
                                        color: AppColors.specialCase,
                                        size: 16,
                                      ),
                                      const SizedBox(width: 5),
                                      const Expanded(
                                        child: Text(
                                          'This formula has key information',
                                          style: TextStyle(
                                            color: AppColors.specialCase,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            height: 1.25,
                          ),
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            subtitle!,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.78),
                              fontSize: 13.5,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExpressionCard extends StatelessWidget {
  final String expression;
  final PointerDownEventListener onPointerDown;
  final PointerUpEventListener onPointerUp;
  final PointerCancelEventListener onPointerCancel;

  const _ExpressionCard({
    required this.expression,
    required this.onPointerDown,
    required this.onPointerUp,
    required this.onPointerCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.16),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 6,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.accent, AppColors.primary],
                ),
              ),
            ),
            Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: onPointerDown,
              onPointerUp: onPointerUp,
              onPointerCancel: onPointerCancel,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return MediaQuery(
                    data: MediaQuery.of(context).copyWith(
                      gestureSettings: const DeviceGestureSettings(
                        touchSlop: 4,
                      ),
                    ),
                    child: InteractiveViewer(
                      minScale: 0.5,
                      maxScale: 4,
                      boundaryMargin: const EdgeInsets.all(20),
                      child: SizedBox(
                        width: constraints.maxWidth,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 44,
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.center,
                            child: Math.tex(
                              expression,
                              textStyle: const TextStyle(fontSize: 32),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  final IconData icon;
  final String title;

  const _SectionHeading({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.expandableCard,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: AppColors.primary),
          ),
          const SizedBox(width: 10),
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.text,
            ),
          ),
        ],
      ),
    );
  }
}

class _VariableCard extends StatelessWidget {
  final String symbol;
  final String description;

  const _VariableCard({required this.symbol, required this.description});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final symbolMaxWidth = (constraints.maxWidth * 0.75)
              .clamp(58.0, 120.0)
              .toDouble();

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: 58,
                  maxWidth: symbolMaxWidth,
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.expandableCard,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Math.tex(
                      symbol,
                      textStyle: const TextStyle(fontSize: 18),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(child: MixedText(text: description)),
            ],
          );
        },
      ),
    );
  }
}

class _SpecialCasesCard extends StatelessWidget {
  final List<String> cases;

  const _SpecialCasesCard({required this.cases});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          for (final item in cases)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 7),
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      color: AppColors.accent,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: MixedText(text: item)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _SiUnitCard extends StatelessWidget {
  final String unit;

  const _SiUnitCard({required this.unit});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.expandableCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.12)),
      ),
      child: MixedText(text: unit),
    );
  }
}
