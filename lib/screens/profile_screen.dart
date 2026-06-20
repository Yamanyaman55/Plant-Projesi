import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../theme/app_colors.dart';
import 'login_screen.dart';
import 'telemetry_screen.dart';
import 'dart:convert';

class ProfileScreen extends StatefulWidget {
  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _userName = 'Çiftçi';
  String _userEmail = '';
  int _scanCount = 0;
  String _profileImagePath = '';
  int _activityCount = 0;
  String _badgeIcon = '🌱';

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userName = prefs.getString('user_name') ?? 'Anonim Çiftçi';
      _userEmail = prefs.getString('user_email') ?? 'Kayıtlı Mail Yok';
      if (_userName.isEmpty) _userName = 'Çiftçi';
      
      final historyKey = 'scan_history_$_userEmail';
      List<String> hist = prefs.getStringList(historyKey) ?? [];
      _scanCount = hist.length;
      
      _profileImagePath = prefs.getString('profile_image_$_userEmail') ?? '';
      
      // Calculate activity from community posts
      List<String> rawPosts = prefs.getStringList('community_posts') ?? [];
      int activity = 0;
      for (String p in rawPosts) {
        if (p.startsWith('{')) {
          try {
            Map<String, dynamic> postObj = jsonDecode(p);
            if (postObj['author'] == _userName) activity++;
            List<dynamic> comments = postObj['comments'] ?? [];
            for (var c in comments) {
              if (c['author'] == _userName) activity++;
            }
          } catch(e) {}
        }
      }
      _activityCount = activity;
      
      if (_activityCount >= 10) _badgeIcon = '🏆';
      else if (_activityCount >= 5) _badgeIcon = '🥇';
      else if (_activityCount >= 1) _badgeIcon = '🏅';
      else _badgeIcon = '🌱';
    });
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_logged_in', false);
    Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => LoginScreen()), (route) => false);
  }

  Future<void> _pickImage() async {
    final XFile? image = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (image != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('profile_image_$_userEmail', image.path);
      setState(() {
        _profileImagePath = image.path;
      });
    }
  }

  Future<void> _deletePhoto() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('profile_image_$_userEmail');
    setState(() {
      _profileImagePath = '';
    });
  }

  void _showEditSheet() {
    TextEditingController nameController = TextEditingController(text: _userName);
    showModalBottomSheet(
      context: context,
      backgroundColor: Color(0xFF1a1c22),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, top: 32, left: 24, right: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Hesabı Düzenle', style: GoogleFonts.inter(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
            SizedBox(height: 24),
            TextField(
              controller: nameController,
              style: TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Ad Soyad',
                labelStyle: TextStyle(color: AppColors.textDim),
                filled: true,
                fillColor: Colors.black26,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
              ),
            ),
            SizedBox(height: 24),
            GestureDetector(
              onTap: () async {
                final prefs = await SharedPreferences.getInstance();
                await prefs.setString('user_name', nameController.text);
                setState(() => _userName = nameController.text);
                Navigator.pop(ctx);
              },
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(color: AppColors.neonGreen, borderRadius: BorderRadius.circular(16)),
                child: Center(child: Text('Kaydet / Güncelle', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16))),
              ),
            ),
            SizedBox(height: 32),
          ]
        ),
      )
    );
  }

  void _confirmDeleteAccount() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Color(0xFF1a1c22),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Hesabı Sil', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: Text('Tüm tarama verileriniz, kişisel bilgileriniz ve hesabınız kalıcı olarak silinecektir. Bu işlem geri alınamaz. Emin misiniz?', style: TextStyle(color: Colors.white70, height: 1.4)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('İptal', style: TextStyle(color: AppColors.neonGreen))),
          TextButton(
            onPressed: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.remove('account_name_$_userEmail');
              await prefs.remove('account_pass_$_userEmail');
              await prefs.remove('user_email');
              await prefs.remove('user_name');
              await prefs.remove('user_pass');
              await prefs.remove('scan_history_$_userEmail');
              await prefs.remove('profile_image_$_userEmail');
              await prefs.setBool('is_logged_in', false);
              Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => LoginScreen()), (route) => false);
            }, 
            child: Text('Kalıcı Olarak Sil', style: TextStyle(color: AppColors.alertRed, fontWeight: FontWeight.bold))
          ),
        ],
      )
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: Stack(
        children: [
          Positioned(top: -100, right: -50, child: Container(width: 400, height: 400, decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [AppColors.neonGreen.withValues(alpha: 0.15), Colors.transparent])))),
          SafeArea(
            child: SingleChildScrollView( 
              padding: EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                   Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('SİSTEM YÖNETİCİSİ', style: GoogleFonts.rajdhani(color: AppColors.textBright, fontSize: 28, fontWeight: FontWeight.bold, letterSpacing: 1)),
                    ],
                  ),
                  SizedBox(height: 32),
                  
                  Stack(
                    children: [
                      Container(
                        width: 140, height: 140,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.neonGreen.withValues(alpha: 0.05),
                          border: Border.all(color: AppColors.neonGreen, width: 2),
                          boxShadow: [BoxShadow(color: AppColors.neonGreen.withValues(alpha: 0.3), blurRadius: 30, spreadRadius: 5)],
                        ),
                        child: ClipOval(
                          child: _profileImagePath.isNotEmpty 
                           ? Image.file(File(_profileImagePath), fit: BoxFit.cover, width: 140, height: 140)
                           : Center(child: Text('🧑‍🌾', style: TextStyle(fontSize: 70))),
                        )
                      ),
                      Positioned(
                        bottom: 0, right: 0,
                        child: GestureDetector(
                          onTap: () {
                            showModalBottomSheet(
                              context: context,
                              backgroundColor: Color(0xFF1a1c22),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
                              builder: (ctx) => Wrap(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(top: 24.0, bottom: 8, left: 24),
                                    child: Text('Profil Fotoğrafı', style: TextStyle(color: AppColors.textDim, fontWeight: FontWeight.bold)),
                                  ),
                                  ListTile(
                                    leading: Icon(Icons.photo_library, color: AppColors.neonGreen),
                                    title: Text('Galeriden Yükle', style: TextStyle(color: Colors.white)),
                                    onTap: () { Navigator.pop(ctx); _pickImage(); },
                                  ),
                                  if (_profileImagePath.isNotEmpty)
                                    ListTile(
                                      leading: Icon(Icons.delete, color: AppColors.alertRed),
                                      title: Text('Fotoğrafı Sil', style: TextStyle(color: AppColors.alertRed)),
                                      onTap: () { Navigator.pop(ctx); _deletePhoto(); },
                                    ),
                                  SizedBox(height: 48, width: double.infinity),
                                ]
                              )
                            );
                          },
                          child: Container(
                            padding: EdgeInsets.all(10),
                            decoration: BoxDecoration(color: AppColors.neonGreen, shape: BoxShape.circle, border: Border.all(color: Colors.black, width: 2)),
                            child: Icon(Icons.camera_alt, color: Colors.black, size: 20),
                          ),
                        ),
                      )
                    ],
                  ),
                  
                  SizedBox(height: 24),
                  Text(_userName.toUpperCase(), style: GoogleFonts.rajdhani(color: AppColors.neonGreen, fontSize: 32, fontWeight: FontWeight.bold, letterSpacing: 2)),
                  SizedBox(height: 8),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.05), borderRadius: BorderRadius.circular(4), border: Border.all(color: Colors.white.withValues(alpha: 0.2))),
                    child: Text(_userEmail.toUpperCase(), style: GoogleFonts.rajdhani(color: AppColors.textBright, fontSize: 14, letterSpacing: 1, fontWeight: FontWeight.bold)),
                  ),
                  
                  SizedBox(height: 32),
                  
                  Row(
                    children: [
                       Expanded(child: _buildStatCard('Tarama', '$_scanCount', Icons.document_scanner, AppColors.neonGreen)),
                       SizedBox(width: 16),
                       Expanded(child: _buildStatCard('Aktivite', '$_activityCount', Icons.forum, Colors.purpleAccent)),
                       SizedBox(width: 16),
                       Expanded(child: _buildStatCard('Rozet', _badgeIcon, Icons.verified, Colors.orangeAccent)),
                    ]
                  ),
                  
                  SizedBox(height: 32),
                  
                  Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.cardColor,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                    ),
                    child: Column(
                      children: [
                        GestureDetector(
                          onTap: _showEditSheet,
                          child: _buildSettingsRow('HESABI GÜNCELLE', Icons.manage_accounts)
                        ),
                        Divider(color: Colors.white.withValues(alpha: 0.1), height: 30),
                        GestureDetector(
                          onTap: () {
                            Navigator.of(context).push(MaterialPageRoute(builder: (_) => TelemetryScreen()));
                          },
                          child: _buildSettingsRow('SİSTEM TELEMETRİSİ', Icons.memory, color: AppColors.neonGreen)
                        ),
                        Divider(color: Colors.white.withValues(alpha: 0.1), height: 30),
                        GestureDetector(
                          onTap: _confirmDeleteAccount,
                          child: _buildSettingsRow('SİSTEMDEN KALICI OLARAK SİL', Icons.delete_forever, color: AppColors.alertRed)
                        ),
                      ]
                    )
                  ),
                  
                  SizedBox(height: 32),
                  
                  GestureDetector(
                    onTap: _logout,
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(vertical: 20),
                      decoration: BoxDecoration(
                        color: AppColors.cardColor,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.alertRed, width: 2),
                        boxShadow: [BoxShadow(color: AppColors.alertRed.withValues(alpha: 0.2), blurRadius: 20)],
                      ),
                      child: Center(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.power_settings_new, color: AppColors.alertRed),
                            SizedBox(width: 12),
                            Text('HESAPTAN ÇIKIŞ YAP', style: GoogleFonts.rajdhani(color: AppColors.alertRed, fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1)),
                          ],
                        ),
                      ),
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

  Widget _buildStatCard(String title, String val, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: AppColors.cardColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.5), width: 1.5),
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.rectangle,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: color.withValues(alpha: 0.3)),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          SizedBox(height: 16),
          Text(val, style: GoogleFonts.rajdhani(color: AppColors.textBright, fontSize: 26, fontWeight: FontWeight.bold)),
          SizedBox(height: 4),
          Text(title.toUpperCase(), style: GoogleFonts.rajdhani(color: color, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1)),
        ]
      )
    );
  }
  
  Widget _buildSettingsRow(String title, IconData icon, {Color color = Colors.white}) {
    return Container(
      color: Colors.transparent,
      child: Row(
        children: [
          Icon(icon, color: color == Colors.white ? AppColors.textDim : color),
          SizedBox(width: 16),
          Text(title, style: GoogleFonts.rajdhani(color: color, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1)),
          Spacer(),
          Icon(Icons.arrow_forward_ios, color: Colors.white38, size: 16),
        ]
      ),
    );
  }
}
