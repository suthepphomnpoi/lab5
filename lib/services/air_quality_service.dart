import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/air_quality_model.dart';

class AirQualityService {
  // 🔑 API Key ฟรีจาก AQICN (https://aqicn.org/data-platform/token/)
  // สามารถสมัครฟรีได้ที่เว็บไซต์
  static const String _apiKey = '2e3ca58e70ef414d6c05fefd0af454fe8f665061'; // ใช้ 'demo' สำหรับทดสอบ หรือใส่ key ของตัวเอง
  static const String _baseUrl = 'https://api.waqi.info';

  // ดึงข้อมูลคุณภาพอากาศจากชื่อเมือง
  static Future<AirQualityData?> getAirQualityByCity(String city) async {
    try {
      final url = '$_baseUrl/feed/$city/?token=$_apiKey';
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        if (json['status'] == 'ok') {
          return AirQualityData.fromJson(json);
        }
      }
      return null;
    } catch (e) {
      print('Error fetching air quality: $e');
      return null;
    }
  }

  // ดึงข้อมูลจาก geo location
  static Future<AirQualityData?> getAirQualityByGeo(double lat, double lng) async {
    try {
      final url = '$_baseUrl/feed/geo:$lat;$lng/?token=$_apiKey';
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        if (json['status'] == 'ok') {
          return AirQualityData.fromJson(json);
        }
      }
      return null;
    } catch (e) {
      print('Error fetching air quality: $e');
      return null;
    }
  }

  // ค้นหาสถานีในประเทศไทย
  static Future<List<Map<String, dynamic>>> searchStations(String keyword) async {
    try {
      final url = '$_baseUrl/search/?keyword=$keyword&token=$_apiKey';
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        if (json['status'] == 'ok') {
          return List<Map<String, dynamic>>.from(json['data'] ?? []);
        }
      }
      return [];
    } catch (e) {
      print('Error searching stations: $e');
      return [];
    }
  }

  // Mapping ชื่อจังหวัดไทยเป็นชื่อที่ API รู้จัก
  static String getCityKeyword(String province) {
    final mapping = {
      'กรุงเทพมหานคร': 'bangkok',
      'เชียงใหม่': 'chiang mai',
      'เชียงราย': 'chiang rai',
      'ขอนแก่น': 'khon kaen',
      'นครราชสีมา': 'nakhon ratchasima',
      'สงขลา': 'hat yai',
      'ภูเก็ต': 'phuket',
      'ระยอง': 'rayong',
      'สมุทรปราการ': 'samut prakan',
      'นนทบุรี': 'nonthaburi',
      'ปทุมธานี': 'pathum thani',
      'ลำปาง': 'lampang',
      'แม่ฮ่องสอน': 'mae hong son',
      'น่าน': 'nan',
      'พะเยา': 'phayao',
      'ลำพูน': 'lamphun',
    };
    return mapping[province] ?? province;
  }
}
