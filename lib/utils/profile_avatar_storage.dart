import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';

/// Firebase Storage path: `profile_images/{uid}/avatar.jpg`
class ProfileAvatarStorage {
  ProfileAvatarStorage._();

  static const String storageFolder = 'profile_images';

  static String storagePath(String uid) => '$storageFolder/$uid/avatar.jpg';

  static Future<String> uploadJpeg(Uint8List bytes, String uid) async {
    final ref = FirebaseStorage.instance.ref().child(storagePath(uid));
    await ref.putData(
      bytes,
      SettableMetadata(contentType: 'image/jpeg'),
    );
    return ref.getDownloadURL();
  }
}
