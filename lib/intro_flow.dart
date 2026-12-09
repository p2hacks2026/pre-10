import 'package:flutter/material.dart';
import 'setting.dart';

class OnboardingScreen extends StatefulWidget {
  final VoidCallback onFinish;

  const OnboardingScreen({super.key, required this.onFinish});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goNextOrFinish() {
    if (_page < 2) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
      );
    } else {
      widget.onFinish();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.white,
      child: Stack(
        children: [
          PageView(
            controller: _controller,
            onPageChanged: (idx) => setState(() => _page = idx),
            children: [
              _buildSlide(
                index: 0,
                title: 'まずは、\n自分の発想をしろう！',
                subtitle: '「！」についての質問に答えて、\nあなたのiタイプを診断。',
                imagePath: 'assets/images/onboard_1.png',
                bottomText: '発想マップから、自分の考え方の\n特徴に気がつけるよ！',
              ),
              _buildSlide(
                index: 1,
                title: 'いろんなお題で、\n自由に発想！',
                subtitle: '記号や写真からお題を追加して、\nあなたの好きなテーマで考えられる！',
                imagePath: 'assets/images/onboard_2.png',
                bottomText: 'どんなお題でもOK!',
              ),
              _buildSlide(
                index: 2,
                title: '他の人の視点に\n「！」しよう！',
                subtitle: '新しい視点に出会ったら、\n「！」ボタンを押してみて！',
                imagePath: 'assets/images/onboard_3.png',
                bottomText: '気に入った発想は、\n自分の図鑑にコレクション！',
              ),
            ],
          ),
          // ドットインジケーター
          Positioned(
            left: 0,
            right: 0,
            bottom: 36,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(3, (i) {
                final active = i == _page;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  margin: const EdgeInsets.symmetric(horizontal: 5),
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: active ? AppColors.royalBlue : AppColors.grayBox,
                  ),
                );
              }),
            ),
          ),
          // スキップボタン
          Positioned(
            right: 24,
            bottom: 26,
            child: TextButton(
              onPressed: widget.onFinish,
              child: const Text(
                'スキップ',
                style: TextStyle(
                  color: AppColors.royalBlue,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSlide({
    required int index,
    required String title,
    required String subtitle,
    required String imagePath,
    required String bottomText,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _goNextOrFinish,
      child: Stack(
        children: [
          // 青・赤の背景シェイプ
          ..._buildDecorations(index),
          // コンテンツ
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              children: [
                const SizedBox(height: 112),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.darkNavy,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkNavy,
                    height: 1.65,
                  ),
                ),
                const SizedBox(height: 18),
                Expanded(
                  child: Center(
                    child: Image.asset(
                      imagePath,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => Container(
                        width: 170,
                        height: 170,
                        decoration: BoxDecoration(
                          color: AppColors.softLavender,
                          borderRadius: BorderRadius.circular(28),
                        ),
                        child: const Center(
                          child: Text(
                            '!',
                            style: TextStyle(
                              fontSize: 64,
                              fontWeight: FontWeight.w900,
                              color: AppColors.crimsonRed,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  bottomText,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkNavy,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 86),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildDecorations(int index) {
    if (index == 0) {
      // 画面1：右上に赤の大きな円、左下に青の丸みシェイプ
      return [
        Positioned(
          top: -45,
          right: -35,
          child: Container(
            width: 155,
            height: 155,
            decoration: const BoxDecoration(
              color: AppColors.crimsonRed,
              shape: BoxShape.circle,
            ),
          ),
        ),
        Positioned(
          bottom: -32,
          left: -24,
          child: Transform.rotate(
            angle: 0.35,
            child: Container(
              width: 105,
              height: 92,
              decoration: BoxDecoration(
                color: AppColors.royalBlue,
                borderRadius: BorderRadius.circular(36),
              ),
            ),
          ),
        ),
      ];
    } else if (index == 1) {
      // 画面2：左上に青の丸みシェイプ、右下に赤の円
      return [
        Positioned(
          top: -36,
          left: -24,
          child: Transform.rotate(
            angle: -0.45,
            child: Container(
              width: 125,
              height: 105,
              decoration: BoxDecoration(
                color: AppColors.royalBlue,
                borderRadius: BorderRadius.circular(36),
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 115,
          right: -52,
          child: Container(
            width: 135,
            height: 135,
            decoration: const BoxDecoration(
              color: AppColors.crimsonRed,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ];
    } else {
      // 画面3：左上に赤の円、左下に青の円
      return [
        Positioned(
          top: -38,
          left: -28,
          child: Container(
            width: 145,
            height: 145,
            decoration: const BoxDecoration(
              color: AppColors.crimsonRed,
              shape: BoxShape.circle,
            ),
          ),
        ),
        Positioned(
          bottom: -28,
          left: -20,
          child: Container(
            width: 115,
            height: 115,
            decoration: const BoxDecoration(
              color: AppColors.royalBlue,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ];
    }
  }
}