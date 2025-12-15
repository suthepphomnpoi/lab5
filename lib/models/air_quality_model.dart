class AirQualityData {
  final int aqi;
  final String stationName;
  final String city;
  final DateTime time;
  final double? pm25;
  final double? pm10;
  final double? o3;
  final double? no2;
  final double? so2;
  final double? co;
  final double? temperature;
  final double? humidity;
  final double? wind;

  AirQualityData({
    required this.aqi,
    required this.stationName,
    required this.city,
    required this.time,
    this.pm25,
    this.pm10,
    this.o3,
    this.no2,
    this.so2,
    this.co,
    this.temperature,
    this.humidity,
    this.wind,
  });

  factory AirQualityData.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    final iaqi = data['iaqi'] ?? {};
    
    return AirQualityData(
      aqi: data['aqi'] is int ? data['aqi'] : int.tryParse(data['aqi'].toString()) ?? 0,
      stationName: data['city']?['name'] ?? 'Unknown',
      city: data['city']?['name']?.split(',')?.first ?? 'Unknown',
      time: DateTime.tryParse(data['time']?['iso'] ?? '') ?? DateTime.now(),
      pm25: (iaqi['pm25']?['v'] as num?)?.toDouble(),
      pm10: (iaqi['pm10']?['v'] as num?)?.toDouble(),
      o3: (iaqi['o3']?['v'] as num?)?.toDouble(),
      no2: (iaqi['no2']?['v'] as num?)?.toDouble(),
      so2: (iaqi['so2']?['v'] as num?)?.toDouble(),
      co: (iaqi['co']?['v'] as num?)?.toDouble(),
      temperature: (iaqi['t']?['v'] as num?)?.toDouble(),
      humidity: (iaqi['h']?['v'] as num?)?.toDouble(),
      wind: (iaqi['w']?['v'] as num?)?.toDouble(),
    );
  }

  // ระดับคุณภาพอากาศ
  String get qualityLevel {
    if (aqi <= 50) return 'ดีมาก';
    if (aqi <= 100) return 'ปานกลาง';
    if (aqi <= 150) return 'ไม่ดีสำหรับกลุ่มเสี่ยง';
    if (aqi <= 200) return 'ไม่ดี';
    if (aqi <= 300) return 'อันตราย';
    return 'อันตรายมาก';
  }

  // สีตามระดับ AQI
  int get qualityColorValue {
    if (aqi <= 50) return 0xFF00E400; // เขียว
    if (aqi <= 100) return 0xFFFFFF00; // เหลือง
    if (aqi <= 150) return 0xFFFF7E00; // ส้ม
    if (aqi <= 200) return 0xFFFF0000; // แดง
    if (aqi <= 300) return 0xFF8F3F97; // ม่วง
    return 0xFF7E0023; // น้ำตาลแดง
  }

  // ไอคอนตามระดับ
  String get qualityEmoji {
    if (aqi <= 50) return '😊';
    if (aqi <= 100) return '🙂';
    if (aqi <= 150) return '😐';
    if (aqi <= 200) return '😷';
    if (aqi <= 300) return '🤢';
    return '☠️';
  }

  // คำแนะนำ
  String get healthAdvice {
    if (aqi <= 50) return 'คุณภาพอากาศดี เหมาะแก่การทำกิจกรรมกลางแจ้ง';
    if (aqi <= 100) return 'คุณภาพอากาศยอมรับได้ กลุ่มเสี่ยงควรระวัง';
    if (aqi <= 150) return 'กลุ่มเสี่ยงควรลดกิจกรรมกลางแจ้ง';
    if (aqi <= 200) return 'ทุกคนควรลดกิจกรรมกลางแจ้ง สวมหน้ากาก N95';
    if (aqi <= 300) return 'หลีกเลี่ยงกิจกรรมกลางแจ้ง สวมหน้ากาก N95';
    return 'อยู่ในอาคาร หลีกเลี่ยงกิจกรรมกลางแจ้งทุกชนิด';
  }
}

class ThailandStation {
  final String name;
  final String province;
  final String stationId;
  final double lat;
  final double lng;

  ThailandStation({
    required this.name,
    required this.province,
    required this.stationId,
    required this.lat,
    required this.lng,
  });
}

// รายชื่อสถานีในประเทศไทย พร้อม coordinates
class ThailandStations {
  // จัดกลุ่มจังหวัดตามภาค
  static Map<String, List<String>> get provincesByRegion => {
    'ภาคกลาง': ['กรุงเทพมหานคร', 'นนทบุรี', 'ปทุมธานี', 'สมุทรปราการ', 'อยุธยา', 'สระบุรี'],
    'ภาคเหนือ': ['เชียงใหม่', 'เชียงราย', 'ลำปาง', 'ลำพูน', 'แม่ฮ่องสอน', 'น่าน', 'พะเยา', 'แพร่', 'อุตรดิตถ์'],
    'ภาคตะวันออกเฉียงเหนือ': ['ขอนแก่น', 'นครราชสีมา', 'อุดรธานี', 'อุบลราชธานี', 'สกลนคร'],
    'ภาคตะวันออก': ['ระยอง', 'ชลบุรี', 'ฉะเชิงเทรา'],
    'ภาคใต้': ['สงขลา', 'ภูเก็ต', 'สุราษฎร์ธานี', 'นครศรีธรรมราช'],
    'ภาคตะวันตก': ['กาญจนบุรี', 'ราชบุรี'],
  };
  
  static List<String> get provinces => [
    // ภาคกลาง
    'กรุงเทพมหานคร',
    'นนทบุรี',
    'ปทุมธานี',
    'สมุทรปราการ',
    'อยุธยา',
    'สระบุรี',
    // ภาคเหนือ
    'เชียงใหม่',
    'เชียงราย',
    'ลำปาง',
    'ลำพูน',
    'แม่ฮ่องสอน',
    'น่าน',
    'พะเยา',
    'แพร่',
    'อุตรดิตถ์',
    // ภาคตะวันออกเฉียงเหนือ
    'ขอนแก่น',
    'นครราชสีมา',
    'อุดรธานี',
    'อุบลราชธานี',
    'สกลนคร',
    // ภาคตะวันออก
    'ระยอง',
    'ชลบุรี',
    'ฉะเชิงเทรา',
    // ภาคใต้
    'สงขลา',
    'ภูเก็ต',
    'สุราษฎร์ธานี',
    'นครศรีธรรมราช',
    // ภาคตะวันตก
    'กาญจนบุรี',
    'ราชบุรี',
  ];

  static Map<String, List<ThailandStation>> get stationsByProvince => {
    'กรุงเทพมหานคร': [
      ThailandStation(name: 'บางรัก', province: 'กรุงเทพมหานคร', stationId: 'bangkok-bangrak', lat: 13.7278, lng: 100.5268),
      ThailandStation(name: 'ดินแดง', province: 'กรุงเทพมหานคร', stationId: 'bangkok-dindeang', lat: 13.7714, lng: 100.5583),
      ThailandStation(name: 'พระโขนง', province: 'กรุงเทพมหานคร', stationId: 'bangkok-phrakanong', lat: 13.7058, lng: 100.6014),
      ThailandStation(name: 'บางนา', province: 'กรุงเทพมหานคร', stationId: 'bangkok-bangna', lat: 13.6695, lng: 100.6048),
      ThailandStation(name: 'พญาไท', province: 'กรุงเทพมหานคร', stationId: 'bangkok-phayathai', lat: 13.7565, lng: 100.5347),
      ThailandStation(name: 'จตุจักร', province: 'กรุงเทพมหานคร', stationId: 'bangkok-chatuchak', lat: 13.8199, lng: 100.5609),
      ThailandStation(name: 'หลักสี่', province: 'กรุงเทพมหานคร', stationId: 'bangkok-laksi', lat: 13.8836, lng: 100.5747),
      ThailandStation(name: 'มีนบุรี', province: 'กรุงเทพมหานคร', stationId: 'bangkok-minburi', lat: 13.8125, lng: 100.7294),
      ThailandStation(name: 'บางกะปิ', province: 'กรุงเทพมหานคร', stationId: 'bangkok-bangkapi', lat: 13.7653, lng: 100.6476),
      ThailandStation(name: 'ธนบุรี', province: 'กรุงเทพมหานคร', stationId: 'bangkok-thonburi', lat: 13.7197, lng: 100.4869),
    ],
    'เชียงใหม่': [
      ThailandStation(name: 'เมืองเชียงใหม่', province: 'เชียงใหม่', stationId: 'chiangmai-city', lat: 18.7883, lng: 98.9853),
      ThailandStation(name: 'แม่ริม', province: 'เชียงใหม่', stationId: 'chiangmai-maerim', lat: 18.9167, lng: 98.9500),
      ThailandStation(name: 'หางดง', province: 'เชียงใหม่', stationId: 'chiangmai-hangdong', lat: 18.6917, lng: 98.9333),
      ThailandStation(name: 'สันทราย', province: 'เชียงใหม่', stationId: 'chiangmai-sansai', lat: 18.8500, lng: 99.0333),
      ThailandStation(name: 'ฝาง', province: 'เชียงใหม่', stationId: 'chiangmai-fang', lat: 19.9167, lng: 99.2167),
    ],
    'เชียงราย': [
      ThailandStation(name: 'เมืองเชียงราย', province: 'เชียงราย', stationId: 'chiangrai-city', lat: 19.9105, lng: 99.8406),
      ThailandStation(name: 'แม่สาย', province: 'เชียงราย', stationId: 'chiangrai-maesai', lat: 20.4333, lng: 99.8833),
      ThailandStation(name: 'เชียงแสน', province: 'เชียงราย', stationId: 'chiangrai-chiangsaen', lat: 20.2750, lng: 100.0833),
    ],
    'ขอนแก่น': [
      ThailandStation(name: 'เมืองขอนแก่น', province: 'ขอนแก่น', stationId: 'khonkaen-city', lat: 16.4322, lng: 102.8236),
      ThailandStation(name: 'บ้านไผ่', province: 'ขอนแก่น', stationId: 'khonkaen-banphai', lat: 16.0667, lng: 102.7333),
    ],
    'นครราชสีมา': [
      ThailandStation(name: 'เมืองนครราชสีมา', province: 'นครราชสีมา', stationId: 'korat-city', lat: 14.9799, lng: 102.0978),
      ThailandStation(name: 'ปากช่อง', province: 'นครราชสีมา', stationId: 'korat-pakchong', lat: 14.7167, lng: 101.4167),
    ],
    'สงขลา': [
      ThailandStation(name: 'หาดใหญ่', province: 'สงขลา', stationId: 'songkhla-hatyai', lat: 7.0086, lng: 100.4747),
      ThailandStation(name: 'เมืองสงขลา', province: 'สงขลา', stationId: 'songkhla-city', lat: 7.1989, lng: 100.5950),
    ],
    'ภูเก็ต': [
      ThailandStation(name: 'เมืองภูเก็ต', province: 'ภูเก็ต', stationId: 'phuket-city', lat: 7.8804, lng: 98.3923),
      ThailandStation(name: 'ป่าตอง', province: 'ภูเก็ต', stationId: 'phuket-patong', lat: 7.8961, lng: 98.2964),
    ],
    'ระยอง': [
      ThailandStation(name: 'มาบตาพุด', province: 'ระยอง', stationId: 'rayong-maptaphut', lat: 12.7167, lng: 101.1500),
      ThailandStation(name: 'เมืองระยอง', province: 'ระยอง', stationId: 'rayong-city', lat: 12.6833, lng: 101.2833),
    ],
    'สมุทรปราการ': [
      ThailandStation(name: 'บางพลี', province: 'สมุทรปราการ', stationId: 'samutprakan-bangpli', lat: 13.6167, lng: 100.7167),
      ThailandStation(name: 'เมืองสมุทรปราการ', province: 'สมุทรปราการ', stationId: 'samutprakan-city', lat: 13.5989, lng: 100.5998),
      ThailandStation(name: 'พระประแดง', province: 'สมุทรปราการ', stationId: 'samutprakan-phrapradaeng', lat: 13.6603, lng: 100.5350),
    ],
    'นนทบุรี': [
      ThailandStation(name: 'เมืองนนทบุรี', province: 'นนทบุรี', stationId: 'nonthaburi-city', lat: 13.8622, lng: 100.5144),
      ThailandStation(name: 'บางใหญ่', province: 'นนทบุรี', stationId: 'nonthaburi-bangyai', lat: 13.8500, lng: 100.4167),
      ThailandStation(name: 'ปากเกร็ด', province: 'นนทบุรี', stationId: 'nonthaburi-pakkret', lat: 13.9125, lng: 100.5028),
    ],
    'ปทุมธานี': [
      ThailandStation(name: 'รังสิต', province: 'ปทุมธานี', stationId: 'pathumthani-rangsit', lat: 13.9667, lng: 100.6000),
      ThailandStation(name: 'คลองหลวง', province: 'ปทุมธานี', stationId: 'pathumthani-klongluang', lat: 14.0667, lng: 100.6500),
      ThailandStation(name: 'ธัญบุรี', province: 'ปทุมธานี', stationId: 'pathumthani-thanyaburi', lat: 14.0333, lng: 100.7500),
    ],
    'ลำปาง': [
      ThailandStation(name: 'เมืองลำปาง', province: 'ลำปาง', stationId: 'lampang-city', lat: 18.2855, lng: 99.4908),
      ThailandStation(name: 'แม่เมาะ', province: 'ลำปาง', stationId: 'lampang-maemoh', lat: 18.4333, lng: 99.7167),
    ],
    'แม่ฮ่องสอน': [
      ThailandStation(name: 'เมืองแม่ฮ่องสอน', province: 'แม่ฮ่องสอน', stationId: 'maehongson-city', lat: 19.3019, lng: 97.9686),
      ThailandStation(name: 'ปาย', province: 'แม่ฮ่องสอน', stationId: 'maehongson-pai', lat: 19.3592, lng: 98.4400),
    ],
    'น่าน': [
      ThailandStation(name: 'เมืองน่าน', province: 'น่าน', stationId: 'nan-city', lat: 18.7756, lng: 100.7730),
    ],
    'พะเยา': [
      ThailandStation(name: 'เมืองพะเยา', province: 'พะเยา', stationId: 'phayao-city', lat: 19.1664, lng: 99.9019),
    ],
    'ลำพูน': [
      ThailandStation(name: 'เมืองลำพูน', province: 'ลำพูน', stationId: 'lamphun-city', lat: 18.5744, lng: 99.0087),
    ],
    // จังหวัดเพิ่มเติม
    'อยุธยา': [
      ThailandStation(name: 'เมืองอยุธยา', province: 'อยุธยา', stationId: 'ayutthaya-city', lat: 14.3532, lng: 100.5689),
      ThailandStation(name: 'บางปะอิน', province: 'อยุธยา', stationId: 'ayutthaya-bangpain', lat: 14.2333, lng: 100.5833),
    ],
    'สระบุรี': [
      ThailandStation(name: 'เมืองสระบุรี', province: 'สระบุรี', stationId: 'saraburi-city', lat: 14.5289, lng: 100.9108),
      ThailandStation(name: 'แก่งคอย', province: 'สระบุรี', stationId: 'saraburi-kaengkhoi', lat: 14.5833, lng: 101.0500),
    ],
    'แพร่': [
      ThailandStation(name: 'เมืองแพร่', province: 'แพร่', stationId: 'phrae-city', lat: 18.1439, lng: 100.1406),
    ],
    'อุตรดิตถ์': [
      ThailandStation(name: 'เมืองอุตรดิตถ์', province: 'อุตรดิตถ์', stationId: 'uttaradit-city', lat: 17.6256, lng: 100.0992),
    ],
    'อุดรธานี': [
      ThailandStation(name: 'เมืองอุดรธานี', province: 'อุดรธานี', stationId: 'udonthani-city', lat: 17.4156, lng: 102.7872),
    ],
    'อุบลราชธานี': [
      ThailandStation(name: 'เมืองอุบลราชธานี', province: 'อุบลราชธานี', stationId: 'ubonratchathani-city', lat: 15.2286, lng: 104.8564),
    ],
    'สกลนคร': [
      ThailandStation(name: 'เมืองสกลนคร', province: 'สกลนคร', stationId: 'sakonnakhon-city', lat: 17.1545, lng: 104.1348),
    ],
    'ชลบุรี': [
      ThailandStation(name: 'เมืองชลบุรี', province: 'ชลบุรี', stationId: 'chonburi-city', lat: 13.3611, lng: 100.9847),
      ThailandStation(name: 'พัทยา', province: 'ชลบุรี', stationId: 'chonburi-pattaya', lat: 12.9236, lng: 100.8824),
      ThailandStation(name: 'ศรีราชา', province: 'ชลบุรี', stationId: 'chonburi-sriracha', lat: 13.1675, lng: 100.9268),
    ],
    'ฉะเชิงเทรา': [
      ThailandStation(name: 'เมืองฉะเชิงเทรา', province: 'ฉะเชิงเทรา', stationId: 'chachoengsao-city', lat: 13.6904, lng: 101.0779),
    ],
    'สุราษฎร์ธานี': [
      ThailandStation(name: 'เมืองสุราษฎร์ธานี', province: 'สุราษฎร์ธานี', stationId: 'suratthani-city', lat: 9.1382, lng: 99.3217),
      ThailandStation(name: 'เกาะสมุย', province: 'สุราษฎร์ธานี', stationId: 'suratthani-samui', lat: 9.5120, lng: 100.0136),
    ],
    'นครศรีธรรมราช': [
      ThailandStation(name: 'เมืองนครศรีธรรมราช', province: 'นครศรีธรรมราช', stationId: 'nakhonsithammarat-city', lat: 8.4322, lng: 99.9631),
    ],
    'กาญจนบุรี': [
      ThailandStation(name: 'เมืองกาญจนบุรี', province: 'กาญจนบุรี', stationId: 'kanchanaburi-city', lat: 14.0227, lng: 99.5328),
    ],
    'ราชบุรี': [
      ThailandStation(name: 'เมืองราชบุรี', province: 'ราชบุรี', stationId: 'ratchaburi-city', lat: 13.5282, lng: 99.8134),
    ],
  };
}
