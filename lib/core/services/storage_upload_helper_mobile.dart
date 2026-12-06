import 'dart:io';
import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Mobile implementation: writes bytes to a temp File, then uploads.
Future<void> uploadPlatformFileImpl(
  SupabaseClient client,
  String bucket,
  String path,
  Uint8List bytes, {
  FileOptions? fileOptions,
}) async {
  final tempFile = File(
    '${Directory.systemTemp.path}/${DateTime.now().millisecondsSinceEpoch}',
  )..writeAsBytesSync(bytes);
  await client.storage.from(bucket).upload(
    path,
    tempFile,
    fileOptions: fileOptions ?? const FileOptions(cacheControl: '3600', upsert: false),
  );
}
