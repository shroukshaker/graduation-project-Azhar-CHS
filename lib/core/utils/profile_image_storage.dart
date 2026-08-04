import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class ProfileImageStorage {
  static const String _profileImageFileName = 'profile_image.jpg';
  
  /// Save a picked image file into app documents/profile_images and return saved path
  /// Always saves with the same filename to ensure persistence
  static Future<String> saveFile(File pickedFile) async {
    final appDir = await getApplicationDocumentsDirectory();
    final imagesDir = Directory(p.join(appDir.path, 'profile_images'));
    if (!await imagesDir.exists()) await imagesDir.create(recursive: true);
    
    // Always use the same filename to ensure the new image replaces the old one
    final saved = await pickedFile.copy(p.join(imagesDir.path, _profileImageFileName));
    return saved.path;
  }

  /// Get the saved profile image path if it exists
  static Future<String?> getSavedImagePath() async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final imagesDir = Directory(p.join(appDir.path, 'profile_images'));
      final imagePath = p.join(imagesDir.path, _profileImageFileName);
      
      final file = File(imagePath);
      if (await file.exists()) {
        return imagePath;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Optionally remove a saved image file
  static Future<void> deleteFile(String path) async {
    try {
      final file = File(
        path.startsWith('file:') ? Uri.parse(path).toFilePath() : path,
      );
      if (await file.exists()) await file.delete();
    } catch (_) {}
  }
  
  /// Clear the saved profile image
  static Future<void> clearProfileImage() async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final imagesDir = Directory(p.join(appDir.path, 'profile_images'));
      final imagePath = p.join(imagesDir.path, _profileImageFileName);
      
      final file = File(imagePath);
      if (await file.exists()) await file.delete();
    } catch (_) {}
  }
}
