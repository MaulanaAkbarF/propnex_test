import 'dart:convert';
import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class FssSqflite {
  static const secureStorage = FlutterSecureStorage();
  static const keyName = 'db_encryption_key';

  static Future<String> getEncryptionKey() async {
    String? key = await secureStorage.read(key: keyName);
    if (key == null) {
      var random = Random.secure();
      var values = List<int>.generate(32, (i) => random.nextInt(256));
      key = base64Url.encode(values);
      await secureStorage.write(key: keyName, value: key);
    }
    return key;
  }
}