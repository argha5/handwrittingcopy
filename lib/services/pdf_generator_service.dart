import 'dart:math';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../models/handwriting_style.dart';
import '../models/page_template.dart';

class PdfGeneratorService {
  final Random _random = Random();

  Future<Uint8List> generatePdf(
      String text, HandwritingStyle style, PageTemplate template) async {
    final pdf = pw.Document();

    pw.Font font;
    try {
      final fontData = await rootBundle.load('assets/fonts/${style.fontName}-Regular.ttf');
      font = pw.Font.ttf(fontData);
    } catch (e) {
      font = pw.Font.courierOblique();
    }

    // A4 size
    final pageFormat = PdfPageFormat.a4;
    final usableWidth = pageFormat.availableWidth - template.marginLeft - template.marginRight;
    final usableHeight = pageFormat.availableHeight - template.marginTop - template.marginBottom;

    // Split text into words, keeping newline characters separate for accurate line breaking
    final rawWords = text.split(RegExp(r'(\s+)'));
    final words = <String>[];
    for (var w in rawWords) {
      if (w.contains('\n')) {
         // Separate newlines into their own tokens
         final splitNl = w.split('\n');
         for (int i = 0; i < splitNl.length; i++) {
           words.add(splitNl[i]);
           if (i < splitNl.length - 1) {
             words.add('\n');
           }
         }
      } else if (w.isNotEmpty) {
         words.add(w);
      }
    }
    int currentWordIndex = 0;

    while (currentWordIndex < words.length) {
      pdf.addPage(
        pw.Page(
          pageFormat: pageFormat,
          margin: pw.EdgeInsets.only(
            top: template.marginTop,
            bottom: template.marginBottom,
            left: template.marginLeft,
            right: template.marginRight,
          ),
          build: (pw.Context context) {
            return pw.CustomPaint(
              size: PdfPoint(usableWidth, usableHeight),
              painter: (PdfGraphics canvas, PdfPoint size) {
                _drawTemplateBackground(canvas, size, template);
                currentWordIndex = _renderHandwriting(context, canvas, size, words, currentWordIndex, style, font, template.lineSpacing);
              },
            );
          },
        ),
      );
    }

    return pdf.save();
  }

  void _drawTemplateBackground(PdfGraphics canvas, PdfPoint size, PageTemplate template) {
    if (template.showLines) {
      canvas.setStrokeColor(PdfColors.lightBlue100);
      canvas.setLineWidth(1.0);
      for (double y = template.lineSpacing; y < size.y; y += template.lineSpacing) {
        canvas.drawLine(0, size.y - y, size.x, size.y - y);
      }
      canvas.strokePath();
    }

    if (template.showMargins) {
      canvas.setStrokeColor(PdfColors.red100);
      canvas.setLineWidth(1.0);
      if (template.type == PageTemplateType.notebook) {
         // Typical notebook vertical margin
         canvas.drawLine(20, 0, 20, size.y);
         canvas.strokePath();
      }
    }
  }

  int _renderHandwriting(pw.Context context, PdfGraphics canvas, PdfPoint size, List<String> words, int startIndex, HandwritingStyle style, pw.Font font, double lineSpacing) {
    double currentX = 0;
    double currentY = size.y - lineSpacing; // Start near the top

    final spaceWidth = style.fontSize * 0.5 * style.spacingDensity;
    final lineHeight = lineSpacing;

    // Apply ink density
    canvas.setFillColor(PdfColor(0, 0, 0, style.inkDensity));

    int index = startIndex;
    while (index < words.length) {
      var word = words[index];

      if (word == '\n') {
        currentX = 0;
        currentY -= lineHeight;
        currentY += (_random.nextDouble() - 0.5) * 2 * style.randomnessLevel;
        index++;
        continue;
      }

      // Calculate word width based on the actual advance of each character rendering
      double wordWidth = 0;
      for (int i = 0; i < word.length; i++) {
        final charAdvance = font.getFont(context).glyphMetrics(word.codeUnitAt(i)).advanceWidth * style.fontSize;
        wordWidth += charAdvance;
      }

      // Line wrapping
      if (currentX + wordWidth > size.x && currentX > 0) {
        currentX = 0;
        currentY -= lineHeight;

        // Simulating drift across the line (up or down slightly)
        currentY += (_random.nextDouble() - 0.5) * 2 * style.randomnessLevel;
      }

      // Stop if we run out of page space
      // For fonts that descend below the baseline, let's leave a bit of a buffer.
      // But if the line is going to draw off the page, break and go to next page
      if (currentY < 0) {
         return index;
      }

      // Render letter by letter for maximum randomness
      for (int i = 0; i < word.length; i++) {
        final char = word[i];

        // Randomizations
        final baselineShift = (_random.nextDouble() - 0.5) * 4 * style.randomnessLevel;
        final rotation = (_random.nextDouble() - 0.5) * 0.1 * style.randomnessLevel + style.slantAngle;

        canvas.saveContext();

        // Move to position and apply rotation (slant)
        final transform = Matrix4.translationValues(currentX, currentY + baselineShift, 0)
          ..multiply(Matrix4.rotationZ(rotation));
        canvas.setTransform(transform);

        // Draw character
        canvas.drawString(font.getFont(context), style.fontSize, char, 0, 0);

        canvas.restoreContext();

        // Advance X with slight randomness
        final charAdvance = font.getFont(context).glyphMetrics(char.codeUnitAt(0)).advanceWidth * style.fontSize;
        currentX += charAdvance + (_random.nextDouble() * 2 * style.randomnessLevel);
      }

      // Add space between words with randomness
      currentX += spaceWidth + (_random.nextDouble() * 4 * style.randomnessLevel);
      index++;
    }

    return index;
  }
}
