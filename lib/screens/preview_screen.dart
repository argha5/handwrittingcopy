import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:printing/printing.dart';
import '../providers/app_state.dart';
import '../services/pdf_generator_service.dart';

class PreviewScreen extends StatelessWidget {
  const PreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Preview Handwriting'),
      ),
      body: Consumer<AppState>(
        builder: (context, appState, child) {
          final pdfService = PdfGeneratorService();

          return PdfPreview(
            build: (format) => pdfService.generatePdf(
              appState.text.isEmpty ? "Type some text to see the handwriting preview..." : appState.text,
              appState.style,
              appState.template,
            ),
            allowPrinting: true,
            allowSharing: true,
            canChangeOrientation: false,
            canChangePageFormat: false,
            canDebug: false,
          );
        },
      ),
    );
  }
}
