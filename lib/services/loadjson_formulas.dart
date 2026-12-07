
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/formula.dart';
import '../models/bookmarked_formula.dart';
import '../services/bookmark_service.dart';

class Loadjson {
  // GitHub URLs
  static const String _baseUrl =
      'https://raw.githubusercontent.com/KidusAbadi21/formula_hub/main/assets/data/';

  static const String _manifestUrl =
      '${_baseUrl}manifest.json';

  // Your JSON filenames
  static const List<String> _files = [
    'chemistry.json',
    'physics.json',
    'maths.json',
  ];

  // Get the local directory for downloaded JSON files
  static Future<Directory> _getDataDirectory() async {
    final directory = await getApplicationSupportDirectory();

    final dataDirectory = Directory(
      '${directory.path}/formula_data',
    );

    if (!await dataDirectory.exists()) {
      await dataDirectory.create(recursive: true);
    }

    return dataDirectory;
  }

  // Check GitHub and download updated JSON files
  static Future<void> updateJsonFiles() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Download the online manifest
      final manifestResponse = await http
          .get(Uri.parse(_manifestUrl))
          .timeout(const Duration(seconds: 8));

      if (manifestResponse.statusCode != 200) {
        return;
      }

      final Map<String, dynamic> manifest =
          jsonDecode(manifestResponse.body);

      final directory = await _getDataDirectory();

      for (final filename in _files) {
        final int onlineVersion =
            manifest[filename] ?? 0;

        final int localVersion =
            prefs.getInt('formula_version_$filename') ?? 0;

        final File localFile = File(
          '${directory.path}/$filename',
        );

        // Skip files that are already up to date
        if (onlineVersion <= localVersion &&
            await localFile.exists()) {
          continue;
        }

        try {
          final response = await http
              .get(Uri.parse('$_baseUrl$filename'))
              .timeout(const Duration(seconds: 10));

          if (response.statusCode != 200) {
            continue;
          }

          // Validate the downloaded JSON before saving
          jsonDecode(response.body);

          // Write to a temporary file first
          final tempFile = File(
            '${directory.path}/$filename.tmp',
          );

          await tempFile.writeAsString(
            response.body,
            flush: true,
          );

          // Replace the previous file
          if (await localFile.exists()) {
            await localFile.delete();
          }

          await tempFile.rename(localFile.path);

          // Record the version only after successful saving
          await prefs.setInt(
            'formula_version_$filename',
            onlineVersion,
          );

        } catch (e) {
          // Keep the previous working file if an update fails
          continue;
        }
      }
    } catch (e) {
      // No internet or GitHub unavailable.
      // The application continues using local files.
    }
  }

  // Read downloaded JSON first, otherwise use APK assets
  static Future<String> _loadJsonString(String path) async {
    final filename = path.split('/').last;

    final directory = await _getDataDirectory();

    final localFile = File(
      '${directory.path}/$filename',
    );

    if (await localFile.exists()) {
      return await localFile.readAsString();
    }

    // Fallback to bundled JSON files
    return await rootBundle.loadString(path);
  }

  // Your existing formula loader
  static Future<List<Formula>> loadJson(
    String path,
    int chapterIndex,
  ) async {
    final jsonString = await _loadJsonString(path);

    Map<String, dynamic> dartMap =
        jsonDecode(jsonString);

    List<dynamic> formulas =
        dartMap["chapters"][chapterIndex]["formulas"];

    return formulas.map(
      (formula) => Formula(
        name: formula['name'],
        expression: formula['expression'],

        variables: Map<String, String>.from(
          formula['Variables'] ?? {},
        ),

        specialCases: List<String>.from(
          formula['specialcases'] ?? [],
        ),

        siUnit: formula['siunit'] ?? '',
      ),
    ).toList();
  }

  // Your existing bookmarked formula loader
  static Future<List<BookmarkedFormula>>
      loadBookmarkedFormulas() async {

    List<String> paths = [
      'assets/data/physics.json',
      'assets/data/mathematics.json',
      'assets/data/chemistry.json',
    ];

    List<String> subjects = [
      'Physics',
      'maths',
      'Chemistry',
    ];

    List<String> bookmarkedIds =
        await BookmarkService.getBookmarks();

    List<BookmarkedFormula> result = [];

    for (int subjectIndex = 0;
        subjectIndex < paths.length;
        subjectIndex++) {

      String jsonString =
          await _loadJsonString(paths[subjectIndex]);

      Map<String, dynamic> dartMap =
          jsonDecode(jsonString);

      List<dynamic> chapters = dartMap["chapters"];

      for (var chapter in chapters) {
        int chapterNumber = chapter["number"];

        String chapterName = chapter["title"];

        List<dynamic> formulas = chapter["formulas"];

        for (var formula in formulas) {
          String formulaName = formula["name"];

          String formulaId = BookmarkService.createId(
            subject: subjects[subjectIndex],
            chapterNumber: chapterNumber,
            formulaName: formulaName,
          );

          if (bookmarkedIds.contains(formulaId)) {
            Formula formulaObject = Formula(
              name: formula['name'],
              expression: formula['expression'],

              variables: Map<String, String>.from(
                formula['Variables'] ?? {},
              ),

              specialCases: List<String>.from(
                formula['specialcases'] ?? [],
              ),

              siUnit: formula['siunit'] ?? '',
            );

            result.add(
              BookmarkedFormula(
                subject: subjects[subjectIndex],
                chapterNumber: chapterNumber,
                chapterName: chapterName,
                formula: formulaObject,
              ),
            );
          }
        }
      }
    }

    return result;
  }
}
