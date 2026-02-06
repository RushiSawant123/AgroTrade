import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorage {
  SecureStorage._internal();

  static final SecureStorage instance = SecureStorage._internal();

  /// 🔐 Single secure storage instance
  final FlutterSecureStorage _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock,
    ),
  );

  // ---------------- WRITE ----------------
  Future<void> write({
    required String key,
    required String value,
  }) async {
    await _storage.write(key: key, value: value);
  }

  // ---------------- READ ----------------
  Future<String?> read({
    required String key,
  }) async {
    return await _storage.read(key: key);
  }

  // ---------------- DELETE ----------------
  Future<void> delete({
    required String key,
  }) async {
    await _storage.delete(key: key);
  }

  // ---------------- CLEAR ALL ----------------
  Future<void> clearAll() async {
    await _storage.deleteAll();
  }
}
