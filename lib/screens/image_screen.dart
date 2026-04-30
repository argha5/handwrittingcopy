import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import 'editor_screen.dart';

class ImageScreen extends StatefulWidget {
  const ImageScreen({super.key});

  @override
  State<ImageScreen> createState() => _ImageScreenState();
}

class _ImageScreenState extends State<ImageScreen> {
  final ImagePicker _picker = ImagePicker();
  XFile? _imageFile;
  final TextEditingController _textController = TextEditingController();

  Future<void> _pickImage(ImageSource source) async {
    try {
      final pickedFile = await _picker.pickImage(source: source);
      if (pickedFile != null) {
        if (!mounted) return;
        setState(() {
          _imageFile = pickedFile;
        });

        // Simulating basic OCR or user instruction
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Image loaded. Please manually transcribe the text below.')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error picking image: $e')),
      );
    }
  }

  void _sendToEditor() {
    final text = _textController.text;
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter some text before sending to editor.')),
      );
      return;
    }

    // Update AppState
    context.read<AppState>().setText(text);

    // Navigate to Editor
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const EditorScreen()),
    );
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // For smaller screens, we use a vertical split. For larger, horizontal.
    final isDesktop = MediaQuery.of(context).size.width > 800;

    Widget imageSection = Container(
      width: double.infinity,
      height: isDesktop ? double.infinity : 300,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      child: _imageFile != null
          ? Image.file(File(_imageFile!.path), fit: BoxFit.contain)
          : Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.image, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => _pickImage(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Load Image from Gallery'),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton.icon(
                    onPressed: () => _pickImage(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Take a Photo'),
                  ),
                ],
              ),
            ),
    );

    Widget editorSection = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Transcribe Text',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        const Text(
          'Read the text from the image and type it here. Since this is the non-AI MVP, automatic OCR is disabled.',
          style: TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: TextField(
              controller: _textController,
              maxLines: null,
              expands: true,
              textAlignVertical: TextAlignVertical.top,
              decoration: const InputDecoration(
                hintText: 'Type extracted text here...',
                border: InputBorder.none,
                contentPadding: EdgeInsets.all(16),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton.icon(
            onPressed: _sendToEditor,
            icon: const Icon(Icons.send),
            label: const Text('Send to Type Mode Editor', style: TextStyle(fontSize: 16)),
          ),
        )
      ],
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Image Mode (Manual OCR)'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: isDesktop
            ? Row(
                children: [
                  Expanded(flex: 1, child: imageSection),
                  const SizedBox(width: 24),
                  Expanded(flex: 1, child: editorSection),
                ],
              )
            : Column(
                children: [
                  imageSection,
                  const SizedBox(height: 24),
                  Expanded(child: editorSection),
                ],
              ),
      ),
    );
  }
}
