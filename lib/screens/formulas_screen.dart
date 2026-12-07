import 'package:flutter/material.dart';
import "../models/formula.dart";
import '../widgets/formula_card.dart';
import '../theme/app_colors.dart';
import '../services/loadjson_formulas.dart';
import 'formula_detail_screen.dart';

class FormulaScreen extends StatefulWidget {
  final String subjectName;
  final int chapterNumber;
  final String chapterName;
  final int chapterIndex;
  final String path;

  const FormulaScreen({
    super.key,
    required this.subjectName,
    required this.chapterNumber,
    required this.chapterName,
    required this.path,
    required this.chapterIndex,
  });

  @override
  State<FormulaScreen> createState() => _FormulaScreenState();
}

class _FormulaScreenState extends State<FormulaScreen> {
  late final Future<List<Formula>> _formulasFuture;

  @override
  void initState() {
    super.initState();
    _formulasFuture = Loadjson.loadJson(widget.path, widget.chapterIndex);
  }

  @override
  Widget build(BuildContext context) {
    final subjectName = widget.subjectName;
    final chapterNumber = widget.chapterNumber;
    final chapterName = widget.chapterName;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        toolbarHeight: 76,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: Colors.white,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF0D47A1), AppColors.primary, Color(0xFF1976D2)],
            ),
          ),
        ),
        title: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "CHAPTER $chapterNumber",
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.1,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              chapterName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              subjectName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ],
        ),
      ),
      body: FutureBuilder<List<Formula>>(
        future: _formulasFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Text("Error loading formulas ${snapshot.error}"),
            );
          }
          if (snapshot.hasData) {
            List<Formula> formulas = snapshot.data!;

            if (formulas.isEmpty) {
              return Center(child: Text("This chapter has no formulas yet."));
            }

            return ListView.builder(
              key: PageStorageKey<String>(
                'formulas-$subjectName-$chapterNumber',
              ),
              itemCount: formulas.length,
              padding: const EdgeInsets.only(top: 5, bottom: 24),
              itemBuilder: (context, index) {
                return FormulaCard(
                  formula: formulas[index],
                  sequence: index + 1,
                  subject: subjectName,
                  chapterNumber: chapterNumber,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => FormulaDetailScreen(
                          formula: formulas[index],
                          subject: subjectName,
                          chapterNumber: chapterNumber,
                          chapterName: chapterName,
                        ),
                      ),
                    );
                  },
                );
              },
            );
          }
          return Center(child: Text("This chapter has no formulas yet."));
        },
      ),
    );
  }
}
