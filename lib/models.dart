import 'package:flutter/material.dart';
import 'user_profile_service.dart';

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
  final int? createdAt; // 投稿した時刻（保存用）

  const PostComment({
    required this.id,
    required this.authorName,
    required this.text,
    this.timeLabel = 'たった今',
    this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'authorName': authorName,
        'text': text,
        'createdAt': createdAt,
      };

  factory PostComment.fromMap(Map<String, dynamic> map) {
    final createdAt = (map['createdAt'] as num?)?.toInt();
    return PostComment(
      id: map['id'] as String? ?? '',
      authorName: map['authorName'] as String? ?? '',
      text: map['text'] as String? ?? '',
      timeLabel: _timeLabel(createdAt),
      createdAt: createdAt,
    );
  }

  static String _timeLabel(int? createdAt) {
    if (createdAt == null) return '';
    final diff = DateTime.now()
        .difference(DateTime.fromMillisecondsSinceEpoch(createdAt));
    if (diff.inMinutes < 1) return 'たった今';
    if (diff.inHours < 1) return '${diff.inMinutes}分前';
    if (diff.inDays < 1) return '${diff.inHours}時間前';
    return '${diff.inDays}日前';
  }
}

class PostItem {
  final String id;
  String authorName;
  final String promptTitle;
  final String discoveryText;
  final Color cardColor;
  final double focusX;
  final double focusY;
  final String focusNote;
  int exclamationCount;
  int commentCount;
  bool isExclaimed;
  bool isCollected;
  final bool isMine;
  final List comments;

  PostItem({
    required this.id,
    required this.authorName,
    required this.promptTitle,
    required this.discoveryText,
    this.cardColor = AppColors.placeholderGray,
    this.focusX = 0.62,
    this.focusY = 0.36,
    this.focusNote = 'ここに目をつけて発想したよ！',
    required this.exclamationCount,
    required this.commentCount,
    this.isExclaimed = false,
    this.isCollected = false,
    this.isMine = false,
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

  late final UserProfileService _service = UserProfileService();

  /// 保存や読み込みに失敗したときの通知先（main.dart で設定）
  void Function(String message)? onSyncError;

  static const Duration _timeout = Duration(seconds: 10);

  /// ログイン後に呼ぶ。保存済みのデータを読み込み、
  /// 診断が済んでいれば true を返す。失敗した場合は例外を投げる。
  Future<bool> loadUserData() async {
    // 未ログイン（Appleボタン）の場合は読み込まず、診断へ進む
    if (!_service.isLoggedIn) return false;

    final data = await _service.fetchUserData().timeout(_timeout);

    // 前に読み込んだ自分の投稿は一度消す
    posts.removeWhere((p) => (p as PostItem).isMine);

    final nickname = (data?['nickname'] as String?)?.trim() ?? '';
    diagnosis.nickname = nickname.isEmpty ? 'あなた' : nickname;

    final saved = data?['diagnosis'];
    if (saved is Map) {
      diagnosis.position = IdeaPosition(
        x: (saved['x'] as num?)?.toDouble() ?? 0,
        y: (saved['y'] as num?)?.toDouble() ?? 0,
      );
      diagnosis.selectedColorIndex =
          (saved['q1ColorIndex'] as num?)?.toInt() ?? 0;
      diagnosis.q2Word = saved['q2'] as String? ?? '';
      diagnosis.q3Choice = saved['q3'] as String? ?? '';
      diagnosis.q4Choice = saved['q4'] as String? ?? '';
      diagnosis.q5Choice = saved['q5'] as String? ?? '';
      diagnosis.q6Text = saved['q6'] as String? ?? '';
      diagnosis.q7Text = saved['q7'] as String? ?? '';
    }

    final savedPosts = data?['posts'];
    if (savedPosts is Map) {
      // IDは投稿時刻なので、大きい順に並べると新しい順になる
      final ids = savedPosts.keys.cast<String>().toList()
        ..sort((a, b) => b.compareTo(a));
      posts.insertAll(0, [
        for (final id in ids)
          _postFromMap(id, Map<String, dynamic>.from(savedPosts[id] as Map)),
      ]);
    }

    _applyReactions(data);

    notifyListeners();
    return saved is Map;
  }

  // 保存しておいた「！」とコメントを、他の人の投稿に反映する
  void _applyReactions(Map<String, dynamic>? data) {
    final reactions = data?['reactions'];
    if (reactions is Map) {
      for (final item in posts) {
        final post = item as PostItem;
        final reaction = reactions[post.id];
        if (post.isMine || reaction is! Map) continue;

        final exclaimed = reaction['isExclaimed'] as bool?;
        if (exclaimed != null && exclaimed != post.isExclaimed) {
          post.isExclaimed = exclaimed;
          post.isCollected = exclaimed;
          post.exclamationCount += exclaimed ? 1 : -1;
        }

        for (final raw in (reaction['comments'] as List? ?? [])) {
          final comment =
              PostComment.fromMap(Map<String, dynamic>.from(raw as Map));
          final exists =
              post.comments.any((c) => (c as PostComment).id == comment.id);
          if (!exists) post.comments.add(comment);
        }
        post.commentCount = post.comments.length;
      }
    }

    final answerReactions = data?['answerReactions'];
    if (answerReactions is Map) {
      for (var i = 0; i < everyoneAnswers.length; i++) {
        final exclaimed = answerReactions['$i'] as bool?;
        if (exclaimed != null) {
          (everyoneAnswers[i] as AnswerItem).isExclaimed = exclaimed;
        }
      }
    }
  }

  // 自分の投稿は投稿ごと保存し、他の人の投稿は自分の反応だけを保存する
  Future<void> _saveChange(PostItem post) async {
    if (post.isMine) {
      await _savePost(post);
      return;
    }
    await _sync(
      () => _service.saveReaction(post.id, {
        'isExclaimed': post.isExclaimed,
        // createdAt があるのは、ユーザーが書いたコメントだけ
        'comments': [
          for (final c in post.comments.cast<PostComment>())
            if (c.createdAt != null) c.toMap(),
        ],
      }),
      '「！」やコメントを保存できませんでした',
    );
  }

  /// 診断結果を保存する
  Future<void> saveDiagnosis({
    required double x,
    required double y,
    required String typeTitle,
    required String summaryComment,
    required int? q1ColorIndex,
    required String? q2,
    required String? q3,
    required String? q4,
    required String q5,
    required String q6,
    required String q7,
  }) async {
    diagnosis.position = IdeaPosition(x: x, y: y);
    diagnosis.selectedColorIndex = q1ColorIndex ?? 0;
    diagnosis.q2Word = q2 ?? '';
    diagnosis.q3Choice = q3 ?? '';
    diagnosis.q4Choice = q4 ?? '';
    diagnosis.q5Choice = q5;
    diagnosis.q6Text = q6;
    diagnosis.q7Text = q7;
    notifyListeners();

    await _sync(
      () => _service.saveDiagnosis(
        nickname: diagnosis.nickname,
        diagnosis: {
          'x': x,
          'y': y,
          'typeTitle': typeTitle,
          'summaryComment': summaryComment,
          'q1ColorIndex': q1ColorIndex,
          'q2': q2,
          'q3': q3,
          'q4': q4,
          'q5': q5,
          'q6': q6,
          'q7': q7,
        },
      ),
      '診断結果を保存できませんでした',
    );
  }

  /// 自分の投稿を削除する。成功したら true
  Future<bool> deletePost(String id) async {
    final ok = await _sync(
      () => _service.deletePost(id),
      '投稿を削除できませんでした',
    );
    if (ok) {
      posts.removeWhere((p) => (p as PostItem).id == id);
      notifyListeners();
    }
    return ok;
  }

  Future<bool> _sync(Future<void> Function() action, String message) async {
    // 未ログインの場合は保存せず、アプリ内だけで反映する
    if (!_service.isLoggedIn) return true;

    try {
      await action().timeout(_timeout);
      return true;
    } catch (e) {
      debugPrint('$message: $e');
      onSyncError?.call(message);
      return false;
    }
  }

  Future<void> _savePost(PostItem post) async {
    await _sync(
      () => _service.savePost(post.id, {
        'promptTitle': post.promptTitle,
        'discoveryText': post.discoveryText,
        'focusX': post.focusX,
        'focusY': post.focusY,
        'focusNote': post.focusNote,
        'exclamationCount': post.exclamationCount,
        'isExclaimed': post.isExclaimed,
        'isCollected': post.isCollected,
        'comments': [
          for (final c in post.comments) (c as PostComment).toMap(),
        ],
      }),
      '投稿を保存できませんでした',
    );
  }

  PostItem _postFromMap(String id, Map<String, dynamic> map) {
    final comments = [
      for (final c in (map['comments'] as List? ?? []))
        PostComment.fromMap(Map<String, dynamic>.from(c as Map)),
    ];
    return PostItem(
      id: id,
      authorName: diagnosis.nickname,
      promptTitle: map['promptTitle'] as String? ?? '',
      discoveryText: map['discoveryText'] as String? ?? '',
      focusX: (map['focusX'] as num?)?.toDouble() ?? 0.5,
      focusY: (map['focusY'] as num?)?.toDouble() ?? 0.5,
      focusNote: map['focusNote'] as String? ?? 'ここに目をつけて発想したよ！',
      exclamationCount: (map['exclamationCount'] as num?)?.toInt() ?? 0,
      commentCount: comments.length,
      isExclaimed: map['isExclaimed'] as bool? ?? false,
      isCollected: map['isCollected'] as bool? ?? false,
      isMine: true,
      comments: comments,
    );
  }

  void updateNickname(String newName) {
    final trimmed = newName.trim();
    if (trimmed.isNotEmpty) {
      diagnosis.nickname = trimmed;
      for (final item in posts) {
        final post = item as PostItem;
        if (post.isMine) post.authorName = trimmed;
      }
      notifyListeners();
    }
  }

  void toggleAnswerExclamation(int index) {
    final item = everyoneAnswers[index] as AnswerItem;
    item.isExclaimed = !item.isExclaimed;
    notifyListeners();
    _sync(
      () => _service.saveAnswerReaction(index, item.isExclaimed),
      '「！」を保存できませんでした',
    );
  }

  void togglePostExclamation(String id) {
    final idx = posts.indexWhere((p) => (p as PostItem).id == id);
    if (idx != -1) {
      final post = posts[idx] as PostItem;
      post.isExclaimed = !post.isExclaimed;
      post.exclamationCount += post.isExclaimed ? 1 : -1;
      post.isCollected = post.isExclaimed;
      notifyListeners();
      _saveChange(post);
    }
  }

  Future<void> addPost({
    required String promptTitle,
    required String discoveryText,
    double focusX = 0.5,
    double focusY = 0.5,
    String focusNote = 'ここに目をつけて発想したよ！',
  }) async {
    final post = PostItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      authorName: diagnosis.nickname,
      promptTitle: promptTitle,
      discoveryText: discoveryText,
      focusX: focusX,
      focusY: focusY,
      focusNote: focusNote,
      exclamationCount: 1,
      commentCount: 0,
      isExclaimed: true,
      isCollected: true,
      isMine: true,
      comments: [],
    );
    posts.insert(0, post);
    notifyListeners();
    await _savePost(post);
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
          createdAt: DateTime.now().millisecondsSinceEpoch,
        ),
      );
      post.commentCount = post.comments.length;
      notifyListeners();
      _saveChange(post);
    }
  }
}
