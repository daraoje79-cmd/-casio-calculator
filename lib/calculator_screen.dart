import 'package:flutter/material.dart';
import 'calculator_logic.dart';
import 'widgets/calc_button.dart';

// Color palette (Casio-inspired dark theme)
const Color kBgColor       = Color(0xFF1A1A1A);
const Color kDisplayBg     = Color(0xFF0D1F0D);
const Color kNumBtn        = Color(0xFF2D2D2D);
const Color kOpBtn         = Color(0xFF1565C0);
const Color kFnBtn         = Color(0xFF333333);
const Color kAltBtn        = Color(0xFF4A235A);
const Color kEqBtn         = Color(0xFFE65100);
const Color kMemBtn        = Color(0xFF1B5E20);

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});
  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final CalculatorLogic _logic = CalculatorLogic();
  bool _shiftActive = false;

  void _press(String value) => setState(() => _logic.input(value));
  void _fn(String fn)       => setState(() => _logic.applyFunction(fn));
  void _calc()              => setState(() => _logic.calculate());
  void _clear()             => setState(() => _logic.clear());
  void _back()              => setState(() => _logic.backspace());
  void _toggleShift()       => setState(() => _shiftActive = !_shiftActive);
  void _toggleMode()        => setState(() => _logic.toggleAngleMode());

  Widget _btn(String label, VoidCallback fn,
      {Color bg = kNumBtn, Color fg = Colors.white, double fs = 15, int flex = 1}) {
    return CalcButton(label: label, onTap: fn, bgColor: bg, textColor: fg, fontSize: fs, flex: flex);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBgColor,
      body: SafeArea(
        child: Column(
          children: [
            // ── Brand bar ─────────────────────────────────────────
            Container(
              color: const Color(0xFF111111),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('CASIO', style: TextStyle(color: Color(0xFF90CAF9), fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 4)),
                  Text('fx-991EX', style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                ],
              ),
            ),

            // ── Display ───────────────────────────────────────────
            Container(
              width: double.infinity,
              color: kDisplayBg,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // Status row
                  Row(
                    children: [
                      _statusChip(_shiftActive ? 'SHIFT' : '', const Color(0xFFFFA000)),
                      const SizedBox(width: 6),
                      _statusChip(_logic.isDeg ? 'D' : 'R', Colors.cyan),
                    ],
                  ),
                  const SizedBox(height: 4),
                  // Expression
                  Text(
                    _logic.expression.isEmpty ? '' : _logic.expression,
                    style: const TextStyle(color: Color(0xFF81C784), fontSize: 13),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                  ),
                  const SizedBox(height: 4),
                  // Result
                  Text(
                    _logic.result,
                    style: const TextStyle(color: Color(0xFF00E676), fontSize: 32, fontWeight: FontWeight.w300),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                  ),
                ],
              ),
            ),

            // ── Keypad ────────────────────────────────────────────
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Column(
                  children: [
                    // Row 1: SHIFT, MODE, trig
                    Row(children: [
                      _btn('SHIFT', _toggleShift,   bg: _shiftActive ? kAltBtn : const Color(0xFF4A235A), fs: 12),
                      _btn(_logic.isDeg ? 'DEG' : 'RAD', _toggleMode, bg: const Color(0xFF303030), fs: 12),
                      _btn(_shiftActive ? 'sin⁻¹' : 'sin', () { _fn(_shiftActive ? 'sin⁻¹' : 'sin'); _shiftActive = false; setState((){}); }, bg: kFnBtn),
                      _btn(_shiftActive ? 'cos⁻¹' : 'cos', () { _fn(_shiftActive ? 'cos⁻¹' : 'cos'); _shiftActive = false; setState((){}); }, bg: kFnBtn),
                      _btn(_shiftActive ? 'tan⁻¹' : 'tan', () { _fn(_shiftActive ? 'tan⁻¹' : 'tan'); _shiftActive = false; setState((){}); }, bg: kFnBtn),
                    ]),
                    // Row 2: log, ln, √, x², 1/x
                    Row(children: [
                      _btn(_shiftActive ? '10^x' : 'log', () { _fn(_shiftActive ? '10^x' : 'log'); _shiftActive = false; setState((){}); }, bg: kFnBtn),
                      _btn(_shiftActive ? 'e^x'  : 'ln',  () { _fn(_shiftActive ? 'e^x'  : 'ln');  _shiftActive = false; setState((){}); }, bg: kFnBtn),
                      _btn('√',   () => _fn('√'),   bg: kFnBtn),
                      _btn('x²',  () => _fn('x²'),  bg: kFnBtn),
                      _btn('n!',  () => _fn('n!'),  bg: kFnBtn),
                    ]),
                    // Row 3: π, e, (, ), ^
                    Row(children: [
                      _btn('π',   () => _fn('π'),   bg: kFnBtn),
                      _btn('e',   () => _fn('e'),   bg: kFnBtn),
                      _btn('(',   () => _press('('), bg: kOpBtn),
                      _btn(')',   () => _press(')'), bg: kOpBtn),
                      _btn('^',   () => _press('^'), bg: kOpBtn),
                    ]),
                    // Row 4: Memory
                    Row(children: [
                      _btn('MC', () => setState(() => _logic.memoryClear()), bg: kMemBtn, fs: 13),
                      _btn('MR', () => setState(() => _logic.memoryRecall()), bg: kMemBtn, fs: 13),
                      _btn('M+', () => setState(() => _logic.memoryAdd()), bg: kMemBtn, fs: 13),
                      _btn('MS', () => setState(() => _logic.memoryStore()), bg: kMemBtn, fs: 13),
                      _btn('±',  () => _fn('±'), bg: kFnBtn),
                    ]),
                    // Row 5: 7 8 9 DEL AC
                    Row(children: [
                      _btn('7',   () => _press('7')),
                      _btn('8',   () => _press('8')),
                      _btn('9',   () => _press('9')),
                      _btn('DEL', _back,  bg: const Color(0xFF880E4F)),
                      _btn('AC',  _clear, bg: const Color(0xFFB71C1C)),
                    ]),
                    // Row 6: 4 5 6 × ÷
                    Row(children: [
                      _btn('4', () => _press('4')),
                      _btn('5', () => _press('5')),
                      _btn('6', () => _press('6')),
                      _btn('×', () => _press('×'), bg: kOpBtn),
                      _btn('÷', () => _press('÷'), bg: kOpBtn),
                    ]),
                    // Row 7: 1 2 3 + -
                    Row(children: [
                      _btn('1', () => _press('1')),
                      _btn('2', () => _press('2')),
                      _btn('3', () => _press('3')),
                      _btn('+', () => _press('+'), bg: kOpBtn),
                      _btn('-', () => _press('-'), bg: kOpBtn),
                    ]),
                    // Row 8: 0 00 . 1/x =
                    Row(children: [
                      _btn('0',   () => _press('0')),
                      _btn('00',  () => _press('00')),
                      _btn('.',   () => _press('.')),
                      _btn('1/x', () => _fn('1/x'), bg: kFnBtn),
                      _btn('=',   _calc, bg: kEqBtn),
                    ]),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusChip(String text, Color color) {
    if (text.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(color: color.withOpacity(0.2), borderRadius: BorderRadius.circular(3), border: Border.all(color: color, width: 0.5)),
      child: Text(text, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }
}