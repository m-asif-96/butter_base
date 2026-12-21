import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';

/// Reusable Firebase Storage image uploader for Web & Mobile.
/// Uploads bakery photos (products, categories, hero banner, custom cakes)
/// and returns the public download URL to store in Firestore.
class FirebaseStorageService {
  FirebaseStorageService({FirebaseStorage? storage})
      : _storage = storage ?? FirebaseStorage.instance;

  final FirebaseStorage _storage;

  Future<String> uploadImage({
    required String folder,
    required String fileName,
    required Uint8List bytes,
    String contentType = 'image/jpeg',
  }) async {
    final safeName = fileName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final path = '$folder/${DateTime.now().millisecondsSinceEpoch}_$safeName';
    final ref = _storage.ref().child(path);
    await ref.putData(
      bytes,
      SettableMetadata(contentType: contentType),
    );
    return ref.getDownloadURL();
  }

  Future<void> deleteByUrl(String url) async {
    if (!url.startsWith('http')) return;
    try {
      await _storage.refFromURL(url).delete();
    } catch (_) {
      // Ignore missing or external URLs safely.
    }
  }
}
