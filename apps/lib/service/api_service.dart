import 'package:flutter/foundation.dart';

class ApiService {
  static const String ipAddress = '10.77.35.134';
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:3000/api';
    }
    return 'http://$ipAddress:3000/api';
  }

  // static const String vpsIpAddress = 'http://#vps:3000';
  // static String get baseUrl {
  //   if (kIsWeb) {
  //     return 'http://localhost:3000/api';
  //   }
  //   return '$vpsIpAddress/api';
  // }
}
