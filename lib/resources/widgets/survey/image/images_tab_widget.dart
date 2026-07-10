import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:nylo_framework/nylo_framework.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import '../../../../app/controllers/form_controller.dart';
import 'image_preview.dart';
import 'media_service.dart';

class ImagesTab extends NyStateManaged {
  ImagesTab({
    super.key,
    super.id,
    required this.loaiId,
    required this.controller,
  }) : super(baseState: state, child: () => _ImagesTabState());

  final String? loaiId;
  final FormController controller;

  static const String state = "images_tab";

  static action(String action, {dynamic data, String? id}) =>
      stateAction(action, data: data, state: state, id: id);
}

class _ImagesTabState extends NyState<ImagesTab> {
  List<File> _selectedImages = [];

  @override
  get init => () {
    // ==== THÊM MỚI: nếu đang sửa và đã có ảnh cũ (nạp qua
    // controller.loadInitialData) thì hiển thị lại các ảnh đó. Chỉ giữ
    // những file thực sự còn tồn tại trên máy (tránh lỗi nếu file đã bị xoá) ====
    if (widget.controller.imagePaths.isNotEmpty) {
      _selectedImages = widget.controller.imagePaths
          .map((path) => File(path))
          .where((file) => file.existsSync())
          .toList();
    }
    // ================================================================================
  };

  @override
  Map<String, Function> get stateActions => {
    "my_action": (data) {},
    "clear_data": () {},
  };

  @override
  Widget view(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(Icons.image_outlined, color: Colors.blue.shade700, size: 22),
              const SizedBox(width: 8),
              const Text(
                "Hình ảnh đính kèm",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const Spacer(),
              if (_selectedImages.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    "${_selectedImages.length} ảnh",
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.blue.shade700,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          ImagePreview(
            images: _selectedImages,
            onAddPressed: () {
              MediaService.showImageSourceBottomSheet(
                context: context,
                onImageSelected: (File file) async {
                  String? savedPath = await _saveImageToAppDirectory(file);
                  if (savedPath != null) {
                    setState(() {
                      _selectedImages.add(File(savedPath));
                    });
                    await _syncImagesToController();
                  }
                },
                onMultiImageSelected: (List<File> files) async {
                  List<File> savedFiles = [];
                  for (var file in files) {
                    String? savedPath = await _saveImageToAppDirectory(file);
                    if (savedPath != null) {
                      savedFiles.add(File(savedPath));
                    }
                  }
                  if (savedFiles.isNotEmpty) {
                    setState(() {
                      _selectedImages.addAll(savedFiles);
                    });
                    _syncImagesToController();
                  }
                },
              );
            },
            onRemovePressed: (int index) async {
              try {
                final fileToDelete = _selectedImages[index];
                if (fileToDelete.existsSync()) {
                  fileToDelete.deleteSync();
                }
              } catch (e) {
                print("Không xóa được file vật lý: $e");
              }
              setState(() {
                _selectedImages.removeAt(index);
              });

              await _syncImagesToController();
            },
          ),
        ],
      ),
    );
  }

  Future<String?> _saveImageToAppDirectory(File imageFile) async {
    try {
      final Directory appDocumentsDir =
          await getApplicationDocumentsDirectory();
      String fileName =
          'survey${DateTime.now().millisecondsSinceEpoch}${p.extension(imageFile.path)}';
      String targetPath = p.join(appDocumentsDir.path, fileName);
      File savedFile = await imageFile.copy(targetPath);
      return savedFile.path;
    } catch (e) {
      showToastNotification(
        context,
        id: 'danger',
        description: "Lỗi lưu ảnh bằng path_provider trong FormWidget: $e",
      );
      return null;
    }
  }

  Future<List<String>> _saveAllImagesToAppDirectory(
    List<File> imageFiles,
  ) async {
    List<String> savedPaths = [];
    for (File file in imageFiles) {
      String? savedPath = await _saveImageToAppDirectory(file);
      if (savedPath != null) {
        savedPaths.add(savedPath);
      }
    }
    return savedPaths;
  }

  Future<String> _syncImagesToController() async {
    // ==== THÊM MỚI: chỉ lưu (copy file) những ảnh MỚI thêm vào, tránh copy
    // lại các ảnh cũ (đã có sẵn trong controller.imagePaths khi sửa phiếu) ====
    final List<String> alreadySavedPaths = widget.controller.imagePaths;
    final List<File> newImages = _selectedImages
        .where((file) => !alreadySavedPaths.contains(file.path))
        .toList();
    final List<File> unchangedImages = _selectedImages
        .where((file) => alreadySavedPaths.contains(file.path))
        .toList();

    List<String> newSavedPaths = newImages.isNotEmpty
        ? await _saveAllImagesToAppDirectory(newImages)
        : [];

    final List<String> finalPaths = [
      ...unchangedImages.map((f) => f.path),
      ...newSavedPaths,
    ];
    // ================================================================================

    widget.controller.imagePaths = finalPaths;
    return jsonEncode(finalPaths);
  }

  @override
  void dispose() {
    _selectedImages.clear();
    super.dispose();
  }
}
