import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../models/handwriting_style.dart';
import '../models/page_template.dart';

// Record to pass data to the isolate
class PdfIsolateData {
  final String text;
  final HandwritingStyle style;
  final PageTemplate template;
  final Uint8List? fontData;

  PdfIsolateData(this.text, this.style, this.template, this.fontData);
}

// Top-level function for compute isolate
Future<Uint8List> _generatePdfIsolate(PdfIsolateData data) async {
  final pdf = pw.Document();
  final Random random = Random();

  pw.Font font;
  if (data.fontData != null) {
    font = pw.Font.ttf(data.fontData!.buffer.asByteData());
  } else {
    font = pw.Font.courierOblique();
  }

  // A4 size
  final pageFormat = PdfPageFormat.a4;
  final usableWidth = pageFormat.availableWidth - data.template.marginLeft - data.template.marginRight;
  final usableHeight = pageFormat.availableHeight - data.template.marginTop - data.template.marginBottom;

  // Split text into words, keeping newline characters separate for accurate line breaking
  final rawWords = data.text.split(RegExp(r'(\s+)'));
  final words = <String>[];
  for (var w in rawWords) {
    if (w.contains('\n')) {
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

  void drawTemplateBackground(PdfGraphics canvas, PdfPoint size, PageTemplate template) {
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
         canvas.drawLine(20, 0, 20, size.y);
         canvas.strokePath();
      }
    }
  }

  int renderHandwriting(pw.Context context, PdfGraphics canvas, PdfPoint size, List<String> words, int startIndex, HandwritingStyle style, pw.Font font, double lineSpacing) {
    double currentX = 0;
    double currentY = size.y - lineSpacing;

    final spaceWidth = style.fontSize * 0.5 * style.spacingDensity;
    final lineHeight = lineSpacing;

    canvas.setFillColor(PdfColor(0, 0, 0, style.inkDensity));

    int index = startIndex;
    while (index < words.length) {
      var word = words[index];

      if (word == '\n') {
        currentX = 0;
        currentY -= lineHeight;
        currentY += (random.nextDouble() - 0.5) * 2 * style.randomnessLevel;
        index++;
        continue;
      }

      double wordWidth = word.length * (style.fontSize * 0.5);

      if (currentX + wordWidth > size.x && currentX > 0) {
        currentX = 0;
        currentY -= lineHeight;
        currentY += (random.nextDouble() - 0.5) * 2 * style.randomnessLevel;
      }

      if (currentY < 0) {
         return index;
      }

      for (int i = 0; i < word.length; i++) {
        final char = word[i];

        final baselineShift = (random.nextDouble() - 0.5) * 4 * style.randomnessLevel;
        final rotation = (random.nextDouble() - 0.5) * 0.1 * style.randomnessLevel + style.slantAngle;

        canvas.saveContext();

        final transform = Matrix4.translationValues(currentX, currentY + baselineShift, 0)
          ..multiply(Matrix4.rotationZ(rotation));
        canvas.setTransform(transform);

        canvas.drawString(font.getFont(context), style.fontSize, char, 0, 0);

        canvas.restoreContext();

        final charAdvance = (style.fontSize * 0.5) + (random.nextDouble() * 2 * style.randomnessLevel);
        currentX += charAdvance;
      }

      currentX += spaceWidth + (random.nextDouble() * 4 * style.randomnessLevel);
      index++;
    }

    return index;
  }

  while (currentWordIndex < words.length) {
    pdf.addPage(
      pw.Page(
        pageFormat: pageFormat,
        margin: pw.EdgeInsets.only(
          top: data.template.marginTop,
          bottom: data.template.marginBottom,
          left: data.template.marginLeft,
          right: data.template.marginRight,
        ),
        build: (pw.Context context) {
          return pw.CustomPaint(
            size: PdfPoint(usableWidth, usableHeight),
            painter: (PdfGraphics canvas, PdfPoint size) {
              drawTemplateBackground(canvas, size, data.template);
              currentWordIndex = renderHandwriting(context, canvas, size, words, currentWordIndex, data.style, font, data.template.lineSpacing);
            },
          );
        },
      ),
    );
  }

  return pdf.save();
}

class PdfGeneratorService {
  Future<Uint8List> generatePdf(
      String text, HandwritingStyle style, PageTemplate template) async {

    Uint8List? fontData;
    try {
      final byteData = await rootBundle.load('assets/fonts/${style.fontName}-Regular.ttf');
      fontData = byteData.buffer.asUint8List();
    } catch (e) {
      // ignore, fallback to default font
    }

    final data = PdfIsolateData(text, style, template, fontData);

    // Run the heavy PDF generation in a background isolate
    return await compute(_generatePdfIsolate, data);
  }
}
