import 'package:flutter/material.dart';

class AppColors {
  static const primaryBlue = Color(0xFF1E5CD6);
  static const accentRed = Color(0xFFE02B2B);
  static const softBlueBg = Color(0xFFEAF0FA);
  static const softRedBg = Color(0xFFFDECEC);
  static const borderGray = Color(0xFFD9DEE8);
  static const textDark = Color(0xFF1A1D24);
  static const textMuted = Color(0xFF6B7280);
  static const placeholderGray = Color(0xFFD9D9D9);
}

class IdeaPosition {
  final double x;
  final double y;

  const IdeaPosition({required this.x, required this.y});
}

class DiagnosisState {
  int selectedColorIndex;
  String q2Word;
  String q3Choice;
  String q4Choice;
  String q5Choice;
  String q6Text;
  String q7Text;
  String nickname;
  IdeaPosition position;

  DiagnosisState({
    this.selectedColorIndex = 0,
    this.q2Word = '驚き',
    this.q3Choice = 'よくつける',
    this.q4Choice = '情報の強調・整理',
    this.q5Choice = 'よくつける',
    this.q6Text = 'お花に見えた！',
    this.q7Text = '丸い花びらと茎みたいだから！',
    this.nickname = 'あなた',
    this.position = const IdeaPosition(x: -0.45, y: 0.35),
  });
}

class AnswerItem {
  final String text;
  final String reason;
  bool isExclaimed;

  AnswerItem({
    required this.text,
    required this.reason,
    this.isExclaimed = false,
  });
}

class PostComment {
  final String id;
  final String authorName;
  final String text;
  final String timeLabel;

  const PostComment({
    required this.id,
    required this.authorName,
    required this.text,
    this.timeLabel = 'たった今',
  });
}

class PostItem {
  final String id;
  final String authorName;
  final String promptTitle;
  final String discoveryText;
  final bool isSymbolPost;
  final String? symbolText;
  final Color cardColor;
  final double focusX;
  final double focusY;
  final String focusNote;
  int exclamationCount;
  int commentCount;
  bool isExclaimed;
  bool isCollected;
  final List comments;

  PostItem({
    required this.id,
    required this.authorName,
    required this.promptTitle,
    required this.discoveryText,
    this.isSymbolPost = false,
    this.symbolText,
    this.cardColor = AppColors.placeholderGray,
    this.focusX = 0.62,
    this.focusY = 0.36,
    this.focusNote = 'ここに目をつけて発想したよ！',
    required this.exclamationCount,
    required this.commentCount,
    this.isExclaimed = false,
    this.isCollected = false,
    List? comments,
  }) : comments = comments ??
            [
              const PostComment(
                id: 'c1',
                authorName: 'そら',
                text: '言われてみるとそこが花びらに見える！',
                timeLabel: '3分前',
              ),
              const PostComment(
                id: 'c2',
                authorName: 'はな',
                text: '視点がおもしろい〜！',
                timeLabel: '1分前',
              ),
            ];
}

class AppStore extends ChangeNotifier {
  final DiagnosisState diagnosis = DiagnosisState();

  final List everyoneAnswers = [
    AnswerItem(text: 'お団子みたい！', reason: 'お腹空いてるからかな', isExclaimed: false),
    AnswerItem(text: '逆立ちしてる人！', reason: 'なんとなく', isExclaimed: true),
    AnswerItem(text: 'ボウリングのピン！', reason: '倒れそうだから', isExclaimed: false),
    AnswerItem(text: 'しずくが落ちる瞬間！', reason: '下の丸が水たまりっぽい', isExclaimed: false),
  ];

  final List posts = [
    PostItem(
      id: '1',
      authorName: 'あなた',
      promptTitle: 'この形何に見える？',
      discoveryText: 'お花に見えた！',
      focusX: 0.65,
      focusY: 0.35,
      focusNote: '上の丸と下の縦線が花と茎みたいに見えた！',
      exclamationCount: 21,
      commentCount: 2,
      isExclaimed: true,
      isCollected: true,
    ),
    PostItem(
      id: '2',
      authorName: 'そら',
      promptTitle: 'この雲何に見える？',
      discoveryText: '空を泳ぐクジラに見えた！',
      cardColor: const Color(0xFFE2E8F0),
      focusX: 0.38,
      focusY: 0.52,
      focusNote: 'ふくらんだお腹のカーブがクジラっぽかった！',
      exclamationCount: 14,
      commentCount: 2,
      isExclaimed: false,
      isCollected: false,
    ),
  ];

  void updateNickname(String newName) {
    final trimmed = newName.trim();
    if (trimmed.isNotEmpty) {
      diagnosis.nickname = trimmed;
      notifyListeners();
    }
  }

  void toggleAnswerExclamation(int index) {
    final item = everyoneAnswers[index] as AnswerItem;
    item.isExclaimed = !item.isExclaimed;
    notifyListeners();
  }

  void togglePostExclamation(String id) {
    final idx = posts.indexWhere((p) => (p as PostItem).id == id);
    if (idx != -1) {
      final post = posts[idx] as PostItem;
      post.isExclaimed = !post.isExclaimed;
      post.exclamationCount += post.isExclaimed ? 1 : -1;
      post.isCollected = post.isExclaimed;
      notifyListeners();
    }
  }

  void addPost({
    required String promptTitle,
    required String discoveryText,
    bool isSymbolPost = false,
    String? symbolText,
    double focusX = 0.5,
    double focusY = 0.5,
  }) {
    posts.insert(
      0,
      PostItem(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        authorName: diagnosis.nickname,
        promptTitle: promptTitle,
        discoveryText: discoveryText,
        isSymbolPost: isSymbolPost,
        symbolText: symbolText,
        focusX: focusX,
        focusY: focusY,
        exclamationCount: 1,
        commentCount: 0,
        isExclaimed: true,
        isCollected: true,
        comments: [],
      ),
    );
    notifyListeners();
  }

  void addComment(String postId, String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    final idx = posts.indexWhere((p) => (p as PostItem).id == postId);
    if (idx != -1) {
      final post = posts[idx] as PostItem;
      post.comments.add(
        PostComment(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          authorName: diagnosis.nickname,
          text: trimmed,
        ),
      );
      post.commentCount = post.comments.length;
      notifyListeners();
    }
  }
}