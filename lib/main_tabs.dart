import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'models.dart';
import 'common_widgets.dart';
import 'post_detail_sheet.dart';
import 'post_photo.dart';

class HomeFeedScreen extends StatefulWidget {
  final AppStore store;

  const HomeFeedScreen({super.key, required this.store});

  @override
  State<HomeFeedScreen> createState() => _HomeFeedScreenState();
}

class _HomeFeedScreenState extends State<HomeFeedScreen> {
  int _tabIndex = 0;
  final List _tabs = const ['みんなの「！」', '投稿／みんなの', '投稿／別タイプ'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 6),
              child: Image.asset(
                'assets/images/title.png',
                height: 28,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Row(
                children: List.generate(_tabs.length, (idx) {
                  final active = _tabIndex == idx;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: idx < 2 ? 8 : 0),
                      child: GestureDetector(
                        onTap: () {
                          setState(() => _tabIndex = idx);
                          // タブを押すたびに、みんなの投稿を読み直す
                          widget.store.refreshOthersPosts(difference: idx == 2);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          decoration: BoxDecoration(
                            color: active
                                ? AppColors.primaryBlue
                                : AppColors.softBlueBg,
                            borderRadius: BorderRadius.circular(22),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            _tabs[idx] as String,
                            style: TextStyle(
                              color: active
                                  ? Colors.white
                                  : AppColors.primaryBlue,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
            Expanded(
              child: AnimatedBuilder(
                animation: widget.store,
                builder: (context, _) {
                  if (_tabIndex == 0) {
                    return _buildEveryoneTab();
                  } else if (_tabIndex == 1) {
                    return _buildPostsTab(showDifferenceBanner: false);
                  } else {
                    return _buildPostsTab(showDifferenceBanner: true);
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEveryoneTab() {
    final answers = widget.store.firstAnswers;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.borderGray),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.softBlueBg,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Text(
                        'みんなの回答',
                        style: TextStyle(
                          color: AppColors.primaryBlue,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      ' この形\n何に見える？',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'みんなの理由も見てみよう！',
                      style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
              Image.asset(
                'assets/images/red_exclamation.png',
                height: 120,
                errorBuilder: (_, __, ___) => const Text(
                  '!',
                  style: TextStyle(
                    color: AppColors.accentRed,
                    fontSize: 100,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ...List.generate(answers.length, (i) {
          final item = answers[i];
          // 理由が未入力の投稿には、決まり文句が入っている
          final hasReason = item.focusNote != 'ここに目をつけて発想したよ！';
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.borderGray),
            ),
            child: Row(
              children: [
                AuthorAvatar(url: item.authorAvatarUrl, radius: 16),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.discoveryText,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      if (hasReason)
                        Text(
                          '理由:${item.focusNote}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textMuted,
                          ),
                        ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => widget.store.togglePostExclamation(item.id),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: item.isExclaimed
                          ? AppColors.accentRed
                          : Colors.white,
                      border: Border.all(
                        color: item.isExclaimed
                            ? AppColors.accentRed
                            : AppColors.borderGray,
                        width: 1.5,
                      ),
                    ),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.all(2),
                    child: Image.asset(
                      item.isExclaimed
                          ? 'assets/images/white_exclamation.png'
                          : 'assets/images/red_exclamation.png',
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => Text(
                        '!',
                        style: TextStyle(
                          color: item.isExclaimed
                              ? Colors.white
                              : AppColors.accentRed,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildPostsTab({required bool showDifferenceBanner}) {
    // 「ちがい」は、診断を済ませた人だけが使える
    if (showDifferenceBanner && !widget.store.hasDiagnosis) {
      return const Center(
        child: Text('診断すると、あなたと見方が違う人の投稿が見られるよ'),
      );
    }

    if (showDifferenceBanner) {
      if (widget.store.loadingPositions) {
        return const Center(child: CircularProgressIndicator());
      }
      final error = widget.store.positionError;
      if (error != null) {
        return Center(child: Text(error));
      }
    }

    // 「みんなの回答」を除外
    final firstAnswerIds = widget.store.firstAnswers
        .map((a) => a.id)
        .toSet();

    // ちがいタブでは、発想マップで自分から遠い人の投稿を、遠い順に表示
    final sourcePosts = showDifferenceBanner
        ? widget.store.distantPosts
        : widget.store.posts;

    final filteredPosts = sourcePosts.where((item) {
      if (item is! PostItem) return true;
      return !firstAnswerIds.contains(item.id);
    }).toList();

    if (showDifferenceBanner &&
        filteredPosts.isEmpty &&
        widget.store.missingPositions) {
      return const Center(
        child: Text(
          '今のところ該当する投稿はないよ。\n座標が未登録の人は対象外だよ。',
          textAlign: TextAlign.center,
        ),
      );
    }

    return _SwipeCardStack(
      key: ValueKey(showDifferenceBanner),
      store: widget.store,
      posts: filteredPosts,
      showDifferenceBanner: showDifferenceBanner,
    );
  }
}

class _SwipeCardStack extends StatefulWidget {
  final AppStore store;
  final List posts;
  final bool showDifferenceBanner;

  const _SwipeCardStack({
    super.key,
    required this.store,
    required this.posts,
    required this.showDifferenceBanner,
  });

  @override
  State<_SwipeCardStack> createState() => _SwipeCardStackState();
}

class _SwipeCardStackState extends State<_SwipeCardStack> {
  int _topIndex = 0;
  Offset _dragOffset = Offset.zero;
  bool _isDragging = false;

  void _openDetail(PostItem post) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PostDetailSheet(store: widget.store, postId: post.id),
      ),
    );
  }

  void _completeSwipe({required bool liked}) {
    if (widget.posts.isEmpty) return;
    final idx = _topIndex % widget.posts.length;
    final post = widget.posts[idx] as PostItem;

    if (liked && !post.isExclaimed) {
      widget.store.togglePostExclamation(post.id);
    }

    setState(() {
      _dragOffset = Offset.zero;
      _isDragging = false;
      _topIndex = (_topIndex + 1) % widget.posts.length;
    });
  }

  void _onPanUpdate(DragUpdateDetails details) {
    setState(() {
      _isDragging = true;
      _dragOffset += details.delta;
    });
  }

  void _onPanEnd(DragEndDetails details) {
    const threshold = 95.0;
    if (_dragOffset.dx > threshold) {
      _completeSwipe(liked: true);
    } else if (_dragOffset.dx < -threshold) {
      _completeSwipe(liked: false);
    } else {
      setState(() {
        _isDragging = false;
        _dragOffset = Offset.zero;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.posts.isEmpty) {
      if (widget.showDifferenceBanner) {
        return const Center(
          child: Text('最近の投稿には、マップであなたから遠い人の投稿がないよ'),
        );
      }
      return const Center(child: Text('まだ投稿がありません'));
    }

    final count = widget.posts.length;
    final currentIdx = _topIndex % count;
    final nextIdx = (_topIndex + 1) % count;

    final currentPost = widget.posts[currentIdx] as PostItem;
    final nextPost = widget.posts[nextIdx] as PostItem;

    final angle = (_dragOffset.dx / 380).clamp(-0.22, 0.22);
    final likeOpacity = (_dragOffset.dx / 90).clamp(0.0, 1.0);
    final nopeOpacity = (-_dragOffset.dx / 90).clamp(0.0, 1.0);

    return Column(
      children: [
        if (widget.showDifferenceBanner)
          Container(
            margin: const EdgeInsets.fromLTRB(16, 6, 16, 2),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.softBlueBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'あなたと発想の軸が違うユーザーの発見をピックアップ！',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryBlue,
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '← スキップ ／ 「！」で図鑑へ →',
                style: TextStyle(fontSize: 11, color: AppColors.textMuted),
              ),
              Text(
                '${currentIdx + 1} / $count',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryBlue,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (count > 1)
                Transform.scale(
                  scale: 0.94,
                  child: Transform.translate(
                    offset: const Offset(0, 10),
                    child: IgnorePointer(
                      child: _buildCardSurface(
                        post: nextPost,
                        likeOpacity: 0,
                        nopeOpacity: 0,
                      ),
                    ),
                  ),
                ),
              AnimatedContainer(
                duration: _isDragging
                    ? Duration.zero
                    : const Duration(milliseconds: 220),
                curve: Curves.easeOut,
                transform: Matrix4.identity()
                  ..translate(_dragOffset.dx, _dragOffset.dy * 0.4)
                  ..rotateZ(angle),
                transformAlignment: Alignment.center,
                child: GestureDetector(
                  onPanUpdate: _onPanUpdate,
                  onPanEnd: _onPanEnd,
                  child: _buildCardSurface(
                    post: currentPost,
                    likeOpacity: likeOpacity,
                    nopeOpacity: nopeOpacity,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCardSurface({
    required PostItem post,
    required double likeOpacity,
    required double nopeOpacity,
  }) {
    final hasSymbol = post.isSymbolPost &&
        post.symbolText != null &&
        post.symbolText!.trim().isNotEmpty;

    final image = postImageOf(post);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.borderGray, width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x18000000),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AuthorAvatar(url: post.authorAvatarUrl, radius: 17),
              const SizedBox(width: 10),
              Text(
                post.authorName,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.softBlueBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  hasSymbol ? '記号タップで注目＆コメント' : '写真タップで注目＆コメント',
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.primaryBlue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: GestureDetector(
              onTap: () => _openDetail(post),
              child: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: hasSymbol || image != null
                          ? Colors.transparent
                          : post.cardColor,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: image != null
                        // 写真と同じ縦横比の枠にして、まわりの余白は白のままにする
                        ? Center(
                            child: AspectRatio(
                              aspectRatio: post.imageAspect,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: Image(
                                  image: image,
                                  fit: BoxFit.fill,
                                ),
                              ),
                            ),
                          )
                        : hasSymbol
                        ? Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 16),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    post.symbolText!.trim(),
                                    style: const TextStyle(
                                      fontSize: 128,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.primaryBlue,
                                      height: 1.05,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                post.promptTitle,
                                style: const TextStyle(
                                  color: AppColors.textMuted,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                post.promptTitle,
                                style: const TextStyle(
                                  color: AppColors.textMuted,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Icon(
                                Icons.touch_app_outlined,
                                color: AppColors.textMuted,
                                size: 22,
                              ),
                            ],
                          ),
                  ),
                  if (likeOpacity > 0)
                    Positioned(
                      top: 16,
                      left: 16,
                      child: Opacity(
                        opacity: likeOpacity,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: AppColors.accentRed,
                              width: 2.5,
                            ),
                            borderRadius: BorderRadius.circular(8),
                            color: Colors.white.withAlpha(220),
                          ),
                          child: const Text(
                            '「！」',
                            style: TextStyle(
                              color: AppColors.accentRed,
                              fontWeight: FontWeight.w900,
                              fontSize: 20,
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (nopeOpacity > 0)
                    Positioned(
                      top: 16,
                      right: 16,
                      child: Opacity(
                        opacity: nopeOpacity,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: AppColors.textMuted,
                              width: 2.5,
                            ),
                            borderRadius: BorderRadius.circular(8),
                            color: Colors.white.withAlpha(220),
                          ),
                          child: const Text(
                            'NEXT',
                            style: TextStyle(
                              color: AppColors.textMuted,
                              fontWeight: FontWeight.w900,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            post.discoveryText,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Image.asset(
                'assets/images/red_exclamation.png',
                width: 34,
                height: 38,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const Text(
                  '!',
                  style: TextStyle(
                    color: AppColors.accentRed,
                    fontWeight: FontWeight.w900,
                    fontSize: 22,
                    height: 1.0,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${post.totalExclamations}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 19,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(width: 24),
              const Icon(Icons.chat_bubble_outline, size: 30),
              const SizedBox(width: 8),
              Text(
                '${post.commentCount}',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 19),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionCircleButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color bgColor;
  final double size;
  final VoidCallback onTap;

  const _ActionCircleButton({
    required this.icon,
    required this.color,
    required this.bgColor,
    required this.size,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: bgColor,
        ),
        alignment: Alignment.center,
        child: Icon(icon, color: color, size: size * 0.48),
      ),
    );
  }
}

class CreatePostScreen extends StatefulWidget {
  final AppStore store;
  final VoidCallback? onBackToHome;

  const CreatePostScreen({
    super.key,
    required this.store,
    this.onBackToHome,
  });

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  int _mode = 0;
  Uint8List? _photoBytes; // フォルダから選んだ写真
  double _photoAspect = 1; // 写真の横÷縦
  final ImagePicker _picker = ImagePicker();
  Offset? _stampOffset;
  bool _isDraggingStamp = false;
  bool _isDraggingFromBanner = false;
  final GlobalKey _photoBoxKey = GlobalKey();
  Size _photoBoxSize = const Size(310, 250);

  final TextEditingController _symbolController = TextEditingController();
  final TextEditingController _discoveryController = TextEditingController();

  @override
  void dispose() {
    _symbolController.dispose();
    _discoveryController.dispose();
    super.dispose();
  }

  // PCのフォルダ（スマホでは写真ライブラリ）を開いて、写真を1枚選ぶ
  Future<void> _pickPhoto() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 800,
    );
    if (picked == null) return; // 選ばずに閉じた場合

    final bytes = await picked.readAsBytes();
    final double aspect;
    try {
      final image = await decodeImageFromList(bytes);
      aspect = image.width / image.height;
      image.dispose();
    } catch (e) {
      debugPrint('Image error: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('この画像は使えません。JPEGかPNGを選んでください')),
      );
      return;
    }
    if (!mounted) return;
    setState(() {
      _photoBytes = bytes;
      _photoAspect = aspect;
      _stampOffset = null;
      _isDraggingStamp = false;
      _isDraggingFromBanner = false;
      _mode = 3;
    });
  }

  void _submitPost({required bool isSymbol}) {
    final rawSymbol = _symbolController.text.trim();
    final symbolValue = rawSymbol.isEmpty ? '∞' : rawSymbol;

    final discovery = _discoveryController.text.trim().isEmpty
        ? '新しい発見があった！'
        : _discoveryController.text.trim();
    final prompt = isSymbol
        ? '「$symbolValue」何に見える？'
        : '写真で見つけた発見';

    final boxW = _photoBoxSize.width > 0 ? _photoBoxSize.width : 310.0;
    final boxH = _photoBoxSize.height > 0 ? _photoBoxSize.height : 250.0;
    final fx = _stampOffset == null
        ? 0.5
        : (_stampOffset!.dx / boxW).clamp(0.0, 1.0);
    final fy = _stampOffset == null
        ? 0.5
        : (_stampOffset!.dy / boxH).clamp(0.0, 1.0);

    widget.store.addPost(
      promptTitle: prompt,
      discoveryText: discovery,
      isSymbolPost: isSymbol,
      symbolText: isSymbol ? symbolValue : null,
      focusX: fx,
      focusY: fy,
      imageBytes: isSymbol ? null : _photoBytes,
      imageAspect: isSymbol ? 1 : _photoAspect,
    );
    setState(() {
      _mode = 4;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_mode == 0) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Text(
                  'お題をつくる',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 24),
                const Text(
                  'どんなお題で\n発想してみる？',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 36),
                _TopicOptionCard(
                  icon: Icons.question_mark_rounded,
                  title: '記号からつくる',
                  subtitle: '♡、?、∞などの\n記号を選ぼう！',
                  onTap: () {
                    _discoveryController.clear();
                    setState(() => _mode = 1);
                  },
                ),
                const SizedBox(height: 18),
                _TopicOptionCard(
                  icon: Icons.image_outlined,
                  title: '写真からつくる',
                  subtitle: 'お気に入りの写真や\n最近の一枚を使おう！',
                  onTap: () {
                    _discoveryController.clear();
                    _pickPhoto();
                  },
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_mode == 1) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.chevron_left, color: AppColors.textDark),
            onPressed: () => setState(() => _mode = 0),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('記号', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextField(
                controller: _symbolController,
                decoration: InputDecoration(
                  hintText: '例：♡、∞',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text('発見！', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextField(
                controller: _discoveryController,
                decoration: InputDecoration(
                  hintText: '例：嬉しい気持ちになる！お花に見える！',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const Spacer(),
              Center(
                child: PrimaryPillButton(
                  label: '投稿する',
                  onPressed: () => _submitPost(isSymbol: true),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      );
    }

    if (_mode == 3) {
      void updateFromGlobalPosition(Offset globalPos) {
        final renderBox =
            _photoBoxKey.currentContext?.findRenderObject() as RenderBox?;
        if (renderBox == null) return;
        final localPos = renderBox.globalToLocal(globalPos);
        final size = renderBox.size;
        if (size.width <= 0 || size.height <= 0) return;

        _photoBoxSize = size;
        setState(() {
          _stampOffset = Offset(
            localPos.dx.clamp(0.0, size.width),
            localPos.dy.clamp(0.0, size.height),
          );
        });
      }

      Widget buildRedExclamationImage({
        required double width,
        required double height,
        required double fallbackFontSize,
      }) {
        return Image.asset(
          'assets/images/red_exclamation.png',
          width: width,
          height: height,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => Text(
            '!',
            style: TextStyle(
              color: AppColors.accentRed,
              fontSize: fallbackFontSize,
              fontWeight: FontWeight.w900,
              height: 1.0,
            ),
          ),
        );
      }

      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.chevron_left, color: AppColors.textDark),
            onPressed: () => setState(() => _mode = 0),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 250,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.placeholderGray,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Stack(
                  children: [
                    Center(
                      // 写真と同じ大きさの枠。「！」の位置は写真が基準
                      child: AspectRatio(
                        aspectRatio: _photoAspect,
                        child: GestureDetector(
                          key: _photoBoxKey,
                          // 写真をタップ、またはなぞって「！」を置く
                          onTapDown: (details) => updateFromGlobalPosition(
                            details.globalPosition,
                          ),
                          onPanUpdate: (details) => updateFromGlobalPosition(
                            details.globalPosition,
                          ),
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              if (_photoBytes != null)
                                Positioned.fill(
                                  child: Image.memory(
                                    _photoBytes!,
                                    fit: BoxFit.fill,
                                  ),
                                ),
                              if (_stampOffset != null)
                                Positioned(
                                  left: _stampOffset!.dx -
                                      ExclamationMarker.size / 2,
                                  top: _stampOffset!.dy -
                                      ExclamationMarker.size / 2,
                                  child: const ExclamationMarker(),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (_stampOffset == null)
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: IgnorePointer(
                          child: Container(
                            margin: const EdgeInsets.all(8),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(220),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text(
                              '写真をタップして「！」を置こう！',
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.softRedBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'この「！」スタンプした写真の中で発見した発想を書いてみよう！',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.accentRed,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onPanStart: (details) {
                        _isDraggingFromBanner = true;
                        _isDraggingStamp = true;
                        updateFromGlobalPosition(details.globalPosition);
                      },
                      onPanUpdate: (details) {
                        if (!_isDraggingFromBanner) return;
                        _isDraggingStamp = true;
                        updateFromGlobalPosition(details.globalPosition);
                      },
                      onPanEnd: (_) {
                        _isDraggingFromBanner = false;
                        setState(() => _isDraggingStamp = false);
                      },
                      onPanCancel: () {
                        _isDraggingFromBanner = false;
                        setState(() => _isDraggingStamp = false);
                      },
                      child: CircleAvatar(
                        radius: 18,
                        backgroundColor: Colors.white,
                        child: buildRedExclamationImage(
                          width: 20,
                          height: 24,
                          fallbackFontSize: 18,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              const Text('発見！', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              TextField(
                controller: _discoveryController,
                decoration: InputDecoration(
                  hintText: '例：嬉しい気持ちになる！お花に見える！',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Center(
                child: PrimaryPillButton(
                  label: '投稿する',
                  onPressed: () => _submitPost(isSymbol: false),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'assets/images/logo.png',
                width: 150,
                height: 140,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) =>
                    const IExclamationLogo(size: 64, showConfetti: true),
              ),
              const SizedBox(height: 20),
              const Text(
                '投稿が完了しました！',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              const Text(
                'あなたの発想が、\n誰かの「！」になるかも...',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: AppColors.textMuted),
              ),
              const SizedBox(height: 32),
              PrimaryPillButton(
                label: 'ホームに戻る',
                onPressed: () {
                  setState(() => _mode = 0);
                  widget.onBackToHome?.call();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopicOptionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _TopicOptionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderGray),
        ),
        child: Row(
          children: [
            Icon(icon, size: 42, color: AppColors.primaryBlue),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}