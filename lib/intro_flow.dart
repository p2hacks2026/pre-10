import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'models.dart';
import 'common_widgets.dart';

class SplashScreen extends StatelessWidget {
  final VoidCallback onFinished;

  const SplashScreen({super.key, required this.onFinished});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onFinished,
      child: ColoredBox(
        color: Colors.white,
        child: Stack(
          children: [
            // 左上の青い楕円
            Positioned(
              top: -35,
              left: -65,
              child: Container(
                width: 165,
                height: 205,
                decoration: const BoxDecoration(
                  color: AppColors.primaryBlue,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            // 左下の青い円
            Positioned(
              bottom: -45,
              left: -30,
              child: Container(
                width: 130,
                height: 130,
                decoration: const BoxDecoration(
                  color: AppColors.primaryBlue,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            // 右下の赤い円
            Positioned(
              bottom: -40,
              right: -55,
              child: Container(
                width: 165,
                height: 175,
                decoration: const BoxDecoration(
                  color: AppColors.accentRed,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            // 中央のロゴ＋キャッチコピー＋赤い2本線アクセント
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/images/applogo.png',
                    width: 155,
                    height: 145,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: 36),
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      // 「自分の」の左上にある赤い2本線
                      Positioned(
                        top: -22,
                        left: 4,
                        child: CustomPaint(
                          size: const Size(34, 24),
                          painter: _SplashRedLinesPainter(),
                        ),
                      ),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: EdgeInsets.only(left: 52),
                            child: Text(
                              '自分の「i」と、',
                              style: TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textDark,
                                height: 1.5,
                              ),
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            '新発見「!」に出会う。',
                            style: TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textDark,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ],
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

class _SplashRedLinesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.accentRed
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;

    // 左側の少し寝かせた赤線
    canvas.drawLine(
      const Offset(2, 14),
      const Offset(18, 22),
      paint,
    );
    // 右側の少し立てた赤線
    canvas.drawLine(
      const Offset(22, 4),
      const Offset(32, 18),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class OnboardingScreen extends StatefulWidget {
  final VoidCallback onComplete;

  const OnboardingScreen({super.key, required this.onComplete});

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

  void _goNextOrComplete() {
    if (_page < 2) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
      );
    } else {
      widget.onComplete();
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
                title: 'まずは、\n自分の発想を知ろう！',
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
                    color: active ? AppColors.primaryBlue : AppColors.borderGray,
                  ),
                );
              }),
            ),
          ),
          Positioned(
            right: 24,
            bottom: 26,
            child: TextButton(
              onPressed: widget.onComplete,
              child: const Text(
                'スキップ',
                style: TextStyle(
                  color: AppColors.primaryBlue,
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
      onTap: _goNextOrComplete,
      child: Stack(
        children: [
          ..._buildDecorations(index),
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
                    color: AppColors.textDark,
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
                    color: AppColors.textDark,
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
                          color: AppColors.softBlueBg,
                          borderRadius: BorderRadius.circular(28),
                        ),
                        child: const Center(
                          child: Text(
                            '!',
                            style: TextStyle(
                              fontSize: 64,
                              fontWeight: FontWeight.w900,
                              color: AppColors.accentRed,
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
                    color: AppColors.textDark,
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
      return [
        Positioned(
          top: -45,
          right: -35,
          child: Container(
            width: 155,
            height: 155,
            decoration: const BoxDecoration(
              color: AppColors.accentRed,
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
                color: AppColors.primaryBlue,
                borderRadius: BorderRadius.circular(36),
              ),
            ),
          ),
        ),
      ];
    } else if (index == 1) {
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
                color: AppColors.primaryBlue,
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
              color: AppColors.accentRed,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ];
    } else {
      return [
        Positioned(
          top: -38,
          left: -28,
          child: Container(
            width: 145,
            height: 145,
            decoration: const BoxDecoration(
              color: AppColors.accentRed,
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
              color: AppColors.primaryBlue,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ];
    }
  }
}

class LoginScreen extends StatefulWidget {
  final VoidCallback onLogin;

  const LoginScreen({super.key, required this.onLogin});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isLoading = false;

  Future<void> _signInWithGoogle() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);

    try {
      await FirebaseAuth.instance.signInWithPopup(GoogleAuthProvider());
      if (!mounted) return;
      widget.onLogin();
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message ?? 'ログインに失敗しました（${e.code}）'),
        ),
      );
    } catch (e, st) {
      debugPrint('Login error: $e');
      debugPrint('$st');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ログイン処理中にエラーが発生しました')),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 48),
      child: Column(
        children: [
          const Spacer(flex: 3),
          const Text(
            '新しい発見に出会おう！',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 84),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton.icon(
              onPressed: _isLoading ? null : widget.onLogin,
              icon: const Icon(Icons.apple, size: 20, color: Colors.white),
              label: const Text(
                'Appleで続ける',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                elevation: 0,
                shape: const StadiumBorder(),
              ),
            ),
          ),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _signInWithGoogle,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                elevation: 0,
                shape: const StadiumBorder(),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'G',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(width: 10),
                  Text(
                    'Googleで続ける',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Spacer(flex: 4),
        ],
      ),
    );
  }
}