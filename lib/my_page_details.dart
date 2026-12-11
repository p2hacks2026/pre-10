import 'package:flutter/material.dart';
import 'models.dart';
import 'post_photo.dart';

/// マイページから開く、自分の投稿の詳細画面
/// 最初に投稿カードが表示され、下にスクロールするとコメントが読める
class MyPostDetailScreen extends StatelessWidget {
  final AppStore store;
  final PostItem post;

  const MyPostDetailScreen({
    super.key,
    required this.store,
    required this.post,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false, // 左上の戻るボタンは出さない
        actions: [
          // 右上の閉じるボタン
          IconButton(
            tooltip: '閉じる',
            icon: const Icon(Icons.close, color: AppColors.textDark),
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: AnimatedBuilder(
        animation: store,
        builder: (context, _) {
          return LayoutBuilder(
            builder: (context, constraints) {
              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                children: [
                  // 画面の高さの88%をカードにして、下にコメントが少し見えるようにする
                  SizedBox(
                    height: constraints.maxHeight * 0.88,
                    child: _buildPostCard(context),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'コメント（${post.comments.length}）',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (post.comments.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Text(
                        'まだコメントはありません',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textMuted,
                        ),
                      ),
                    )
                  else
                    for (final comment in post.comments)
                      _buildComment(comment as PostComment),
                ],
              );
            },
          );
        },
      ),
    );
  }

  // 「削除しますか？」と確認してから削除する
  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text('削除しますか？'),
        content: const Text('削除した投稿は元に戻せません。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('キャンセル'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              '削除する',
              style: TextStyle(color: AppColors.accentRed),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final deleted = await store.deletePost(post.id);
    // 削除中に「×」で閉じていた場合は、何もしない
    if (deleted &&
        context.mounted &&
        (ModalRoute.of(context)?.isCurrent ?? false)) {
      Navigator.pop(context);
    }
  }

  Widget _buildPostCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x28000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // アイコン＋ユーザー名
          Row(
            children: [
              AuthorAvatar(url: post.authorAvatarUrl, radius: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  post.authorName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
              ),
              // 削除ボタン
              IconButton(
                tooltip: '削除',
                icon: const Icon(
                  Icons.delete_outline,
                  color: AppColors.accentRed,
                ),
                onPressed: () => _confirmDelete(context),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // 写真エリア（写真がない投稿は、お題を表示）
          Expanded(
            child: postSymbolOf(post) != null
                ? SymbolView(post: post)
                : postImageOf(post) != null
                ? StampedPhoto(post: post)
                : Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: post.cardColor,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Text(
                post.promptTitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textMuted,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          // 投稿の一言
          Text(
            post.discoveryText,
            style: const TextStyle(fontSize: 14, color: AppColors.textDark),
          ),
          if (post.focusNote != 'ここに目をつけて発想したよ！') ...[
            const SizedBox(height: 4),
            Text(
              '理由：${post.focusNote}',
              style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
          ],
          const SizedBox(height: 12),
          // 「！」の数とコメント数
          Row(
            children: [
              const CircleAvatar(
                radius: 15,
                backgroundColor: AppColors.accentRed,
                child: Text(
                  '!',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${post.exclamationCount}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 24),
              const Icon(Icons.chat_bubble_outline, size: 22),
              const SizedBox(width: 8),
              Text(
                '${post.comments.length}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildComment(PostComment comment) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderGray),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AuthorAvatar(
                url: comment.isMine ? store.avatarUrl : comment.authorAvatarUrl,
                radius: 12,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  comment.authorName,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                comment.timeLabel,
                style: const TextStyle(
                  fontSize: 10,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(comment.text, style: const TextStyle(fontSize: 13)),
        ],
      ),
    );
  }
}