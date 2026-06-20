import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:ui';
import '../theme/app_colors.dart';
import '../widgets/grid_painter.dart';
import 'main_container.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;
  String _errorText = '';

  bool _isValidEmail(String email) {
    return RegExp(r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+").hasMatch(email);
  }

  Future<void> _register() async {
    setState(() => _errorText = '');
    
    if (_nameController.text.length < 3) {
      setState(() => _errorText = 'Adınız ve Soyadınız en az 3 karakter olmalıdır.');
      return;
    }
    if (!_isValidEmail(_emailController.text)) {
      setState(() => _errorText = 'Lütfen geçerli bir e-posta formatı (örn: ciftci@mail.com) giriniz.');
      return;
    }
    if (_passwordController.text.length < 6) {
      setState(() => _errorText = 'Şifreniz güvenliğiniz için en az 6 karakterden (harf/rakam) oluşmalıdır.');
      return;
    }

    setState(() { _isLoading = true; });
    
    await Future.delayed(Duration(seconds: 2));
    
    final prefs = await SharedPreferences.getInstance();
    // Yeni kullanıcıyı e-postasına özel anahtarla kaydediyoruz (Çoklu hesap desteği)
    await prefs.setString('account_name_${_emailController.text}', _nameController.text);
    await prefs.setString('account_pass_${_emailController.text}', _passwordController.text);
    
    // Aktif oturum bilgisi boş bırakılıyor (login olana kadar)
    await prefs.setBool('is_logged_in', false);
    
    // Seed initial database structure for this specific user
    final historyKey = 'scan_history_${_emailController.text}';
    if (!prefs.containsKey(historyKey)) {
       await prefs.setStringList(historyKey, []);
    }
    
    // SIKINTIYI ÇÖZEN KISIM (Global topluluğu SİLMEYECEK)
    if (!prefs.containsKey('community_posts')) {
      List<String> starterPosts = [
        '{"author": "Mehmet Akın", "time": "2 saat önce", "content": "Domateslerimde Erken Yanıklık tespit ettim, ilaçlamayı sabah mı yapsam daha iyi olur?", "category": "Hastalık", "likes": 12, "hasLiked": false, "imagePath": "", "comments": []}',
        '{"author": "Zeynep Yılmaz", "time": "5 saat önce", "content": "Yeni sera otomasyon sistemimi kurdum, nem oranı %65te sabitlendi!", "category": "Sera", "likes": 45, "hasLiked": false, "imagePath": "", "comments": []}'
      ];
      await prefs.setStringList('community_posts', starterPosts);
    }
    
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Kayıt Başarılı! Lütfen E-Posta şifrenizle giriş yapınız. ✅', style: TextStyle(fontWeight: FontWeight.bold)), 
        backgroundColor: AppColors.neonGreen,
    ));

    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => LoginScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: Stack(
        children: [
           // Grid background pattern
           Positioned.fill(
             child: Opacity(
               opacity: 0.05,
               child: CustomPaint(
                 painter: GridPainter(color: AppColors.emeraldGreen),
               ),
             ),
           ),
           Positioned(top: -100, right: -50, child: Container(width: 300, height: 300, decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [AppColors.emeraldGreen.withValues(alpha: 0.15), Colors.transparent]))).animate(onPlay: (controller) => controller.repeat()).shimmer(duration: 5.seconds, color: AppColors.emeraldGreen.withValues(alpha: 0.3))),
           Positioned(bottom: -50, left: -100, child: Container(width: 400, height: 400, decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [AppColors.neonGreen.withValues(alpha: 0.1), Colors.transparent]))).animate(onPlay: (controller) => controller.repeat(reverse: true)).scaleXY(end: 1.2, duration: 6.seconds)),
          
          SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   IconButton(
                     icon: Icon(Icons.arrow_back_ios_new, color: AppColors.emeraldGreen),
                     onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LoginScreen())),
                   ),
                   SizedBox(height: 20),
                   Text('YENİ BAĞLANTI\nOLUŞTUR', style: GoogleFonts.rajdhani(color: Colors.white, fontSize: 40, fontWeight: FontWeight.bold, height: 1.1, letterSpacing: 2)).animate().fadeIn(duration: 800.ms).slideX(begin: -0.2),
                   SizedBox(height: 12),
                   Text('Sisteme profilinizi tanımlayın ve global tarım ağına entegre olun.', style: GoogleFonts.rajdhani(color: AppColors.emeraldGreen, fontSize: 16, fontWeight: FontWeight.w600, letterSpacing: 2)).animate().fadeIn(delay: 300.ms),
                   
                   SizedBox(height: 40),
                   
                   Container(
                     padding: EdgeInsets.all(32),
                     decoration: BoxDecoration(
                       color: AppColors.cardColor,
                       borderRadius: BorderRadius.circular(12),
                       border: Border.all(color: AppColors.emeraldGreen.withValues(alpha: 0.5), width: 1.5),
                       boxShadow: [BoxShadow(color: AppColors.emeraldGreen.withValues(alpha: 0.1), blurRadius: 30, spreadRadius: 5)],
                     ),
                     child: Column(
                       children: [
                         TextField(
                           controller: _nameController,
                           style: TextStyle(color: Colors.white),
                           decoration: InputDecoration(
                             hintText: 'Ad Soyad (Örn: Nurullah Yaman)',
                             hintStyle: TextStyle(color: Colors.white38),
                             prefixIcon: Icon(Icons.person_outline, color: AppColors.emeraldGreen),
                             filled: true,
                             fillColor: Colors.white.withValues(alpha: 0.05),
                             border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                             focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: AppColors.neonGreen, width: 2)),
                           ),
                         ),
                         SizedBox(height: 16),
                         TextField(
                           controller: _emailController,
                           style: TextStyle(color: Colors.white),
                           decoration: InputDecoration(
                             hintText: 'E-Posta Adresi (format: @mail.com)',
                             hintStyle: TextStyle(color: Colors.white38),
                             prefixIcon: Icon(Icons.email_outlined, color: AppColors.emeraldGreen),
                             filled: true,
                             fillColor: Colors.white.withValues(alpha: 0.05),
                             border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                             focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: AppColors.neonGreen, width: 2)),
                           ),
                         ),
                         SizedBox(height: 16),
                         TextField(
                           controller: _passwordController,
                           obscureText: true,
                           style: TextStyle(color: Colors.white),
                           decoration: InputDecoration(
                             hintText: 'Şifre Belirleyin (En az 6 karakter)',
                             hintStyle: TextStyle(color: Colors.white38),
                             prefixIcon: Icon(Icons.lock_outline, color: AppColors.emeraldGreen),
                             filled: true,
                             fillColor: Colors.white.withValues(alpha: 0.05),
                             border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                             focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: AppColors.neonGreen, width: 2)),
                           ),
                         ),
                         
                         if (_errorText.isNotEmpty) ...[
                           SizedBox(height: 16),
                           Container(
                             padding: EdgeInsets.all(12),
                             decoration: BoxDecoration(color: AppColors.alertRed.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.alertRed.withValues(alpha: 0.5))),
                             child: Row(
                               children: [
                                 Icon(Icons.error_outline, color: AppColors.alertRed, size: 20),
                                 SizedBox(width: 8),
                                 Expanded(child: Text(_errorText, style: TextStyle(color: AppColors.alertRed, fontSize: 13, fontWeight: FontWeight.bold))),
                               ],
                             ),
                           ),
                         ],
                         
                         SizedBox(height: 32),
                         GestureDetector(
                           onTap: _isLoading ? null : _register,
                           child: Container(
                             width: double.infinity,
                             padding: EdgeInsets.symmetric(vertical: 18),
                             decoration: BoxDecoration(
                               color: _isLoading ? Colors.grey : AppColors.emeraldGreen.withValues(alpha: 0.2),
                               borderRadius: BorderRadius.circular(8),
                               border: Border.all(color: AppColors.emeraldGreen, width: 2),
                               boxShadow: [BoxShadow(color: AppColors.emeraldGreen.withValues(alpha: 0.4), blurRadius: 20)],
                             ),
                             child: Center(
                               child: _isLoading 
                                ? SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: AppColors.emeraldGreen, strokeWidth: 3))
                                : Text('AĞA KATIL', style: GoogleFonts.rajdhani(color: AppColors.textBright, fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 2)),
                             ),
                           ),
                         ),
                       ],
                     ),
                   ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
