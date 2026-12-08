import 'package:flutter/material.dart';
import 'setting.dart';
import 'common_widgets.dart';

class HomeFeedScreen extends StatefulWidget {
  final List<PostItem> posts;
  final ValueChanged<PostItem> onToggleLike;

  const HomeFeedScreen({
    super.key,
    required this.posts,
    required this.onToggleLike,
  });

  @override
  State<HomeFeedScreen> createState() => _HomeFeedScreenState();
}

class _HomeFeedScreenState extends State<HomeFeedScreen> {
  bool _isDiagnosisTab = true; // true: みんなの「！」診断, false: みんなの投稿

  final List<DiagnosisAnswerItem> _answers = [
    DiagnosisAnswerItem(
      title: 'お団子みたい！',
      reason: '理由:お腹空いてるからかな',
      liked: false,
    ),
    DiagnosisAnswerItem(
      title: '逆立ちしてる人！',
      reason: '理由:なんとなく',
      liked: true,
    ),
    DiagnosisAnswerItem(
      title: '',
      reason: '',
      liked: false,
    ),
    DiagnosisAnswerItem(
      title: '',
      reason: '',
      liked: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(
                  width: 38,
                  height: 38,
                  child: IExclamationLogo(scale: 0.28),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _isDiagnosisTab = true),
                        child: Container(
                          height: 38,
                          alignment: Alignment.center,
                          decoration: ShapeDecoration(
                            color: _isDiagnosisTab
                                ? AppColors.royalBlue
                                : AppColors.softLavender,
                            shape: const StadiumBorder(),
                          ),
                          child: Text(
                            'みんなの「！」診断',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: _isDiagnosisTab
                                  ? Colors.white
                                  : AppColors.royalBlue,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _isDiagnosisTab = false),
                        child: Container(
                          height: 38,
                          alignment: Alignment.center,
                          decoration: ShapeDecoration(
                            color: !_isDiagnosisTab
                                ? AppColors.royalBlue
                                : AppColors.softLavender,
                            shape: const StadiumBorder(),
                          ),
                          child: Text(
                            'みんなの投稿',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: !_isDiagnosisTab
                                  ? Colors.white
                                  : AppColors.royalBlue,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
          Expanded(
            child: _isDiagnosisTab ? _buildDiagnosisTab() : _buildPostsTab(),
          ),
        ],
      ),
    );
  }

  Widget _buildDiagnosisTab() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 110),
      children: [
        // みんなの回答カード
        Container(
          padding: const EdgeInsets.fromLTRB(20, 16, 16, 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.borderGray, width: 1.2),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 5,
                      ),
                      decoration: const ShapeDecoration(
                        color: AppColors.softLavender,
                        shape: StadiumBorder(),
                      ),
                      child: const Text(
                        'みんなの回答',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: AppColors.royalBlue,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      '「！」この形\n何に見える？',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: AppColors.darkNavy,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'みんなの理由も見てみよう！',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textSub,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Transform.rotate(
                angle: 0.16,
                child: const Padding(
                  padding: EdgeInsets.only(top: 24, right: 8),
                  child: Text(
                    '!',
                    style: TextStyle(
                      fontSize: 96,
                      fontWeight: FontWeight.w900,
                      color: AppColors.crimsonRed,
                      height: 1.0,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        ...List.generate(_answers.length, (idx) {
          final item = _answers[idx];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Container(
              height: 58,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: AppColors.borderGray, width: 1.2),
              ),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: const BoxDecoration(
                      color: AppColors.grayBox,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: item.title.isNotEmpty
                        ? Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.darkNavy,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                item.reason,
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  color: AppColors.textSub,
                                ),
                              ),
                            ],
                          )
                        : const SizedBox.shrink(),
                  ),
                  GestureDetector(
                    onTap: () => setState(() => item.liked = !item.liked),
                    child: Container(
                      width: 28,
                      height: 28,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: item.liked
                            ? AppColors.crimsonRed
                            : Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.crimsonRed,
                          width: 1.4,
                        ),
                      ),
                      child: Text(
                        '!',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: item.liked
                              ? Colors.white
                              : AppColors.crimsonRed,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildPostsTab() {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(24, 4, 24, 110),
      itemCount: widget.posts.length,
      separatorBuilder: (_, _) => const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Divider(height: 1, color: Color(0xFFE5E7EB)),
      ),
      itemBuilder: (context, idx) {
        final post = widget.posts[idx];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: const BoxDecoration(
                    color: AppColors.grayBox,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  post.author,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkNavy,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              width: 245,
              height: 120,
              color: AppColors.grayBox,
            ),
            const SizedBox(height: 10),
            Text(
              post.question,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: AppColors.darkNavy,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              post.discovery,
              style: const TextStyle(
                fontSize: 11.5,
                color: AppColors.textSub,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                GestureDetector(
                  onTap: () => widget.onToggleLike(post),
                  child: Container(
                    padding: const EdgeInsets.only(right: 12),
                    decoration: const ShapeDecoration(
                      color: Color(0xFFE5E7EB),
                      shape: StadiumBorder(),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 26,
                          height: 26,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: post.liked
                                ? AppColors.crimsonRed
                                : Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.crimsonRed,
                              width: 1.4,
                            ),
                          ),
                          child: Text(
                            '!',
                            style: TextStyle(
                              color: post.liked
                                  ? Colors.white
                                  : AppColors.crimsonRed,
                              fontWeight: FontWeight.w900,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${post.likes}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkNavy,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: const ShapeDecoration(
                    color: Color(0xFFE5E7EB),
                    shape: StadiumBorder(),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.chat_bubble_outline,
                        size: 15,
                        color: AppColors.darkNavy,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${post.comments}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkNavy,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}