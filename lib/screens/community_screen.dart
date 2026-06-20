import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:convert';
import 'dart:ui';
import '../theme/app_colors.dart';
import '../widgets/glass_card.dart';
import 'package:share_plus/share_plus.dart';

class CommunityScreen extends StatefulWidget {
  @override
  _CommunityScreenState createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  List<String> _posts = [];
  String _selectedFilter = 'Tümü';
  String _userName = 'Anonim Çiftçi';

  final List<String> _filters = ['Tümü', 'Hastalık', 'Sera', 'Zirai İlaç', 'Duyuru'];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> rawPosts = prefs.getStringList('community_posts') ?? [];
    List<String> validJsonPosts = [];
    
    for (String p in rawPosts) {
      if (p.startsWith('{')) {
        validJsonPosts.add(p);
      } else {
        // old format migration
        final parts = p.split('|');
        if (parts.length >= 6) {
          Map<String, dynamic> converted = {
            "author": parts[0],
            "time": parts[1],
            "content": parts[2],
            "category": parts[3],
            "likes": int.tryParse(parts[4]) ?? 0,
            "hasLiked": false,
            "imagePath": parts.length > 6 ? parts[6] : "",
            "comments": []
          };
          validJsonPosts.add(jsonEncode(converted));
        }
      }
    }
    
    setState(() {
      _posts = validJsonPosts;
      _userName = prefs.getString('user_name') ?? 'Anonim Çiftçi';
    });
    
    if (rawPosts.isNotEmpty && !rawPosts[0].startsWith('{')) {
       await prefs.setStringList('community_posts', validJsonPosts);
    }
  }
  
  Future<void> _addPost(String text, String category, String imagePath) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> currentPosts = prefs.getStringList('community_posts') ?? [];
    
    Map<String, dynamic> newPost = {
      "author": _userName,
      "time": "Şimdi",
      "content": text.replaceAll('\n', ' '),
      "category": category,
      "likes": 0,
      "hasLiked": false,
      "imagePath": imagePath,
      "comments": []
    };
    
    currentPosts.insert(0, jsonEncode(newPost));
    await prefs.setStringList('community_posts', currentPosts);
    setState(() => _posts = currentPosts);
  }

  Future<void> _deletePost(int trueIndex) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> currentPosts = prefs.getStringList('community_posts') ?? [];
    currentPosts.removeAt(trueIndex);
    await prefs.setStringList('community_posts', currentPosts);
    setState(() => _posts = currentPosts);
  }

  void _likePost(int trueIndex) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> currentPosts = prefs.getStringList('community_posts') ?? [];
    
    Map<String, dynamic> postObj = jsonDecode(currentPosts[trueIndex]);
    bool currentLiked = postObj['hasLiked'] ?? false;
    postObj['hasLiked'] = !currentLiked;
    
    int currentLikes = postObj['likes'] ?? 0;
    postObj['likes'] = currentLiked ? (currentLikes > 0 ? currentLikes - 1 : 0) : currentLikes + 1;
    
    currentPosts[trueIndex] = jsonEncode(postObj);
    await prefs.setStringList('community_posts', currentPosts);
    setState(() => _posts = currentPosts);
    
    if (!currentLiked) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gönderi beğenildi! 💚', style: TextStyle(fontWeight: FontWeight.bold)), backgroundColor: Colors.black87, duration: Duration(milliseconds: 1000)));
    }
  }

  void _sharePost(String content, String author) {
    Share.share('AgroVision Topluluğunda $author diyor ki: "$content"\n\nTarım teknolojileriyle tanışın: https://agrovision.app');
  }

  void _openComments(int trueIndex, Map<String, dynamic> postObj) {
    TextEditingController commentCtl = TextEditingController();
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Color(0xFF1a1c22),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          List<dynamic> comments = postObj['comments'] ?? [];
          return Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, top: 24, left: 24, right: 24),
            child: Container(
              height: MediaQuery.of(ctx).size.height * 0.6,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('İLETİŞİM KAYITLARI (${comments.length})', style: GoogleFonts.rajdhani(color: AppColors.textBright, fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 1)),
                  SizedBox(height: 24),
                  
                  Expanded(
                    child: comments.isEmpty 
                    ? Center(child: Text('Henüz yorum yapılmamış. İlk yorumu sen yap!', style: TextStyle(color: AppColors.textDim)))
                    : ListView.builder(
                        itemCount: comments.length,
                        itemBuilder: (c, i) {
                          var com = comments[i];
                          bool isMyComment = com['author'] == _userName;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CircleAvatar(radius: 16, backgroundColor: Colors.white10, child: Text(com['author'][0], style: TextStyle(color: AppColors.neonGreen, fontSize: 12, fontWeight: FontWeight.bold))),
                                SizedBox(width: 12),
                                Expanded(
                                  child: Container(
                                    padding: EdgeInsets.all(12),
                                    decoration: BoxDecoration(color: isMyComment ? AppColors.neonGreen.withValues(alpha: 0.1) : Colors.white.withValues(alpha: 0.05), borderRadius: BorderRadius.circular(16)),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(com['author'], style: TextStyle(color: isMyComment ? AppColors.neonGreen : Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                                        SizedBox(height: 4),
                                        Text(com['text'], style: TextStyle(color: Colors.white70, fontSize: 14)),
                                      ],
                                    ),
                                  ),
                                )
                              ],
                            ),
                          );
                        }
                      )
                  ),
                  
                  Container(
                    margin: EdgeInsets.only(top: 16, bottom: 32),
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.05), borderRadius: BorderRadius.circular(24), border: Border.all(color: Colors.white.withValues(alpha: 0.1))),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: commentCtl,
                            style: TextStyle(color: Colors.white),
                            decoration: InputDecoration(hintText: 'Yorum yaz...', hintStyle: TextStyle(color: AppColors.textDim, fontSize: 14), border: InputBorder.none),
                          ),
                        ),
                        GestureDetector(
                          onTap: () async {
                            if (commentCtl.text.isEmpty) return;
                            final prefs = await SharedPreferences.getInstance();
                            List<String> currentPosts = prefs.getStringList('community_posts') ?? [];
                            
                            Map<String, dynamic> cPost = jsonDecode(currentPosts[trueIndex]);
                            List<dynamic> cComments = cPost['comments'] ?? [];
                            cComments.add({"author": _userName, "text": commentCtl.text});
                            cPost['comments'] = cComments;
                            
                            currentPosts[trueIndex] = jsonEncode(cPost);
                            await prefs.setStringList('community_posts', currentPosts);
                            
                            setState(() { _posts = currentPosts; });
                            setModalState(() {
                               comments = cComments; 
                               postObj = cPost;
                            });
                            commentCtl.clear();
                          },
                          child: Container(
                            padding: EdgeInsets.all(8),
                            decoration: BoxDecoration(color: AppColors.neonGreen, shape: BoxShape.circle),
                            child: Icon(Icons.send, color: Colors.black, size: 16),
                          ),
                        )
                      ],
                    ),
                  )
                ],
              ),
            ),
          );
        }
      )
    );
  }

  void _showPostDialog() {
    String localCategory = 'Hastalık';
    final TextEditingController localController = TextEditingController();
    File? localImage;
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
              child: Container(
                padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, left: 24, right: 24, top: 24),
                decoration: BoxDecoration(
                  color: Color(0xFF1a1c22).withValues(alpha: 0.8), 
                  borderRadius: BorderRadius.vertical(top: Radius.circular(30)), 
                  border: Border.all(color: AppColors.neonGreen.withValues(alpha: 0.3))
                ),
                child: Wrap(
                  children: [
                    Text('AĞA VERİ GÖNDER', style: GoogleFonts.rajdhani(color: AppColors.neonGreen, fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 2)),
                    SizedBox(height: 32, width: double.infinity),
                    Text('1. PROTOKOL KATEGORİSİ', style: GoogleFonts.rajdhani(color: AppColors.textDim, fontWeight: FontWeight.bold, letterSpacing: 1)),
                    SizedBox(height: 12, width: double.infinity),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: ['Hastalık', 'Sera', 'Zirai İlaç', 'Duyuru'].map((item) {
                          bool isSel = localCategory == item;
                          return GestureDetector(
                            onTap: () => setModalState(() => localCategory = item),
                            child: Container(
                              margin: EdgeInsets.only(right: 8),
                              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(color: isSel ? AppColors.neonGreen : Colors.white.withValues(alpha: 0.05), borderRadius: BorderRadius.circular(4), border: isSel ? null : Border.all(color: Colors.white.withValues(alpha: 0.1))),
                              child: Text(item.toUpperCase(), style: GoogleFonts.rajdhani(color: isSel ? Colors.black : Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1)),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    SizedBox(height: 32, width: double.infinity),
                    Text('2. VERİ YÜKÜ VE GÖRSEL BAĞLANTI', style: GoogleFonts.rajdhani(color: AppColors.textDim, fontWeight: FontWeight.bold, letterSpacing: 1)),
                    SizedBox(height: 12, width: double.infinity),
                    
                    Container(
                      decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.neonGreen.withValues(alpha: 0.3))),
                      child: TextField(
                        controller: localController,
                        maxLines: 4,
                        style: GoogleFonts.rajdhani(color: Colors.white, fontSize: 16),
                        decoration: InputDecoration(hintText: 'Sistem ağına aktarılacak veriyi girin...', hintStyle: GoogleFonts.rajdhani(color: Colors.white38), border: InputBorder.none, contentPadding: EdgeInsets.all(16)),
                      ),
                    ),
                    SizedBox(height: 16, width: double.infinity),
                    
                    if (localImage != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16.0),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Stack(
                            alignment: Alignment.topRight,
                            children: [
                              Image.file(localImage!, height: 100, width: double.infinity, fit: BoxFit.cover),
                              IconButton(icon: Icon(Icons.cancel, color: Colors.white), onPressed: () => setModalState(() => localImage = null)),
                            ],
                          ),
                        ),
                      ),

                    Row(
                      children: [
                        GestureDetector(
                          onTap: () async {
                            final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
                            if(picked != null) { setModalState(() => localImage = File(picked.path)); }
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.05), borderRadius: BorderRadius.circular(4), border: Border.all(color: Colors.white.withValues(alpha: 0.2))),
                            child: Row(children: [Icon(Icons.photo_library, color: AppColors.neonGreen, size: 20), SizedBox(width: 8), Text('VERİTABANI (GALERİ)', style: GoogleFonts.rajdhani(color: Colors.white, fontWeight: FontWeight.bold))]),
                          ),
                        ),
                        Spacer(),
                        GestureDetector(
                          onTap: () async {
                            if(localController.text.isEmpty) return;
                            await _addPost(localController.text, localCategory, localImage?.path ?? "");
                            Navigator.pop(ctx);
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                            decoration: BoxDecoration(color: AppColors.neonGreen.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(4), border: Border.all(color: AppColors.neonGreen)),
                            child: Text('AĞA YÜKLE', style: GoogleFonts.rajdhani(color: AppColors.neonGreen, fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 1)),
                          ),
                        )
                      ],
                    ),
                    SizedBox(height: 48, width: double.infinity),
                  ],
                ),
              ),
            );
          }
        );
      }
    );
  }

  @override
  Widget build(BuildContext context) {
    List<Map<String, dynamic>> filteredList = [];
    for(int i=0; i< _posts.length; i++){
       final p = _posts[i];
       if(p.startsWith('{')){
         Map<String, dynamic> postObj = jsonDecode(p);
         if(_selectedFilter == 'Tümü' || postObj['category'] == _selectedFilter) {
            filteredList.add({'index': i, 'obj': postObj});
         }
       }
    }

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.neonGreen,
        onPressed: _showPostDialog,
        icon: Icon(Icons.add, color: Colors.black),
        label: Text('Soru Sor', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
      ),
      body: SafeArea(
        child: Column(
          children: [
             Padding(
               padding: const EdgeInsets.all(20.0),
               child: Row(
                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
                 children: [
                   Text('SAHA RAPORLARI VE İLETİŞİM AĞI', style: GoogleFonts.rajdhani(color: AppColors.textBright, fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 1)),
                   Icon(Icons.hub, color: AppColors.neonGreen, size: 28),
                 ],
               ),
             ),
             
             Container(
               height: 40,
               child: ListView.builder(
                 scrollDirection: Axis.horizontal,
                 padding: EdgeInsets.symmetric(horizontal: 16),
                 itemCount: _filters.length,
                 itemBuilder: (context, index) {
                   final filter = _filters[index];
                   final isSelected = _selectedFilter == filter;
                   return GestureDetector(
                     onTap: () {
                       setState(() {
                         _selectedFilter = filter;
                       });
                     },
                     child: Container(
                       margin: EdgeInsets.only(right: 8),
                       padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                       decoration: BoxDecoration(
                         color: isSelected ? AppColors.neonGreen.withValues(alpha: 0.15) : Colors.white.withValues(alpha: 0.05),
                         borderRadius: BorderRadius.circular(4),
                         border: isSelected ? Border.all(color: AppColors.neonGreen) : Border.all(color: Colors.white.withValues(alpha: 0.1)),
                       ),
                       child: Center(child: Text(filter.toUpperCase(), style: GoogleFonts.rajdhani(color: isSelected ? AppColors.neonGreen : Colors.white70, fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 1))),
                     ),
                   );
                 },
               ),
             ),
             
             SizedBox(height: 16),
             
             Expanded(
               child: filteredList.isEmpty 
               ? Center(child: Text('Bu kategoride henüz gönderi yok.', style: GoogleFonts.inter(color: AppColors.textDim)))
               : ListView.builder(
                 padding: EdgeInsets.only(left: 20, right: 20, top: 8, bottom: 80),
                 itemCount: filteredList.length,
                 itemBuilder: (context, index) {
                   final item = filteredList[index];
                   final trueIndex = item['index'];
                   final postObj = item['obj'];
                   
                   final author = postObj['author'];
                   final time = postObj['time'];
                   final content = postObj['content'];
                   final category = postObj['category'];
                   final likes = postObj['likes'].toString();
                   final hasLiked = postObj['hasLiked'] ?? false;
                   final commentsCount = (postObj['comments'] ?? []).length.toString();
                   final imagePath = postObj['imagePath'] ?? '';
                   
                   final bool isMine = author == _userName;
                   
                   return Container(
                       margin: EdgeInsets.only(bottom: 24),
                       padding: EdgeInsets.all(20),
                       decoration: BoxDecoration(
                         color: AppColors.cardColor,
                         borderRadius: BorderRadius.circular(8),
                         border: Border.all(color: isMine ? AppColors.neonGreen.withValues(alpha: 0.5) : Colors.white.withValues(alpha: 0.08), width: 1.5),
                         boxShadow: [
                            BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 5)),
                         ]
                       ),
                       child: Column(
                         crossAxisAlignment: CrossAxisAlignment.start,
                         children: [
                             Row(
                               crossAxisAlignment: CrossAxisAlignment.start,
                               children: [
                                 Container(
                                   width: 40, height: 40,
                                   decoration: BoxDecoration(color: isMine ? AppColors.neonGreen.withValues(alpha: 0.2) : Colors.white.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(4), border: Border.all(color: isMine ? AppColors.neonGreen : Colors.white38)),
                                   child: Center(child: Text(author.isNotEmpty ? author[0] : 'U', style: GoogleFonts.rajdhani(color: isMine ? AppColors.neonGreen : Colors.white, fontWeight: FontWeight.bold, fontSize: 18))),
                                 ),
                                 SizedBox(width: 12),
                                 Expanded(
                                   child: Column(
                                     crossAxisAlignment: CrossAxisAlignment.start,
                                     children: [
                                       Text(author.toUpperCase(), style: GoogleFonts.rajdhani(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 1)),
                                       Text(time, style: GoogleFonts.rajdhani(color: AppColors.textDim, fontSize: 12)),
                                     ],
                                   ),
                                 ),
                                if (isMine)
                                  IconButton(
                                    icon: Icon(Icons.delete_outline, color: AppColors.alertRed, size: 20),
                                    onPressed: () => _deletePost(trueIndex),
                                    constraints: BoxConstraints(),
                                    padding: EdgeInsets.zero,
                                  ),
                                if (!isMine)
                                  Container(
                                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(4), border: Border.all(color: Colors.white24)),
                                    child: Text(category.toUpperCase(), style: GoogleFonts.rajdhani(color: AppColors.textBright, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1)),
                                  )
                              ],
                            ),
                            SizedBox(height: 16),
                            Text(content, style: GoogleFonts.rajdhani(color: Colors.white, fontSize: 16, height: 1.5, letterSpacing: 0.5, fontWeight: FontWeight.w500)),
                           
                           if (imagePath.isNotEmpty) ...[
                             SizedBox(height: 16),
                             ClipRRect(
                               borderRadius: BorderRadius.circular(12),
                               child: Image.file(
                                 File(imagePath),
                                 width: double.infinity,
                                 fit: BoxFit.cover,
                                 errorBuilder: (ctx, err, stack) => Container(height: 100, color: Colors.white10, child: Center(child: Icon(Icons.broken_image, color: Colors.white38))),
                               ),
                             ),
                           ],
                           
                           SizedBox(height: 16),
                           Divider(color: Colors.white.withValues(alpha: 0.1)),
                           Row(
                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
                             children: [
                               GestureDetector(
                                 onTap: () => _likePost(trueIndex),
                                 child: Row(
                                   children: [
                                     Icon(hasLiked ? Icons.favorite : Icons.favorite_border, color: hasLiked ? AppColors.neonGreen : AppColors.textDim, size: 20),
                                     SizedBox(width: 6),
                                     Text(likes, style: TextStyle(color: hasLiked ? AppColors.neonGreen : AppColors.textDim, fontWeight: hasLiked ? FontWeight.bold : FontWeight.normal)),
                                   ],
                                 ),
                               ),
                               GestureDetector(
                                 onTap: () => _openComments(trueIndex, postObj),
                                 child: Row(
                                   children: [
                                     Icon(Icons.chat_bubble_outline, color: AppColors.textDim, size: 20),
                                     SizedBox(width: 6),
                                     Text(commentsCount, style: TextStyle(color: AppColors.textDim)),
                                   ],
                                 ),
                               ),
                                GestureDetector(
                                  onTap: () => _sharePost(content, author),
                                  child: Icon(Icons.share, color: AppColors.textBright, size: 20),
                                ),
                              ],
                            )
                          ],
                        ),
                    );
                  },
               ),
             )
          ],
        ),
      ),
    );
  }
}
