import 'package:flutter/material.dart';
import 'models.dart';

class PostDetailSheet extends StatefulWidget {
  final AppStore store;
  final String postId;

  const PostDetailSheet({
    super.key,
    required this.store,
    required this.postId,
  });

  @override
  State<PostDetailSheet> createState() => _PostDetailSheetState();
}

class _PostDetailSheetState extends State<PostDetailSheet> {
  final TextEditingController _commentController = TextEditingController();

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  void _sendComment() {
    widget.store.addComment(widget.postId, _commentController.text);
    _commentController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.store,
      builder: (context, _) {
        final myPosts =
            widget.store.posts.cast<PostItem>().where((p) => p.isMine).toList();
        PostItem post = widget.store.posts.first as PostItem;
        for (final item in widget.store.posts) {
          final p = item as PostItem;
          if (p.id == widget.postId) {
            post = p;
            break;
          }
        }

        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.close, color: AppColors.textDark),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              '${post.authorName} さんの発見',
              style: const TextStyle(
                color: AppColors.textDark,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
            centerTitle: true,
          ),
          body: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.center_focus_strong,
                          size: 16,
                          color: AppColors.accentRed,
                        ),
                        SizedBox(width: 6),
                        Text(
                          '投稿者が目をつけた場所',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        const double boxHeight = 230;
                        final double markerLeft =
                            (constraints.maxWidth * post.focusX.clamp(0.1, 0.9)) -
                                22;
                        final double markerTop =
                            (boxHeight * post.focusY.clamp(0.1, 0.9)) - 22;

                        return Container(
                          height: boxHeight,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: post.cardColor,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.borderGray),
                          ),
                          child: Stack(
                            children: [
                              Center(
                                child: Text(
                                  post.promptTitle,
                                  style: const TextStyle(
                                    color: AppColors.textMuted,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Positioned(
                                left: markerLeft,
                                top: markerTop,
                                child: Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.accentRed.withAlpha(35),
                                    border: Border.all(
                                      color: AppColors.accentRed,
                                      width: 2.5,
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: const CircleAvatar(
                                    radius: 12,
                                    backgroundColor: AppColors.accentRed,
                                    child: Text(
                                      '!',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w900,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.softRedBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '「${post.discoveryText}」— ${post.focusNote}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'みんなのコメント（${post.comments.length}）',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...post.comments.map((rawComment) {
                      final c = rawComment as PostComment;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.borderGray),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const CircleAvatar(
                                  radius: 12,
                                  backgroundColor: AppColors.placeholderGray,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  c.authorName,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  c.timeLabel,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              c.text,
                              style: const TextStyle(fontSize: 13),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
              SafeArea(
                top: false,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(top: BorderSide(color: AppColors.borderGray)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _commentController,
                          decoration: InputDecoration(
                            hintText: 'あなたの感想や「！」をコメントしよう',
                            hintStyle: const TextStyle(fontSize: 12),
                            filled: true,
                            fillColor: AppColors.softBlueBg,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(20),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(
                          Icons.send_rounded,
                          color: AppColors.primaryBlue,
                        ),
                        onPressed: _sendComment,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
