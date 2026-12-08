import 'package:flutter/material.dart';
import 'setting.dart';
import 'common_widgets.dart';

class CreateTopicFlowScreen extends StatefulWidget {
  final void Function(String question, String discovery) onSubmitPost;
  final VoidCallback onReturnHome;

  const CreateTopicFlowScreen({
    super.key,
    required this.onSubmitPost,
    required this.onReturnHome,
  });

  @override
  State<CreateTopicFlowScreen> createState() => _CreateTopicFlowScreenState();
}

class _CreateTopicFlowScreenState extends State<CreateTopicFlowScreen> {
  String _subStep = 'select';
  final TextEditingController _symbolCtrl = TextEditingController();
  final TextEditingController _questionCtrl = TextEditingController();
  final TextEditingController _discoveryCtrl = TextEditingController();

  void _back() {
    setState(() {
      if (_subStep == 'photo_form') {
        _subStep = 'photo_grid';
      } else if (_subStep == 'photo_grid' || _subStep == 'symbol_form') {
        _subStep = 'select';
      } else if (_subStep == 'done') {
        _subStep = 'select';
      } else {
        widget.onReturnHome();
      }
    });
  }

  void _completePost() {
    widget.onSubmitPost(_questionCtrl.text, _discoveryCtrl.text);
    setState(() => _subStep = 'done');
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          children: [
            const SizedBox(height: 16),
            Row(
              children: [
                GestureDetector(
                  onTap: _back,
                  child: const Icon(
                    Icons.chevron_left,
                    color: AppColors.darkNavy,
                    size: 26,
                  ),
                ),
                const Expanded(
                  child: Center(
                    child: Text(
                      'お題をつくる',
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
            Expanded(child: _buildSubContent()),
          ],
        ),
      ),
    );
  }

  Widget _buildSubContent() {
    switch (_subStep) {
      case 'select':
        return Column(
          children: [
            const SizedBox(height: 44),
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: CustomPaint(
                    size: const Size(22, 22),
                    painter: SmallRedAccentPainter(),
                  ),
                ),
                const Text(
                  'どんなお題で\n発想してみる？',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.darkNavy,
                    height: 1.5,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 52),
            _buildModeCard(
              leading: const Text(
                '?',
                style: TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.w800,
                  color: AppColors.royalBlue,
                ),
              ),
              title: '記号からつくる',
              desc: '♡、?、∞などの\n記号を選ぼう！',
              onTap: () => setState(() => _subStep = 'symbol_form'),
            ),
            const SizedBox(height: 24),
            _buildModeCard(
              leading: const Icon(
                Icons.image_outlined,
                size: 40,
                color: AppColors.royalBlue,
              ),
              title: '写真からつくる',
              desc: 'お気に入りの写真や\n最近の一枚を使おう！',
              onTap: () => setState(() => _subStep = 'photo_grid'),
            ),
          ],
        );

      case 'photo_grid':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 24),
            const Row(
              children: [
                Text(
                  '最近の項目',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkNavy,
                  ),
                ),
                SizedBox(width: 4),
                Icon(Icons.keyboard_arrow_down, size: 18),
              ],
            ),
            const SizedBox(height: 16),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 9,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 2,
                crossAxisSpacing: 2,
                childAspectRatio: 0.72,
              ),
              itemBuilder: (context, idx) {
                return GestureDetector(
                  onTap: () => setState(() => _subStep = 'photo_form'),
                  child: Container(color: AppColors.grayBox),
                );
              },
            ),
          ],
        );

      case 'photo_form':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 24),
            Center(
              child: Container(
                width: 240,
                height: 120,
                color: AppColors.grayBox,
              ),
            ),
            const SizedBox(height: 28),
            _buildInputBlock('質問内容', '例：どんな気持ちになる？何に見える？', _questionCtrl),
            const SizedBox(height: 20),
            _buildInputBlock('発見！', '例：嬉しい気持ちになる！お団子に見える！', _discoveryCtrl),
            const SizedBox(height: 36),
            Center(
              child: PrimaryPillButton(
                label: '投稿する',
                width: 170,
                height: 40,
                onPressed: _completePost,
              ),
            ),
          ],
        );

      case 'symbol_form':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 28),
            _buildInputBlock('記号', '例：♡、∞', _symbolCtrl),
            const SizedBox(height: 20),
            _buildInputBlock('質問内容', '例：どんな気持ちになる？何に見える？', _questionCtrl),
            const SizedBox(height: 20),
            _buildInputBlock('発見！', '例：嬉しい気持ちになる！お団子に見える！', _discoveryCtrl),
            const SizedBox(height: 40),
            Center(
              child: PrimaryPillButton(
                label: '投稿する',
                width: 170,
                height: 40,
                onPressed: _completePost,
              ),
            ),
          ],
        );

      case 'done':
      default:
        return GestureDetector(
          onTap: () => setState(() => _subStep = 'select'),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const IExclamationLogo(scale: 1.15, withConfetti: true),
                const SizedBox(height: 24),
                const Text(
                  '投稿が完了しました！',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: AppColors.darkNavy,
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'あなたの発想が、\n誰かの「！」になるかも...',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSub,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        );
    }
  }

  Widget _buildModeCard({
    required Widget leading,
    required String title,
    required String desc,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 22),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.borderGray, width: 1.2),
        ),
        child: Row(
          children: [
            SizedBox(width: 48, child: Center(child: leading)),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.darkNavy,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    desc,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSub,
                      height: 1.5,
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

  Widget _buildInputBlock(
    String label,
    String hint,
    TextEditingController controller,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.bold,
            color: AppColors.darkNavy,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          style: const TextStyle(fontSize: 13),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              fontSize: 12,
              color: Color(0xFF9CA3AF),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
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
      ],
    );
  }
}