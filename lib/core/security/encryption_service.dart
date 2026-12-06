import 'dart:convert';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:encrypt/encrypt.dart' as enc;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class EncryptionService {
  static const _saltKey = 'siginak_salt';
  static const _verificationKey = 'siginak_verification';
  static const _verificationPlaintext = 'SIGINAK_VERIFY_OK';
  static const _iterKey = 'siginak_iterations';
  // Eski sürümlerle oluşturulmuş günlükler 10.000 yineleme kullanıyordu.
  // Kayıtlı sayı yoksa eski değer varsayılır; yeni PIN'ler daha yüksek sayı alır.
  static const _legacyIterations = 10000;
  static const _newIterations = 150000;

  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  Uint8List? _derivedKey;

  // Derives a 32-byte AES key from pin using PBKDF2-HmacSHA256.
  // Generates a random 16-byte salt and stores it securely.
  Future<String> deriveAndStoreKey(String pin) async {
    final salt = _randomBytes(16);
    await _storage.write(key: _saltKey, value: base64Encode(salt));

    await _storage.write(key: _iterKey, value: '$_newIterations');
    _derivedKey = await Isolate.run(() => _pbkdf2(pin, salt, _newIterations, 32));

    // Store a verification token so we can check PIN later without storing it.
    final token = _encryptWithKey(_verificationPlaintext, _derivedKey!);
    await _storage.write(key: _verificationKey, value: token);

    return base64Encode(_derivedKey!);
  }

  // Loads salt, re-derives key from pin, attempts to decrypt verification token.
  Future<bool> verifyPin(String pin) async {
    final saltB64 = await _storage.read(key: _saltKey);
    if (saltB64 == null) return false;

    final salt = base64Decode(saltB64);
    final iterations =
        int.tryParse(await _storage.read(key: _iterKey) ?? '') ??
            _legacyIterations;
    final key = await Isolate.run(() => _pbkdf2(pin, salt, iterations, 32));

    final tokenEncoded = await _storage.read(key: _verificationKey);
    if (tokenEncoded == null) return false;

    try {
      // token is stored as "ciphertext:iv"
      final parts = tokenEncoded.split(':');
      if (parts.length != 2) return false;
      final decrypted = _decryptWithKey(parts[0], parts[1], key);
      if (decrypted == _verificationPlaintext) {
        _derivedKey = key;
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  // Returns true if a PIN salt already exists in secure storage.
  Future<bool> hasPinSet() async {
    final salt = await _storage.read(key: _saltKey);
    return salt != null;
  }

  // Synchronous encrypt using the currently loaded derived key.
  // Returns "ciphertext:ivBase64"
  String encrypt(String plainText) {
    if (_derivedKey == null)
      throw StateError(
          'Key not initialized. Call deriveAndStoreKey or verifyPin first.');
    return _encryptWithKey(plainText, _derivedKey!);
  }

  // Synchronous decrypt. cipherText is base64, ivBase64 is base64-encoded IV.
  String decrypt(String cipherText, String ivBase64) {
    if (_derivedKey == null) throw StateError('Key not initialized.');
    return _decryptWithKey(cipherText, ivBase64, _derivedKey!);
  }

  String _encryptWithKey(String plainText, Uint8List key) {
    final iv = _randomBytes(16);
    final encKey = enc.Key(key);
    final encIv = enc.IV(iv);
    final encrypter = enc.Encrypter(enc.AES(encKey, mode: enc.AESMode.cbc));
    final encrypted = encrypter.encrypt(plainText, iv: encIv);
    return '${encrypted.base64}:${base64Encode(iv)}';
  }

  String _decryptWithKey(String cipherBase64, String ivBase64, Uint8List key) {
    final iv = base64Decode(ivBase64);
    final encKey = enc.Key(key);
    final encIv = enc.IV(iv);
    final encrypter = enc.Encrypter(enc.AES(encKey, mode: enc.AESMode.cbc));
    return encrypter.decrypt64(cipherBase64, iv: encIv);
  }

  static Uint8List _pbkdf2(
      String password, Uint8List salt, int iterations, int keyLength) {
    final passwordBytes = utf8.encode(password);
    // Kullanılmayan 'block' değişkeni kaldırıldı.
    var blockCount = (keyLength / 32).ceil();

    var output = <int>[];
    for (var i = 1; i <= blockCount; i++) {
      output.addAll(_pbkdf2Block(passwordBytes, salt, iterations, i));
    }
    return Uint8List.fromList(output.sublist(0, keyLength));
  }

  static Uint8List _pbkdf2Block(
      List<int> password, Uint8List salt, int iterations, int blockIndex) {
    final hmac = Hmac(sha256, password);

    // U1 = PRF(Password, Salt || INT(i))
    final saltWithIndex = Uint8List(salt.length + 4);
    saltWithIndex.setAll(0, salt);
    saltWithIndex[salt.length] = (blockIndex >> 24) & 0xff;
    saltWithIndex[salt.length + 1] = (blockIndex >> 16) & 0xff;
    saltWithIndex[salt.length + 2] = (blockIndex >> 8) & 0xff;
    saltWithIndex[salt.length + 3] = blockIndex & 0xff;

    var u = Uint8List.fromList(hmac.convert(saltWithIndex).bytes);
    var result = Uint8List.fromList(u);

    for (var i = 1; i < iterations; i++) {
      u = Uint8List.fromList(hmac.convert(u).bytes);
      for (var j = 0; j < result.length; j++) {
        result[j] ^= u[j];
      }
    }
    return result;
  }

  Uint8List _randomBytes(int length) {
    final rng = Random.secure();
    return Uint8List.fromList(List.generate(length, (_) => rng.nextInt(256)));
  }
}
