import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';

class EncyclopediaDetailScreen extends StatelessWidget {
  final String title;
  final String emoji;
  final Color themeColor;
  final String description;
  final String detailedTreatment;

  const EncyclopediaDetailScreen({
    Key? key,
    required this.title,
    required this.emoji,
    required this.themeColor,
    required this.description,
    required this.detailedTreatment,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 350,
            pinned: true,
            backgroundColor: AppColors.backgroundDark,
            leading: IconButton(
              icon: Icon(Icons.arrow_back_ios_new, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              title: Text(title.replaceAll('\n', ' ').toUpperCase(), style: GoogleFonts.rajdhani(fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1)),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [themeColor.withValues(alpha: 0.5), AppColors.backgroundDark],
                  ),
                ),
                child: Center(
                  child: Text(emoji, style: TextStyle(fontSize: 140, shadows: [Shadow(color: themeColor.withValues(alpha: 0.5), blurRadius: 40)])),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(color: themeColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(4), border: Border.all(color: themeColor.withValues(alpha: 0.5))),
                    child: Text('>> VERİTABANI KAYDI', style: GoogleFonts.rajdhani(color: themeColor, fontWeight: FontWeight.bold, letterSpacing: 1)),
                  ),
                  SizedBox(height: 24),
                  
                  Text('SİSTEM VERİTABANI: HASTALIK BİLGİSİ', style: GoogleFonts.rajdhani(color: AppColors.textBright, fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 1)),
                  SizedBox(height: 16),
                  Text(description, style: GoogleFonts.rajdhani(color: AppColors.textDim, fontSize: 16, height: 1.5, fontWeight: FontWeight.w600)),
                  
                  SizedBox(height: 32),
                  
                  Text('TESPİT EDİLEN SEMPTOMLAR', style: GoogleFonts.rajdhani(color: AppColors.textBright, fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 1)),
                  SizedBox(height: 16),
                  Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.cardColor,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.05),
                            shape: BoxShape.rectangle,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                          ),
                          child: Icon(Icons.saved_search, color: Colors.white70),
                        ),
                        SizedBox(width: 16),
                        Expanded(child: Text('Botanik incelemelerde yapraklarda görselde yer alan lokal nekrotik (ölü doku) dairesel halkalar veya sararmalar göze çarpar.', style: GoogleFonts.rajdhani(color: AppColors.textDim, fontSize: 15, height: 1.6, fontWeight: FontWeight.w600))),
                      ],
                    ),
                  ),
                  
                  SizedBox(height: 32),
                  
                  Text('REAKSİYON VE TEDAVİ PROTOKOLÜ', style: GoogleFonts.rajdhani(color: AppColors.textBright, fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 1)),
                  SizedBox(height: 16),
                  Container(
                    padding: EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.cardColor,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: themeColor.withValues(alpha: 0.5), width: 1.5),
                      boxShadow: [BoxShadow(color: themeColor.withValues(alpha: 0.1), blurRadius: 20)],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: themeColor.withValues(alpha: 0.1),
                            shape: BoxShape.rectangle,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: themeColor.withValues(alpha: 0.5)),
                          ),
                          child: Icon(Icons.healing, color: themeColor),
                        ),
                        SizedBox(width: 16),
                        Expanded(child: Text(detailedTreatment, style: GoogleFonts.rajdhani(color: Colors.white, fontSize: 15, height: 1.6, fontWeight: FontWeight.w600))),
                      ],
                    ),
                  ),
                  
                  SizedBox(height: 80),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
