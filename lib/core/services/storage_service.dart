import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Supabase Storage service for managing product photos and profile images.
///
/// Creates and manages two buckets:
/// - `product-images` — product photos uploaded by the bakery owner
/// - `profile-images` — customer and owner profile pictures
class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  SupabaseClient get _client => Supabase.instance.client;

  // Bucket names
  static const String productImagesBucket = 'product-images';
  static const String profileImagesBucket = 'profile-images';

  // Allowed image MIME types
  static const Set<String> allowedMimeTypes = {
    'image/jpeg',
    'image/jpg',
    'image/png',
    'image/webp',
  };

  // Max file size: 5 MB
  static const int maxFileSizeBytes = 5 * 1024 * 1024;

  /// Initialize storage buckets. Call this once in main() after Supabase init.
  Future<void> initializeBuckets() async {
    try {
      // Try to create product-images bucket
      await _createBucketIfNotExists(productImagesBucket, isPublic: true);

      // Try to create profile-images bucket
      await _createBucketIfNotExists(profileImagesBucket, isPublic: true);
    } catch (e) {
      if (kDebugMode) {
        print('Storage bucket initialization failed: $e');
      }
      // Buckets may already exist; non-fatal.
    }
  }

  /// Create a bucket if it doesn't already exist.
  Future<void> _createBucketIfNotExists(
    String bucketName, {
    required bool isPublic,
  }) async {
    try {
      final buckets = await _client.storage.listBuckets();
      final exists = buckets.any((b) => b.name == bucketName);
      if (!exists) {
        await _client.storage.createBucket(
          bucketName,
          BucketOptions(public: isPublic, allowedMimeTypes: [
            'image/jpeg',
            'image/jpg',
            'image/png',
            'image/webp',
          ]),
        );
      }
    } on StorageException catch (e) {
      // Bucket may already exist (409/403); ignore.
      if (kDebugMode) {
        print('Bucket $bucketName may already exist: ${e.message}');
      }
    }
  }

  /// Validate image bytes before upload.
  ///
  /// Throws [StorageException] if the file is invalid.
  void validateImage(Uint8List bytes, String fileName) {
    // Check file size
    if (bytes.length > maxFileSizeBytes) {
      throw StorageException('File too large. Maximum size is 5 MB.');
    }

    // Check MIME type by extension
    final ext = fileName.toLowerCase();
    if (!ext.endsWith('.jpg') &&
        !ext.endsWith('.jpeg') &&
        !ext.endsWith('.png') &&
        !ext.endsWith('.webp')) {
      throw StorageException('Invalid file type. Only JPG, PNG, and WebP images are allowed.');
    }
  }

  /// Upload raw image bytes to the given bucket path.
  ///
  /// The pinned `supabase_flutter` 2.x `StorageBucket.upload` accepts a [File],
  /// so the bytes are written to a temporary file first and cleaned up afterwards.
  Future<void> _uploadBytes({
    required String bucket,
    required String path,
    required Uint8List bytes,
  }) async {
    final tempFile = File(
      '${Directory.systemTemp.path}/storage_upload_${DateTime.now().millisecondsSinceEpoch}',
    );
    await tempFile.writeAsBytes(bytes);
    try {
      await _client.storage.from(bucket).upload(
        path,
        tempFile,
        fileOptions: const FileOptions(cacheControl: '3600', upsert: false),
      );
    } finally {
      try {
        await tempFile.delete();
      } catch (_) {
        // Ignore errors while cleaning up the temporary file.
      }
    }
  }

  /// Upload a product image to the `product-images` bucket.
  ///
  /// Returns the public URL of the uploaded image.
  Future<String> uploadProductImage({
    required Uint8List imageBytes,
    required String originalFileName,
    required String productId,
  }) async {
    validateImage(imageBytes, originalFileName);

    final storedFileName = 'products/$productId/${DateTime.now().millisecondsSinceEpoch}';
    final path = '$storedFileName${_getExtension(originalFileName)}';

    try {
      await _uploadBytes(
        bucket: productImagesBucket,
        path: path,
        bytes: imageBytes,
      );

      final publicUrl = _client.storage.from(productImagesBucket).getPublicUrl(path);
      return publicUrl;
    } on StorageException catch (e) {
      throw StorageException(
        'Failed to upload product image: ${e.message}',
        statusCode: e.statusCode,
      );
    }
  }

  /// Upload a profile image to the `profile-images` bucket.
  ///
  /// Returns the public URL of the uploaded image.
  Future<String> uploadProfileImage({
    required Uint8List imageBytes,
    required String originalFileName,
    required String profileId,
  }) async {
    validateImage(imageBytes, originalFileName);

    final storedFileName = 'profiles/$profileId/${DateTime.now().millisecondsSinceEpoch}';
    final path = '$storedFileName${_getExtension(originalFileName)}';

    try {
      await _uploadBytes(
        bucket: profileImagesBucket,
        path: path,
        bytes: imageBytes,
      );

      final publicUrl = _client.storage.from(profileImagesBucket).getPublicUrl(path);
      return publicUrl;
    } on StorageException catch (e) {
      throw StorageException(
        'Failed to upload profile image: ${e.message}',
        statusCode: e.statusCode,
      );
    }
  }

  /// Delete a product image from storage.
  Future<void> deleteProductImage(String imageUrl) async {
    try {
      final path = _extractPathFromUrl(imageUrl, productImagesBucket);
      await _client.storage.from(productImagesBucket).remove([path]);
    } on StorageException catch (e) {
      if (kDebugMode) {
        print('Failed to delete product image: ${e.message}');
      }
    }
  }

  /// Delete a profile image from storage.
  Future<void> deleteProfileImage(String imageUrl) async {
    try {
      final path = _extractPathFromUrl(imageUrl, profileImagesBucket);
      await _client.storage.from(profileImagesBucket).remove([path]);
    } on StorageException catch (e) {
      if (kDebugMode) {
        print('Failed to delete profile image: ${e.message}');
      }
    }
  }

  /// Get the public URL for a stored image path.
  String getPublicUrl(String path, {required bool isProductImage}) {
    final bucket = isProductImage ? productImagesBucket : profileImagesBucket;
    return Supabase.instance.client.storage.from(bucket).getPublicUrl(path);
  }

  /// Extract the storage path from a public URL.
  String _extractPathFromUrl(String url, String bucketName) {
    // URL format: https://{project}.supabase.co/storage/v1/object/public/{bucket}/{path}
    final marker = '/object/public/$bucketName/';
    final idx = url.indexOf(marker);
    if (idx == -1) {
      // Fallback: try to extract everything after the bucket name
      final parts = url.split('/');
      final bucketIdx = parts.indexOf(bucketName);
      if (bucketIdx != -1 && bucketIdx + 1 < parts.length) {
        return parts.sublist(bucketIdx + 1).join('/');
      }
      throw StorageException('Cannot extract path from URL: $url');
    }
    return url.substring(idx + marker.length);
  }

  /// Get file extension including the dot (e.g., '.jpg').
  String _getExtension(String filePath) {
    final idx = filePath.lastIndexOf('.');
    if (idx == -1) return '';
    return filePath.substring(idx);
  }
}