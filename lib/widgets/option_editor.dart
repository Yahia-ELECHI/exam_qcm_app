import 'dart:io';
import 'package:flutter/material.dart';
import 'package:desktop_drop/desktop_drop.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

class OptionEditor extends StatefulWidget {
  final String initialText;
  final String? initialImagePath;
  final Function(String text, String? imagePath) onChanged;
  final VoidCallback onDelete;

  const OptionEditor({
    Key? key,
    required this.initialText,
    this.initialImagePath,
    required this.onChanged,
    required this.onDelete,
  }) : super(key: key);

  @override
  State<OptionEditor> createState() => _OptionEditorState();
}

class _OptionEditorState extends State<OptionEditor> {
  late TextEditingController _controller;
  String? _imagePath;
  bool _isDragging = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialText);
    _imagePath = widget.initialImagePath;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _saveImage(File sourceFile) async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final imagesDir = Directory('${appDir.path}/exam_images');
      
      if (!await imagesDir.exists()) {
        await imagesDir.create(recursive: true);
      }

      final fileName = '${DateTime.now().millisecondsSinceEpoch}${path.extension(sourceFile.path)}';
      final targetPath = '${imagesDir.path}/$fileName';
      
      await sourceFile.copy(targetPath);
      
      setState(() {
        _imagePath = targetPath;
      });
      
      widget.onChanged(_controller.text, targetPath);
    } catch (e) {
      print('❌ Erreur image option: $e');
    }
  }

  void _removeImage() {
    setState(() {
      _imagePath = null;
    });
    widget.onChanged(_controller.text, null);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      labelText: 'Texte de l\'option',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onChanged: (value) {
                      widget.onChanged(value, _imagePath);
                    },
                  ),
                  const SizedBox(height: 8),
                  DropTarget(
                    onDragEntered: (details) {
                      setState(() => _isDragging = true);
                    },
                    onDragExited: (details) {
                      setState(() => _isDragging = false);
                    },
                    onDragDone: (details) async {
                      setState(() => _isDragging = false);
                      
                      for (var file in details.files) {
                        final extension = path.extension(file.path).toLowerCase();
                        if (['.png', '.jpg', '.jpeg', '.gif', '.webp'].contains(extension)) {
                          await _saveImage(File(file.path));
                          break;
                        }
                      }
                    },
                    child: Container(
                      height: _imagePath != null ? 100 : 60,
                      decoration: BoxDecoration(
                        color: _isDragging ? Colors.blue.withOpacity(0.1) : Colors.grey[50],
                        border: Border.all(
                          color: _isDragging ? Colors.blue : Colors.grey[300]!,
                          width: 1,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: _imagePath != null && File(_imagePath!).existsSync()
                          ? Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.file(
                                    File(_imagePath!),
                                    width: double.infinity,
                                    height: double.infinity,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                Positioned(
                                  top: 4,
                                  right: 4,
                                  child: IconButton(
                                    icon: Icon(Icons.close, size: 16),
                                    iconSize: 16,
                                    padding: EdgeInsets.all(4),
                                    constraints: BoxConstraints(),
                                    style: IconButton.styleFrom(
                                      backgroundColor: Colors.red.withOpacity(0.8),
                                      foregroundColor: Colors.white,
                                    ),
                                    onPressed: _removeImage,
                                  ),
                                ),
                              ],
                            )
                          : Center(
                              child: Text(
                                _isDragging ? '📷' : '+ Image',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: widget.onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
