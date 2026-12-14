import 'package:flutter/material.dart';

void main() => runApp(const CalculatorApp());

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const CalculatorPage(),
    );
  }
}

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  String _display = '0';
  double? _first;
  String? _op;
  bool _newEntry = true;

  void _onDigit(String d) {
    setState(() {
      if (_newEntry || _display == 'Error') {
        _display = d == '.' ? '0.' : d;
        _newEntry = false;
      } else {
        if (d == '.' && _display.contains('.')) return;
        _display = _display == '0' && d != '.' ? d : _display + d;
      }
    });
  }

  void _onOperator(String op) {
    setState(() {
      if (_first != null && _op != null && !_newEntry) {
        _display = _compute();
      }
      _first = double.tryParse(_display) ?? 0;
      _op = op;
      _newEntry = true;
    });
  }

  void _onEquals() {
    setState(() {
      if (_first == null || _op == null) return;
      _display = _compute();
      _first = null;
      _op = null;
      _newEntry = true;
    });
  }

  String _compute() {
    final a = _first ?? 0;
    final b = double.tryParse(_display) ?? 0;
    double result;
    switch (_op) {
      case '+':
        result = a + b;
        break;
      case '-':
        result = a - b;
        break;
      case '×':
        result = a * b;
        break;
      case '÷':
        if (b == 0) return 'Error';
        result = a / b;
        break;
      default:
        result = b;
    }
    return result % 1 == 0 ? result.toInt().toString() : result.toString();
  }

  void _clear() {
    setState(() {
      _display = '0';
      _first = null;
      _op = null;
      _newEntry = true;
    });
  }

  void _backspace() {
    setState(() {
      if (_newEntry || _display == 'Error') return;
      _display = _display.length > 1
          ? _display.substring(0, _display.length - 1)
          : '0';
    });
  }

  Widget _button(String label, VoidCallback onTap, {Color? color}) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: color,
            padding: const EdgeInsets.symmetric(vertical: 22),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          onPressed: onTap,
          child: Text(label, style: const TextStyle(fontSize: 24)),
        ),
      ),
    );
  }

  Widget _row(List<Widget> children) => Row(children: children);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final opColor = scheme.primary;
    final numColor = scheme.secondaryContainer;
    final numText = scheme.onSecondaryContainer;

    Widget digit(String d) => Expanded(
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: numColor,
                foregroundColor: numText,
                padding: const EdgeInsets.symmetric(vertical: 22),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onPressed: () => _onDigit(d),
              child: Text(d, style: const TextStyle(fontSize: 24)),
            ),
          ),
        );

    return Scaffold(
      appBar: AppBar(title: const Text('Calculator')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Container(
                alignment: Alignment.bottomRight,
                padding: const EdgeInsets.all(24),
                child: FittedBox(
                  child: Text(
                    _display,
                    style: const TextStyle(
                      fontSize: 64,
                      fontWeight: FontWeight.w300,
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                children: [
                  _row([
                    _button('C', _clear, color: scheme.error),
                    _button('⌫', _backspace, color: scheme.tertiary),
                    _button('÷', () => _onOperator('÷'), color: opColor),
                  ]),
                  _row([
                    digit('7'),
                    digit('8'),
                    digit('9'),
                    _button('×', () => _onOperator('×'), color: opColor),
                  ]),
                  _row([
                    digit('4'),
                    digit('5'),
                    digit('6'),
                    _button('-', () => _onOperator('-'), color: opColor),
                  ]),
                  _row([
                    digit('1'),
                    digit('2'),
                    digit('3'),
                    _button('+', () => _onOperator('+'), color: opColor),
                  ]),
                  _row([
                    digit('0'),
                    digit('.'),
                    _button('=', _onEquals, color: opColor),
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}