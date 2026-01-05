import 'dart:io';
import 'package:flutter/foundation.dart';

class Constants {
  static String get baseUrl {
    if (kIsWeb) {
      return "http://localhost:8000/api";
    }

    if (Platform.isAndroid) {
      return "http://10.0.2.2:8000/api";
    }

    return "http://localhost:8000/api";
  }

  static String get baseImageUrl {
    if (kIsWeb) {
      return "http://localhost:8000/storage";
    }

    if (Platform.isAndroid) {
      return "http://10.0.2.2:8000/storage";
    }

    return "http://localhost:8000/storage";
  }
}
