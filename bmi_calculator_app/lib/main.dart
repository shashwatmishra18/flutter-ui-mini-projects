import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  runApp(const BMICalculatorApp());
}

class BMICalculatorApp extends StatelessWidget {
  const BMICalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BMI Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4ECDC4),
          brightness: Brightness.dark,
        ),
        textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme),
        useMaterial3: true,
      ),
      home: const BMICalculatorScreen(),
    );
  }
}

class BMICalculatorScreen extends StatefulWidget {
  const BMICalculatorScreen({super.key});

  @override
  State<BMICalculatorScreen> createState() => _BMICalculatorScreenState();
}

class _BMICalculatorScreenState extends State<BMICalculatorScreen>
    with SingleTickerProviderStateMixin {
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  double? _bmiResult;
  String _category = '';
  Color _categoryColor = Colors.white;
  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOutCubic);
  }

  @override
  void dispose() {
    _heightController.dispose();
    _weightController.dispose();
    _animCtrl.dispose();
    super.dispose();
  }

  void _calculateBMI() {
    if (!_formKey.currentState!.validate()) return;
    final h = double.parse(_heightController.text) / 100;
    final w = double.parse(_weightController.text);
    final bmi = w / (h * h);

    setState(() {
      _bmiResult = bmi;
      if (bmi < 18.5) {
        _category = 'Underweight';
        _categoryColor = const Color(0xFF74B9FF);
      } else if (bmi < 25) {
        _category = 'Normal';
        _categoryColor = const Color(0xFF00B894);
      } else if (bmi < 30) {
        _category = 'Overweight';
        _categoryColor = const Color(0xFFFDAA5C);
      } else {
        _category = 'Obese';
        _categoryColor = const Color(0xFFFF6B6B);
      }
    });
    _animCtrl.forward(from: 0);
    FocusScope.of(context).unfocus();
  }

  void _reset() {
    setState(() {
      _heightController.clear();
      _weightController.clear();
      _bmiResult = null;
    });
    _animCtrl.reset();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1A1A2E), Color(0xFF0D1B2A), Color(0xFF1B2838)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  const SizedBox(height: 16),
                  // Title
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF4ECDC4).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.monitor_weight_rounded,
                            color: Color(0xFF4ECDC4), size: 28),
                      ),
                      const SizedBox(width: 14),
                      Text('BMI Calculator',
                          style: GoogleFonts.poppins(
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                              color: Colors.white)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text('Know your Body Mass Index',
                      style: GoogleFonts.poppins(
                          fontSize: 14, color: Colors.white38)),
                  const SizedBox(height: 40),
                  _inputField(_heightController, 'Height', 'Height in cm',
                      Icons.height_rounded, 'cm'),
                  const SizedBox(height: 20),
                  _inputField(_weightController, 'Weight', 'Weight in kg',
                      Icons.fitness_center_rounded, 'kg'),
                  const SizedBox(height: 36),
                  // Buttons
                  Row(children: [
                    Container(
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.white12)),
                      child: IconButton(
                          onPressed: _reset,
                          icon: const Icon(Icons.refresh_rounded,
                              color: Colors.white54),
                          padding: const EdgeInsets.all(14)),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Container(
                        height: 56,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          gradient: const LinearGradient(
                              colors: [Color(0xFF4ECDC4), Color(0xFF44B09E)]),
                          boxShadow: [
                            BoxShadow(
                                color:
                                    const Color(0xFF4ECDC4).withOpacity(0.35),
                                blurRadius: 20,
                                offset: const Offset(0, 8))
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: _calculateBMI,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16)),
                          ),
                          child: Text('Calculate BMI',
                              style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white)),
                        ),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 36),
                  // Result
                  if (_bmiResult != null)
                    FadeTransition(
                      opacity: _fadeAnim,
                      child: ScaleTransition(
                        scale: _fadeAnim,
                        child: Card(
                          elevation: 0,
                          color: Colors.white.withOpacity(0.06),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: BorderSide(
                                color: _categoryColor.withOpacity(0.2)),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(28),
                            child: Column(children: [
                              Text('Your BMI',
                                  style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      color: Colors.white38,
                                      fontWeight: FontWeight.w500)),
                              const SizedBox(height: 12),
                              Text(_bmiResult!.toStringAsFixed(1),
                                  style: GoogleFonts.poppins(
                                      fontSize: 56,
                                      fontWeight: FontWeight.w800,
                                      color: _categoryColor,
                                      height: 1)),
                              const SizedBox(height: 16),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 20, vertical: 8),
                                decoration: BoxDecoration(
                                  color: _categoryColor.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(30),
                                  border: Border.all(
                                      color: _categoryColor.withOpacity(0.3)),
                                ),
                                child: Text(_category,
                                    style: GoogleFonts.poppins(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: _categoryColor,
                                        letterSpacing: 1)),
                              ),
                              const SizedBox(height: 24),
                              _bmiScale(),
                              const SizedBox(height: 16),
                              Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.04),
                                    borderRadius: BorderRadius.circular(12)),
                                child: Row(children: [
                                  const Icon(Icons.info_outline_rounded,
                                      color: Colors.white24, size: 18),
                                  const SizedBox(width: 10),
                                  Expanded(
                                      child: Text(
                                          'Healthy BMI is between 18.5 and 24.9',
                                          style: GoogleFonts.poppins(
                                              fontSize: 12,
                                              color: Colors.white38))),
                                ]),
                              ),
                            ]),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _inputField(TextEditingController c, String label, String hint,
      IconData icon, String suffix) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(label,
              style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Colors.white54))),
      TextFormField(
        controller: c,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}'))
        ],
        style: GoogleFonts.poppins(
            fontSize: 16, color: Colors.white, fontWeight: FontWeight.w500),
        validator: (v) {
          if (v == null || v.isEmpty) return 'Please enter $label';
          final n = double.tryParse(v);
          if (n == null || n <= 0) return 'Enter a valid $label';
          return null;
        },
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.poppins(color: Colors.white24, fontSize: 14),
          prefixIcon: Container(
            margin: const EdgeInsets.all(8),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
                color: const Color(0xFF4ECDC4).withOpacity(0.12),
                borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: const Color(0xFF4ECDC4), size: 20),
          ),
          suffixText: suffix,
          suffixStyle: GoogleFonts.poppins(
              color: Colors.white30, fontWeight: FontWeight.w500),
          filled: true,
          fillColor: Colors.white.withOpacity(0.05),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: Colors.white.withOpacity(0.08))),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide:
                  const BorderSide(color: Color(0xFF4ECDC4), width: 1.5)),
          errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Color(0xFFFF6B6B))),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        ),
      ),
    ]);
  }

  Widget _bmiScale() {
    return Column(children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Row(children: [
          _seg(const Color(0xFF74B9FF), 18.5, 0),
          _seg(const Color(0xFF00B894), 25, 18.5),
          _seg(const Color(0xFFFDAA5C), 30, 25),
          _seg(const Color(0xFFFF6B6B), 40, 30),
        ]),
      ),
      const SizedBox(height: 8),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        for (final l in ['0', '18.5', '25', '30', '40+'])
          Text(l,
              style: GoogleFonts.poppins(fontSize: 10, color: Colors.white24)),
      ]),
    ]);
  }

  Widget _seg(Color c, double max, double min) {
    final active = _bmiResult != null && _bmiResult! >= min && _bmiResult! < max;
    return Expanded(
        child: Container(
            height: active ? 10 : 6, color: active ? c : c.withOpacity(0.3)));
  }
}
