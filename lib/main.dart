
import 'package:flutter/material.dart';

import 'screens/main_screen.dart';
import 'services/loadjson_formulas.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Check for formula database updates before opening the app.
  try {
    await Loadjson.updateJsonFiles().timeout(
      const Duration(seconds: 8),
    );
  } catch (e) {
    // Continue opening the application if updating fails.
  }

  runApp(const FormulaHub());
}

class FormulaHub extends StatelessWidget {
  const FormulaHub({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const MainScreen(),
    );
  }
}
