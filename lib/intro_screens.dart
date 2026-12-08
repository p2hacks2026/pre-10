import 'package:flutter/material.dart';
import 'setting.dart';
import 'common_widgets.dart';

//Googleログイン用
import 'package:firebase_auth/firebase_auth.dart';

class SplashScreen extends StatelessWidget {
  final VoidCallback onNext;

  const SplashScreen({super.key, required this.onNext});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onNext,
      child: Stack(
        children: [
          Positioned(
            top: -20,
            left: -55,
            child: Container(
              width: 145,
              height: 175,
              decoration: const BoxDecoration(
                color: AppColors.royalBlue,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            bottom: -35,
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
          Positioned(
            bottom: -25,
            right: -35,
            child: Container(
              width: 135,
              height: 145,
              decoration: const BoxDecoration(
                color: AppColors.crimsonRed,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const IExclamationLogo(scale: 1.05),
                const SizedBox(height: 36),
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
                      '自分の「i」と、\n新発見「!」に出会う。',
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
              ],
            ),
          ),
        ],
      ),
    );
  }
}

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
  Widget build(BuildContext context) {
    return Stack(
      children: [
        PageView(
          controller: _controller,
          onPageChanged: (idx) => setState(() => _page = idx),
          children: [
            _buildSlide(
              index: 0,
              title: 'まずは、\n自分の発想をしろう！',
              subtitle: '「！」についての質問に答えて、\nあなたのiタイプを診断。',
              bottomText: '自分の考え方の特徴や、\n真逆の視点にも出会えるよ！',
            ),
            _buildSlide(
              index: 1,
              title: 'いろんなお題で、\n自由に発想！',
              subtitle: '記号や写真からお題を追加して、\nあなたの好きなテーマで考えられる！',
              bottomText: 'どんなお題でもOK!',
            ),
            _buildSlide(
              index: 2,
              title: '他の人の視点に\n「！」しよう！',
              subtitle: '新しい視点に出会ったら、\n「！」ボタンを押してみて！',
              bottomText: '気に入った発想は、\n自分の図鑑にコレクション！',
            ),
          ],
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 44,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(3, (i) {
              final active = i == _page;
              return Container(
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
        Positioned(
          right: 28,
          bottom: 36,
          child: TextButton(
            onPressed: () {
              if (_page < 2) {
                _controller.nextPage(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOut,
                );
              } else {
                widget.onFinish();
              }
            },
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
    );
  }

  Widget _buildSlide({
    required int index,
    required String title,
    required String subtitle,
    required String bottomText,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (_page < 2) {
          _controller.nextPage(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
          );
        } else {
          widget.onFinish();
        }
      },
      child: Stack(
        children: [
          ..._buildDecorations(index),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              children: [
                const SizedBox(height: 120),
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
                const SizedBox(height: 24),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkNavy,
                    height: 1.7,
                  ),
                ),
                const SizedBox(height: 28),
                _buildIllustrationBadge(index),
                const Spacer(),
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
                const SizedBox(height: 115),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIllustrationBadge(int index) {
    if (index == 0) {
      return Container(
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
              fontSize: 68,
              fontWeight: FontWeight.w900,
              color: AppColors.crimsonRed,
            ),
          ),
        ),
      );
    } else if (index == 1) {
      return Container(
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
      );
    } else {
      return Container(
        width: 170,
        height: 170,
        decoration: BoxDecoration(
          color: AppColors.softPink.withValues(alpha: 0.7),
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
      );
    }
  }

  List<Widget> _buildDecorations(int index) {
    if (index == 0) {
      return [
        Positioned(
          top: -45,
          right: -35,
          child: Container(
            width: 170,
            height: 170,
            decoration: const BoxDecoration(
              color: AppColors.crimsonRed,
              shape: BoxShape.circle,
            ),
          ),
        ),
        Positioned(
          bottom: -40,
          left: -25,
          child: Transform.rotate(
            angle: 0.4,
            child: Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                color: AppColors.royalBlue,
                borderRadius: BorderRadius.circular(28),
              ),
            ),
          ),
        ),
      ];
    } else if (index == 1) {
      return [
        Positioned(
          top: -45,
          left: -20,
          child: Transform.rotate(
            angle: -0.45,
            child: Container(
              width: 130,
              height: 110,
              decoration: BoxDecoration(
                color: AppColors.royalBlue,
                borderRadius: BorderRadius.circular(28),
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 130,
          right: -55,
          child: Container(
            width: 145,
            height: 145,
            decoration: const BoxDecoration(
              color: AppColors.crimsonRed,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ];
    } else {
      return [
        Positioned(
          top: -35,
          left: -25,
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
          bottom: -25,
          left: -15,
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

/// iPhone 16 - 31：ログイン画面
class LoginScreen extends StatefulWidget {
  final VoidCallback onLoginSuccess;

  const LoginScreen({super.key, required this.onLoginSuccess});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>{
  bool _isLoading = false;

  Future<void> _signInWithProvider(AuthProvider provider) async {
    if (_isLoading) return;
    setState(() => _isLoading = true);

    try {
    if (provider is GoogleAuthProvider) {
      await FirebaseAuth.instance.signInWithPopup(provider);
    } else {
      await FirebaseAuth.instance.signInWithProvider(provider);
    }
    if (!mounted) return;
    widget.onLoginSuccess();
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
              color: AppColors.darkNavy,
            ),
          ),
          const SizedBox(height: 84),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton.icon(
              onPressed: _isLoading
                  ? null : widget.onLoginSuccess,
                  //: () => _signInWithProvider(AppleAuthProvider()),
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
                backgroundColor: AppColors.royalBlue,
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
              onPressed: _isLoading
                  ? null
                  : () => _signInWithProvider(GoogleAuthProvider()),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.royalBlue,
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