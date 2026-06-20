import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:ui';
import '../theme/app_colors.dart';
import '../widgets/grid_painter.dart';

class WeatherScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: Stack(
        children: [
          // Cyber Grid Background
          Positioned.fill(
            child: Opacity(
              opacity: 0.05,
              child: CustomPaint(
                painter: GridPainter(color: Colors.orangeAccent),
              ),
            ),
          ),
          Positioned(top: -100, left: -50, child: Container(width: 400, height: 400, decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [Colors.orangeAccent.withValues(alpha: 0.15), Colors.transparent]))).animate(onPlay: (controller) => controller.repeat()).shimmer(duration: 5.seconds, color: Colors.orangeAccent.withValues(alpha: 0.3))),
          Positioned(bottom: -100, right: -50, child: Container(width: 400, height: 400, decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [AppColors.neonGreen.withValues(alpha: 0.15), Colors.transparent])))),
          
          SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   Row(
                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
                     children: [
                        Text('SİSTEM İKLİM SENSÖRLERİ', style: GoogleFonts.rajdhani(color: AppColors.textBright, fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 2)),
                        Icon(Icons.radar, color: Colors.orangeAccent, size: 28).animate(onPlay: (controller) => controller.repeat()).shimmer(duration: 2.seconds),
                     ],
                   ),
                   SizedBox(height: 32),
                   
                   // Weather HUD panel
                   ClipRRect(
                     borderRadius: BorderRadius.circular(12),
                     child: BackdropFilter(
                       filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                       child: Container(
                         padding: EdgeInsets.all(32),
                         decoration: BoxDecoration(
                           color: AppColors.cardColor,
                           borderRadius: BorderRadius.circular(12),
                           border: Border.all(color: Colors.orangeAccent.withValues(alpha: 0.5), width: 1.5),
                           boxShadow: [BoxShadow(color: Colors.orangeAccent.withValues(alpha: 0.1), blurRadius: 20)],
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
                                       Text('AKDENİZ HAVZASI', style: GoogleFonts.rajdhani(color: AppColors.textBright, fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 2)),
                                       SizedBox(height: 4),
                                       Text('// ANLIK SENSÖR VERİSİ', style: GoogleFonts.rajdhani(color: AppColors.textDim, fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 1)),
                                     ]
                                   ),
                                 ),
                                 Container(
                                   padding: EdgeInsets.all(8),
                                   decoration: BoxDecoration(color: Colors.orangeAccent.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.orangeAccent.withValues(alpha: 0.5))),
                                   child: Text('☀️', style: TextStyle(fontSize: 40)),
                                 ),
                               ],
                             ),
                             SizedBox(height: 16),
                             Row(
                               crossAxisAlignment: CrossAxisAlignment.end,
                               children: [
                                 Text('32.4°', style: GoogleFonts.rajdhani(color: Colors.orangeAccent, fontSize: 80, fontWeight: FontWeight.bold, height: 1)),
                                 Expanded(
                                   child: Padding(
                                     padding: const EdgeInsets.only(bottom: 12.0, left: 12),
                                     child: Text('>> ÇOĞUNLUKLA\n   GÜNEŞLİ', style: GoogleFonts.rajdhani(color: AppColors.textDim, fontSize: 16, fontWeight: FontWeight.bold, height: 1.2, letterSpacing: 1)),
                                   ),
                                 ),
                               ],
                             )
                           ]
                         ),
                       ),
                     ),
                   ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.1),
                   
                   SizedBox(height: 24),
                   
                   Row(
                     children: [
                       Expanded(child: _buildWeatherMetric('Havadaki Nem', '💧', '%45', 'Optimum Sistem')),
                       SizedBox(width: 16),
                       Expanded(child: _buildWeatherMetric('Rüzgar Hızı', '💨', '12 km/s', 'Kuzey Yönlü')),
                     ]
                   ),
                   SizedBox(height: 16),
                   Row(
                     children: [
                       Expanded(child: _buildWeatherMetric('UV İndeksi', '☢️', '9', 'Çok Yüksek', color: Colors.purpleAccent)),
                       SizedBox(width: 16),
                       Expanded(child: _buildWeatherMetric('Toprak Basıncı', '🌡️', '1012 hPa', 'Banka Sabit')),
                     ]
                   ),
                   
                   SizedBox(height: 32),
                   SizedBox(height: 32),
                   Text('SİSTEM ALARMLARI', style: GoogleFonts.rajdhani(color: AppColors.textBright, fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 2)),
                   SizedBox(height: 16),
                   Container(
                     padding: EdgeInsets.all(20),
                     decoration: BoxDecoration(
                       color: AppColors.cardColor,
                       borderRadius: BorderRadius.circular(8),
                       border: Border.all(color: AppColors.alertRed, width: 1.5),
                       boxShadow: [BoxShadow(color: AppColors.alertRed.withValues(alpha: 0.2), blurRadius: 20)],
                     ),
                     child: Row(
                       crossAxisAlignment: CrossAxisAlignment.start,
                       children: [
                         Container(
                           padding: EdgeInsets.all(12),
                           decoration: BoxDecoration(shape: BoxShape.rectangle, borderRadius: BorderRadius.circular(4), color: AppColors.alertRed.withValues(alpha: 0.2), border: Border.all(color: AppColors.alertRed)),
                           child: Icon(Icons.warning_amber_rounded, color: AppColors.alertRed, size: 24).animate(onPlay: (controller) => controller.repeat(reverse: true)).fade(end: 0.2, duration: 800.ms),
                         ),
                         SizedBox(width: 16),
                         Expanded(
                           child: Column(
                             crossAxisAlignment: CrossAxisAlignment.start,
                             children: [
                               Text('KIRMIZI KOD: YÜKSEK ISI UYARISI', style: GoogleFonts.rajdhani(color: AppColors.alertRed, fontWeight: FontWeight.bold, fontSize: 18, letterSpacing: 1)),
                               SizedBox(height: 6),
                               Text('Önümüzdeki 72 saat boyunca otonom sulama sistemlerini gece periyotlarına ayarlayınız. Bitki stres limitleri kritik seviyeye yaklaşıyor.', style: GoogleFonts.rajdhani(color: AppColors.textDim, fontSize: 14, height: 1.5, fontWeight: FontWeight.w600)),
                             ]
                           ),
                         )
                       ]
                     )
                   ),
                   SizedBox(height: 100),
                ],
              ),
            ),
          )
        ],
      )
    );
  }

  Widget _buildWeatherMetric(String title, String emoji, String value, String subtitle, {Color color = Colors.blueAccent}) {
    return Container(
      padding: EdgeInsets.all(16),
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
            children: [
              Container(
                padding: EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: color.withValues(alpha: 0.5)),
                ),
                child: Text(emoji, style: TextStyle(fontSize: 14)),
              ),
              SizedBox(width: 8),
              Expanded(child: Text(title.toUpperCase(), style: GoogleFonts.rajdhani(color: AppColors.textDim, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1))),
            ],
          ),
          SizedBox(height: 16),
          Text(value, style: GoogleFonts.rajdhani(color: AppColors.textBright, fontSize: 28, fontWeight: FontWeight.w700, letterSpacing: 1)),
          SizedBox(height: 4),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.1), border: Border.all(color: color.withValues(alpha: 0.3))),
            child: Text('>> ${subtitle.toUpperCase()}', style: GoogleFonts.rajdhani(color: color, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1)),
          ),
        ]
      )
    ).animate().scale(delay: 200.ms, duration: 400.ms, curve: Curves.easeOut);
  }
}
