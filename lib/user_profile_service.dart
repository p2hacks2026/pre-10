import 'dart:async';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'idea_position.dart';

/// プロフィール全体を表すモデルクラス
class UserProfile {
  const UserProfile({
    required this.uid,
    required this.nickname,
    this.avatarUrl,
  });

  final String uid;
  final String nickname;
  final String? avatarUrl;

  /// Firestore のドキュメントデータから UserProfile を生成する
  factory UserProfile.fromMap(String uid, Map<String, dynamic> data) {
    return UserProfile(
      uid: uid,
      nickname: (data['nickname'] as String?)?.trim() ?? '',
      avatarUrl: data['avatarUrl'] as String?,
    );
  }

  /// Firestore 保存用の Map に変換する
  Map<String, dynamic> toMap({bool includeTimestamp = false}) {
    final map = <String, dynamic>{
      'nickname': nickname.trim(),
      if (avatarUrl != null) 'avatarUrl': avatarUrl,
    };

    if (includeTimestamp) {
      map['updatedAt'] = FieldValue.serverTimestamp();
    }

    return map;
  }

  /// 一部だけ書き換えた新しいインスタンスを作る
  UserProfile copyWith({
    String? nickname,
    String? avatarUrl,
  }) {
    return UserProfile(
      uid: uid,
      nickname: nickname ?? this.nickname,
      avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }
}

/// ログイン中ユーザーのプロフィール（ニックネーム・プロフィール画像）を
/// Cloud Firestore と Firebase Storage に保存・取得するサービスクラス
class UserProfileService {
  UserProfileService({
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _storage = storage ?? FirebaseStorage.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;
  final FirebaseAuth _auth;

  // 現在ログイン中のユーザーID（未ログイン時は null）
  String? get _uid => _auth.currentUser?.uid;

  /// Firestore から保存済みのプロフィール情報を取得する
  Future<UserProfile?> fetchProfile() async {
    final uid = _uid;
    if (uid == null) return null;

    // users/{uid} ドキュメントを読み込む
    final doc = await _firestore.collection('users').doc(uid).get();
    final data = doc.data();
    if (!doc.exists || data == null) return null;

    return UserProfile.fromMap(uid, data);
  }

  /// ニックネーム（および任意でプロフィール画像URL）を Firestore に保存する
  Future<void> saveProfile({
    required String nickname,
    String? avatarUrl,
  }) async {
    final uid = _uid;
    if (uid == null) return;

    final data = <String, dynamic>{
      'nickname': nickname.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    };

    // 画像URLが渡された場合のみ更新対象に含める
    if (avatarUrl != null) {
      data['avatarUrl'] = avatarUrl;
    }

    // merge: true にすることで既存フィールドを消さずに更新する
    await _firestore
        .collection('users')
        .doc(uid)
        .set(data, SetOptions(merge: true));
  }

  bool get isLoggedIn => _uid != null;
  String? get currentUid => _uid;

  CollectionReference<Map<String, dynamic>> get _positions =>
      _firestore.collection('publicPositions');

  // Read the current private result inside the transaction so that an older
  // login cannot overwrite a newer diagnosis from another device.
  Future<void> syncMyPosition() async {
    final user = _userDoc;
    final target = _positions.doc(user.id);
    await _firestore.runTransaction<void>((tx) async {
      final data = (await tx.get(user)).data();
      final point = IdeaPosition.read(data?['diagnosis']);
      if (point == null) return;
      final previous = IdeaPosition.read((await tx.get(target)).data());
      if (previous?.x != point.x || previous?.y != point.y) {
        tx.set(target, point.toMap());
      }
    });
  }

  Future<Map<String, IdeaPosition>> fetchPositions(Set<String> ids) async {
    final result = <String, IdeaPosition>{};
    await Future.wait(ids.map((id) async {
      final doc = await _positions.doc(id).get(
        const GetOptions(source: Source.server),
      );
      final position = IdeaPosition.read(doc.data());
      if (position != null) result[id] = position;
    }));
    return result;
  }

  // users/{uid} ドキュメント（未ログイン時はエラー）
  DocumentReference<Map<String, dynamic>> get _userDoc {
    final uid = _uid;
    if (uid == null) throw StateError('ログインしていません');
    return _firestore.collection('users').doc(uid);
  }

  /// ニックネーム・診断結果・投稿をまとめて読み込む（未保存なら null）
  Future<Map<String, dynamic>?> fetchUserData() async {
    final doc = await _userDoc.get();
    return doc.data();
  }

  /// ニックネームと診断結果を保存する
  Future<void> saveDiagnosis({
    required String nickname,
    required Map<String, dynamic> diagnosis,
  }) {
    return _userDoc.set({
      'nickname': nickname.trim(),
      'diagnosis': diagnosis,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// 投稿を1件保存する（同じIDなら上書き）
  Future<void> savePost(String postId, Map<String, dynamic> post) {
    return _userDoc.set({
      'posts': {postId: post},
    }, SetOptions(merge: true));
  }

  /// 投稿を1件削除する
  Future<void> deletePost(String postId) {
    return _userDoc.update({
      FieldPath(['posts', postId]): FieldValue.delete(),
    });
  }

  /// 他の人の投稿につけた「！」と、自分が書いたコメントを保存する
  Future<void> saveReaction(String postId, Map<String, dynamic> reaction) {
    return _userDoc.set({
      'reactions': {postId: reaction},
    }, SetOptions(merge: true));
  }

  /// 「みんなの回答」につけた「！」を保存する
  Future<void> saveAnswerReaction(int index, bool isExclaimed) {
    return _userDoc.set({
      'answerReactions': {'$index': isExclaimed},
    }, SetOptions(merge: true));
  }

  // 全員が見られる投稿の保存場所
  CollectionReference<Map<String, dynamic>> get _sharedPosts =>
      _firestore.collection('posts');

  /// 自分の投稿を、みんなに公開する（同じIDなら上書き）
  Future<void> publishPost(String postId, Map<String, dynamic> post) async {
    final uid = _uid;
    if (uid == null) return;
    await _sharedPosts.doc(postId).set({
      ...post,
      'authorId': uid,
      'createdAt': int.tryParse(postId) ?? 0, // IDは投稿時刻
    }, SetOptions(merge: true));
  }

  /// 公開した投稿を取り下げる
  Future<void> unpublishPost(String postId) =>
      _sharedPosts.doc(postId).delete();

  /// 他の人の投稿を新しい順に読み込む（キーは投稿ID）
  Future<Map<String, Map<String, dynamic>>> fetchOthersPosts() async {
    final uid = _uid;
    if (uid == null) return {};
    final snapshot =
        await _sharedPosts.orderBy('createdAt', descending: true).limit(50).get();
    return {
      for (final doc in snapshot.docs)
        if (doc.data()['authorId'] != uid) doc.id: doc.data(),
    };
  }

  // 投稿ごとのコメント置き場（全員が読める）
  CollectionReference<Map<String, dynamic>> _comments(String postId) =>
      _sharedPosts.doc(postId).collection('comments');

  /// コメントを1件追加する
  Future<void> addSharedComment(
    String postId,
    String commentId,
    Map<String, dynamic> comment,
  ) async {
    final uid = _uid;
    if (uid == null) return;
    await _comments(postId).doc(commentId).set({...comment, 'authorId': uid});
  }

  /// 投稿のコメントを古い順に読み込む
  Future<List<Map<String, dynamic>>> fetchComments(String postId) async {
    final uid = _uid;
    if (uid == null) return [];
    final snapshot = await _comments(postId).orderBy('createdAt').get();
    return [
      for (final doc in snapshot.docs)
        {...doc.data(), 'id': doc.id, 'isMine': doc.data()['authorId'] == uid},
    ];
  }

  // 投稿ごとの「！」置き場（つけた人のIDが、そのままドキュメントのID）
  CollectionReference<Map<String, dynamic>> _reactions(String postId) =>
      _sharedPosts.doc(postId).collection('reactions');

  /// 投稿に「！」をつけた人のID一覧
  Future<Set<String>> fetchReactorIds(String postId) async {
    if (_uid == null) return {};
    // 手元の古いデータではなく、必ずサーバーの最新を読む
    final snapshot =
        await _reactions(postId).get(const GetOptions(source: Source.server));
    return {for (final doc in snapshot.docs) doc.id};
  }

  /// 「！」をつけた人のID一覧を、変わるたびに受け取る
  Stream<Set<String>> watchReactorIds(String postId) => _reactions(postId)
      .snapshots()
      .map((snapshot) => {for (final doc in snapshot.docs) doc.id});

  /// コメント一覧を、変わるたびに受け取る（古い順）
  Stream<List<Map<String, dynamic>>> watchComments(String postId) {
    final uid = _uid;
    return _comments(postId).orderBy('createdAt').snapshots().map(
          (snapshot) => [
            for (final doc in snapshot.docs)
              {
                ...doc.data(),
                'id': doc.id,
                'isMine': doc.data()['authorId'] == uid,
              },
          ],
        );
  }

  /// 自分の「！」をつける・外す
  Future<void> setSharedReaction(String postId, bool on) async {
    final uid = _uid;
    if (uid == null) return;
    final ref = _reactions(postId).doc(uid);
    if (on) {
      await ref.set({'createdAt': DateTime.now().millisecondsSinceEpoch});
    } else {
      await ref.delete();
    }
  }

  // 投稿写真の保存場所
  Reference _postImageRef(String uid, String postId) =>
      _storage.ref().child('users/$uid/posts/$postId.jpg');

  /// 投稿写真を Storage にアップロードし、URL を返す
  Future<String?> uploadPostImage(String postId, Uint8List bytes) async {
    final uid = _uid;
    if (uid == null) return null;

    final ref = _postImageRef(uid, postId);
    await ref.putData(bytes, SettableMetadata(contentType: 'image/jpeg'));
    return ref.getDownloadURL();
  }

  /// 投稿写真を削除する
  Future<void> deletePostImage(String postId) async {
    final uid = _uid;
    if (uid == null) return;
    await _postImageRef(uid, postId).delete();
  }

  /// 画像のバイト列（Web / モバイル共通）を Storage にアップロードし、URL を返す
  Future<String?> uploadAvatarBytes(Uint8List bytes) async {
    final uid = _uid;
    if (uid == null) return null;

    // ユーザーごとの画像パスに保存
    final ref = _storage.ref().child('users/$uid/avatar.jpg');
    await ref.putData(
      bytes,
      SettableMetadata(contentType: 'image/jpeg'),
    );

    // 画面表示用にダウンロードURLを取得して返す
    return ref.getDownloadURL();
  }
}
