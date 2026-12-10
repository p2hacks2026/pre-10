import 'package:flutter/material.dart';
import 'models.dart';
import 'common_widgets.dart';
import 'my_page_details.dart';

class MyPageScreen extends StatelessWidget {
  final AppStore store;

  const MyPageScreen({super.key, required this.store});

    void _openMenuSheet(BuildContext context) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'メニューを閉じる',
      barrierColor: const Color(0xD9FFFFFF), // 背景を白くぼかす濃さ
      transitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (ctx, animation, secondaryAnimation) {
        void open(Widget screen) {
          Navigator.pop(ctx);
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => screen),
          );
        }

        return Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.only(top: 48), // メニュー上端の位置
            child: SizedBox(
              width: 230, // メニューの幅
              height: double.infinity,
              child: Material(
                color: Colors.white,
                                elevation: 8,
                shadowColor: const Color(0x40000000),
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(32),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerRight,
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: IconButton(
                          icon: const Icon(Icons.menu, color: AppColors.textDark),
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ),
                    ),
                    _MenuItem(
                      label: '発見マップ',
                      onTap: () => open(DiscoveryMapScreen(store: store)),
                    ),
                    _MenuItem(
                      label: 'MY図鑑',
                      onTap: () => open(MyEncyclopediaScreen(store: store)),
                    ),
                    _MenuItem(
                      label: 'ニックネームの変更',
                      onTap: () => open(EditNicknameScreen(store: store)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (ctx, animation, secondaryAnimation, child) {
        return SlideTransition(
          position: Tween(begin: const Offset(1, 0), end: Offset.zero).animate(
            CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
          ),
          child: child,
        );
      },
    );
  }

  void _showMapPopup(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: AppColors.textDark, width: 1.5),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const CircleAvatar(
                      radius: 16,
                      backgroundColor: AppColors.placeholderGray,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      store.diagnosis.nickname,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                QuadrantMapCard(position: store.diagnosis.position),
              ],
            ),
          ),
        );
      },
    );
  }

   @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            scrolledUnderElevation: 0, // スクロール時にグレーになるのを防ぐ
            actions: [
              IconButton(
                icon: const Icon(Icons.menu, color: AppColors.textDark),
                onPressed: () => _openMenuSheet(context),
              ),
            ],
          ),
          body: CustomScrollView(
            slivers: [
              // 上部に固定されるプロフィール部分
              SliverPersistentHeader(
                pinned: true,
                delegate: _ProfileHeaderDelegate(
                  child: Column(
                    children: [
                      const CircleAvatar(
                        radius: 36,
                        backgroundColor: AppColors.placeholderGray,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        store.diagnosis.nickname,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      GestureDetector(
                        onTap: () => _showMapPopup(context),
                        child: QuadrantMapCard(
                          position: store.diagnosis.position,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // ここから下がスクロールする部分
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList.builder(
                  itemCount: store.posts.length,
                  itemBuilder: (context, index) {
                    final post = store.posts[index] as PostItem;
                      return InkWell(
                        onTap: () => Navigator.push(
                          context,
                           MaterialPageRoute(
                            builder: (_) => MyPostDetailScreen(store: store, post: post),
                            ),
                           ),
                  child: Container(
                      // ここから下は元のまま(
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: const BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: AppColors.borderGray),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 64,
                              height: 52,
                              color: AppColors.placeholderGray,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    post.promptTitle,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    post.discoveryText,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Text(
                              'i',
                              style: TextStyle(
                                color: AppColors.primaryBlue,
                                fontWeight: FontWeight.w900,
                                fontSize: 22,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ),
                  );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class MyEncyclopediaScreen extends StatelessWidget {
  final AppStore store;

  const MyEncyclopediaScreen({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    final collected = [];
    for (final item in store.posts) {
      final p = item as PostItem;
      if (p.isCollected) {
        collected.add(p);
      }
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left, color: AppColors.textDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'MY図鑑',
          style: TextStyle(
            color: AppColors.textDark,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: collected.isEmpty
          ? const Center(child: Text('「！」を押した発想がここに集まります'))
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: collected.length,
              itemBuilder: (context, idx) {
                final item = collected[idx] as PostItem;
                return Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: AppColors.borderGray),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 68,
                        height: 54,
                        color: AppColors.placeholderGray,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.promptTitle,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '「${item.discoveryText}」',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Image.asset(
                        'assets/images/exclamation_red.png',
                        height: 34,
                        errorBuilder: (_, __, ___) => const Text(
                          '!',
                          style: TextStyle(
                            color: AppColors.accentRed,
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

class EditNicknameScreen extends StatefulWidget {
  final AppStore store;

  const EditNicknameScreen({super.key, required this.store});

  @override
  State<EditNicknameScreen> createState() => _EditNicknameScreenState();
}

class _EditNicknameScreenState extends State<EditNicknameScreen> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller =
        TextEditingController(text: widget.store.diagnosis.nickname);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left, color: AppColors.textDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'ニックネームの変更',
          style: TextStyle(
            color: AppColors.textDark,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            const SizedBox(height: 24),
            const CircleAvatar(
              radius: 38,
              backgroundColor: AppColors.placeholderGray,
            ),
            const SizedBox(height: 28),
            TextField(
              controller: _controller,
              textAlign: TextAlign.center,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 28),
            PrimaryPillButton(
              label: '変更する',
              onPressed: () {
                widget.store.updateNickname(_controller.text);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class DiscoveryMapScreen extends StatelessWidget {
  final AppStore store;

  const DiscoveryMapScreen({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left, color: AppColors.textDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          '発見マップ',
          style: TextStyle(
            color: AppColors.textDark,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            QuadrantMapCard(
              position: store.diagnosis.position,
              pointLabel: store.diagnosis.nickname,
            ),
            const SizedBox(height: 20),
            const Text(
              'あなたの「！」の傾向がマップ上に表示されます',
              style: TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _MenuItem({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(left: 10, right: 6),
        padding: const EdgeInsets.fromLTRB(4, 16, 4, 6),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.textDark)),
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 14, color: AppColors.textDark),
        ),
      ),
    );
  }
}

class _ProfileHeaderDelegate extends SliverPersistentHeaderDelegate {
  static const double profileHeight = 400; // プロフィール部分の縮む前の高さ
  static const double titleHeight = 36; // 「あなたの投稿」の高さ
  static const double minScale = 0.6; // 縮んだ後の倍率

  final Widget child;

  const _ProfileHeaderDelegate({required this.child});

  @override
  double get maxExtent => profileHeight + titleHeight;

  @override
  double get minExtent => profileHeight * minScale + titleHeight;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // アイコン・名前・分布図（スクロールで縮む）
          Expanded(
            child: Align(
              alignment: Alignment.topCenter,
              child: FittedBox(
                child: SizedBox(
                  width: 350,
                  height: profileHeight,
                  child: child,
                ),
              ),
            ),
          ),
          // 見出し（常に同じ大きさで表示）
          Container(
            height: titleHeight,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            alignment: Alignment.centerLeft,
            child: const Text(
              '・あなたの投稿',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _ProfileHeaderDelegate oldDelegate) => true;
}