import 'dart:async';
import 'diagnosis_ai.dart' show prepareLocalDiagnosisDebug;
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
  unawaited(prepareLocalDiagnosisDebug());
}

// どの画面からでもエラーメッセージを出せるようにするキー
final GlobalKey<ScaffoldMessengerState> messengerKey =
    GlobalKey<ScaffoldMessengerState>();

void showMessage(String message) {
  messengerKey.currentState?.showSnackBar(SnackBar(content: Text(message)));
}

class IExclamationApp extends StatelessWidget {
  const IExclamationApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      scaffoldMessengerKey: messengerKey,
      title: 'i! 発想・診断アプリ',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primaryBlue),
        useMaterial3: true,
      ),
            builder: (context, child) {
        // スマホなど幅の狭い画面では、枠をつけずに画面いっぱいに表示する
        if (MediaQuery.of(context).size.width < 600) {
          return child ?? const SizedBox.shrink();
        }
        // PCなど広い画面では、これまで通りスマホ風の枠で表示する
        return Container(
          color: const Color(0xFFF1F4F9),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Container(
              width: 390,
              height: 844,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(32),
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

enum AppStage { splash, onboarding, login, loading, diagnosis, main }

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
  void initState() {
    super.initState();
    _store.onSyncError = showMessage;
  }

  // ログイン後に保存済みデータを読み込む
  Future<void> _loadAfterLogin() async {
    setState(() => _stage = AppStage.loading);
    try {
      final diagnosed = await _store.loadUserData();
      if (!mounted) return;
      // 診断済みのアカウントは、そのままホームへ
      setState(
        () => _stage = diagnosed ? AppStage.main : AppStage.diagnosis,
      );
    } catch (e) {
      debugPrint('Load error: $e');
      if (!mounted) return;
      setState(() => _stage = AppStage.login);
      showMessage('データを読み込めませんでした。もう一度ログインしてください');
    }
  }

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
        return LoginScreen(onLogin: _loadAfterLogin);
      case AppStage.loading:
        return const Scaffold(
          body: Center(child: CircularProgressIndicator()),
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
              CreatePostScreen(
                store: _store,
                onBackToHome: () => setState(() => _bottomTabIndex = 0),
              ),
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
      {'icon': Icons.home_outlined, 'label': ' ホーム '},
      {'icon': Icons.add_circle_outline, 'label': ' 投稿 '},
      {'icon': Icons.person_outline, 'label': 'マイページ'},
    ];

    return SafeArea(
      top: false,
      child: Center(
        heightFactor: 1.0,
        child: Container(
          width: 220,
          margin: const EdgeInsets.only(top: 6, bottom: 12),
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(36),
            border: Border.all(color: AppColors.borderGray),
            boxShadow: const [
              BoxShadow(
                color: Color(0x14000000),
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              for (int i = 0; i < items.length; i++) ...[
                if (i > 0) const SizedBox(width: 5), // ← アイコン同士の距離（ここを調整）
                _buildNavItem(context, items[i] as Map, i),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, Map item, int i) {
    final selected = currentIndex == i;
    return GestureDetector(
      onTap: () => onTap(i),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.softBlueBg : Colors.transparent,
          borderRadius: BorderRadius.circular(28),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              item['icon'] as IconData,
              size: 22,
              color: selected ? AppColors.primaryBlue : AppColors.textDark,
            ),
            const SizedBox(height: 2),
            Text(
              item['label'] as String,
              style: TextStyle(
                fontSize: 10,
                fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                color: selected ? AppColors.primaryBlue : AppColors.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}