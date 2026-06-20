import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';
import 'dart:ui';
import '../theme/app_colors.dart';
import '../widgets/glass_card.dart';
import '../widgets/grid_painter.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'encyclopedia_detail_screen.dart';
import 'profile_screen.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import 'map_screen.dart';

class DashboardScreen extends StatefulWidget {
  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with SingleTickerProviderStateMixin {
  List<String> _history = [];
  String _userName = 'Çiftçi';
  String _userEmail = '';
  String? _profileImagePath;
  String _weatherTemp = '--°C';
  String _weatherDesc = 'Yükleniyor...';
  String _weatherEmoji = '⏳';
  String _locationName = 'Konum Aranıyor...';

  @override
  void initState() {
    super.initState();
    _loadHistory();
    _loadWeather();
  }

  Future<void> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userEmail = prefs.getString('user_email') ?? '';
      _history = prefs.getStringList('scan_history_$_userEmail') ?? [];
      _userName = prefs.getString('user_name') ?? 'Çiftçi';
      _profileImagePath = prefs.getString('profile_image_$_userEmail');
      if (_userName.isEmpty) _userName = 'Çiftçi';
    });
  }

  Future<void> _loadWeather() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() { _locationName = "Konum İzni Yok"; _weatherDesc = "Bilinmiyor"; _weatherEmoji = "❓"; });
          return;
        }
      }
      
      if (permission == LocationPermission.deniedForever) {
        setState(() { _locationName = "Konum İzni Kapalı"; _weatherDesc = "Bilinmiyor"; _weatherEmoji = "❓"; });
        return;
      }
      
      Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.low);
      setState(() { _locationName = "Tarımsal Alanınız"; });
      
      final url = Uri.parse('https://api.open-meteo.com/v1/forecast?latitude=${position.latitude}&longitude=${position.longitude}&current_weather=true');
      final response = await http.get(url);
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final current = data['current_weather'];
        final temp = current['temperature'];
        final code = current['weathercode'];
        
        String emoji = '⛅';
        String desc = 'Parçalı Bulutlu';
        
        if (code == 0) { emoji = '☀️'; desc = 'Güneşli ve Açık'; }
        else if (code == 1 || code == 2 || code == 3) { emoji = '⛅'; desc = 'Parçalı Bulutlu'; }
        else if (code == 45 || code == 48) { emoji = '🌫️'; desc = 'Sisli'; }
        else if (code >= 51 && code <= 67) { emoji = '🌧️'; desc = 'Yağmurlu'; }
        else if (code >= 71 && code <= 77) { emoji = '❄️'; desc = 'Kar Yağışlı'; }
        else if (code >= 95) { emoji = '⛈️'; desc = 'Fırtınalı'; }
        
        setState(() {
          _weatherTemp = '${temp.round()}°C';
          _weatherEmoji = emoji;
          _weatherDesc = desc;
        });
      }
    } catch(e) {
      setState(() { _locationName = "Bağlantı Hatası"; _weatherDesc = "Veri alınamadı"; _weatherEmoji = "⚠️"; });
    }
  }

  @override
  Widget build(BuildContext context) {
    int total = _history.length;
    int risk = _history.where((s) => !s.toLowerCase().contains("healthy")).length;
    int healthy = total - risk;

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: Stack(
        children: [
          // Cyber Grid Background
          Positioned.fill(
            child: Opacity(
              opacity: 0.05,
              child: CustomPaint(
                painter: GridPainter(color: AppColors.emeraldGreen),
              ),
            ),
          ),
          Positioned(
             top: -100, left: -150,
             child: Container(width: 400, height: 400, decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [AppColors.emeraldGreen.withValues(alpha: 0.15), Colors.transparent]))).animate(onPlay: (controller) => controller.repeat()).shimmer(duration: 5.seconds, color: AppColors.emeraldGreen.withValues(alpha: 0.3)),
          ),
          
          SafeArea(
            child: RefreshIndicator(
              color: AppColors.neonGreen,
              backgroundColor: Color(0xFF1a1c22),
              onRefresh: _loadHistory,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Navbar
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.neonGreen.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.neonGreen.withValues(alpha: 0.5), width: 1.5),
                            boxShadow: [
                              BoxShadow(color: AppColors.neonGreen.withValues(alpha: 0.2), blurRadius: 10, spreadRadius: 1),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.admin_panel_settings, color: AppColors.neonGreen, size: 24),
                              SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('SİSTEM YÖNETİCİSİ', style: GoogleFonts.rajdhani(color: AppColors.neonGreen, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 2)),
                                  Text(_userName.toUpperCase(), style: GoogleFonts.rajdhani(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () {
                                Navigator.of(context).push(MaterialPageRoute(builder: (_) => MapScreen()));
                              },
                              child: Container(
                                padding: EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.cardColor,
                                  border: Border.all(color: AppColors.emeraldGreen, width: 2),
                                  boxShadow: [BoxShadow(color: AppColors.emeraldGreen.withValues(alpha: 0.3), blurRadius: 15)]
                                ),
                                child: Icon(Icons.map, color: AppColors.emeraldGreen, size: 20),
                              ),
                            ),
                            SizedBox(width: 16),
                            GestureDetector(
                          onTap: () async {
                            await Navigator.of(context).push(MaterialPageRoute(builder: (_) => ProfileScreen()));
                            _loadHistory(); // Profilden dönünce fotoyu güncelle
                          },
                          child: Container(
                            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.emeraldGreen, width: 2), boxShadow: [BoxShadow(color: AppColors.emeraldGreen.withValues(alpha: 0.3), blurRadius: 15)]),
                            child: CircleAvatar(
                              radius: 22, 
                              backgroundColor: AppColors.cardColor, 
                              backgroundImage: _profileImagePath != null && _profileImagePath!.isNotEmpty && File(_profileImagePath!).existsSync() 
                                               ? FileImage(File(_profileImagePath!)) 
                                               : null,
                              child: _profileImagePath != null && _profileImagePath!.isNotEmpty && File(_profileImagePath!).existsSync() 
                                     ? null 
                                     : Icon(Icons.person, color: AppColors.emeraldGreen),
                            ),
                          ),
                        )
                      ],
                    ),
                  ],
                ),
                SizedBox(height: 32),
                    
                    // Smart Weather Widget (HUD)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: Container(
                          padding: EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: AppColors.cardColor,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.emeraldGreen.withValues(alpha: 0.5), width: 1.5),
                            boxShadow: [BoxShadow(color: AppColors.emeraldGreen.withValues(alpha: 0.1), blurRadius: 20)],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(Icons.satellite_alt, color: AppColors.neonGreen, size: 16),
                                      SizedBox(width: 4),
                                      Text(_locationName.toUpperCase(), style: GoogleFonts.rajdhani(color: AppColors.textBright, fontWeight: FontWeight.bold, letterSpacing: 2)),
                                    ],
                                  ),
                                  SizedBox(height: 8),
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.baseline,
                                    textBaseline: TextBaseline.alphabetic,
                                    children: [
                                      Text(_weatherTemp, style: GoogleFonts.rajdhani(color: AppColors.emeraldGreen, fontSize: 32, fontWeight: FontWeight.bold)),
                                      SizedBox(width: 8),
                                      Text('// ${_weatherDesc.toUpperCase()}', style: GoogleFonts.rajdhani(color: AppColors.textDim, fontWeight: FontWeight.w600, letterSpacing: 1)),
                                    ],
                                  ),
                                ],
                              ),
                              Container(
                                padding: EdgeInsets.all(8),
                                decoration: BoxDecoration(color: AppColors.neonGreen.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                                child: Text(_weatherEmoji, style: TextStyle(fontSize: 32)),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.1),
                    
                    SizedBox(height: 24),
                    
                    // Hero AI Banner (Cyber HUD Variant)
                    Container(
                      width: double.infinity,
                      height: 200,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: AppColors.cardColor,
                        border: Border.all(color: AppColors.emeraldGreen, width: 2),
                        boxShadow: [BoxShadow(color: AppColors.emeraldGreen.withValues(alpha: 0.3), blurRadius: 25)],
                        // No image needed for cyber hud, flat color is better
                      ),
                      child: Stack(
                        children: [
                          // Animated scanline
                          Positioned.fill(
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [Colors.transparent, AppColors.neonGreen.withValues(alpha: 0.2), Colors.transparent],
                                )
                              ),
                            ).animate(onPlay: (controller) => controller.repeat()).slideY(begin: -1, end: 1, duration: 2.seconds),
                          ),
                          Positioned(
                            right: -20,
                            bottom: -20,
                            child: Icon(Icons.radar, size: 150, color: AppColors.emeraldGreen.withValues(alpha: 0.1)),
                          ),
                          Padding(
                            padding: EdgeInsets.all(24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: AppColors.neonGreen.withValues(alpha: 0.2), 
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(color: AppColors.neonGreen),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.wifi_tethering, color: AppColors.neonGreen, size: 16),
                                      SizedBox(width: 8),
                                      Text('YAPAY ZEKA AKTİF', style: GoogleFonts.rajdhani(color: AppColors.neonGreen, fontWeight: FontWeight.bold, fontSize: 14, letterSpacing: 1)),
                                    ],
                                  ),
                                ).animate(onPlay: (controller) => controller.repeat(reverse: true)).fade(end: 0.5, duration: 1.seconds),
                                SizedBox(height: 16),
                                Text('BİTKİ HÜCRESEL\nANALİZİ BAŞLAT', style: GoogleFonts.rajdhani(color: AppColors.textBright, fontSize: 24, fontWeight: FontWeight.w700, height: 1.1, letterSpacing: 2)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    SizedBox(height: 32),
                    
                    // Stats Bar UI (Cyber)
                    Container(
                      padding: EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppColors.cardColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.emeraldGreen.withValues(alpha: 0.5), width: 1.5),
                        boxShadow: [BoxShadow(color: AppColors.emeraldGreen.withValues(alpha: 0.1), blurRadius: 20)],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('SİSTEM VERİTABANI İSTATİSTİKLERİ', style: GoogleFonts.rajdhani(color: AppColors.emeraldGreen, fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 2)),
                          SizedBox(height: 16),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text('$total', style: GoogleFonts.rajdhani(color: AppColors.textBright, fontSize: 48, fontWeight: FontWeight.bold, height: 1)),
                              SizedBox(width: 8),
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8.0),
                                child: Text('TOPLAM\nTARAMA', style: GoogleFonts.rajdhani(color: AppColors.textDim, fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 1)),
                              ),
                              Spacer(),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text('[ TEHDİT: $risk ]', style: GoogleFonts.rajdhani(color: AppColors.alertRed, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1)),
                                  SizedBox(height: 4),
                                  Text('[ SAĞLAM: $healthy ]', style: GoogleFonts.rajdhani(color: AppColors.neonGreen, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1)),
                                ],
                              )
                            ],
                          ),
                          SizedBox(height: 24),
                          Container(
                            height: 8,
                            width: double.infinity,
                            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.05), borderRadius: BorderRadius.circular(4)),
                            child: Row(
                              children: [
                                if (healthy > 0 || total == 0)
                                Expanded(
                                  flex: total == 0 ? 1 : healthy,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: AppColors.neonGreen,
                                      borderRadius: BorderRadius.horizontal(left: Radius.circular(4), right: risk == 0 ? Radius.circular(4) : Radius.zero),
                                      boxShadow: [BoxShadow(color: AppColors.neonGreen.withValues(alpha: 0.8), blurRadius: 10)],
                                    ),
                                  ),
                                ),
                                if (risk > 0)
                                Expanded(
                                  flex: risk,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: AppColors.alertRed,
                                      borderRadius: BorderRadius.horizontal(right: Radius.circular(4), left: healthy == 0 ? Radius.circular(4) : Radius.zero),
                                      boxShadow: [BoxShadow(color: AppColors.alertRed.withValues(alpha: 0.8), blurRadius: 10)],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    SizedBox(height: 32),
                    
                    // Encyclopedia Section UI-Emoji based (No URLs)
                    Row(
                      children: [
                        Icon(Icons.folder_shared, color: AppColors.emeraldGreen, size: 20),
                        SizedBox(width: 8),
                        Text('VERİTABANI ARŞİVİ', style: GoogleFonts.rajdhani(color: AppColors.textBright, fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 2)),
                      ],
                    ),
                    SizedBox(height: 16),
                    Container(
                      height: 210,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        clipBehavior: Clip.none,
                        children: [
                          _buildEmojiLibraryCard(
                            'Erken Yanıklık', '🍄', AppColors.alertRed,
                            'Alternaria solani adlı patojen bir mantarın neden olduğu, özellikle nemli ve sıcak hava koşullarında hızla yayılan yıkıcı bir bitki hastalığıdır. İlk semptomları alt yaşlı yapraklarda görünür. İç içe geçmiş koyu kahverengi ve siyah konsantrik (hedef tahtası MS) halkalar tipik göstergesidir. İlerleyen vakalarda gövdede lezyonlar yapar ve meyve dökümüne neden olur. Bulaşmayı önlemek için sulama yaparken yapraklar mutlaka ıslanmaktan korunmalıdır.',
                            'Hastalığın ilk evresinde klorothalonil veya bakır sülfat içerikli koruyucu fungisitler uygulanmalıdır. Mantar sporlarının tarlada kalıcı hale gelmesini engellemek için enfekte olan tüm yapraklar ve dallar acilen budanmalı, tarladan uzaklaştırılarak imha edilmeli veya yakılmalıdır.',
                          ),
                          SizedBox(width: 20),
                          _buildEmojiLibraryCard(
                            'Sarı Kırışık Virüsü', '🦟', Colors.orange,
                            'Domates Sarı Yaprak Kıvırcıklık Virüsü (TYLCV), Bemisia tabaci adı verilen tütün beyazsineği tarafından hızla etrafa yayılan, son derece bulaşıcı ve tamamen yıkıcı bir virüstür. Bitki özsuyunu emen sinekler, virüsü dakikalar içinde salgılar. İlk belirtisi genç yaprakların sararması, küçülmesi ve sertleşip yukarı/aşağı doğru kıvrılmasıdır. Bitkinin büyümesi tamamen durur, çiçekler meyve bağlamadan çürür.',
                            'Zirai bir ilacı veya antidotu yoktur! Hastalık teşhis edildiği anda saniyeler bile önemlidir; o bitki tamamen topraktan sökülüp seranın uzağında yok edilmelidir. Tek çözüm, virüs taşıyıcı beyazsineklere karşı sistemik insektisitler uygulamak ve serayı ince delikli böcek tülleriyle sıkıca kaplamaktır.',
                          ),
                          SizedBox(width: 20),
                          _buildEmojiLibraryCard(
                            'Örümcek Akarları', '🕷️', Colors.deepOrange,
                            'Örümcek akarları (Tetranychidae), gözle zor görülen, sıcak ve kuru hava koşullarını çok seven bitki parazitleridir. Bitkinin hücre özsuyunu emerek beslenirler; bu da yaprak üstünde gümüşi/sarı piksel gibi iğne deliği büyüklüğünde lekelerin oluşmasına sebep olur. Hastalık ilerlediğinde bitkiyi tamamen ince ipek gibi bir ağ tabakasıyla kaplarlar ve bitki fotosentez yapamadığı için sararıp kurur.',
                            'Kuru ve tozlu sera ortamları bu böcekler için cennettir. Bu sebeple içerideki nispi nemi belirli aralıklarla artırıp bitkiyi tazyikli temiz suyla yıkamak etkilidir. İlerlemiş seviyelerde Spiromesifen veya Abamectin etken maddeli güçlü akarisitler kullanılmalı ve bu ilaçlar parazitler bağışıklık kazanmasın diye dönüşümlü olarak sıkılmalıdır.',
                          ),
                        ],
                      ),
                    ),
                    
                    SizedBox(height: 32),
                    
                    // Cyber Timeline History
                    Row(
                      children: [
                        Icon(Icons.history_toggle_off, color: AppColors.emeraldGreen, size: 20),
                        SizedBox(width: 8),
                        Text('SİSTEM KAYITLARI', style: GoogleFonts.rajdhani(color: AppColors.textBright, fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 2)),
                      ],
                    ),
                    SizedBox(height: 24),
                    
                    if (_history.isEmpty)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 20.0),
                          child: Text('// KAYIT BULUNAMADI', style: GoogleFonts.rajdhani(color: AppColors.textDim, fontWeight: FontWeight.w600, letterSpacing: 2)),
                        ),
                      )
                    else
                      for (var entry in _history.asMap().entries)
                        Builder(
                          builder: (context) {
                            int index = entry.key;
                            String record = entry.value;
                            final parts = record.split('|');
                            final plantName = parts[0];
                            final date = DateTime.parse(parts[1]);
                            
                            final isHealthy = plantName.toLowerCase().contains("healthy");
                            final icon = isHealthy ? Icons.verified : Icons.warning_amber_rounded;
                            final color = isHealthy ? AppColors.neonGreen : AppColors.alertRed;
                            
                            return _buildTimelineItem(
                              plantName,
                              isHealthy ? "Güvende" : "Riskli",
                              "${date.day}/${date.month} ${date.hour}:${date.minute.toString().padLeft(2, '0')}",
                              icon, color, index == _history.length - 1
                            );
                          }
                        ),
                      
                    SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmojiLibraryCard(String title, String emoji, Color color, String description, String treatment) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => EncyclopediaDetailScreen(
            title: title,
            emoji: emoji,
            themeColor: color,
            description: description,
            detailedTreatment: treatment,
          )
        ));
      },
      child: Container(
        width: 150,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: AppColors.cardColor,
          border: Border.all(color: color.withValues(alpha: 0.5), width: 1.5),
          boxShadow: [BoxShadow(color: color.withValues(alpha: 0.1), blurRadius: 10)],
        ),
        child: Stack(
          children: [
            Positioned(
              right: -10, top: -10,
              child: Icon(Icons.hub, size: 80, color: color.withValues(alpha: 0.05)),
            ),
            Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(emoji, style: TextStyle(fontSize: 48)),
                  Spacer(),
                  Text(
                    title.toUpperCase(),
                    textAlign: TextAlign.center,
                    style: GoogleFonts.rajdhani(color: AppColors.textBright, fontSize: 14, fontWeight: FontWeight.bold, height: 1.1, letterSpacing: 1),
                  ),
                  SizedBox(height: 12),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(color: color.withValues(alpha: 0.1), border: Border.all(color: color)),
                    child: Text('VERİ ÇEK', style: GoogleFonts.rajdhani(color: color, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineItem(String plant, String status, String time, IconData icon, Color color, bool isLast) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Timeline graphics
          Column(
            children: [
              Container(
                margin: EdgeInsets.only(top: 8),
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                  border: Border.all(color: color, width: 3),
                  boxShadow: [BoxShadow(color: color.withValues(alpha: 0.6), blurRadius: 15, spreadRadius: 2)],
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 3,
                    margin: EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [color.withValues(alpha: 0.8), color.withValues(alpha: 0.1)],
                      ),
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(width: 24),
          // Content
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 32.0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.cardColor,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: color.withValues(alpha: 0.5), width: 1.5),
                      boxShadow: [BoxShadow(color: color.withValues(alpha: 0.1), blurRadius: 10)],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(plant.replaceAll('_', ' ').toUpperCase(), style: GoogleFonts.rajdhani(color: AppColors.textBright, fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 1), overflow: TextOverflow.ellipsis),
                            ),
                            SizedBox(width: 8),
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(color: color.withValues(alpha: 0.1), border: Border.all(color: color)),
                              child: Text(time, style: GoogleFonts.rajdhani(color: color, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1)),
                            ),
                          ],
                        ),
                        SizedBox(height: 12),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(color: color.withValues(alpha: 0.1), border: Border.all(color: color.withValues(alpha: 0.5))),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                               Icon(Icons.terminal, color: color, size: 14),
                               SizedBox(width: 6),
                               Text('DURUM: ${status.toUpperCase()}', style: GoogleFonts.rajdhani(color: color, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1)),
                            ],
                          ),
                        ),
                        if (status == "Riskli") ...[
                          SizedBox(height: 12),
                          Text('Dikkat: Bu alan için acil zirai müdahale öneriliyor. Uygulama detayları sonuç ekranındadır.', style: GoogleFonts.inter(color: AppColors.textDim, fontSize: 13, height: 1.4)),
                        ]
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
