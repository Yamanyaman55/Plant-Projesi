import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:ui';
import '../theme/app_colors.dart';
import '../widgets/grid_painter.dart';
import 'main_container.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;
  String _errorText = '';

  bool _isValidEmail(String email) {
    return RegExp(r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+").hasMatch(email);
  }

  Future<void> _login() async {
    setState(() => _errorText = '');
    
    if (!_isValidEmail(_emailController.text)) {
      setState(() => _errorText = 'Lütfen geçerli bir e-posta formatı (örn: ali@mail.com) giriniz.');
      return;
    }
    if (_passwordController.text.length < 6) {
      setState(() => _errorText = 'Şifreniz en az 6 karakter olmalıdır.');
      return;
    }

    setState(() { _isLoading = true; });
    
    await Future.delayed(Duration(seconds: 2));
    
    final prefs = await SharedPreferences.getInstance();
    final enteredEmail = _emailController.text;
    final savedPasswordForEmail = prefs.getString('account_pass_$enteredEmail');
    
    // Eskiden kalan (ilk) hesaba da giriş yapabilmek için geriye dönük uyumluluk
    final legacyEmail = prefs.getString('user_email');
    final legacyPass = prefs.getString('user_pass');
    
    bool isSuccess = false;
    if (savedPasswordForEmail != null && _passwordController.text == savedPasswordForEmail) {
      isSuccess = true;
      await prefs.setString('user_name', prefs.getString('account_name_$enteredEmail') ?? 'Çiftçi');
    } else if (legacyEmail == enteredEmail && legacyPass == _passwordController.text && legacyEmail!.isNotEmpty) {
      isSuccess = true;
      // Eski hesabı yeni sisteme geçir
      await prefs.setString('account_pass_$enteredEmail', legacyPass!);
      await prefs.setString('account_name_$enteredEmail', prefs.getString('user_name') ?? 'Çiftçi');
    }
    
    if (isSuccess) {
      await prefs.setString('user_email', enteredEmail);
      await prefs.setBool('is_logged_in', true);
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => MainContainer()));
    } else {
      setState(() {
        _isLoading = false;
        _errorText = 'Kayıtlı e-posta bulunamadı veya şifre hatalı.';
      });
    }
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
           Positioned(top: -50, left: -50, child: Container(width: 300, height: 300, decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [AppColors.emeraldGreen.withValues(alpha: 0.15), Colors.transparent]))).animate(onPlay: (controller) => controller.repeat()).shimmer(duration: 4.seconds, color: AppColors.emeraldGreen.withValues(alpha: 0.3))),
           Positioned(bottom: -100, right: -100, child: Container(width: 400, height: 400, decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [AppColors.neonGreen.withValues(alpha: 0.1), Colors.transparent]))).animate(onPlay: (controller) => controller.repeat(reverse: true)).scaleXY(end: 1.2, duration: 6.seconds)),
          
          SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   SizedBox(height: 40),
                   Center(
                     child: Container(
                       padding: EdgeInsets.all(20),
                       decoration: BoxDecoration(
                         shape: BoxShape.rectangle,
                         borderRadius: BorderRadius.circular(16),
                         border: Border.all(color: AppColors.emeraldGreen, width: 2),
                         boxShadow: [BoxShadow(color: AppColors.emeraldGreen.withValues(alpha: 0.3), blurRadius: 20)],
                         color: AppColors.emeraldGreen.withValues(alpha: 0.1),
                       ),
                       child: Icon(Icons.radar, color: AppColors.emeraldGreen, size: 60),
                     ).animate().scale(delay: 200.ms, duration: 600.ms).shimmer(delay: 800.ms),
                   ),
                   SizedBox(height: 40),
                   Text('SİSTEME\nBAĞLAN', style: GoogleFonts.rajdhani(color: Colors.white, fontSize: 48, fontWeight: FontWeight.w700, height: 1.0, letterSpacing: 2)).animate().fadeIn(duration: 800.ms).slideX(begin: -0.2),
                   SizedBox(height: 12),
                   Text('AGROVISION KOMUTA MERKEZİ', style: GoogleFonts.rajdhani(color: AppColors.emeraldGreen, fontSize: 16, fontWeight: FontWeight.w600, letterSpacing: 4)).animate().fadeIn(delay: 300.ms),
                   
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
                           controller: _emailController,
                           style: TextStyle(color: Colors.white),
                           decoration: InputDecoration(
                             hintText: 'E-Posta Adresi',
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
                             hintText: 'Şifreniz',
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
                           onTap: _isLoading ? null : _login,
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
                                : Text('BAĞLANTIYI KUR', style: GoogleFonts.rajdhani(color: AppColors.textBright, fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 2)),
                             ),
                           ),
                         ),
                       ],
                     ),
                   ),
                   
                   SizedBox(height: 32),
                   Row(
                     mainAxisAlignment: MainAxisAlignment.center,
                     children: [
                       Text('SİSTEMDE KAYDINIZ YOK MU? ', style: GoogleFonts.rajdhani(color: AppColors.textDim, fontWeight: FontWeight.w600)),
                       GestureDetector(
                         onTap: () {
                           Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => RegisterScreen()));
                         },
                         child: Text('YENİ BAĞLANTI', style: GoogleFonts.rajdhani(color: AppColors.neonGreen, fontWeight: FontWeight.bold, letterSpacing: 1)),
                       ),
                     ],
                   )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
