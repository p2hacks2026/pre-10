import 'package:flutter/material.dart';
import 'setting.dart';
import 'home_screen.dart';
import 'create_topic_screen.dart';
import 'my_page_screen.dart';

class MainTabScaffold extends StatefulWidget {
  final String nickname;
  final ValueChanged<String> onUpdateNickname;
  final List<PostItem> posts;
  final void Function(String question, String discovery) onAddPost;
  final VoidCallback onRestartDiagnosis;

  const MainTabScaffold({
    super.key,
    required this.nickname,
    required this.onUpdateNickname,
    required this.posts,
    required this.onAddPost,
    required this.onRestartDiagnosis,
  });

  @override
  State<MainTabScaffold> createState() => _MainTabScaffoldState();
}

class _MainTabScaffoldState extends State<MainTabScaffold> {
  int _tabIndex = 0; // 0:ホーム, 1:投稿, 2:マイページ

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(child: _buildTabBody()),
        Positioned(
          left: 44,
          right: 44,
          bottom: 24,
          child: Container(
            height: 66,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(36),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildTabItem(0, Icons.home_outlined, 'ホーム'),
                _buildTabItem(1, Icons.add_circle_outline, '投稿'),
                _buildTabItem(2, Icons.person_outline, 'マイページ'),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTabItem(int index, IconData icon, String label) {
    final selected = _tabIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _tabIndex = index),
      child: Container(
        width: 84,
        height: 52,
        decoration: BoxDecoration(
          color: selected ? AppColors.softLavender : Colors.transparent,
          borderRadius: BorderRadius.circular(26),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 22, color: AppColors.darkNavy),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.bold,
                color: AppColors.darkNavy,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabBody() {
    switch (_tabIndex) {
      case 0:
        return HomeFeedScreen(
          posts: widget.posts,
          onToggleLike: (post) {
            setState(() {
              post.liked = !post.liked;
              post.likes += post.liked ? 1 : -1;
            });
          },
        );
      case 1:
        return CreateTopicFlowScreen(
          onSubmitPost: (q, d) => widget.onAddPost(q, d),
          onReturnHome: () => setState(() => _tabIndex = 0),
        );
      case 2:
      default:
        return MyPageScreen(
          nickname: widget.nickname,
          onUpdateNickname: widget.onUpdateNickname,
          onBack: () => setState(() => _tabIndex = 0),
          onRetake: widget.onRestartDiagnosis,
        );
    }
  }
}