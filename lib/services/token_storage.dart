import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  static const _storage = FlutterSecureStorage();
  static const _keyToken = 'auth_token';
  static const _keyId = 'auth_id';
  static const _keyNama = 'auth_nama';
  static const _keyEmail = 'auth_email';

  static Future<void> simpan(String token) =>
      _storage.write(key: _keyToken, value: token);

  static Future<String?> ambil() => _storage.read(key: _keyToken);

  static Future<void> simpanUser(Map user) async {
    await _storage.write(key: _keyId, value: (user['id'] ?? 1).toString());
    await _storage.write(key: _keyNama, value: user['nama']?.toString() ?? '');
    await _storage.write(key: _keyEmail, value: user['email']?.toString() ?? '');
  }

  static Future ambilUser() async {
    final idStr = await _storage.read(key: _keyId);
    final nama = await _storage.read(key: _keyNama);
    final email = await _storage.read(key: _keyEmail);
    if (nama == null && email == null) return null;
    return {
      'id': int.tryParse(idStr ?? '1') ?? 1,
      'nama': nama ?? 'Pengguna',
      'email': email ?? '',
    };
  }

  static Future<void> hapus() async {
    await _storage.delete(key: _keyToken);
    await _storage.delete(key: _keyId);
    await _storage.delete(key: _keyNama);
    await _storage.delete(key: _keyEmail);
  }
}