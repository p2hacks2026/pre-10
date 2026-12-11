import 'package:flutter/material.dart';
import 'models.dart';
import 'common_widgets.dart';
import 'user_profile_service.dart';

class MyPageScreen extends StatelessWidget {
  final AppStore store;

  const MyPageScreen({super.key, required this.store});

  void _openMenuSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: const Text('発見マップ'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DiscoveryMapScreen(store: store),
                    ),
                  );
                },
              ),
              const Divider(height: 1),
              ListTile(
                title: const Text('MY図鑑'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MyEncyclopediaScreen(store: store),
                    ),
                  );
                },
              ),
              const Divider(height: 1),
              ListTile(
                title: const Text('ニックネームの変更'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => EditNicknameScreen(store: store),
                    ),
                  );
                },
              ),
            ],
          ),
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
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final nickname = store.diagnosis.nickname;

        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            actions: [
              IconButton(
                icon: const Icon(Icons.menu, color: AppColors.textDark),
                onPressed: () => _openMenuSheet(context),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            children: [
              const Center(
                child: CircleAvatar(
                  radius: 36,
                  backgroundColor: AppColors.placeholderGray,
                ),
              ),
              const SizedBox(height: 10),
              Center(
                child: Text(
                  //store.diagnosis.nickname,
                  nickname.isEmpty ? 'ゲスト' : nickname,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () => _showMapPopup(context),
                child: QuadrantMapCard(position: store.diagnosis.position),
              ),
              const SizedBox(height: 20),
              const Text(
                '・あなたの投稿',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              const SizedBox(height: 10),
              ...store.posts.map((rawPost) {
                final post = rawPost as PostItem;
                return Container(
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
                );
              }),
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
              onPressed: () async {
                final newName = _controller.text.trim();
                if(newName.isEmpty)return;

                //ローカルの AppStore を更新（診断結果や画面に即時反映）
                widget.store.updateNickname(newName);
                //Firestore にもニックネームを保存
                await UserProfileService().saveProfile(nickname: newName);

                // 3. 画面がまだ表示中なら前の画面に戻る
                if (!context.mounted) return;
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
