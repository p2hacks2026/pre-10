import 'package:flutter/material.dart';
import 'models.dart';
import 'intro_flow.dart';
import 'diagnosis_flow.dart';
import 'main_tabs.dart';
import 'my_page_flow.dart';

//firebase
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
//firebase ログイン用
import 'package:firebase_auth/firebase_auth.dart';
//import 'auth_gate.dart';認証判定画面用

Future<void> main() async {
  //アプリを立ち上げる前にfirebaseを初期化
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const IExclamationApp());
}

class IExclamationApp extends StatelessWidget {
  const IExclamationApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'i! 発想・診断アプリ',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primaryBlue),
        useMaterial3: true,
      ),
      builder: (context, child) {
        return Container(
          color: const Color(0xFFF1F4F9),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: AspectRatio(
            aspectRatio: 393 / 852,
            child: Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(44),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x22000000),
                    blurRadius: 24,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: child,
            ),
          ),
        );
      },
      home: const AppRootFlow(),
    );
  }
}

enum AppStage { splash, onboarding, login, diagnosis, main }

class AppRootFlow extends StatefulWidget {
  const AppRootFlow({super.key});

  @override
  State<AppRootFlow> createState() => _AppRootFlowState();
}

class _AppRootFlowState extends State<AppRootFlow> {
  final AppStore _store = AppStore();
  AppStage _stage = AppStage.splash;
  int _bottomTabIndex = 0;

  @override
  Widget build(BuildContext context) {
    switch (_stage) {
      case AppStage.splash:
        return SplashScreen(
          onFinished: () => setState(() => _stage = AppStage.onboarding),
        );
      case AppStage.onboarding:
        return OnboardingScreen(
          onComplete: () => setState(() => _stage = AppStage.login),
        );
      case AppStage.login:
        return LoginScreen(
          onLogin: () => setState(() => _stage = AppStage.diagnosis),
        );
      case AppStage.diagnosis:
        return DiagnosisScreen(
          store: _store,
          onCompleted: () => setState(() => _stage = AppStage.main),
        );
      case AppStage.main:
        return Scaffold(
          body: IndexedStack(
            index: _bottomTabIndex,
            children: [
              HomeFeedScreen(store: _store),
              CreatePostScreen(store: _store),
              MyPageScreen(store: _store),
            ],
          ),
          bottomNavigationBar: _CustomBottomNav(
            currentIndex: _bottomTabIndex,
            onTap: (idx) => setState(() => _bottomTabIndex = idx),
          ),
        );
    }
  }
}

class _CustomBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _CustomBottomNav({
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      {'icon': Icons.home_outlined, 'label': 'ホーム'},
      {'icon': Icons.add_circle_outline, 'label': '投稿'},
      {'icon': Icons.person_outline, 'label': 'マイページ'},
    ];

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(999),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(items.length, (i) {
                final selected = currentIndex == i;
                final item = items[i];
                return Padding(
                  padding: EdgeInsets.only(left: i == 0 ? 0 : 12),
                  child: GestureDetector(
                    onTap: () => onTap(i),
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color:
                            selected ? AppColors.softBlueBg : Colors.transparent,
                        borderRadius: BorderRadius.circular(28),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            item['icon'] as IconData,
                            size: 22,
                            color: AppColors.textDark,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item['label'] as String,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight:
                                  selected ? FontWeight.w600 : FontWeight.w400,
                              color: AppColors.textDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}