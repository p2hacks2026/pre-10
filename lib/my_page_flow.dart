import 'package:flutter/material.dart';

import 'post_detail_sheet.dart';
import 'models.dart';
import 'common_widgets.dart';
import 'my_page_details.dart';
import 'post_photo.dart';
import 'user_profile_service.dart';

import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

class MyPageScreen extends StatefulWidget {
  final AppStore store;

  const MyPageScreen({super.key, required this.store});

  @override
  State<MyPageScreen> createState() => _MyPageScreenState();
}

class _MyPageScreenState extends State<MyPageScreen> {
  final UserProfileService _profileService = UserProfileService();
  String? _avatarUrl;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final profile = await _profileService.fetchProfile();
    if (!mounted) return;
    setState(() {
      _avatarUrl = profile?.avatarUrl;
    });
  }

  void _openMenuSheet(BuildContext context) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'メニューを閉じる',
      barrierColor: const Color(0xD9FFFFFF), // 背景を白くぼかす濃さ
      transitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (ctx, animation, secondaryAnimation) {
        Future<void> open(Widget screen) async {
          Navigator.pop(ctx);
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => screen),
          );
          // 編集画面から戻ってきたらプロフィールを再取得
          await _loadProfile();
        }

        // 右からスライドして開くメニュー（青い枠・ロゴ・赤い×）
        return Stack(
          children: [
            Positioned(
              top: 12, // メニュー上端の位置（三本線の位置に合わせる）
              bottom: -40, // 枠の下側は画面の外に出す
              right: -40, // 枠の右側は画面の外に出す
              width: 300,
              child: Material(
                color: Colors.white,
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                  side: const BorderSide(
                    color: AppColors.primaryBlue,
                    width: 3,
                  ),
                ),
                child: Padding(
                  // 右と下の40pxは、画面の外に出している分
                  padding: const EdgeInsets.fromLTRB(20, 14, 56, 40),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          // ロゴ（背景が透明な画像）
                          Image.asset(
                            'assets/images/product_logo.png',
                            height: 30,
                          ),
                          const Spacer(),
                          IconButton(
                            tooltip: '閉じる',
                            icon: const Icon(
                              Icons.close,
                              color: Colors.red,
                              size: 28,
                            ),
                            onPressed: () => Navigator.pop(ctx),
                          ),
                        ],
                      ),
                      const Text(
                        'メニュー',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 18),
                      _MenuItem(
                        label: '発見マップ',
                        onTap: () =>
                            open(DiscoveryMapScreen(store: widget.store)),
                      ),
                      _MenuItem(
                        label: '!図鑑',
                        useRedExclamationPrefix: true,
                        onTap: () =>
                            open(MyEncyclopediaScreen(store: widget.store)),
                      ),
                      _MenuItem(
                        label: 'プロフィールの編集',
                        onTap: () =>
                            open(EditNicknameScreen(store: widget.store)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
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

  @override
  Widget build(BuildContext context) {
    final hasAvatar = _avatarUrl != null && _avatarUrl!.isNotEmpty;

    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final myPosts = widget.store.posts
            .cast<PostItem>()
            .where((p) => p.isMine)
            .toList();
        final nickname = widget.store.diagnosis.nickname;

        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            scrolledUnderElevation: 0, // スクロール時にグレーになるのを防ぐ
            // メニューを開いたときの三本線と同じ位置にそろえる
            // （上から12px下、右から8px内側。メニュー側の位置と合わせている）
            toolbarHeight: 72,
            actions: [
              Padding(
                padding: const EdgeInsets.only(top: 20, right: 8),
                child: IconButton(
                  icon: const Icon(Icons.menu, color: AppColors.textDark),
                  onPressed: () => _openMenuSheet(context),
                ),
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
                      CircleAvatar(
                        radius: 36,
                        backgroundColor: AppColors.placeholderGray,
                        backgroundImage: hasAvatar
                            ? NetworkImage(_avatarUrl!)
                            : null,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        //store.diagnosis.nickname,
                        nickname.isEmpty ? 'ゲスト' : nickname,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 16),
                      QuadrantMapCard(
                        position: widget.store.diagnosis.position,
                      ),
                    ],
                  ),
                ),
              ),
              // ここから下がスクロールする部分
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList.builder(
                  itemCount: myPosts.length,
                  itemBuilder: (context, index) {
                    final post = myPosts[index];
                    return InkWell(
                      onTap: () {
                        widget.store.loadComments(post.id);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => MyPostDetailScreen(
                              store: widget.store,
                              post: post,
                            ),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: const BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: AppColors.borderGray),
                          ),
                        ),
                        child: Row(
                          children: [
                            PostThumbnail(post: post, width: 64, height: 52),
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
                            // ゴミ箱ボタン（この中のタップは、投稿を開かない）
                            IconButton(
                              tooltip: '削除',
                              icon: const Icon(
                                Icons.delete_outline,
                                color: AppColors.textDark,
                              ),
                              onPressed: () => confirmDeletePost(
                                context,
                                widget.store,
                                post,
                              ),
                            ),
                          ],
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
       title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/red_exclamation.png',
              height: 18,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const Text(
                '!',
                style: TextStyle(
                  color: AppColors.accentRed,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(width: 2),
            const Text(
              '図鑑',
              style: TextStyle(
                color: AppColors.textDark,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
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
                // タップすると、投稿を拡大表示（コメントもここから見られる）
                return InkWell(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          PostDetailSheet(store: store, postId: item.id),
                    ),
                  ),
                  child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: AppColors.borderGray),
                    ),
                  ),
                  child: Row(
                    children: [
                      PostThumbnail(post: item, width: 68, height: 54),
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
                        'assets/images/red_exclamation.png',
                        height: 34,
                        fit: BoxFit.contain,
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
  final ImagePicker _picker = ImagePicker();
  final UserProfileService _profileService = UserProfileService();

  Uint8List? _pickedImageBytes;
  String? _currentAvatarUrl;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.store.diagnosis.nickname);
    _loadCurrentAvatar();
  }

  Future<void> _loadCurrentAvatar() async {
    final profile = await _profileService.fetchProfile();
    if (!mounted || profile == null) return;
    setState(() {
      _currentAvatarUrl = profile.avatarUrl;
      if (profile.nickname.isNotEmpty) {
        _controller.text = profile.nickname;
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    if (_isSaving) return;
    final XFile? picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 800,
    );
    if (picked == null) return;

    final bytes = await picked.readAsBytes();
    if (!mounted) return;
    setState(() {
      _pickedImageBytes = bytes;
    });
  }

  Future<void> _onSave() async {
    if (_isSaving) return;
    final nickname = _controller.text.trim();
    if (nickname.isEmpty) return;

    setState(() => _isSaving = true);
    try {
      String? avatarUrl = _currentAvatarUrl;

      // 新しい画像が選ばれていたら Storage にアップロードして URL を取得
      if (_pickedImageBytes != null) {
        avatarUrl = await _profileService.uploadAvatarBytes(_pickedImageBytes!);
      }

      // アプリ内の store と Firestore に保存
      widget.store.updateNickname(nickname);
      await _profileService.saveProfile(
        nickname: nickname,
        avatarUrl: avatarUrl,
      );
      widget.store.updateAvatar(avatarUrl);

      if (!mounted) return;
      Navigator.pop(context);
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    ImageProvider? backgroundImage;
    if (_pickedImageBytes != null) {
      backgroundImage = MemoryImage(_pickedImageBytes!);
    } else if (_currentAvatarUrl != null && _currentAvatarUrl!.isNotEmpty) {
      backgroundImage = NetworkImage(_currentAvatarUrl!);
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
          'プロフィールの変更',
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
            GestureDetector(
              onTap: _pickImage,
              child: CircleAvatar(
                radius: 38,
                backgroundColor: AppColors.placeholderGray,
                backgroundImage: backgroundImage,
                child: backgroundImage == null
                    ? const Icon(Icons.camera_alt, color: Colors.white)
                    : null,
              ),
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
              label: _isSaving ? '保存中...' : '変更する',
              onPressed: _isSaving ? () {} : _onSave,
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
  final bool useRedExclamationPrefix;
  final VoidCallback onTap;

  const _MenuItem({
    required this.label,
    this.useRedExclamationPrefix = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final textStyle = const TextStyle(
      fontSize: 14,
      color: AppColors.textDark,
    );

    final Widget titleWidget;
    if (useRedExclamationPrefix && label.startsWith('!')) {
      final restText = label.substring(1);
      titleWidget = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            'assets/images/red_exclamation.png',
            height: 18,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => Text(
              '!',
              style: textStyle.copyWith(
                color: AppColors.accentRed,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 2),
          Text(restText, style: textStyle),
        ],
      );
    } else {
      titleWidget = Text(label, style: textStyle);
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Material(
        color: AppColors.softBlueBg,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            child: Row(
              children: [
                Expanded(child: titleWidget),
                const Icon(
                  Icons.chevron_right,
                  size: 30,
                  color: AppColors.textDark,
                ),
              ],
            ),
          ),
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
            child: Row(
              children: [
                // 青い「i」のロゴ（画像の余白を切り取って表示）
                SizedBox(
                  width: 14,
                  height: 22,
                  child: Image.asset(
                    'assets/images/blue_i.png',
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 6),
                const Text(
                  'あなたの投稿',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _ProfileHeaderDelegate oldDelegate) => true;
}