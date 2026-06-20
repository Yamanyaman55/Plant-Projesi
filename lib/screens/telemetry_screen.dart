import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:ui';
import '../theme/app_colors.dart';
import '../widgets/grid_painter.dart';

class TelemetryScreen extends StatefulWidget {
  @override
  _TelemetryScreenState createState() => _TelemetryScreenState();
}

class _TelemetryScreenState extends State<TelemetryScreen> with SingleTickerProviderStateMixin {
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
                painter: GridPainter(color: AppColors.neonGreen),
              ),
            ),
          ),
          Positioned(top: -100, left: -50, child: Container(width: 400, height: 400, decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [AppColors.neonGreen.withValues(alpha: 0.15), Colors.transparent]))).animate(onPlay: (controller) => controller.repeat()).shimmer(duration: 5.seconds, color: AppColors.neonGreen.withValues(alpha: 0.3))),
          
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Row(
                    children: [
                      IconButton(
                        icon: Icon(Icons.arrow_back_ios_new, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                      SizedBox(width: 8),
                      Text('SİSTEM TELEMETRİSİ', style: GoogleFonts.rajdhani(color: AppColors.textBright, fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 2)),
                      Spacer(),
                      Icon(Icons.memory, color: AppColors.neonGreen, size: 28).animate(onPlay: (controller) => controller.repeat(reverse: true)).fade(end: 0.3, duration: 1.seconds),
                    ],
                  ),
                ),
                
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildMainMetricRow(),
                        SizedBox(height: 32),
                        Text('YAPAY ZEKA MODEL DURUMU', style: GoogleFonts.rajdhani(color: AppColors.textDim, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 2)),
                        SizedBox(height: 16),
                        _buildModelStatsCard(),
                        SizedBox(height: 32),
                        Text('SENSÖR & API AĞI', style: GoogleFonts.rajdhani(color: AppColors.textDim, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 2)),
                        SizedBox(height: 16),
                        _buildNetworkStatusGrid(),
                        SizedBox(height: 100),
                      ],
                    ),
                  ),
                )
              ],
            ),
          )
        ],
      )
    );
  }

  Widget _buildMainMetricRow() {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.cardColor,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.neonGreen.withValues(alpha: 0.5), width: 1.5),
              boxShadow: [BoxShadow(color: AppColors.neonGreen.withValues(alpha: 0.1), blurRadius: 20)],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.bolt, color: AppColors.neonGreen, size: 20),
                    SizedBox(width: 8),
                    Text('DOĞRULUK', style: GoogleFonts.rajdhani(color: AppColors.textDim, fontWeight: FontWeight.bold, letterSpacing: 1)),
                  ],
                ),
                SizedBox(height: 16),
                Text('%98.4', style: GoogleFonts.rajdhani(color: AppColors.neonGreen, fontSize: 42, fontWeight: FontWeight.bold, height: 1)).animate().slideY(begin: 0.5, duration: 800.ms, curve: Curves.easeOutBack),
                SizedBox(height: 8),
                Container(
                  height: 4,
                  width: double.infinity,
                  decoration: BoxDecoration(color: Colors.white12, borderRadius: BorderRadius.circular(2)),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: 0.98,
                    child: Container(
                      decoration: BoxDecoration(color: AppColors.neonGreen, borderRadius: BorderRadius.circular(2), boxShadow: [BoxShadow(color: AppColors.neonGreen, blurRadius: 8)]),
                    ).animate().scaleX(begin: 0, duration: 1.seconds, curve: Curves.easeOut),
                  ),
                )
              ],
            ),
          ).animate().fadeIn(duration: 400.ms),
        ),
        SizedBox(width: 16),
        Expanded(
          child: Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.cardColor,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.orangeAccent.withValues(alpha: 0.5), width: 1.5),
              boxShadow: [BoxShadow(color: Colors.orangeAccent.withValues(alpha: 0.1), blurRadius: 20)],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.speed, color: Colors.orangeAccent, size: 20),
                    SizedBox(width: 8),
                    Text('GECİKME', style: GoogleFonts.rajdhani(color: AppColors.textDim, fontWeight: FontWeight.bold, letterSpacing: 1)),
                  ],
                ),
                SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text('142', style: GoogleFonts.rajdhani(color: Colors.orangeAccent, fontSize: 42, fontWeight: FontWeight.bold, height: 1)).animate().slideY(begin: 0.5, duration: 800.ms, delay: 200.ms, curve: Curves.easeOutBack),
                    SizedBox(width: 4),
                    Text('ms', style: GoogleFonts.rajdhani(color: AppColors.textDim, fontSize: 16, fontWeight: FontWeight.bold)),
                  ],
                ),
                SizedBox(height: 8),
                Row(
                  children: List.generate(10, (index) {
                    bool isActive = index < 3;
                    return Expanded(
                      child: Container(
                        margin: EdgeInsets.only(right: 2),
                        height: 4,
                        decoration: BoxDecoration(
                          color: isActive ? Colors.orangeAccent : Colors.white12,
                          boxShadow: isActive ? [BoxShadow(color: Colors.orangeAccent, blurRadius: 5)] : null,
                        ),
                      ),
                    );
                  }),
                ).animate(onPlay: (controller) => controller.repeat(reverse: true)).shimmer(duration: 1.seconds),
              ],
            ),
          ).animate().fadeIn(duration: 400.ms, delay: 200.ms),
        )
      ],
    );
  }

  Widget _buildModelStatsCard() {
    return Container(
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.cardColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Column(
        children: [
          _buildStatRow('YAPAY ZEKA MODELİ', 'AgroVision V3.2.1'),
          Divider(color: Colors.white12, height: 32),
          _buildStatRow('EĞİTİM VERİ SETİ BÜYÜKLÜĞÜ', '1.2M+ GÖRSEL'),
          Divider(color: Colors.white12, height: 32),
          _buildStatRow('TANIMLANABİLİR HASTALIK', '348 TÜR'),
          Divider(color: Colors.white12, height: 32),
          _buildStatRow('DONANIM HIZLANDIRMA', 'NPU / GPU AKTİF', isGood: true),
        ],
      )
    ).animate().slideY(begin: 0.1, duration: 600.ms, curve: Curves.easeOut);
  }

  Widget _buildStatRow(String label, String value, {bool isGood = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: GoogleFonts.rajdhani(color: AppColors.textDim, fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 1)),
        Text(value, style: GoogleFonts.rajdhani(color: isGood ? AppColors.neonGreen : Colors.white, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1)),
      ],
    );
  }

  Widget _buildNetworkStatusGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      childAspectRatio: 2.5,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      children: [
        _buildNetworkBadge('BİTKİ API', true),
        _buildNetworkBadge('HAVA DURUMU API', true),
        _buildNetworkBadge('TOPLULUK DB', true),
        _buildNetworkBadge('UYDU BAĞLANTISI', false),
      ],
    ).animate().fadeIn(duration: 800.ms, delay: 400.ms);
  }

  Widget _buildNetworkBadge(String title, bool isOnline) {
    Color color = isOnline ? AppColors.neonGreen : AppColors.alertRed;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Container(
            width: 8, height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              boxShadow: [BoxShadow(color: color, blurRadius: 5)],
            ),
          ).animate(onPlay: (controller) => isOnline ? controller.repeat(reverse: true) : null).fade(duration: 800.ms),
          SizedBox(width: 8),
          Expanded(
            child: Text(title, style: GoogleFonts.rajdhani(color: AppColors.textBright, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1)),
          ),
        ],
      ),
    );
  }
}
