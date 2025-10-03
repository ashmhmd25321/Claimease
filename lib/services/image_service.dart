import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:permission_handler/permission_handler.dart';

class ImageService {
  static final ImagePicker _picker = ImagePicker();

  // Check camera permission
  static Future<bool> checkCameraPermission() async {
    final status = await Permission.camera.status;
    if (status.isGranted) {
      return true;
    }

    final result = await Permission.camera.request();
    return result.isGranted;
  }

  // Check photo library permission
  static Future<bool> checkPhotoLibraryPermission() async {
    final status = await Permission.photos.status;
    if (status.isGranted) {
      return true;
    }

    final result = await Permission.photos.request();
    return result.isGranted;
  }

  // Capture photo using camera
  static Future<File?> capturePhoto() async {
    try {
      // Check camera permission
      if (!await checkCameraPermission()) {
        throw Exception('Camera permission denied');
      }

      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1080,
      );

      if (photo != null) {
        return File(photo.path);
      }

      return null;
    } catch (e) {
      throw Exception('Failed to capture photo: $e');
    }
  }

  // Pick photo from gallery
  static Future<File?> pickPhotoFromGallery() async {
    try {
      // Check photo library permission
      if (!await checkPhotoLibraryPermission()) {
        throw Exception('Photo library permission denied');
      }

      final XFile? photo = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1080,
      );

      if (photo != null) {
        return File(photo.path);
      }

      return null;
    } catch (e) {
      throw Exception('Failed to pick photo from gallery: $e');
    }
  }

  // Pick multiple photos from gallery
  static Future<List<File>> pickMultiplePhotosFromGallery(
      {int maxImages = 5}) async {
    try {
      // Check photo library permission
      if (!await checkPhotoLibraryPermission()) {
        throw Exception('Photo library permission denied');
      }

      final List<XFile> photos = await _picker.pickMultiImage(
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1080,
      );

      if (photos.length > maxImages) {
        throw Exception('Maximum $maxImages photos allowed');
      }

      return photos.map((photo) => File(photo.path)).toList();
    } catch (e) {
      throw Exception('Failed to pick photos from gallery: $e');
    }
  }

  // Compress image
  static Future<File> compressImage(File imageFile, {int quality = 80}) async {
    try {
      // Get temporary directory
      final tempDir = await getTemporaryDirectory();

      // Generate compressed file path
      final fileName = path.basename(imageFile.path);
      final compressedPath = path.join(tempDir.path, 'compressed_$fileName');

      // Compress image
      final compressedFile = await FlutterImageCompress.compressAndGetFile(
        imageFile.absolute.path,
        compressedPath,
        quality: quality,
        minWidth: 800,
        minHeight: 600,
        format: CompressFormat.jpeg,
      );

      if (compressedFile != null) {
        return File(compressedFile.path);
      } else {
        throw Exception('Failed to compress image');
      }
    } catch (e) {
      throw Exception('Failed to compress image: $e');
    }
  }

  // Compress multiple images
  static Future<List<File>> compressImages(List<File> imageFiles,
      {int quality = 80}) async {
    try {
      final List<File> compressedImages = [];

      for (final imageFile in imageFiles) {
        final compressedImage =
            await compressImage(imageFile, quality: quality);
        compressedImages.add(compressedImage);
      }

      return compressedImages;
    } catch (e) {
      throw Exception('Failed to compress images: $e');
    }
  }

  // Get image file size in MB
  static double getImageSizeInMB(File imageFile) {
    final bytes = imageFile.lengthSync();
    return bytes / (1024 * 1024);
  }

  // Check if image size is acceptable (less than 5MB)
  static bool isImageSizeAcceptable(File imageFile) {
    return getImageSizeInMB(imageFile) <= 5.0;
  }

  // Get image dimensions
  static Future<Map<String, int>> getImageDimensions(File imageFile) async {
    try {
      // This would typically use a package like image_downloader or similar
      // For now, we'll return placeholder values
      return {
        'width': 1920,
        'height': 1080,
      };
    } catch (e) {
      throw Exception('Failed to get image dimensions: $e');
    }
  }

  // Delete temporary files
  static Future<void> deleteTempFiles(List<File> files) async {
    try {
      for (final file in files) {
        if (await file.exists()) {
          await file.delete();
        }
      }
    } catch (e) {
      print('Failed to delete temporary files: $e');
    }
  }

  // Get file extension
  static String getFileExtension(File file) {
    return path.extension(file.path).toLowerCase();
  }

  // Check if file is a valid image
  static bool isValidImageFile(File file) {
    final extension = getFileExtension(file);
    const validExtensions = ['.jpg', '.jpeg', '.png', '.gif', '.bmp', '.webp'];
    return validExtensions.contains(extension);
  }

  // Create thumbnail (simplified version)
  static Future<File> createThumbnail(File imageFile, {int size = 200}) async {
    try {
      final tempDir = await getTemporaryDirectory();
      final fileName = path.basename(imageFile.path);
      final thumbnailPath = path.join(tempDir.path, 'thumb_$fileName');

      final thumbnailFile = await FlutterImageCompress.compressAndGetFile(
        imageFile.absolute.path,
        thumbnailPath,
        quality: 70,
        minWidth: size,
        minHeight: size,
        format: CompressFormat.jpeg,
      );

      if (thumbnailFile != null) {
        return File(thumbnailFile.path);
      } else {
        throw Exception('Failed to create thumbnail');
      }
    } catch (e) {
      throw Exception('Failed to create thumbnail: $e');
    }
  }
}
