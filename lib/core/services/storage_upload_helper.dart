import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'storage_upload_helper_web.dart' if (dart.library.io) 'storage_upload_helper_mobile.dart';

/// Uploads image bytes to Supabase Storage using the platform-appropriate method.
/// On web, passes `Uint8List` directly. On mobile, writes to a temp `File`.
Future<void> uploadPlatformFile(
  SupabaseClient client,
  String bucket,
  String path,
  Uint8List bytes, {
  FileOptions? fileOptions,
}) async {
  uploadPlatformFileImpl(
    client,
    bucket,
    path,
    bytes,
    fileOptions: fileOptions ?? const FileOptions(cacheControl: '3600', upsert: false),
  );
}
