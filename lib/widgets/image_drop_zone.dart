import 'dart:io';
import 'package:flutter/material.dart';
import 'package:desktop_drop/desktop_drop.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

class ImageDropZone extends StatefulWidget {
  final String? initialImagePath;
  final Function(String?) onImageChanged;

  const ImageDropZone({
    Key? key,
    this.initialImagePath,
    required this.onImageChanged,
  }) : super(key: key);

  @override
  State<ImageDropZone> createState() => _ImageDropZoneState();
}

class _ImageDropZoneState extends State<ImageDropZone> {
  String? _imagePath;
  bool _isDragging = false;

  @override
  void initState() {
    super.initState();
    _imagePath = widget.initialImagePath;
    print('🖼️ ImageDropZone initState: imagePath = $_imagePath');
    if (_imagePath != null) {
      final exists = File(_imagePath!).existsSync();
      print('🖼️ Fichier existe? $exists');
      if (!exists) {
        print('❌ Fichier introuvable: $_imagePath');
      }
    }
  }

  @override
  void didUpdateWidget(ImageDropZone oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialImagePath != oldWidget.initialImagePath) {
      setState(() {
        _imagePath = widget.initialImagePath;
      });
    }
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
      
      widget.onImageChanged(targetPath);
    } catch (e) {
      print('❌ Erreur lors de la sauvegarde de l\'image: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    }
  }

  void _removeImage() {
    setState(() {
      _imagePath = null;
    });
    widget.onImageChanged(null);
  }

  @override
  Widget build(BuildContext context) {
    return DropTarget(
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
        height: _imagePath != null ? 300 : 200,
        decoration: BoxDecoration(
          color: _isDragging ? Colors.blue.withOpacity(0.1) : Colors.grey[100],
          border: Border.all(
            color: _isDragging ? Colors.blue : Colors.grey[300]!,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: _imagePath != null && File(_imagePath!).existsSync()
            ? Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(
                      File(_imagePath!),
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        print('❌ Erreur chargement image: $error');
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.broken_image, size: 64, color: Colors.red),
                              SizedBox(height: 8),
                              Text('Erreur de chargement', style: TextStyle(color: Colors.red)),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: IconButton(
                      icon: Icon(Icons.close, color: Colors.white),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.red.withOpacity(0.8),
                      ),
                      onPressed: _removeImage,
                    ),
                  ),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.cloud_upload_outlined,
                    size: 64,
                    color: _isDragging ? Colors.blue : Colors.grey[400],
                  ),
                  SizedBox(height: 16),
                  Text(
                    _isDragging
                        ? 'Déposez l\'image ici'
                        : 'Glissez-déposez une image',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: _isDragging ? Colors.blue : Colors.grey[700],
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Formats: PNG, JPG, GIF, WebP',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
