import 'package:flutter/material.dart';

void main() {
  runApp(const CalculatorApp());
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ماشین حساب',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const CalculatorScreen(),
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String _display = '0';
  double? _firstOperand;
  String? _operator;
  bool _waitingForSecond = false;

  double _current() {
    final text = _display.endsWith('.') ? '${_display}0' : _display;
    return double.tryParse(text) ?? 0;
  }

  bool _isValid(double v) => !(v.isNaN || v.isInfinite);

  String _format(double value) {
    if (value == value.truncateToDouble() && value.abs() < 1e15) {
      return value.toInt().toString();
    }
    var s = value.toStringAsFixed(8);
    s = s.replaceAll(RegExp(r'0+$'), '');
    if (s.endsWith('.')) s = s.substring(0, s.length - 1);
    return s;
  }

  double _calculate(double a, double b, String op) {
    return switch (op) {
      '+' => a + b,
      '-' => a - b,
      '×' => a * b,
      '÷' => b == 0 ? double.nan : a / b,
      _ => b,
    };
  }

  void _setError() {
    _display = 'خطا';
    _firstOperand = null;
    _operator = null;
    _waitingForSecond = true;
  }

  void _onButtonPressed(String label) {
    switch (label) {
      case 'C':
        _onClear();
      case '±':
        _onToggleSign();
      case '%':
        _onPercent();
      case '.':
        _onDecimal();
      case '=':
        _onEquals();
      case '+':
      case '-':
      case '×':
      case '÷':
        _onOperator(label);
      default:
        _onNumber(label);
    }
  }

  void _onNumber(String digit) {
    setState(() {
      if (_waitingForSecond) {
        _display = digit;
        _waitingForSecond = false;
      } else {
        _display = _display == '0' ? digit : _display + digit;
      }
    });
  }

  void _onDecimal() {
    setState(() {
      if (_waitingForSecond) {
        _display = '0.';
        _waitingForSecond = false;
      } else if (!_display.contains('.')) {
        _display += '.';
      }
    });
  }

  void _onOperator(String op) {
    setState(() {
      if (_firstOperand != null && _operator != null && !_waitingForSecond) {
        final result = _calculate(_firstOperand!, _current(), _operator!);
        if (!_isValid(result)) {
          _setError();
          return;
        }
        _display = _format(result);
        _firstOperand = result;
      } else {
        _firstOperand = _current();
      }
      _operator = op;
      _waitingForSecond = true;
    });
  }

  void _onEquals() {
    if (_firstOperand == null || _operator == null) return;
    setState(() {
      final result = _calculate(_firstOperand!, _current(), _operator!);
      if (!_isValid(result)) {
        _setError();
        return;
      }
      _display = _format(result);
      _firstOperand = null;
      _operator = null;
      _waitingForSecond = true;
    });
  }

  void _onClear() {
    setState(() {
      _display = '0';
      _firstOperand = null;
      _operator = null;
      _waitingForSecond = false;
    });
  }

  void _onPercent() {
    setState(() {
      _display = _format(_current() / 100);
    });
  }

  void _onToggleSign() {
    setState(() {
      if (_display == '0' || _display == 'خطا') return;
      _display = _display.startsWith('-') ? _display.substring(1) : '-$_display';
    });
  }

  Widget _buildButton(String label, ColorScheme scheme) {
    Color bg;
    Color fg;
    if (label == '=') {
      bg = scheme.primary;
      fg = scheme.onPrimary;
    } else if (['+', '-', '×', '÷'].contains(label)) {
      bg = scheme.primaryContainer;
      fg = scheme.onPrimaryContainer;
    } else if (['C', '±', '%'].contains(label)) {
      bg = scheme.secondaryContainer;
      fg = scheme.onSecondaryContainer;
    } else {
      bg = scheme.surfaceContainerHighest;
      fg = scheme.onSurface;
    }

    return Expanded(
      flex: label == '0' ? 2 : 1,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: bg,
            foregroundColor: fg,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            padding: const EdgeInsets.symmetric(vertical: 18),
          ),
          onPressed: () => _onButtonPressed(label),
          child: Text(
            label,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w500),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    const rows = [
      ['C', '±', '%', '÷'],
      ['7', '8', '9', '×'],
      ['4', '5', '6', '-'],
      ['1', '2', '3', '+'],
      ['0', '.', '='],
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              flex: 2,
              child: Container(
                alignment: Alignment.bottomRight,
                padding: const EdgeInsets.all(24),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.bottomRight,
                  child: Text(
                    _display,
                    style: TextStyle(
                      fontSize: 88,
                      fontWeight: FontWeight.w300,
                      color: scheme.onSurface,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 5,
              child: Column(
                children: [
                  for (final row in rows)
                    Expanded(
                      child: Row(
                        children: [
                          for (final label in row) _buildButton(label, scheme),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
