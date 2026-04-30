import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import 'package:printing/printing.dart';
import '../widgets/style_settings_panel.dart';
import '../services/pdf_generator_service.dart';
import 'preview_screen.dart';

class EditorScreen extends StatefulWidget {
  const EditorScreen({super.key});

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  final TextEditingController _textController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final text = context.read<AppState>().text;
    _textController.text = text;
    _textController.addListener(() {
      context.read<AppState>().setText(_textController.text);
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isWideScreen = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('Type Mode'),
        actions: [
          IconButton(
            icon: const Icon(Icons.home),
            tooltip: 'Home',
            onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
          ),
          if (!isWideScreen)
            IconButton(
              icon: const Icon(Icons.preview),
              tooltip: 'Preview PDF',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const PreviewScreen()),
                );
              },
            ),
        ],
      ),
      body: Row(
        children: [
          // Text Input Area
          Expanded(
            flex: 2,
            child: Container(
              color: const Color(0xFFFDFBF7), // Clean paper-textured background (off-white)
              padding: const EdgeInsets.all(16.0),
              child: TextField(
                controller: _textController,
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                decoration: InputDecoration(
                  hintText: 'Start typing to see magic...',
                  hintStyle: TextStyle(color: Colors.grey[500], fontStyle: FontStyle.italic),
                  border: InputBorder.none, // Removed OutlineInputBorder for a cleaner look
                ),
              ),
            ),
          ),
          // Settings Panel
          const Expanded(
            flex: 1,
            child: StyleSettingsPanel(),
          ),
          // Split-Screen Live Preview
          if (isWideScreen)
            Expanded(
              flex: 2,
              child: Consumer<AppState>(
                builder: (context, appState, child) {
                  final pdfService = PdfGeneratorService();
                  return Container(
                    color: Colors.grey[200],
                    child: PdfPreview(
                      build: (format) => pdfService.generatePdf(
                        appState.text.isEmpty ? "Start typing to see magic..." : appState.text,
                        appState.style,
                        appState.template,
                      ),
                      allowPrinting: true,
                      allowSharing: true,
                      canChangeOrientation: false,
                      canChangePageFormat: false,
                      canDebug: false,
                    ),
                  );
                },
              ),
            ),
        ],
      ),
      floatingActionButton: !isWideScreen
          ? FloatingActionButton.extended(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const PreviewScreen()),
                );
              },
              icon: const Icon(Icons.picture_as_pdf),
              label: const Text('Generate PDF'),
            )
          : null,
    );
  }
}
