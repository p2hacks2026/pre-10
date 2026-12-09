import 'package:flutter/material.dart';
import 'models.dart';
import 'common_widgets.dart';

class SplashScreen extends StatefulWidget {
  final VoidCallback onFinished;

  const SplashScreen({super.key, required this.onFinished});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1400), () {
      if (mounted) widget.onFinished();
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onFinished,
      child: const CornerDecoratedScaffold(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              IExclamationLogo(size: 64),
              SizedBox(height: 20),
              Text(
                '自分の「i」と、\n新発見「!」に出会う。',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  height: 1.6,
                  color: AppColors.textDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class OnboardingScreen extends StatefulWidget {
  final VoidCallback onComplete;

  const OnboardingScreen({super.key, required this.onComplete});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _pageIndex = 0;

  final List _pages = const [
    {
      'title': 'まずは、\n自分の発想をしよう！',
      'sub1': '「！」についての質問に答えて、\nあなたのiタイプを診断。',
      'sub2': '発想マップから、自分の考え方の\n特徴に気がつけるよ！',
      'image': 'assets/images/onboard_1.png',
      'fallbackIcon': Icons.edit_note_rounded,
    },
    {
      'title': 'いろんなお題で、\n自由に発想！',
      'sub1': '記号や写真からお題を追加して、\nあなたの好きなテーマで考えられる！',
      'sub2': 'どんなお題でもOK!',
      'image': 'assets/images/onboard_2.jpg',
      'fallbackIcon': Icons.photo_library_outlined,
    },
    {
      'title': '他の人の視点に\n「！」しよう！',
      'sub1': '新しい視点に出会ったら、\n「！」ボタンを押してみて！',
      'sub2': '気に入った発想は、\n自分の図鑑にコレクション！',
      'image': 'assets/images/onboard_3.jpg',
      'fallbackIcon': Icons.touch_app_outlined,
    },
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _pages.length,
                onPageChanged: (idx) => setState(() => _pageIndex = idx),
                itemBuilder: (context, index) {
                  final item = _pages[index] as Map;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          item['title'] as String,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          item['sub1'] as String,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textDark,
                            height: 1.6,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Image.asset(
                          item['image'] as String,
                          height: 210,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => Container(
                            width: 160,
                            height: 160,
                            decoration: BoxDecoration(
                              color: AppColors.softBlueBg,
                              borderRadius: BorderRadius.circular(28),
                            ),
                            child: Icon(
                              item['fallbackIcon'] as IconData,
                              size: 76,
                              color: AppColors.primaryBlue,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          item['sub2'] as String,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            height: 1.6,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: Row(
                children: [
                  const SizedBox(width: 60),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(_pages.length, (idx) {
                        final active = idx == _pageIndex;
                        return Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: active
                                ? AppColors.primaryBlue
                                : AppColors.borderGray,
                          ),
                        );
                      }),
                    ),
                  ),
                  SizedBox(
                    width: 60,
                    child: TextButton(
                      onPressed: widget.onComplete,
                      child: Text(
                        _pageIndex == _pages.length - 1 ? '次へ' : 'スキップ',
                        style: const TextStyle(
                          color: AppColors.primaryBlue,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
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

class LoginScreen extends StatelessWidget {
  final VoidCallback onLogin;

  const LoginScreen({super.key, required this.onLogin});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 36),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  '新しい発見に出会おう！',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 72),
                _SnsLoginButton(
                  icon: Icons.apple,
                  label: 'Appleで続ける',
                  onTap: onLogin,
                ),
                const SizedBox(height: 16),
                _SnsLoginButton(
                  icon: Icons.g_mobiledata_rounded,
                  label: 'Googleで続ける',
                  onTap: onLogin,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SnsLoginButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _SnsLoginButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 22),
        label: Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryBlue,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
      ),
    );
  }
}
