import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_colors.dart';
import 'results_screen.dart';

class ScannerScreen extends StatefulWidget {
  @override
  _ScannerScreenState createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scanAnimation;
  File? _selectedImage;
  bool _isAnalyzing = false;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    
    _scanAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 70,
      );
      if (pickedFile != null) {
        setState(() {
          _selectedImage = File(pickedFile.path);
        });
        _analyzeImage();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Fotoğraf seçilemedi: $e')));
    }
  }

  Future<void> _analyzeImage() async {
    if (_selectedImage == null) return;
    
    setState(() {
      _isAnalyzing = true;
    });

    try {
      // Get location if available
      double? lat;
      double? lng;
      try {
        LocationPermission permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.whileInUse || permission == LocationPermission.always) {
          Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.low);
          lat = position.latitude;
          lng = position.longitude;
        }
      } catch(e) {
        // ignore location errors silently
      }

      // Sunucu (API) Bağlantı Adresi
      String apiUrl = 'http://10.191.0.235:8000/predict'; 
          
      var request = http.MultipartRequest('POST', Uri.parse(apiUrl));
      request.files.add(await http.MultipartFile.fromPath('file', _selectedImage!.path));
      if (lat != null && lng != null) {
        request.fields['latitude'] = lat.toString();
        request.fields['longitude'] = lng.toString();
      }
      
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);
      
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data['success'] == true) {
          String predictedClass = data['predictions'][0]['class_name'];
          
          // Save to history locally via shared_prefs in encapsulated silo
          final prefs = await SharedPreferences.getInstance();
          final String userEmail = prefs.getString('user_email') ?? '';
          final String historyKey = 'scan_history_$userEmail';
          List<String> history = prefs.getStringList(historyKey) ?? [];
          history.insert(0, "$predictedClass|${DateTime.now().toIso8601String()}");
          if (history.length > 20) history = history.sublist(0, 20); // Keep last 20
          await prefs.setStringList(historyKey, history);
          
          Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => ResultsScreen(
              imagePath: _selectedImage!.path,
              predictions: data['predictions'],
            )
          ));
        } else {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Sunucu Hatası: ${data['error']}')));
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('API Hatası: HTTP ${response.statusCode} - Lütfen python api.py çalıştırın.')));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Bağlantı Hatası: Lütfen terminalden "python api.py" komutunu çalıştırarak sunucuyu başlatın.')));
    } finally {
      setState(() {
        _isAnalyzing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Background Image
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: _selectedImage != null 
                    ? FileImage(_selectedImage!) as ImageProvider 
                    : NetworkImage('https://images.unsplash.com/photo-1591857177580-dc82b9ac4e1e?auto=format&fit=crop&q=80'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          
          // Dark overlay for focus
          Container(
            color: Colors.black.withValues(alpha: 0.4),
          ),
          
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                  child: Center(
                    child: Text(
                      'HEDEFİ ÇERÇEVEYE ALIN',
                      style: GoogleFonts.rajdhani(
                        color: AppColors.neonGreen,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ).animate(onPlay: (controller) => controller.repeat(reverse: true)).fade(end: 0.5, duration: 1.seconds),
                  ),
                ),
                
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32.0),
                  child: Text(
                    '>> SİSTEM UYARISI: Lütfen taramak istediğiniz organik materyali vizörün merkezine hizalayın. Tanımlanamayan nesneler reddedilecektir.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.rajdhani(
                      color: AppColors.textDim,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                
                Spacer(),
                
                // Scanner Frame with Animation
                if (_isAnalyzing || _selectedImage == null)
                Center(
                  child: Container(
                    width: 300,
                    height: 300,
                    child: Stack(
                      children: [
                        _buildCorner(Alignment.topLeft),
                        _buildCorner(Alignment.topRight),
                        _buildCorner(Alignment.bottomLeft),
                        _buildCorner(Alignment.bottomRight),
                        if (_isAnalyzing)
                        AnimatedBuilder(
                          animation: _scanAnimation,
                          builder: (context, child) {
                            return Positioned(
                              top: _scanAnimation.value * 290,
                              left: 0,
                              right: 0,
                              child: Container(
                                height: 3,
                                decoration: BoxDecoration(
                                  color: AppColors.emeraldGreen,
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.emeraldGreen,
                                      blurRadius: 10,
                                      spreadRadius: 2,
                                    )
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                
                Spacer(),
                
                // Action Buttons (Gallery & Camera)
                Padding(
                  padding: const EdgeInsets.only(bottom: 32.0, left: 24, right: 24),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Column(
                        children: [
                          GestureDetector(
                            onTap: () => _pickImage(ImageSource.gallery),
                            child: Container(
                              height: 60,
                              width: 60,
                              decoration: BoxDecoration(
                                shape: BoxShape.rectangle,
                                borderRadius: BorderRadius.circular(8),
                                color: Colors.white.withValues(alpha: 0.05),
                                border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 1.5),
                                boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10)],
                              ),
                              child: Icon(Icons.folder_shared, color: Colors.white, size: 26),
                            ),
                          ),
                          SizedBox(height: 12),
                          Text('VERİTABANI', style: GoogleFonts.rajdhani(color: AppColors.textBright, fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 1)),
                        ],
                      ),
                      
                      Column(
                        children: [
                          GestureDetector(
                            onTap: () => _pickImage(ImageSource.camera),
                            child: Container(
                              height: 84,
                              width: 84,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: AppColors.neonGreen.withValues(alpha: 0.5), width: 2),
                                boxShadow: [BoxShadow(color: AppColors.neonGreen.withValues(alpha: 0.3), blurRadius: 20)],
                              ),
                              child: Center(
                                child: Container(
                                  height: 64,
                                  width: 64,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.neonGreen.withValues(alpha: 0.1),
                                    border: Border.all(color: AppColors.neonGreen, width: 2),
                                  ),
                                  child: Icon(Icons.camera, color: AppColors.neonGreen, size: 32),
                                ).animate(onPlay: (controller) => controller.repeat(reverse: true)).scaleXY(end: 0.95, duration: 1.seconds),
                              ),
                            ),
                          ),
                          SizedBox(height: 12),
                          Text('TARAMAYI BAŞLAT', style: GoogleFonts.rajdhani(color: AppColors.neonGreen, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1)),
                        ],
                      ),
                      
                      SizedBox(width: 60), // placeholder to balance the row
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          if (_isAnalyzing)
          Positioned(
            top: 150,
            left: 20,
            right: 20,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                color: AppColors.cardColor.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.neonGreen, width: 1.5),
                boxShadow: [BoxShadow(color: AppColors.neonGreen.withValues(alpha: 0.2), blurRadius: 15)],
              ),
              child: Row(
                children: [
                  SizedBox(
                    height: 24,
                    width: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(AppColors.neonGreen),
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'SİSTEM ANALİZ EDİYOR...',
                          style: GoogleFonts.rajdhani(
                            color: AppColors.neonGreen,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          '// HÜCRESEL TARAMA DEVAM EDİYOR',
                          style: GoogleFonts.rajdhani(
                            color: AppColors.textDim,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ).animate(onPlay: (controller) => controller.repeat(reverse: true)).fade(end: 0.8, duration: 500.ms),
          ),
        ],
      ),
    );
  }

  Widget _buildCorner(Alignment alignment) {
    return Align(
      alignment: alignment,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          border: Border(
            top: alignment.y < 0 ? BorderSide(color: AppColors.neonGreen, width: 3) : BorderSide.none,
            bottom: alignment.y > 0 ? BorderSide(color: AppColors.neonGreen, width: 3) : BorderSide.none,
            left: alignment.x < 0 ? BorderSide(color: AppColors.neonGreen, width: 3) : BorderSide.none,
            right: alignment.x > 0 ? BorderSide(color: AppColors.neonGreen, width: 3) : BorderSide.none,
          ),
        ),
      ),
    );
  }
}
