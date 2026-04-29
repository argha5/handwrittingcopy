import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';

class WriteScreen extends StatefulWidget {
  const WriteScreen({super.key});

  @override
  State<WriteScreen> createState() => _WriteScreenState();
}

class _WriteScreenState extends State<WriteScreen> {
  final List<List<Offset>> _strokes = [];
  List<Offset> _currentStroke = [];

  void _analyzeAndApply() {
    if (_strokes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please draw something first!')),
      );
      return;
    }

    // Heuristics (NO AI - Rule based extraction)
    double slantSum = 0;
    int slantCount = 0;

    for (var stroke in _strokes) {
      if (stroke.length < 5) continue;
      // Analyze vertical-ish strokes for slant
      for (int i = 0; i < stroke.length - 2; i++) {
        final p1 = stroke[i];
        final p2 = stroke[i + 2];

        final dx = p2.dx - p1.dx;
        final dy = p2.dy - p1.dy;

        // If stroke is moving downwards
        if (dy > 2) {
          double angle = atan2(dx, dy); // Angle relative to vertical
          slantSum += angle;
          slantCount++;
        }
      }
    }

    double avgSlant = 0;
    if (slantCount > 0) {
      avgSlant = slantSum / slantCount;
      // Clamp the angle to what the UI supports (-0.5 to 0.5 radians)
      avgSlant = avgSlant.clamp(-0.5, 0.5);
    }

    // Rough spacing heuristic based on bounding box width vs number of strokes
    double minX = double.infinity;
    double maxX = double.negativeInfinity;
    for (var stroke in _strokes) {
      for (var point in stroke) {
        if (point.dx < minX) minX = point.dx;
        if (point.dx > maxX) maxX = point.dx;
      }
    }

    double spacingDensity = 1.0;
    if (_strokes.isNotEmpty && (maxX - minX) > 0) {
       double avgStrokeWidth = (maxX - minX) / _strokes.length;
       if (avgStrokeWidth > 30) {
         spacingDensity = 1.5; // Wide writing
       } else if (avgStrokeWidth < 15) {
         spacingDensity = 0.7; // Dense writing
       }
    }

    final appState = context.read<AppState>();
    final currentStyle = appState.style;

    appState.updateStyle(currentStyle.copyWith(
      slantAngle: avgSlant,
      spacingDensity: spacingDensity,
    ));

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Style applied! Slant: ${(avgSlant * 180 / pi).toStringAsFixed(1)}°, Spacing: $spacingDensity')),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Write Mode (Style Capture)'),
        actions: [
          IconButton(
            icon: const Icon(Icons.clear),
            onPressed: () {
              setState(() {
                _strokes.clear();
                _currentStroke.clear();
              });
            },
            tooltip: 'Clear Canvas',
          ),
        ],
      ),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'Write a sample sentence (e.g., "The quick brown fox jumps over the lazy dog.") to capture your handwriting slant and spacing.',
              style: TextStyle(fontSize: 16),
            ),
          ),
          Expanded(
            child: Container(
              margin: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                color: Colors.white,
              ),
              child: GestureDetector(
                onPanStart: (details) {
                  setState(() {
                    _currentStroke = [details.localPosition];
                  });
                },
                onPanUpdate: (details) {
                  setState(() {
                    _currentStroke.add(details.localPosition);
                  });
                },
                onPanEnd: (details) {
                  setState(() {
                    _strokes.add(List.from(_currentStroke));
                    _currentStroke.clear();
                  });
                },
                child: CustomPaint(
                  painter: HandwritingPainter(strokes: _strokes, currentStroke: _currentStroke),
                  size: Size.infinite,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton.icon(
              onPressed: _analyzeAndApply,
              icon: const Icon(Icons.auto_awesome),
              label: const Text('Analyze & Apply Style', style: TextStyle(fontSize: 18)),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
            ),
          )
        ],
      ),
    );
  }
}

class HandwritingPainter extends CustomPainter {
  final List<List<Offset>> strokes;
  final List<Offset> currentStroke;

  HandwritingPainter({required this.strokes, required this.currentStroke});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    for (final stroke in strokes) {
      if (stroke.isEmpty) continue;
      final path = Path()..moveTo(stroke.first.dx, stroke.first.dy);
      for (int i = 1; i < stroke.length; i++) {
        path.lineTo(stroke[i].dx, stroke[i].dy);
      }
      canvas.drawPath(path, paint);
    }

    if (currentStroke.isNotEmpty) {
      final path = Path()..moveTo(currentStroke.first.dx, currentStroke.first.dy);
      for (int i = 1; i < currentStroke.length; i++) {
        path.lineTo(currentStroke[i].dx, currentStroke[i].dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
