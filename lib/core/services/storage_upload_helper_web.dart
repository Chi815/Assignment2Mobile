import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Web implementation: passes Uint8List directly to Supabase upload.
Future<void> uploadPlatformFileImpl(
  SupabaseClient client,
  String bucket,
  String path,
  Uint8List bytes, {
  FileOptions? fileOptions,
}) async {
  await client.storage.from(bucket).upload(
    path,
    bytes,
    fileOptions: fileOptions ?? const FileOptions(cacheControl: '3600', upsert: false),
  );
}
