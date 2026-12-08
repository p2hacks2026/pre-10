import 'package:flutter/material.dart';
import 'setting.dart';
import 'intro_screens.dart';
import 'diagnosis_screens.dart';
import 'main_tab_screen.dart';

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
      title: 'i!',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.white,
        fontFamily: 'Noto Sans JP',
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.royalBlue),
        useMaterial3: true,
      ),
      home: const AppRoot(),
    );
  }
}

class AppRoot extends StatefulWidget {
  const AppRoot({super.key});

  @override
  State<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<AppRoot> {
  // 'splash' -> 'onboarding' -> 'login' -> 'diag_start' -> 'diag_q' -> 'diag_result' -> 'main'
  String _phase = 'splash';
  String _nickname = 'かりん';

  final List<PostItem> _posts = [
    PostItem(
      id: '1',
      author: 'かりん',
      question: 'この雲何に見える？',
      discovery: '「お花に見えた！」',
      likes: 21,
      comments: 12,
      liked: true,
    ),
    PostItem(
      id: '2',
      author: 'かりん',
      question: 'この雲何に見える？',
      discovery: '「お花に見えた！」',
      likes: 21,
      comments: 12,
      liked: false,
    ),
  ];

  void _addPost(String question, String discovery) {
    setState(() {
      _posts.insert(
        0,
        PostItem(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          author: _nickname.isEmpty ? 'かりん' : _nickname,
          question: question.isEmpty ? 'この雲何に見える？' : question,
          discovery: discovery.isEmpty ? '「お花に見えた！」' : '「$discovery」',
          likes: 1,
          comments: 0,
          liked: true,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFCDE5FA),
      body: Center(
        child: Container(
          width: AppSettings.screenWidth,
          height: AppSettings.screenHeight,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: _buildCurrentScreen(),
        ),
      ),
    );
  }

  Widget _buildCurrentScreen() {
    switch (_phase) {
      case 'splash':
        return SplashScreen(
          onNext: () => setState(() => _phase = 'onboarding'),
        );
      case 'onboarding':
        return OnboardingScreen(
          onFinish: () => setState(() => _phase = 'login'),
        );
      case 'login':
        return LoginScreen(
          onLoginSuccess: () => setState(() => _phase = 'diag_start'),
        );
      case 'diag_start':
        return DiagnosisStartScreen(
          onStart: () => setState(() => _phase = 'diag_q'),
        );
      case 'diag_q':
        return DiagnosisQuizScreen(
          onBack: () => setState(() => _phase = 'diag_start'),
          onComplete: () => setState(() => _phase = 'diag_result'),
        );
      case 'diag_result':
        return DiagnosisResultScreen(
          initialNickname: _nickname,
          onDone: (name) {
            setState(() {
              if (name.trim().isNotEmpty) _nickname = name.trim();
              _phase = 'main';
            });
          },
        );
      case 'main':
      default:
        return MainTabScaffold(
          nickname: _nickname,
          onUpdateNickname: (name) => setState(() => _nickname = name),
          posts: _posts,
          onAddPost: _addPost,
          onRestartDiagnosis: () => setState(() => _phase = 'diag_start'),
        );
    }
  }
}