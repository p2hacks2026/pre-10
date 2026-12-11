import 'package:flutter/material.dart';

import 'models.dart';

/// 投稿の写真（写真がない投稿は null）
ImageProvider? postImageOf(PostItem post) {
  // 投稿した直後は手元のデータ、再起動後は保存先のURLから表示する
  if (post.imageBytes != null) return MemoryImage(post.imageBytes!);
  if (post.imageUrl != null) return NetworkImage(post.imageUrl!);
  return null;
}

/// 投稿者のアイコン（画像がなければグレーの丸）
class AuthorAvatar extends StatelessWidget {
  final String? url;
  final double radius;

  const AuthorAvatar({super.key, required this.url, required this.radius});

  @override
  Widget build(BuildContext context) {
    final hasImage = url != null && url!.isNotEmpty;
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.placeholderGray,
      backgroundImage: hasImage ? NetworkImage(url!) : null,
    );
  }
}

/// 写真の上に置く「！」。どんな色の写真でも見えるように白い丸を敷く
class ExclamationMarker extends StatelessWidget {
  static const double size = 36;

  const ExclamationMarker({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: Border.all(color: AppColors.accentRed, width: 2),
      ),
      child: Image.asset(
        'assets/images/red_exclamation.png',
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => const FittedBox(
          child: Text(
            '!',
            style: TextStyle(
              color: AppColors.accentRed,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    );
  }
}

/// 写真全体を表示して、「！」を置いた場所に重ねる
class StampedPhoto extends StatelessWidget {
  final PostItem post;

  const StampedPhoto({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    final image = postImageOf(post);
    if (image == null) return const SizedBox.shrink();

    return Center(
      // 写真と同じ縦横比の枠にすることで、「！」の位置がずれないようにする
      child: AspectRatio(
        aspectRatio: post.imageAspect,
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: Image(
                    image: image,
                    fit: BoxFit.fill,
                    errorBuilder: (_, __, ___) =>
                        const Center(child: Text('写真を表示できません')),
                  ),
                ),
                Positioned(
                  left: constraints.maxWidth * post.focusX -
                      ExclamationMarker.size / 2,
                  top: constraints.maxHeight * post.focusY -
                      ExclamationMarker.size / 2,
                  child: const ExclamationMarker(),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// 一覧に出す小さい写真（写真がない投稿はグレーの四角）
class PostThumbnail extends StatelessWidget {
  final PostItem post;
  final double width;
  final double height;

  const PostThumbnail({
    super.key,
    required this.post,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    final image = postImageOf(post);
    return Container(
      width: width,
      height: height,
      color: AppColors.placeholderGray,
      child: image == null
          ? null
          : Image(
              image: image,
              width: width,
              height: height,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) =>
                  const Icon(Icons.broken_image_outlined),
            ),
    );
  }
}
