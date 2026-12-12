import 'dart:async';
import 'dart:typed_data';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'user_profile_service.dart';
import 'idea_type.dart';
import 'idea_position.dart';
export 'idea_position.dart';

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
  final bool isMine; // 自分が書いたコメントか
  final String? authorAvatarUrl; // 書いた人のアイコン画像

  const PostComment({
    required this.id,
    required this.authorName,
    required this.text,
    this.timeLabel = 'たった今',
    this.createdAt,
    this.isMine = true,
    this.authorAvatarUrl,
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
      // 個人データに保存したコメントには isMine がなく、すべて自分のもの
      isMine: map['isMine'] as bool? ?? true,
      authorAvatarUrl: map['authorAvatarUrl'] as String?,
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
  String? authorAvatarUrl; // 投稿者のアイコン画像
  final String promptTitle;
  final String discoveryText;
  final bool isSymbolPost;
  final String? symbolText;
  String? imageUrl; // 保存した写真のURL
  final Uint8List? imageBytes; // 投稿した直後に表示するための写真データ
  final double imageAspect; // 写真の横÷縦
  final Color cardColor;
  final double focusX;
  final double focusY;
  final String focusNote;

  // 写真に「！」を置いて投稿したか（置かなかった投稿は、ちょうど中央0.5・0.5で保存されている）
  bool get hasFocusMark =>
      focusX >= 0 && focusY >= 0 && !(focusX == 0.5 && focusY == 0.5);
  int exclamationCount; // 投稿者自身がつけた分（自分の投稿は、自分の「！」の数）
  int reactionCount = 0; // 他の人がつけた「！」の数（みんなで共有）

  /// 画面に出す「！」の合計
  int get totalExclamations => exclamationCount + reactionCount;
  int commentCount;
  bool isExclaimed;
  bool isCollected;
  final bool isMine;
  final String? authorId;
  final List comments;

  PostItem({
    this.authorId,
    required this.id,
    required this.authorName,
    this.authorAvatarUrl,
    required this.promptTitle,
    required this.discoveryText,
    this.isSymbolPost = false,
    this.symbolText,
    this.imageUrl,
    this.imageBytes,
    this.imageAspect = 1,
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

  /// 自分のアイコン画像
  String? avatarUrl;

  /// 診断の最後の回答から作る投稿のお題（diagnosis_flow.dart と同じ文字列）
  static const String firstPostTitle = '「！」この形、何に見える？';

  /// 「みんなの回答」に出す投稿
  List<PostItem> get firstAnswers => posts
      .cast<PostItem>()
      .where((p) => p.promptTitle == firstPostTitle)
      .toList();

  final List posts = [];
  IdeaType? _viewerType;
  bool get hasDiagnosis => _viewerType != null;
  Map<String, IdeaPosition> _positions = {};
  int _refreshId = 0;
  bool loadingPositions = false;
  String? positionError;
  bool get missingPositions => posts.cast<PostItem>().any(
    (post) => !post.isMine && !_positions.containsKey(post.authorId),
  );

  Future<void> _syncPosition() async {
    if (!_service.isLoggedIn || !hasDiagnosis) return;
    await _sync(_service.syncMyPosition, '発想マップの座標を共有できませんでした');
  }

  List<PostItem> get distantPosts {
    if (!hasDiagnosis) return [];
    final viewer = diagnosis.position;
    if (!viewer.x.isFinite || !viewer.y.isFinite) return [];
    final ranked = <({PostItem post, double score, int order})>[];
    for (final post in posts.cast<PostItem>()) {
      if (post.isMine || post.authorId == null) continue;
      final other = _positions[post.authorId];
      if (other == null || !other.x.isFinite || !other.y.isFinite) continue;
      if (IdeaType.fromPosition(other.x, other.y) == _viewerType) continue;
      final dx = other.x + viewer.x;
      final dy = other.y + viewer.y;
      // At the origin there is no opposite direction. Keep feed order.
      final score = viewer.x == 0 && viewer.y == 0 ? 0.0 : dx * dx + dy * dy;
      ranked.add((post: post, score: score.toDouble(), order: ranked.length));
    }
    ranked.sort((a, b) {
      final cmp = a.score.compareTo(b.score);
      return cmp == 0 ? a.order.compareTo(b.order) : cmp;
    });
    return [for (final item in ranked) item.post];
  }

  late final UserProfileService _service = UserProfileService();

  /// 保存や読み込みに失敗したときの通知先（main.dart で設定）
  void Function(String message)? onSyncError;

  static const Duration _timeout = Duration(seconds: 10);

  /// ログイン後に呼ぶ。保存済みのデータを読み込み、
  /// 診断が済んでいれば true を返す。失敗した場合は例外を投げる。
  Future<bool> loadUserData() async {
    _stopWatching();
    _refreshId++;
    _positions = {};
    loadingPositions = false;
    positionError = null;
    _viewerType = null;
    // 未ログイン（Appleボタン）の場合は読み込まず、診断へ進む
    if (!_service.isLoggedIn) return false;

    final data = await _service.fetchUserData().timeout(_timeout);

    // 前に読み込んだ投稿は一度消す
    posts.clear();

    final nickname = (data?['nickname'] as String?)?.trim() ?? '';
    diagnosis.nickname = nickname.isEmpty ? 'あなた' : nickname;

    avatarUrl = data?['avatarUrl'] as String?;

    final saved = data?['diagnosis'];
    final position = IdeaPosition.read(saved);
    if (saved is Map && position != null) {
      _viewerType = IdeaType.fromPosition(position.x, position.y);
      diagnosis.position = position;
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

    if (hasDiagnosis) _syncPosition();
    await _loadOthersPosts();
    _applyReactions(data);

    notifyListeners();
    // まだ公開していない自分の投稿も公開する（完了は待たない）
    _publishMyPosts();
    _watchPosts();
    return _viewerType != null;
  }

  // 他の人の投稿を読み込んで、新しい順に並べる。
  // 失敗しても、自分の投稿は使えるようにする
  Future<void> _loadOthersPosts() async {
    try {
      final others = await _service.fetchOthersPosts().timeout(_timeout);
      for (final entry in others.entries) {
        posts.add(_postFromMap(entry.key, entry.value, isMine: false));
      }
      posts.sort((a, b) => (b as PostItem).id.compareTo((a as PostItem).id));
    } catch (e) {
      debugPrint('みんなの投稿を読み込めませんでした: $e');
      onSyncError?.call('みんなの投稿を読み込めませんでした');
    }
  }

  /// 他の人の投稿を読み直す（自分がつけた「！」とコメントは残す）
  Future<void> refreshOthersPosts({bool difference = false}) async {
    if (!_service.isLoggedIn) return;
    // 「！」とコメントの数は、投稿の読み込みを待たずに、先に最新にする
    _refreshCounts();
    final request = ++_refreshId;
    final uid = _service.currentUid;
    bool current() => request == _refreshId && uid == _service.currentUid;
    loadingPositions = difference;
    positionError = null;
    _positions = {};
    notifyListeners();
    try {
      final others = await _service.fetchOthersPosts().timeout(_timeout);
      if (!current()) return;
      final old = {
        for (final p in posts.cast<PostItem>())
          if (!p.isMine) p.id: p,
      };
      posts.removeWhere((p) => !(p as PostItem).isMine);
      for (final entry in others.entries) {
        final post = _postFromMap(entry.key, entry.value, isMine: false);
        final before = old[entry.key];
        if (before != null) {
          post.isExclaimed = before.isExclaimed;
          post.isCollected = before.isCollected;
          post.reactionCount = before.reactionCount;
          post.comments.addAll(before.comments);
          post.commentCount = post.comments.length;
        }
        posts.add(post);
      }
      posts.sort((a, b) => (b as PostItem).id.compareTo((a as PostItem).id));
      notifyListeners();
      _watchPosts();
      _refreshCounts();
      if (difference && hasDiagnosis) {
        final ids = posts.cast<PostItem>().where((p) => !p.isMine)
            .map((p) => p.authorId).whereType<String>().toSet();
        final points = await _service.fetchPositions(ids).timeout(_timeout);
        if (current()) _positions = points;
      }
    } catch (e) {
      debugPrint('みんなの投稿を更新できませんでした: $e');
      if (current() && difference) {
        positionError = '投稿か座標を取得できませんでした。もう一度「ちがい」を押してね';
      }
    } finally {
      if (current()) {
        loadingPositions = false;
        notifyListeners();
      }
    }
  }

  /// 投稿についたみんなのコメントを読み込む
  Future<void> loadComments(String postId) async {
    if (!_service.isLoggedIn) return;
    try {
      final shared = await _service.fetchComments(postId).timeout(_timeout);
      _applySharedComments(postId, shared);
    } catch (e) {
      debugPrint('コメントを読み込めませんでした: $e');
    }
  }

  void _applySharedComments(String postId, List<Map<String, dynamic>> shared) {
    final idx = posts.indexWhere((p) => (p as PostItem).id == postId);
    if (idx == -1 || shared.isEmpty) return;
    final post = posts[idx] as PostItem;

    // 手元のコメントと合わせて、古い順に並べる（同じIDは1件にする）
    final merged = {
      for (final c in post.comments.cast<PostComment>()) c.id: c,
      for (final map in shared) map['id'] as String: PostComment.fromMap(map),
    }.values.toList()
      ..sort((a, b) => (a.createdAt ?? 0).compareTo(b.createdAt ?? 0));
    post.comments
      ..clear()
      ..addAll(merged);
    post.commentCount = post.comments.length;
    notifyListeners();
  }

  /// 画面にある投稿の「！」とコメントの数を、サーバーの最新に合わせる
  Future<void> _refreshCounts() async {
    await Future.wait([
      for (final post in posts.cast<PostItem>().toList()) ...[
        loadComments(post.id),
        loadReactions(post.id),
      ],
    ]);
  }

  // 投稿ごとの「！」とコメントを、変わった瞬間に受け取る（リアルタイム）
  final Map<String, List<StreamSubscription<dynamic>>> _watchers = {};

  void _stopWatching() {
    for (final subs in _watchers.values) {
      for (final sub in subs) {
        sub.cancel();
      }
    }
    _watchers.clear();
  }

  /// 画面にある投稿の「！」とコメントの変化を、受け取り続ける。
  /// 投稿が増えたとき・減ったときに呼ぶと、受け取る対象が入れ替わる
  void _watchPosts() {
    if (!_service.isLoggedIn) return;
    final ids = {for (final p in posts.cast<PostItem>()) p.id};

    for (final id in _watchers.keys.toList()) {
      if (ids.contains(id)) continue;
      for (final sub in _watchers.remove(id)!) {
        sub.cancel();
      }
    }

    for (final id in ids) {
      if (_watchers.containsKey(id)) continue;
      _watchers[id] = [
        _service.watchReactorIds(id).listen(
          (reactors) => _applyReactors(id, reactors),
          onError: (Object e) => debugPrint('「！」の数を受け取れませんでした: $e'),
        ),
        _service.watchComments(id).listen(
          (shared) => _applySharedComments(id, shared),
          onError: (Object e) => debugPrint('コメントを受け取れませんでした: $e'),
        ),
      ];
    }
  }

  /// 投稿についた、みんなの「！」の数を読み込む
  Future<void> loadReactions(String postId) async {
    if (!_service.isLoggedIn) return;
    try {
      final ids = await _service.fetchReactorIds(postId).timeout(_timeout);
      _applyReactors(postId, ids);
    } catch (e) {
      debugPrint('「！」の数を読み込めませんでした: $e');
    }
  }

  void _applyReactors(String postId, Set<String> ids) {
    final idx = posts.indexWhere((p) => (p as PostItem).id == postId);
    if (idx == -1) return;
    final post = posts[idx] as PostItem;

    var count = ids.length;
    if (!post.isMine) {
      final myUid = _service.currentUid;
      final hasMine = myUid != null && ids.contains(myUid);
      if (post.isExclaimed && !hasMine) {
        // 以前につけた「！」を、みんなの数にも反映する
        count += 1;
        _shareReaction(post.id, true);
      } else if (!post.isExclaimed && hasMine) {
        count -= 1;
      }
    }
    post.reactionCount = count < 0 ? 0 : count;
    notifyListeners();
  }

  // 自分の「！」を、みんなに見える形で保存する（失敗しても画面には出さない）
  Future<void> _shareReaction(String postId, bool on) async {
    try {
      await _service.setSharedReaction(postId, on).timeout(_timeout);
    } catch (e) {
      debugPrint('「！」を共有できませんでした: $e');
    }
  }

  // 他の人に見せる内容（自分の反応やコメントは含めない）
  Map<String, dynamic> _sharedData(PostItem post) => {
        'authorName': post.authorName,
        'authorAvatarUrl': post.authorAvatarUrl,
        'promptTitle': post.promptTitle,
        'discoveryText': post.discoveryText,
        'isSymbolPost': post.isSymbolPost,
        'symbolText': post.symbolText,
        'imageUrl': post.imageUrl,
        'imageAspect': post.imageAspect,
        'focusX': post.focusX,
        'focusY': post.focusY,
        'focusNote': post.focusNote,
        'exclamationCount': post.exclamationCount,
      };

  // 公開に失敗しても自分の投稿は保存済み。次のログイン時にもう一度公開する
  Future<void> _publish(PostItem post) async {
    if (!_service.isLoggedIn) return;
    try {
      await _service
          .publishPost(post.id, _sharedData(post))
          .timeout(_timeout);
    } catch (e) {
      debugPrint('投稿を公開できませんでした: $e');
    }
  }

  Future<void> _publishMyPosts() async {
    for (final post in posts.cast<PostItem>().where((p) => p.isMine).toList()) {
      await _publish(post);
    }
  }

  Future<void> _unpublish(String id) async {
    try {
      await _service.unpublishPost(id);
    } on FirebaseException catch (e) {
      // 権限の設定前は公開もできていないので、そのまま削除を進める
      if (e.code != 'permission-denied') rethrow;
    }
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
            if (c.createdAt != null && c.isMine) c.toMap(),
        ],
      }),
      '「！」やコメントを保存できませんでした',
    );
  }

  /// 診断結果を保存する
  Future<void> saveDiagnosis({
    required double x,
    required double y,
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
    _viewerType = IdeaType.fromPosition(x, y);
    diagnosis.selectedColorIndex = q1ColorIndex ?? 0;
    diagnosis.q2Word = q2 ?? '';
    diagnosis.q3Choice = q3 ?? '';
    diagnosis.q4Choice = q4 ?? '';
    diagnosis.q5Choice = q5;
    diagnosis.q6Text = q6;
    diagnosis.q7Text = q7;
    notifyListeners();

    final saved = await _sync(
      () => _service.saveDiagnosis(
        nickname: diagnosis.nickname,
        diagnosis: {
          'type': _viewerType!.name,
          'x': x,
          'y': y,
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
    if (saved) await _syncPosition();
  }

  /// 自分の投稿を削除する。成功したら true
  Future<bool> deletePost(String id) async {
    final ok = await _sync(
      () async {
        await _unpublish(id);
        await _service.deletePost(id);
      },
      '投稿を削除できませんでした',
    );
    if (ok) {
      final hadImage = posts
          .cast<PostItem>()
          .any((p) => p.id == id && p.imageUrl != null);
      posts.removeWhere((p) => (p as PostItem).id == id);
      notifyListeners();
      _watchPosts();
      if (hadImage) _deleteImage(id);
    }
    return ok;
  }

  // 写真の削除に失敗しても投稿は消えているので、記録だけ残す
  Future<void> _deleteImage(String id) async {
    try {
      await _service.deletePostImage(id).timeout(_timeout);
    } catch (e) {
      debugPrint('写真を削除できませんでした: $e');
    }
  }

  // 写真をアップロードして、URLを投稿に持たせる
  Future<void> _uploadImage(PostItem post) async {
    if (!_service.isLoggedIn || post.imageBytes == null) return;
    try {
      post.imageUrl = await _service
          .uploadPostImage(post.id, post.imageBytes!)
          .timeout(const Duration(seconds: 30));
    } catch (e) {
      debugPrint('写真を保存できませんでした: $e');
      onSyncError?.call('写真を保存できませんでした');
    }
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
    final ok = await _sync(
      () => _service.savePost(post.id, {
        'promptTitle': post.promptTitle,
        'discoveryText': post.discoveryText,
        'isSymbolPost': post.isSymbolPost,
        'symbolText': post.symbolText,
        'imageUrl': post.imageUrl,
        'imageAspect': post.imageAspect,
        'focusX': post.focusX,
        'focusY': post.focusY,
        'focusNote': post.focusNote,
        'exclamationCount': post.exclamationCount,
        'isExclaimed': post.isExclaimed,
        'isCollected': post.isCollected,
        'comments': [
          for (final c in post.comments.cast<PostComment>())
            if (c.isMine) c.toMap(),
        ],
      }),
      '投稿を保存できませんでした',
    );
    if (ok) await _publish(post);
  }

  String? _readAuthorId(Object? value) {
    if (value is! String || value.isEmpty || value.contains('/')) return null;
    return value;
  }

  PostItem _postFromMap(
    String id,
    Map<String, dynamic> map, {
    bool isMine = true,
  }) {
    final comments = [
      for (final c in (map['comments'] as List? ?? []))
        PostComment.fromMap(Map<String, dynamic>.from(c as Map)),
    ];
    return PostItem(
      authorId: isMine ? null : _readAuthorId(map['authorId']),
      id: id,
      authorName:
          isMine ? diagnosis.nickname : map['authorName'] as String? ?? '',
      authorAvatarUrl:
          isMine ? avatarUrl : map['authorAvatarUrl'] as String?,
      promptTitle: map['promptTitle'] as String? ?? '',
      discoveryText: map['discoveryText'] as String? ?? '',
      isSymbolPost: map['isSymbolPost'] as bool? ?? false,
      symbolText: map['symbolText'] as String?,
      imageUrl: map['imageUrl'] as String?,
      imageAspect: (map['imageAspect'] as num?)?.toDouble() ?? 1,
      focusX: (map['focusX'] as num?)?.toDouble() ?? 0.5,
      focusY: (map['focusY'] as num?)?.toDouble() ?? 0.5,
      focusNote: map['focusNote'] as String? ?? 'ここに目をつけて発想したよ！',
      exclamationCount: (map['exclamationCount'] as num?)?.toInt() ?? 0,
      commentCount: comments.length,
      isExclaimed: map['isExclaimed'] as bool? ?? false,
      isCollected: map['isCollected'] as bool? ?? false,
      isMine: isMine,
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
      _publishMyPosts();
    }
  }

  /// アイコン画像を変えたら、自分の投稿にも反映する
  void updateAvatar(String? url) {
    avatarUrl = url;
    for (final post in posts.cast<PostItem>()) {
      if (post.isMine) post.authorAvatarUrl = url;
    }
    notifyListeners();
    _publishMyPosts();
  }

  void togglePostExclamation(String id) {
    final idx = posts.indexWhere((p) => (p as PostItem).id == id);
    if (idx != -1) {
      final post = posts[idx] as PostItem;
      post.isExclaimed = !post.isExclaimed;
      post.isCollected = post.isExclaimed;
      if (post.isMine) {
        post.exclamationCount += post.isExclaimed ? 1 : -1;
      } else {
        // 他の人の投稿への「！」は、みんなの数として共有する
        post.reactionCount += post.isExclaimed ? 1 : -1;
        if (post.reactionCount < 0) post.reactionCount = 0;
        final on = post.isExclaimed;
        _sync(
          () => _service.setSharedReaction(post.id, on),
          '「！」をみんなに共有できませんでした',
        );
      }
      notifyListeners();
      _saveChange(post);
    }
  }

  Future<void> addPost({
    required String promptTitle,
    required String discoveryText,
    bool isSymbolPost = false,
    String? symbolText,
    double focusX = 0.5,
    double focusY = 0.5,
    String focusNote = 'ここに目をつけて発想したよ！',
    Uint8List? imageBytes,
    double imageAspect = 1,
  }) async {
    final post = PostItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      authorName: diagnosis.nickname,
      authorAvatarUrl: avatarUrl,
      promptTitle: promptTitle,
      discoveryText: discoveryText,
      isSymbolPost: isSymbolPost,
      symbolText: symbolText,
      imageBytes: imageBytes,
      imageAspect: imageAspect,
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
    _watchPosts();
    await _uploadImage(post);
    // アップロード中に削除された場合は、保存しない
    if (!posts.contains(post)) {
      if (post.imageUrl != null) await _deleteImage(post.id);
      return;
    }
    await _savePost(post);
  }

  void addComment(String postId, String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    final idx = posts.indexWhere((p) => (p as PostItem).id == postId);
    if (idx != -1) {
      final post = posts[idx] as PostItem;
      final now = DateTime.now().millisecondsSinceEpoch;
      final comment = PostComment(
        id: now.toString(),
        authorName: diagnosis.nickname,
        // 保存先のルールに合わせて500文字まで
        text: trimmed.length > 500 ? trimmed.substring(0, 500) : trimmed,
        createdAt: now,
        authorAvatarUrl: avatarUrl,
      );
      post.comments.add(comment);
      post.commentCount = post.comments.length;
      notifyListeners();
      _sync(
        () => _service.addSharedComment(post.id, comment.id, {
          'authorName': comment.authorName,
          'authorAvatarUrl': comment.authorAvatarUrl,
          'text': comment.text,
          'createdAt': comment.createdAt,
        }),
        'コメントを送れませんでした',
      );
      _saveChange(post);
    }
  }
}
