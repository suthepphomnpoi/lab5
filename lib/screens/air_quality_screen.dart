import 'package:flutter/material.dart';
import '../models/air_quality_model.dart';
import '../services/air_quality_service.dart';

class AirQualityScreen extends StatefulWidget {
  const AirQualityScreen({super.key});

  @override
  State<AirQualityScreen> createState() => _AirQualityScreenState();
}

class _AirQualityScreenState extends State<AirQualityScreen> {
  String _selectedProvince = 'กรุงเทพมหานคร';
  ThailandStation? _selectedStation;
  List<ThailandStation> _availableStations = [];
  AirQualityData? _airQualityData;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _updateStations();
  }

  void _updateStations() {
    final stations = ThailandStations.stationsByProvince[_selectedProvince] ?? [];
    setState(() {
      _availableStations = stations;
      _selectedStation = stations.isNotEmpty ? stations.first : null;
    });
    _fetchAirQuality();
  }

  Future<void> _fetchAirQuality() async {
    if (_selectedStation == null) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final data = await AirQualityService.getAirQualityByGeo(
        _selectedStation!.lat,
        _selectedStation!.lng,
      );

      if (mounted) {
        setState(() {
          _airQualityData = data;
          _isLoading = false;
          if (data == null) {
            _errorMessage = 'ไม่สามารถดึงข้อมูลได้';
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'เกิดข้อผิดพลาด: $e';
        });
      }
    }
  }

  // สีพื้นหลังตาม AQI (โทนนุ่มนวล)
  Color _getBackgroundColor() {
    if (_airQualityData == null) return const Color(0xFFF8FAFC);
    final aqi = _airQualityData!.aqi;
    if (aqi <= 50) return const Color(0xFFF0FDF4);
    if (aqi <= 100) return const Color(0xFFFEFCE8);
    if (aqi <= 150) return const Color(0xFFFFF7ED);
    if (aqi <= 200) return const Color(0xFFFEF2F2);
    return const Color(0xFFFAF5FF);
  }

  // สี AQI หลัก (โทนนุ่มนวล)
  Color _getAqiColor() {
    if (_airQualityData == null) return const Color(0xFF64748B);
    final aqi = _airQualityData!.aqi;
    if (aqi <= 50) return const Color(0xFF22C55E);
    if (aqi <= 100) return const Color(0xFFEAB308);
    if (aqi <= 150) return const Color(0xFFF97316);
    if (aqi <= 200) return const Color(0xFFEF4444);
    if (aqi <= 300) return const Color(0xFFA855F7);
    return const Color(0xFF7C2D12);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _getBackgroundColor(),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _fetchAirQuality,
          color: _getAqiColor(),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: _buildHeader()),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      const SizedBox(height: 16),
                      _buildLocationSelector(),
                      const SizedBox(height: 24),
                      if (_isLoading)
                        _buildLoading()
                      else if (_errorMessage != null)
                        _buildError()
                      else if (_airQualityData != null)
                        _buildContent(),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Row(
        children: [
          _buildIconButton(
            icon: Icons.arrow_back_ios_new,
            onTap: () => Navigator.pop(context),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'คุณภาพอากาศ',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E293B),
                  ),
                ),
                Text(
                  _formatDateTime(DateTime.now()),
                  style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                ),
              ],
            ),
          ),
          _buildIconButton(
            icon: Icons.refresh_rounded,
            onTap: _fetchAirQuality,
            color: _getAqiColor(),
          ),
        ],
      ),
    );
  }

  Widget _buildIconButton({
    required IconData icon,
    required VoidCallback onTap,
    Color? color,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      elevation: 1,
      shadowColor: Colors.black12,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, size: 20, color: color ?? const Color(0xFF475569)),
        ),
      ),
    );
  }

  Widget _buildLocationSelector() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _getAqiColor().withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.location_on_rounded, color: _getAqiColor(), size: 22),
              ),
              const SizedBox(width: 14),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'เลือกพื้นที่',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  Text(
                    'จังหวัดและเขต/อำเภอ',
                    style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildDropdown<String>(
            value: _selectedProvince,
            hint: 'เลือกจังหวัด',
            items: ThailandStations.provinces
                .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                .toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() => _selectedProvince = value);
                _updateStations();
              }
            },
          ),
          if (_availableStations.length > 1) ...[
            const SizedBox(height: 12),
            _buildDropdown<ThailandStation>(
              value: _selectedStation,
              hint: 'เลือกเขต/อำเภอ',
              items: _availableStations
                  .map((s) => DropdownMenuItem(value: s, child: Text(s.name)))
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedStation = value);
                  _fetchAirQuality();
                }
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDropdown<T>({
    required T? value,
    required String hint,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          hint: Text(hint, style: const TextStyle(color: Color(0xFF94A3B8))),
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF64748B)),
          style: const TextStyle(color: Color(0xFF334155), fontSize: 15),
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildLoading() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 60),
      child: Column(
        children: [
          SizedBox(
            width: 48,
            height: 48,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              color: _getAqiColor(),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'กำลังโหลดข้อมูล...',
            style: TextStyle(color: Color(0xFF64748B), fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Container(
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFFEE2E2),
              borderRadius: BorderRadius.circular(50),
            ),
            child: const Icon(Icons.cloud_off_rounded, size: 40, color: Color(0xFFEF4444)),
          ),
          const SizedBox(height: 20),
          Text(
            _errorMessage ?? 'เกิดข้อผิดพลาด',
            style: const TextStyle(fontSize: 15, color: Color(0xFF64748B)),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _fetchAirQuality,
            style: ElevatedButton.styleFrom(
              backgroundColor: _getAqiColor(),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              elevation: 0,
            ),
            child: const Text('ลองใหม่', style: TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return Column(
      children: [
        _buildAqiCard(),
        const SizedBox(height: 20),
        _buildPollutantsGrid(),
        const SizedBox(height: 20),
        _buildWeatherRow(),
        const SizedBox(height: 20),
        _buildHealthCard(),
        const SizedBox(height: 20),
        _buildAqiLegend(),
      ],
    );
  }

  Widget _buildAqiCard() {
    final data = _airQualityData!;
    final aqiColor = _getAqiColor();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [aqiColor.withOpacity(0.9), aqiColor],
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: aqiColor.withOpacity(0.35),
            blurRadius: 25,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(data.qualityEmoji, style: const TextStyle(fontSize: 52)),
          const SizedBox(height: 4),
          Text(
            '${data.aqi}',
            style: const TextStyle(
              fontSize: 76,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              height: 1,
              letterSpacing: -2,
            ),
          ),
          const Text(
            'AQI',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.white70,
              letterSpacing: 4,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Text(
              data.qualityLevel,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.place_rounded, color: Colors.white70, size: 16),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    '${_selectedStation?.name ?? ''}, $_selectedProvince',
                    style: const TextStyle(fontSize: 13, color: Colors.white),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'อัพเดท ${_formatTime(data.time)}',
            style: const TextStyle(fontSize: 12, color: Colors.white60),
          ),
        ],
      ),
    );
  }

  Widget _buildPollutantsGrid() {
    final data = _airQualityData!;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(Icons.science_outlined, 'สารมลพิษ'),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.05,
            children: [
              _buildPollutantTile('PM2.5', data.pm25, 'μg/m³', const Color(0xFFEF4444)),
              _buildPollutantTile('PM10', data.pm10, 'μg/m³', const Color(0xFFF97316)),
              _buildPollutantTile('O₃', data.o3, 'ppb', const Color(0xFF3B82F6)),
              _buildPollutantTile('NO₂', data.no2, 'ppb', const Color(0xFFA855F7)),
              _buildPollutantTile('SO₂', data.so2, 'ppb', const Color(0xFFEAB308)),
              _buildPollutantTile('CO', data.co, 'ppm', const Color(0xFF78716C)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPollutantTile(String name, double? value, String unit, Color color) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.06),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            name,
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color),
          ),
          const SizedBox(height: 4),
          Text(
            value != null ? value.toStringAsFixed(0) : '-',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1E293B),
            ),
          ),
          Text(unit, style: const TextStyle(fontSize: 9, color: Color(0xFF94A3B8))),
        ],
      ),
    );
  }

  Widget _buildWeatherRow() {
    final data = _airQualityData!;

    return Row(
      children: [
        Expanded(
          child: _buildWeatherTile(
            Icons.thermostat_outlined,
            'อุณหภูมิ',
            data.temperature != null ? '${data.temperature!.toStringAsFixed(0)}°' : '-',
            const Color(0xFFEF4444),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildWeatherTile(
            Icons.water_drop_outlined,
            'ความชื้น',
            data.humidity != null ? '${data.humidity!.toStringAsFixed(0)}%' : '-',
            const Color(0xFF3B82F6),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildWeatherTile(
            Icons.air_rounded,
            'ลม',
            data.wind != null ? '${data.wind!.toStringAsFixed(1)}' : '-',
            const Color(0xFF06B6D4),
          ),
        ),
      ],
    );
  }

  Widget _buildWeatherTile(IconData icon, String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8))),
        ],
      ),
    );
  }

  Widget _buildHealthCard() {
    final data = _airQualityData!;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(Icons.health_and_safety_outlined, 'คำแนะนำสุขภาพ'),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(data.qualityEmoji, style: const TextStyle(fontSize: 40)),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  data.healthAdvice,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF475569),
                    height: 1.6,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAqiLegend() {
    final levels = [
      {'range': '0-50', 'label': 'ดีมาก', 'color': const Color(0xFF22C55E)},
      {'range': '51-100', 'label': 'ปานกลาง', 'color': const Color(0xFFEAB308)},
      {'range': '101-150', 'label': 'ไม่ดีสำหรับกลุ่มเสี่ยง', 'color': const Color(0xFFF97316)},
      {'range': '151-200', 'label': 'ไม่ดี', 'color': const Color(0xFFEF4444)},
      {'range': '201-300', 'label': 'อันตราย', 'color': const Color(0xFFA855F7)},
      {'range': '300+', 'label': 'อันตรายมาก', 'color': const Color(0xFF7C2D12)},
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(Icons.info_outline_rounded, 'มาตรฐาน AQI'),
          const SizedBox(height: 16),
          ...levels.map((level) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: level['color'] as Color,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 60,
                  child: Text(
                    level['range'] as String,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF475569),
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    level['label'] as String,
                    style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF64748B), size: 20),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Color(0xFF334155),
          ),
        ),
      ],
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.03),
          blurRadius: 15,
          offset: const Offset(0, 5),
        ),
      ],
    );
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')} น.';
  }

  String _formatDateTime(DateTime time) {
    final months = ['ม.ค.', 'ก.พ.', 'มี.ค.', 'เม.ย.', 'พ.ค.', 'มิ.ย.',
                    'ก.ค.', 'ส.ค.', 'ก.ย.', 'ต.ค.', 'พ.ย.', 'ธ.ค.'];
    return '${time.day} ${months[time.month - 1]} ${time.year + 543}';
  }
}
