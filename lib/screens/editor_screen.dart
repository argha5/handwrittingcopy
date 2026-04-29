import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../widgets/style_settings_panel.dart';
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Type Mode'),
        actions: [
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
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextField(
                controller: _textController,
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                decoration: const InputDecoration(
                  hintText: 'Type your text here...',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
          ),
          // Settings Panel
          const Expanded(
            flex: 1,
            child: StyleSettingsPanel(),
          ),
        ],
      ),
    );
  }
}
