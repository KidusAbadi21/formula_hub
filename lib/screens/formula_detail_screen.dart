import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../models/formula.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import '../services/mixed_text_refiner.dart';

bool _containsLatex(String text) {
  return RegExp(r'\\[A-Za-z]+|[_^](?:\{[^{}]*\}|[A-Za-z0-9])')
      .hasMatch(text);
}

class FormulaDetailScreen extends StatefulWidget {

  final Formula formula;

  const FormulaDetailScreen({
    super.key,
    required this.formula,

  });

  @override
  State<FormulaDetailScreen> createState() => _FormulaDetailScreenState();
}

class _FormulaDetailScreenState extends State<FormulaDetailScreen> {
  final Set<int> _formulaPointers = {};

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
    final siUnitHasLatex = _containsLatex(formula.siUnit);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: Text(formula.name)    
      ),
      body: ListView(
        physics: _formulaPointers.isEmpty
            ? null
            : const NeverScrollableScrollPhysics(),
        children: [
          Container(
            margin: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 20,
            ),
            padding: EdgeInsets.zero,
            decoration: BoxDecoration(
              color: AppColors.formulaDetail,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: _onFormulaPointerDown,
              onPointerUp: _onFormulaPointerEnd,
              onPointerCancel: _onFormulaPointerEnd,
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
                            vertical: 60,
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.center,
                            child: Math.tex(
                              formula.expression,
                              textStyle: const TextStyle(fontSize: 30),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                Icon(
                  Icons.pinch,
                  size: 18,
                  color: AppColors.subtitle,
                ),
                const SizedBox(width: 6),
                Text(
                  'Pinch to zoom the above expression',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.subtitle,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 30),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                margin: const EdgeInsets.only(left: 20,),
                child: Text(
                  'Where:',
                  // padding: const EdgeInsets.fromLTRB(10, 0, 0, 20),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              SizedBox(height: 15
              ),
              ...formula.variables.entries.map((entry) => 
                Container(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      Math.tex(
                        entry.key,
                        // style: TextStyle(
                          // fontSize: 16,
                          // fontWeight: FontWeight.bold,
                        // ),
                      ),
                      SizedBox(width: 25),
                      Expanded(
                        child: MixedText(
                          text: entry.value,
                          //style: TextStyle(
                            // fontSize: 16,
                          // ),
                        ),
                      ),
                    ],
                  ),
                ),
              ).toList()
            ],
          ),
          SizedBox(height: 20),
         if (formula.specialCases.isNotEmpty) ...[
            Container(
              margin: const EdgeInsets.fromLTRB(20, 0, 0, 0),
              child: Text(
                'Special Cases:',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Container(
              margin: const EdgeInsets.fromLTRB(20, 0, 0, 10),
              child: MixedText(
                text: formula.specialCases.join('\n - '),
              ),
            ),
          ],
          Container(
            margin: const EdgeInsets.fromLTRB(20, 0, 20, 35),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Si Unit: ',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                Expanded(
                  child: MixedText(
                    text: formula.siUnit,
                  ),
                ),
              ],
            ),
          ),
        ],
      )
    );
  }
}

