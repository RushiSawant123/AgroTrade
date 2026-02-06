import 'package:firebase_auth/firebase_auth.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../utils/secure_storage.dart';

class FarmerSessionService {
  static final _supabase = Supabase.instance.client;
  static final _auth = FirebaseAuth.instance;

  /// Call this AFTER Firebase login / OTP success
  static Future<void> initFarmerSession() async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Firebase user not logged in');
    }

    final firebaseUid = user.uid;

    // 1️⃣ Fetch farmer by firebase_uid
    final farmer = await _supabase
        .from('farmers')
        .select('id')
        .eq('firebase_uid', firebaseUid)
        .maybeSingle();

    if (farmer == null) {
      throw Exception(
        'Farmer record not found for firebase_uid: $firebaseUid',
      );
    }

    final farmerId = farmer['id'];

    // 2️⃣ Save farmer_id to secure storage
    await SecureStorage.instance.write(
      key: 'farmer_id',
      value: farmerId,
    );

    // 3️⃣ Optional: save role (if needed later)
    await SecureStorage.instance.write(
      key: 'user_role',
      value: 'farmer',
    );

    // 4️⃣ Debug confirmation
    final stored =
        await SecureStorage.instance.read(key: 'farmer_id');
    // ignore: avoid_print
    print('✅ farmer_id saved successfully: $stored');
  }

  /// Logout cleanup (recommended)
  static Future<void> clearSession() async {
    await SecureStorage.instance.delete(key: 'farmer_id');
    await SecureStorage.instance.delete(key: 'user_role');
    await _auth.signOut();
  }
}
