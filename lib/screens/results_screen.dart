import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';

class ResultsScreen extends StatelessWidget {
  final String imagePath;
  final List<dynamic> predictions;

  const ResultsScreen({
    Key? key,
    required this.imagePath,
    required this.predictions,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (predictions.isEmpty) {
      return Scaffold(
        backgroundColor: AppColors.backgroundDark,
        body: Center(child: Text("VERİ BULUNAMADI // HATA: 404", style: GoogleFonts.rajdhani(color: AppColors.alertRed, fontSize: 18, fontWeight: FontWeight.bold))),
      );
    }
    
    var topPrediction = predictions[0];
    String className = topPrediction['class_name'];
    String confidence = "${topPrediction['confidence']}%";

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: AppColors.backgroundDark,
            expandedHeight: 300,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.file(
                    File(imagePath),
                    fit: BoxFit.cover,
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          AppColors.backgroundDark,
                        ],
                        stops: [0.5, 1.0],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            leading: IconButton(
              icon: Icon(Icons.arrow_back_ios_new, color: Colors.white),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
          
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Main Result Card
                  Container(
                    padding: EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.cardColor,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.neonGreen, width: 2),
                      boxShadow: [BoxShadow(color: AppColors.neonGreen.withValues(alpha: 0.15), blurRadius: 20)],
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    className.toUpperCase(),
                                    style: GoogleFonts.rajdhani(
                                      color: AppColors.textBright,
                                      fontSize: 26,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                  SizedBox(height: 12),
                                  Container(
                                    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: AppColors.neonGreen.withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(4),
                                      border: Border.all(color: AppColors.neonGreen.withValues(alpha: 0.5)),
                                    ),
                                    child: Text(
                                      'YAPAY ZEKA TEŞHİSİ',
                                      style: GoogleFonts.rajdhani(
                                        color: AppColors.neonGreen,
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 2,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              height: 64,
                              width: 64,
                              decoration: BoxDecoration(
                                shape: BoxShape.rectangle,
                                borderRadius: BorderRadius.circular(8),
                                color: AppColors.neonGreen.withValues(alpha: 0.1),
                                border: Border.all(color: AppColors.neonGreen, width: 2),
                              ),
                              child: Center(
                                child: Text(
                                  confidence,
                                  style: GoogleFonts.rajdhani(
                                    color: AppColors.neonGreen,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  
                  SizedBox(height: 32),
                  
                  // Disease Details
                  Text(
                    'HÜCRESEL ANALİZ ÖZETİ',
                    style: GoogleFonts.rajdhani(
                      color: AppColors.textBright,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                  SizedBox(height: 16),
                  Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.cardColor,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                    ),
                    child: Text(
                      'SİSTEM RAPORU: Sensör tarafından yüklenen optik veri analiz edildi. Fizyolojik anomaliler taranarak, %$confidence doğruluk oranı ile veri tabanındaki tehdit profiliyle eşleşme sağlandı.',
                      style: GoogleFonts.rajdhani(
                        color: AppColors.textDim,
                        fontSize: 16,
                        height: 1.6,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  
                  SizedBox(height: 32),
                  
                  // Treatment Plan
                  Text(
                    'REAKSİYON PROTOKOLÜ',
                    style: GoogleFonts.rajdhani(
                      color: AppColors.textBright,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                  SizedBox(height: 16),
                  
                  ..._getDiseaseTreatment(className).asMap().entries.map((entry) {
                    var data = entry.value;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: _buildTreatmentStep(
                        (entry.key + 1).toString(),
                        data['title'],
                        data['desc'],
                        data['icon'],
                      ),
                    );
                  }).toList(),
                  
                  SizedBox(height: 48),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTreatmentStep(String step, String title, String desc, IconData icon) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.neonGreen.withValues(alpha: 0.3), width: 1.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 48,
            width: 48,
            decoration: BoxDecoration(
              color: AppColors.neonGreen.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.neonGreen.withValues(alpha: 0.5)),
            ),
            child: Center(child: Icon(icon, color: AppColors.neonGreen, size: 24)),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ADIM $step: ${title.toUpperCase()}',
                  style: GoogleFonts.rajdhani(
                    color: AppColors.neonGreen,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  desc,
                  style: GoogleFonts.rajdhani(
                    color: AppColors.textDim,
                    fontSize: 15,
                    height: 1.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _getDiseaseTreatment(String diseaseName) {
    String lowerName = diseaseName.toLowerCase();
    
    if (lowerName.contains("sağlıklı")) {
      return [
        {'title': 'Harika İş!', 'desc': 'Bitkiniz son derece sağlıklı görünüyor. Mevcut sulama ve bakım rutininize aynen devam edin.', 'icon': Icons.thumb_up},
      ];
    } else if (lowerName.contains("bakteriyel")) {
      return [
        {'title': 'Bakır Bazlı İlaçlama', 'desc': 'Bakteriyel yayılımı durdurmak için bakır sülfat içeren bakterisitler kullanın.', 'icon': Icons.medication},
        {'title': 'Sıçramayı Önleyin', 'desc': 'Sulamayı damlama yöntemiyle yapın, yapraklara su sıçratmaktan kaçının.', 'icon': Icons.water_drop},
        {'title': 'Hastalıklı Yaprakları Yakın', 'desc': 'Kestiğiniz enfekte dalları tarladan uzaklaştırıp imha edin.', 'icon': Icons.local_fire_department},
      ];
    } else if (lowerName.contains("yanıklık") || lowerName.contains("hedef") || lowerName.contains("septoria") || lowerName.contains("küf")) {
      return [
        {'title': 'Fungisit Uygulaması', 'desc': 'Mantar kaynaklı hastalıklar için klorothalonil veya bakır bazlı mantar ilaçları kullanın.', 'icon': Icons.healing},
        {'title': 'Alt Yaprakları Budayın', 'desc': 'Toprağa temas eden ilk yaprakları keserek hava sirkülasyonu sağlayın.', 'icon': Icons.content_cut},
        {'title': 'Nemi Düşürün', 'desc': 'Mantarlar nemi sever. Seraları havalandırın ve sıkışık ekimden kaçının.', 'icon': Icons.air},
      ];
    } else if (lowerName.contains("örümcek") || lowerName.contains("akar")) {
      return [
        {'title': 'Akarisit Kullanımı', 'desc': 'Örümcek akarlarına özel zirai akarisit ilaçları veya neem yağı uygulayın.', 'icon': Icons.bug_report},
        {'title': 'Basınçlı Yıkama', 'desc': 'Yaprak altlarına tazyikli su sıkarak ağları ve yumurtaları fiziksel olarak temizleyin.', 'icon': Icons.water},
        {'title': 'Nem Oranını Artırın', 'desc': 'Akarlar kuru ortamı sever. Ortam nemini geçici olarak yükseltin.', 'icon': Icons.thermostat},
      ];
    } else if (lowerName.contains("virüs") || lowerName.contains("kıvırcık") || lowerName.contains("mozaik")) {
      return [
        {'title': 'Vektör Kontrolü', 'desc': 'Virüsü yayan böceklere (yaprak biti, beyaz sinek) karşı derhal böcek ilacı kullanın.', 'icon': Icons.pest_control},
        {'title': 'Bitkiyi Uzaklaştırın', 'desc': 'Virüslerin tedavisi yoktur. Hasta bitkiyi derhal kökleyip tarladan uzaklaştırın.', 'icon': Icons.delete_forever},
        {'title': 'Aletleri Dezenfekte Edin', 'desc': 'Kullandığınız makas ve bıçakları çamaşır suyu veya alkol ile sterilize edin.', 'icon': Icons.clean_hands},
      ];
    } else {
      return [
        {'title': 'Enfekte Yaprakları Budayın', 'desc': 'Hastalığın diğer bitkilere yayılmasını önlemek için lekeli yaprakları derhal kesip imha edin.', 'icon': Icons.content_cut},
        {'title': 'Ziraat Uzmanına Danışın', 'desc': 'Bu hastalığa yönelik doğru ilacı bulmak için bir ziraat mühendisi ile görüşün.', 'icon': Icons.support_agent},
        {'title': 'Gözlem Altında Tutun', 'desc': 'Bitkinin genel durumunu her gün takip edin ve gübrelemeyi optimize edin.', 'icon': Icons.visibility},
      ];
    }
  }
}
