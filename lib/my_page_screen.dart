import 'package:flutter/material.dart';
import 'setting.dart';
import 'common_widgets.dart';

class MyPageScreen extends StatefulWidget {
  final String nickname;
  final ValueChanged<String> onUpdateNickname;
  final VoidCallback onBack;
  final VoidCallback onRetake;

  const MyPageScreen({
    super.key,
    required this.nickname,
    required this.onUpdateNickname,
    required this.onBack,
    required this.onRetake,
  });

  @override
  State<MyPageScreen> createState() => _MyPageScreenState();
}

class _MyPageScreenState extends State<MyPageScreen> {
  // 'profile' | 'zukan' | 'edit_name' | 'all_types'
  String _viewMode = 'profile';
  bool _showTypeModal = false;
  bool _showDrawer = false;
  late final TextEditingController _nameEditController;

  @override
  void initState() {
    super.initState();
    _nameEditController = TextEditingController(text: widget.nickname);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SafeArea(child: _buildCurrentSubView()),
        // タイプ詳細モーダル
        if (_showTypeModal)
          Positioned.fill(
            child: Container(
              color: Colors.black.withValues(alpha: 0.35),
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.darkNavy, width: 1.2),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Align(
                      alignment: Alignment.centerRight,
                      child: GestureDetector(
                        onTap: () => setState(() => _showTypeModal = false),
                        child: const Icon(
                          Icons.close,
                          size: 22,
                          color: AppColors.darkNavy,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'ひらめき探求型',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.darkNavy,
                      ),
                    ),
                    const SizedBox(height: 44),
                    const Text(
                      '好きが深く、\n新しいものにワクワクするタイプ',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkNavy,
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
        // 右側ハンバーガーメニュー（すべてのタイプ / 私の「i」 / ニックネームの変更）
        if (_showDrawer)
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() => _showDrawer = false),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      color: Colors.black.withValues(alpha: 0.25),
                    ),
                  ),
                  Container(
                    width: 220,
                    height: double.infinity,
                    color: Colors.white,
                    child: SafeArea(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Align(
                            alignment: Alignment.centerRight,
                            child: Padding(
                              padding: const EdgeInsets.only(top: 12, right: 20),
                              child: GestureDetector(
                                onTap: () => setState(() => _showDrawer = false),
                                child: const Icon(
                                  Icons.menu,
                                  size: 24,
                                  color: AppColors.darkNavy,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          _buildDrawerItem('すべてのタイプ', () {
                            setState(() {
                              _showDrawer = false;
                              _viewMode = 'all_types';
                            });
                          }),
                          _buildDrawerItem('私の「i」', () {
                            setState(() {
                              _showDrawer = false;
                              _viewMode = 'zukan';
                            });
                          }),
                          _buildDrawerItem('ニックネームの変更', () {
                            _nameEditController.text = widget.nickname;
                            setState(() {
                              _showDrawer = false;
                              _viewMode = 'edit_name';
                            });
                          }),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildDrawerItem(String title, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(color: AppColors.borderGray, width: 1.0),
          ),
        ),
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.darkNavy,
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentSubView() {
    switch (_viewMode) {
      case 'zukan':
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 16),
              Row(
                children: [
                  GestureDetector(
                    onTap: () => setState(() => _viewMode = 'profile'),
                    child: const Icon(
                      Icons.chevron_left,
                      color: AppColors.darkNavy,
                      size: 26,
                    ),
                  ),
                  const Expanded(
                    child: Center(
                      child: Text(
                        'MY図鑑',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkNavy,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 26),
                ],
              ),
              const SizedBox(height: 24),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.only(bottom: 110),
                  itemCount: 3,
                  separatorBuilder: (_, _) => const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Divider(height: 1, color: Color(0xFFE5E7EB)),
                  ),
                  itemBuilder: (context, idx) {
                    final isFirst = idx == 0;
                    return Row(
                      children: [
                        Container(
                          width: 96,
                          height: 72,
                          color: AppColors.grayBox,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: isFirst
                              ? const Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'この雲何に見える？',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.darkNavy,
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      '「お花に見えた！」',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: AppColors.textSub,
                                      ),
                                    ),
                                  ],
                                )
                              : const SizedBox.shrink(),
                        ),
                        Transform.rotate(
                          angle: 0.18,
                          child: const Text(
                            '!',
                            style: TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.w900,
                              color: AppColors.crimsonRed,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        );

      case 'edit_name':
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            children: [
              const SizedBox(height: 16),
              Row(
                children: [
                  GestureDetector(
                    onTap: () => setState(() => _viewMode = 'profile'),
                    child: const Icon(
                      Icons.chevron_left,
                      color: AppColors.darkNavy,
                      size: 26,
                    ),
                  ),
                  const Expanded(
                    child: Center(
                      child: Text(
                        'ニックネームの変更',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkNavy,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 26),
                ],
              ),
              const SizedBox(height: 44),
              Container(
                width: 84,
                height: 84,
                decoration: const BoxDecoration(
                  color: AppColors.grayBox,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(height: 28),
              TextField(
                controller: _nameEditController,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkNavy,
                ),
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: const BorderSide(color: AppColors.borderGray),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: const BorderSide(color: AppColors.royalBlue),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              PrimaryPillButton(
                label: '変更する',
                width: 170,
                height: 40,
                onPressed: () {
                  if (_nameEditController.text.trim().isNotEmpty) {
                    widget.onUpdateNickname(_nameEditController.text.trim());
                  }
                  setState(() => _viewMode = 'profile');
                },
              ),
            ],
          ),
        );

      case 'all_types':
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            children: [
              const SizedBox(height: 16),
              Row(
                children: [
                  GestureDetector(
                    onTap: () => setState(() => _viewMode = 'profile'),
                    child: const Icon(
                      Icons.chevron_left,
                      color: AppColors.darkNavy,
                      size: 26,
                    ),
                  ),
                  const Expanded(
                    child: Center(
                      child: Text(
                        'すべてのタイプ',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkNavy,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 26),
                ],
              ),
              const SizedBox(height: 28),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.only(bottom: 110),
                  itemCount: 6,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 0.92,
                  ),
                  itemBuilder: (context, idx) {
                    return Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: AppColors.borderGray,
                          width: 1.2,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );

      case 'profile':
      default:
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: widget.onBack,
                    child: const Icon(
                      Icons.chevron_left,
                      color: AppColors.darkNavy,
                      size: 26,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => setState(() => _showDrawer = true),
                    child: const Icon(
                      Icons.menu,
                      color: AppColors.darkNavy,
                      size: 24,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 84,
                      height: 84,
                      decoration: const BoxDecoration(
                        color: AppColors.grayBox,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      widget.nickname,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.darkNavy,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              GestureDetector(
                onTap: () => setState(() => _showTypeModal = true),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 20,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.softLavender,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: const Column(
                    children: [
                      Text(
                        'あなたの「i」タイプ',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkNavy,
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        'ひらめき探求型',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.darkNavy,
                        ),
                      ),
                      SizedBox(height: 12),
                      Text(
                        '好きが深く、\n新しいものにワクワクするタイプ',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkNavy,
                          height: 1.55,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                '・あなたの投稿',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkNavy,
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.only(bottom: 110),
                  itemCount: 3,
                  separatorBuilder: (_, _) => const Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: Divider(height: 1, color: Color(0xFFE5E7EB)),
                  ),
                  itemBuilder: (context, idx) {
                    final isFirst = idx == 0;
                    return Row(
                      children: [
                        Container(
                          width: 92,
                          height: 68,
                          color: AppColors.grayBox,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: isFirst
                              ? const Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'この雲何に見える？',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.darkNavy,
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      '「お花に見えた！」',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: AppColors.textSub,
                                      ),
                                    ),
                                  ],
                                )
                              : const SizedBox.shrink(),
                        ),
                        Transform.rotate(
                          angle: -0.18,
                          child: const Text(
                            'i',
                            style: TextStyle(
                              fontSize: 34,
                              fontWeight: FontWeight.w900,
                              color: AppColors.royalBlue,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        );
    }
  }
}