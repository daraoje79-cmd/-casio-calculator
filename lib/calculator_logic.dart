import 'dart:math';

class CalculatorLogic {
  String _expression = '';
  String _result = '0';
  double _memory = 0;
  bool _isDeg = true; // degree mode by default

  String get expression => _expression;
  String get result => _result;
  bool get isDeg => _isDeg;

  void input(String value) {
    _expression += value;
    _result = _expression;
  }

  void clear() {
    _expression = '';
    _result = '0';
  }

  void toggleAngleMode() {
    _isDeg = !_isDeg;
  }

  void memoryStore() => _memory = double.tryParse(_result) ?? 0;
  void memoryRecall() {
    _expression += _memory.toString();
    _result = _expression;
  }
  void memoryClear() => _memory = 0;
  void memoryAdd() => _memory += double.tryParse(_result) ?? 0;

  void calculate() {
    try {
      final raw = _expression
          .replaceAll('×', '*')
          .replaceAll('÷', '/')
          .replaceAll('^', '**');

      final answer = _evalExpression(raw);
      _result = _formatResult(answer);
      _expression = _result;
    } catch (_) {
      _result = 'Error';
      _expression = '';
    }
  }

  void applyFunction(String fn) {
    try {
      double val = double.tryParse(_result) ?? 0;
      double rad = _isDeg ? val * pi / 180 : val;
      double answer;

      switch (fn) {
        case 'sin':  answer = sin(rad); break;
        case 'cos':  answer = cos(rad); break;
        case 'tan':  answer = tan(rad); break;
        case 'sin⁻¹': answer = _isDeg ? asin(val) * 180 / pi : asin(val); break;
        case 'cos⁻¹': answer = _isDeg ? acos(val) * 180 / pi : acos(val); break;
        case 'tan⁻¹': answer = _isDeg ? atan(val) * 180 / pi : atan(val); break;
        case 'log':  answer = log(val) / ln10; break;
        case 'ln':   answer = log(val); break;
        case '√':    answer = sqrt(val); break;
        case 'x²':   answer = val * val; break;
        case '1/x':  answer = 1 / val; break;
        case 'π':    _expression += pi.toString(); _result = _expression; return;
        case 'e':    _expression += e.toString();  _result = _expression; return;
        case '10^x': answer = pow(10, val).toDouble(); break;
        case 'e^x':  answer = exp(val); break;
        case '±':    answer = -val; break;
        case 'n!':   answer = _factorial(val.toInt()).toDouble(); break;
        default: return;
      }

      _result = _formatResult(answer);
      _expression = _result;
    } catch (_) {
      _result = 'Error';
      _expression = '';
    }
  }

  void backspace() {
    if (_expression.isNotEmpty) {
      _expression = _expression.substring(0, _expression.length - 1);
      _result = _expression.isEmpty ? '0' : _expression;
    }
  }

  String _formatResult(double val) {
    if (val == val.truncateToDouble()) return val.toInt().toString();
    return val.toStringAsPrecision(10).replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
  }

  int _factorial(int n) {
    if (n < 0) throw Exception('Negative factorial');
    return n <= 1 ? 1 : n * _factorial(n - 1);
  }

  // Simple recursive expression evaluator
  double _evalExpression(String expr) {
    expr = expr.trim();
    // Handle addition and subtraction (lowest precedence)
    int depth = 0;
    for (int i = expr.length - 1; i >= 0; i--) {
      if (expr[i] == ')') depth++;
      if (expr[i] == '(') depth--;
      if (depth == 0 && (expr[i] == '+' || (expr[i] == '-' && i > 0))) {
        double left  = _evalExpression(expr.substring(0, i));
        double right = _evalExpression(expr.substring(i + 1));
        return expr[i] == '+' ? left + right : left - right;
      }
    }
    // Handle * and /
    depth = 0;
    for (int i = expr.length - 1; i >= 0; i--) {
      if (expr[i] == ')') depth++;
      if (expr[i] == '(') depth--;
      if (depth == 0 && (expr[i] == '*' || expr[i] == '/')) {
        double left  = _evalExpression(expr.substring(0, i));
        double right = _evalExpression(expr.substring(i + 1));
        return expr[i] == '*' ? left * right : left / right;
      }
    }
    // Handle ** (power)
    if (expr.contains('**')) {
      final parts = expr.split('**');
      return pow(_evalExpression(parts[0]), _evalExpression(parts[1])).toDouble();
    }
    // Handle parentheses
    if (expr.startsWith('(') && expr.endsWith(')')) {
      return _evalExpression(expr.substring(1, expr.length - 1));
    }
    return double.parse(expr);
  }
}