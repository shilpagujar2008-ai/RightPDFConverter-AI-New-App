import 'dart:convert';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:encrypt/encrypt.dart' as enc;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class EncryptionService {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );
  static const _keyStorageKey = 'rightpdf_enc_key';

  Future<enc.Key> _getOrCreateKey() async {
    String? stored = await _storage.read(key: _keyStorageKey);
    if (stored == null) {
      final key = enc.Key.fromSecureRandom(32);
      stored = base64Encode(key.bytes);
      await _storage.write(key: _keyStorageKey, value: stored);
    }
    return enc.Key(Uint8List.fromList(base64Decode(stored)));
  }

  Future<Uint8List> encryptBytes(Uint8List data) async {
    final key = await _getOrCreateKey();
    final iv = enc.IV.fromSecureRandom(16);
    final encrypter = enc.Encrypter(enc.AES(key, mode: enc.AESMode.cbc));
    final encrypted = encrypter.encryptBytes(data, iv: iv);
    // Prepend IV to encrypted data
    return Uint8List.fromList([...iv.bytes, ...encrypted.bytes]);
  }

  Future<Uint8List> decryptBytes(Uint8List data) async {
    final key = await _getOrCreateKey();
    final iv = enc.IV(data.sublist(0, 16));
    final encryptedData = enc.Encrypted(data.sublist(16));
    final encrypter = enc.Encrypter(enc.AES(key, mode: enc.AESMode.cbc));
    return Uint8List.fromList(encrypter.decryptBytes(encryptedData, iv: iv));
  }

  String hashPin(String pin) {
    return sha256.convert(utf8.encode('rightpdf_$pin')).toString();
  }

  bool verifyPin(String pin, String hash) {
    return hashPin(pin) == hash;
  }
}
