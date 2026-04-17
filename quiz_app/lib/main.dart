import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  runApp(const QuizApp());
}

class QuizApp extends StatelessWidget {
  const QuizApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Quiz App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFA855F7),
          brightness: Brightness.dark,
        ),
        textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme),
        useMaterial3: true,
      ),
      home: const QuizScreen(),
    );
  }
}

// ── Data Model ──
class Question {
  final String question;
  final List<String> options;
  final int correctIndex;

  const Question({
    required this.question,
    required this.options,
    required this.correctIndex,
  });
}

// ── Questions ──
const List<Question> questions = [
  Question(
    question: 'What language is used to build Flutter apps?',
    options: ['Java', 'Dart', 'Swift', 'Kotlin'],
    correctIndex: 1,
  ),
  Question(
    question: 'Which widget makes a scrollable list in Flutter?',
    options: ['Column', 'Row', 'ListView', 'Stack'],
    correctIndex: 2,
  ),
  Question(
    question: 'What is the default state management in Flutter?',
    options: ['Redux', 'Bloc', 'setState', 'Provider'],
    correctIndex: 2,
  ),
  Question(
    question: 'Which file contains Flutter app dependencies?',
    options: ['main.dart', 'pubspec.yaml', 'build.gradle', 'package.json'],
    correctIndex: 1,
  ),
  Question(
    question: 'What does the "hot reload" feature do?',
    options: [
      'Restarts the app',
      'Clears cache',
      'Applies code changes instantly',
      'Builds APK'
    ],
    correctIndex: 2,
  ),
];

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _currentIndex = 0;
  int? _selectedOption;
  bool _answered = false;
  int _score = 0;
  bool _quizDone = false;

  void _selectOption(int index) {
    if (_answered) return;
    setState(() {
      _selectedOption = index;
      _answered = true;
      if (index == questions[_currentIndex].correctIndex) _score++;
    });

    // Auto‑advance after a short delay
    Future.delayed(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      if (_currentIndex < questions.length - 1) {
        setState(() {
          _currentIndex++;
          _selectedOption = null;
          _answered = false;
        });
      } else {
        setState(() => _quizDone = true);
      }
    });
  }

  void _restart() {
    setState(() {
      _currentIndex = 0;
      _selectedOption = null;
      _answered = false;
      _score = 0;
      _quizDone = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    const accent = Color(0xFFA855F7);

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1A1025), Color(0xFF0F0A1A), Color(0xFF1C1132)],
          ),
        ),
        child: SafeArea(
          child: _quizDone ? _resultView(accent) : _quizView(accent),
        ),
      ),
    );
  }

  // ── Quiz View ──
  Widget _quizView(Color accent) {
    final q = questions[_currentIndex];
    final progress = (_currentIndex + 1) / questions.length;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: accent.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.quiz_rounded, color: accent, size: 24),
              ),
              const SizedBox(width: 12),
              Text('Flutter Quiz',
                  style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Colors.white)),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: accent.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: accent.withOpacity(0.3)),
                ),
                child: Text(
                  '${_currentIndex + 1} / ${questions.length}',
                  style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: accent),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: Colors.white.withOpacity(0.06),
              valueColor: AlwaysStoppedAnimation<Color>(accent),
            ),
          ),
          const SizedBox(height: 32),

          // Question card
          Card(
            elevation: 0,
            color: Colors.white.withOpacity(0.06),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: accent.withOpacity(0.15)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                        color: accent.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(8)),
                    child: Text('Question ${_currentIndex + 1}',
                        style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: accent,
                            letterSpacing: 1)),
                  ),
                  const SizedBox(height: 16),
                  Text(q.question,
                      style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                          height: 1.4)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Options
          ...List.generate(q.options.length, (i) {
            final isSelected = _selectedOption == i;
            final isCorrect = i == q.correctIndex;

            Color bg = Colors.white.withOpacity(0.05);
            Color border = Colors.white.withOpacity(0.08);
            Color textColor = Colors.white;
            IconData? trailingIcon;

            if (_answered) {
              if (isCorrect) {
                bg = const Color(0xFF00B894).withOpacity(0.15);
                border = const Color(0xFF00B894).withOpacity(0.5);
                textColor = const Color(0xFF00B894);
                trailingIcon = Icons.check_circle_rounded;
              } else if (isSelected && !isCorrect) {
                bg = const Color(0xFFFF6B6B).withOpacity(0.15);
                border = const Color(0xFFFF6B6B).withOpacity(0.5);
                textColor = const Color(0xFFFF6B6B);
                trailingIcon = Icons.cancel_rounded;
              }
            } else if (isSelected) {
              bg = accent.withOpacity(0.15);
              border = accent;
            }

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: InkWell(
                onTap: () => _selectOption(i),
                borderRadius: BorderRadius.circular(16),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: border, width: 1.5),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: (_answered && isCorrect)
                              ? const Color(0xFF00B894).withOpacity(0.2)
                              : (_answered && isSelected && !isCorrect)
                                  ? const Color(0xFFFF6B6B).withOpacity(0.2)
                                  : accent.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          String.fromCharCode(65 + i), // A, B, C, D
                          style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: textColor),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(q.options[i],
                            style: GoogleFonts.poppins(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: textColor)),
                      ),
                      if (trailingIcon != null)
                        Icon(trailingIcon, color: textColor, size: 22),
                    ],
                  ),
                ),
              ),
            );
          }),

          const SizedBox(height: 16),

          // Score tracker
          Center(
            child: Text(
              'Score: $_score / ${questions.length}',
              style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: Colors.white30,
                  fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  // ── Result View ──
  Widget _resultView(Color accent) {
    final pct = (_score / questions.length * 100).round();
    final emoji = pct >= 80
        ? '🎉'
        : pct >= 60
            ? '👍'
            : '📚';

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Card(
          elevation: 0,
          color: Colors.white.withOpacity(0.06),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(color: accent.withOpacity(0.2)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(emoji, style: const TextStyle(fontSize: 56)),
                const SizedBox(height: 20),
                Text('Quiz Complete!',
                    style: GoogleFonts.poppins(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: Colors.white)),
                const SizedBox(height: 8),
                Text('You scored',
                    style: GoogleFonts.poppins(
                        fontSize: 14, color: Colors.white38)),
                const SizedBox(height: 16),
                Text('$_score / ${questions.length}',
                    style: GoogleFonts.poppins(
                        fontSize: 48,
                        fontWeight: FontWeight.w800,
                        color: accent,
                        height: 1)),
                const SizedBox(height: 8),
                Text('$pct%',
                    style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: accent.withOpacity(0.7))),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _restart,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accent,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      elevation: 0,
                    ),
                    child: Text('Restart Quiz',
                        style: GoogleFonts.poppins(
                            fontSize: 16, fontWeight: FontWeight.w600)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
