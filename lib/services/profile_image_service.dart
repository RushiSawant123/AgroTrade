import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileImageService {
  static final ImagePicker _picker = ImagePicker();
  static final SupabaseClient _supabase = Supabase.instance.client;

  static const String _bucketName = 'profile-images(helper)'; // ✅ EXACT NAME

  static Future<String?> pickCropAndUploadHelperImage() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        debugPrint('❌ No Firebase user');
        return null;
      }

      // 1️⃣ Pick image
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 90,
      );
      if (picked == null) {
        debugPrint('❌ Image picking cancelled');
        return null;
      }

      // 2️⃣ Crop image
      final cropped = await ImageCropper().cropImage(
        sourcePath: picked.path,
        aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
        compressQuality: 90,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Crop Image',
            lockAspectRatio: true,
          ),
        ],
      );
      if (cropped == null) {
        debugPrint('❌ Cropping cancelled');
        return null;
      }

      final file = File(cropped.path);

      // 3️⃣ Unique filename (VERY IMPORTANT)
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final path = 'helpers/${user.uid}_$timestamp.jpg';

      debugPrint('⬆️ Uploading to $_bucketName/$path');

      // 4️⃣ Upload to Supabase Storage
      await _supabase.storage.from(_bucketName).upload(
            path,
            file,
            fileOptions: const FileOptions(
              upsert: true,
              contentType: 'image/jpeg',
            ),
          );

      // 5️⃣ Get public URL
      final publicUrl =
          _supabase.storage.from(_bucketName).getPublicUrl(path);

      debugPrint('✅ Uploaded image URL: $publicUrl');

      // 6️⃣ Save URL in helpers table
      await _supabase.from('helpers').update({
        'profile_image': publicUrl,
      }).eq('firebase_uid', user.uid);

      debugPrint('✅ Profile image saved in DB');

      return publicUrl;
    } catch (e, stack) {
      debugPrint('❌ Profile image upload failed: $e');
      debugPrint(stack.toString());
      return null;
    }
  }
}
