import 'package:flutter/material.dart';

import '../models/chapter.dart';
import '../services/loadjson_chapters.dart';
import '../theme/app_colors.dart';
import '../widgets/chapter_card.dart';
import 'formulas_screen.dart';

class ChapterScreen extends StatefulWidget {
  final String subjectName;
  final String path;

  const ChapterScreen({
    super.key,
    required this.subjectName,
    required this.path,
  });

  @override
  State<ChapterScreen> createState() => _ChapterScreenState();
}

class _ChapterScreenState extends State<ChapterScreen> {
  late final Future<List<Chapter>> _chaptersFuture;

  @override
  void initState() {
    super.initState();
    _chaptersFuture = Loadjson.loadJson(widget.path);
  }

  @override
  Widget build(BuildContext context) {
    final subjectName = widget.subjectName;
    final path = widget.path;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: Colors.white,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF0D47A1),
                AppColors.primary,
                Color(0xFF1976D2),
              ],
            ),
          ),
        ),
        title: const Text(
          'Chapters',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: FutureBuilder<List<Chapter>>(
        future: _chaptersFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text('Error loading chapters'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No chapters found'));
          }

          final chapters = snapshot.data!;
          return ListView.builder(
            key: PageStorageKey<String>('chapters-$subjectName'),
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
            itemCount: chapters.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return const Padding(
                  padding: EdgeInsets.fromLTRB(4, 0, 4, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Choose a chapter',
                        style: TextStyle(
                          color: AppColors.text,
                          fontSize: 21,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Select a chapter to browse its formulas.',
                        style: TextStyle(
                          color: AppColors.subtitle,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                );
              }

              final chapterIndex = index - 1;
              final chapter = chapters[chapterIndex];
              return ChapterCard(
                chapter: chapter,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => FormulaScreen(
                        subjectName: subjectName,
                        chapterNumber: chapter.number,
                        chapterName: chapter.title,
                        path: path,
                        chapterIndex: chapterIndex,
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
