import 'package:flutter/material.dart';
import 'setting.dart';
import 'common_widgets.dart';

class DiagnosisStartScreen extends StatelessWidget {
  final VoidCallback onStart;

  const DiagnosisStartScreen({super.key, required this.onStart});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          top: -20,
          left: -55,
          child: Container(
            width: 145,
            height: 175,
            decoration: const BoxDecoration(
              color: AppColors.royalBlue,
              shape: BoxShape.circle,
            ),
          ),
        ),
        Positioned(
          bottom: -35,
          left: -20,
          child: Container(
            width: 115,
            height: 115,
            decoration: const BoxDecoration(
              color: AppColors.royalBlue,
              shape: BoxShape.circle,
            ),
          ),
        ),
        Positioned(
          bottom: -25,
          right: -35,
          child: Container(
            width: 135,
            height: 145,
            decoration: const BoxDecoration(
              color: AppColors.crimsonRed,
              shape: BoxShape.circle,
            ),
          ),
        ),
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const IExclamationLogo(scale: 1.0, withAccentLines: true),
              const SizedBox(height: 28),
              const Text(
                'さあ、はじめよう！',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  color: AppColors.darkNavy,
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                '「！」についての質問で、\n自分の「！」タイプを診断しよう！',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.darkNavy,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 44),
              PrimaryPillButton(
                label: '診断をはじめる',
                onPressed: onStart,
                width: 210,
                height: 44,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class DiagnosisQuizScreen extends StatefulWidget {
  final VoidCallback onBack;
  final VoidCallback onComplete;

  const DiagnosisQuizScreen({
    super.key,
    required this.onBack,
    required this.onComplete,
  });

  @override
  State<DiagnosisQuizScreen> createState() => _DiagnosisQuizScreenState();
}

class _DiagnosisQuizScreenState extends State<DiagnosisQuizScreen> {
  int _step = 0; // 0..6 (Q1..Q7)
  Color? _q1SelectedColor;
  int _q2SelectedIndex = -1;
  int _q3SelectedIndex = -1;
  int _q4SelectedIndex = -1;
  int _q5SelectedIndex = 0;
  final TextEditingController _q6Controller = TextEditingController();
  final TextEditingController _q7Controller = TextEditingController();

  final List<Color> _paletteBorders = const [
    Color(0xFFE05252),
    Color(0xFF4A78D6),
    Color(0xFFF5D042),
    Color(0xFF52B788),
    Color(0xFF9B7EDE),
    Color(0xFFF4A261),
    Color(0xFFF25C9A),
    Color(0xFF56CFE1),
    Color(0xFF9CA3AF),
    Color(0xFF6B7280),
  ];

  final List<Color> _paletteFills = const [
    Color(0xFFFADBD8),
    Color(0xFFD6E4FF),
    Color(0xFFFEF3C7),
    Color(0xFFD1FAE5),
    Color(0xFFEDE9FE),
    Color(0xFFFFEDD5),
    Color(0xFFF46A9B),
    Color(0xFFCFFAFE),
    Color(0xFFFFFFFF),
    Color(0xFFB8BCC2),
  ];

  void _prev() {
    if (_step > 0) {
      setState(() => _step--);
    } else {
      widget.onBack();
    }
  }

  void _next() {
    if (_step < 6) {
      setState(() => _step++);
    } else {
      widget.onComplete();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Column(
          children: [
            const SizedBox(height: 24),
            Row(
              children: [
                GestureDetector(
                  onTap: _prev,
                  child: const Icon(
                    Icons.chevron_left,
                    color: AppColors.darkNavy,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Row(
                    children: List.generate(7, (i) {
                      return Expanded(
                        child: Container(
                          height: 6,
                          margin: const EdgeInsets.symmetric(horizontal: 2.5),
                          decoration: BoxDecoration(
                            color: i <= _step
                                ? AppColors.royalBlue
                                : AppColors.grayBox,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
                const SizedBox(width: 20),
              ],
            ),
            const SizedBox(height: 32),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              decoration: const ShapeDecoration(
                color: AppColors.royalBlue,
                shape: StadiumBorder(),
              ),
              child: Text(
                'Q${_step + 1}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 26),
            Expanded(child: _buildQuestionBody()),
            PrimaryPillButton(
              label: _step < 6 ? 'つぎへ' : '診断結果を見る',
              color: _step < 6 ? AppColors.royalBlue : AppColors.crimsonRed,
              width: _step < 6 ? 120 : 185,
              height: 42,
              onPressed: _next,
            ),
            const SizedBox(height: 56),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestionBody() {
    switch (_step) {
      case 0:
        return Column(
          children: [
            const Text(
              '「！」に色を塗るとしたら\n何色？',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.darkNavy,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: 100,
              height: 190,
              child: CustomPaint(
                painter: _OutlineExclamationPainter(fillColor: _q1SelectedColor),
              ),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: 270,
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: 10,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 5,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                ),
                itemBuilder: (context, idx) {
                  final fill = _paletteFills[idx];
                  final border = _paletteBorders[idx];
                  final selected = _q1SelectedColor == fill;
                  return GestureDetector(
                    onTap: () => setState(() => _q1SelectedColor = fill),
                    child: Container(
                      decoration: BoxDecoration(
                        color: fill,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: border,
                          width: selected ? 3.0 : 1.6,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );

      case 1:
        const emotions = ['危険', 'びっくり', 'うれしい', 'ショック', '怒り', '楽しい'];
        return Column(
          children: [
            const Text(
              '「！」をみたときに\n真っ先に思い浮かぶ感情は？',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.darkNavy,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 52),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: emotions.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 20,
                crossAxisSpacing: 14,
                childAspectRatio: 3.1,
              ),
              itemBuilder: (context, idx) {
                final selected = _q2SelectedIndex == idx;
                return GestureDetector(
                  onTap: () => setState(() => _q2SelectedIndex = idx),
                  child: Container(
                    alignment: Alignment.center,
                    decoration: ShapeDecoration(
                      color: selected ? AppColors.softLavender : Colors.white,
                      shape: StadiumBorder(
                        side: BorderSide(
                          color: selected
                              ? AppColors.softLavender
                              : AppColors.borderGray,
                          width: 1.2,
                        ),
                      ),
                    ),
                    child: Text(
                      emotions[idx],
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkNavy,
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        );

      case 2:
        const options = ['よくつける', 'ときどきつける', 'あまりつけない', 'ほとんどつけない'];
        return Column(
          children: [
            const Text(
              '「！」をSNSの投稿や\nメッセージの語尾によくつける？',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.darkNavy,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 44),
            ...List.generate(options.length, (idx) {
              final selected = _q3SelectedIndex == idx;
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: GestureDetector(
                  onTap: () => setState(() => _q3SelectedIndex = idx),
                  child: Container(
                    width: 240,
                    height: 46,
                    alignment: Alignment.center,
                    decoration: ShapeDecoration(
                      color: selected ? AppColors.softLavender : Colors.white,
                      shape: StadiumBorder(
                        side: BorderSide(
                          color: selected
                              ? AppColors.softLavender
                              : AppColors.borderGray,
                          width: 1.2,
                        ),
                      ),
                    ),
                    child: Text(
                      options[idx],
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkNavy,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ],
        );

      case 3:
        const q4Options = [
          '発想の仕組み・理由',
          'どんな背景・気持ちか',
          '自分に活かせそうか',
          'そこから広がる世界',
        ];
        return Column(
          children: [
            const Text(
              '誰かの作品に「！」と衝撃を\n受けたとき、一番気になるのは？',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.darkNavy,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 44),
            ...List.generate(q4Options.length, (idx) {
              final selected = _q4SelectedIndex == idx;
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: GestureDetector(
                  onTap: () => setState(() => _q4SelectedIndex = idx),
                  child: Container(
                    width: 240,
                    height: 46,
                    alignment: Alignment.center,
                    decoration: ShapeDecoration(
                      color: selected ? AppColors.softLavender : Colors.white,
                      shape: StadiumBorder(
                        side: BorderSide(
                          color: selected
                              ? AppColors.softLavender
                              : AppColors.borderGray,
                          width: 1.2,
                        ),
                      ),
                    ),
                    child: Text(
                      q4Options[idx],
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkNavy,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ],
        );

      case 4:
        const q5Options = ['よくつける', 'ときどきつける', 'あまりつけない', 'ほとんどつけない'];
        return Column(
          children: [
            const Text(
              '「！」をSNSの投稿や\nメッセージの語尾によくつける？',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.darkNavy,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 44),
            ...List.generate(q5Options.length, (idx) {
              final selected = _q5SelectedIndex == idx;
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: GestureDetector(
                  onTap: () => setState(() => _q5SelectedIndex = idx),
                  child: Container(
                    width: 240,
                    height: 46,
                    alignment: Alignment.center,
                    decoration: ShapeDecoration(
                      color: selected ? AppColors.softLavender : Colors.white,
                      shape: StadiumBorder(
                        side: BorderSide(
                          color: selected
                              ? AppColors.softLavender
                              : AppColors.borderGray,
                          width: 1.2,
                        ),
                      ),
                    ),
                    child: Text(
                      q5Options[idx],
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkNavy,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ],
        );

      case 5:
        return Column(
          children: [
            const Text(
              '「！」この形、何に見える？',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.darkNavy,
              ),
            ),
            const SizedBox(height: 32),
            const SizedBox(
              width: 100,
              height: 190,
              child: CustomPaint(
                painter: _OutlineExclamationPainter(
                  fillColor: AppColors.darkNavy,
                ),
              ),
            ),
            const SizedBox(height: 36),
            TextField(
              controller: _q6Controller,
              maxLines: 3,
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.all(16),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: const BorderSide(color: AppColors.borderGray),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: const BorderSide(color: AppColors.royalBlue),
                ),
              ),
            ),
          ],
        );

      case 6:
      default:
        return Column(
          children: [
            const Text(
              'Q6でそう見えたのは、\nどうして？',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.darkNavy,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 52),
            TextField(
              controller: _q7Controller,
              maxLines: 7,
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.all(16),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: const BorderSide(color: AppColors.borderGray),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: const BorderSide(color: AppColors.royalBlue),
                ),
              ),
            ),
          ],
        );
    }
  }
}

class _OutlineExclamationPainter extends CustomPainter {
  final Color? fillColor;

  const _OutlineExclamationPainter({this.fillColor});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final topPath = Path()
      ..moveTo(cx - 17, 18)
      ..arcToPoint(
        Offset(cx + 17, 18),
        radius: const Radius.circular(17),
      )
      ..lineTo(cx + 9, 118)
      ..arcToPoint(
        Offset(cx - 9, 118),
        radius: const Radius.circular(9),
      )
      ..close();

    final dotRect = Rect.fromCircle(center: Offset(cx, 156), radius: 15);

    if (fillColor != null) {
      final fillPaint = Paint()
        ..color = fillColor!
        ..style = PaintingStyle.fill;
      canvas.drawPath(topPath, fillPaint);
      canvas.drawOval(dotRect, fillPaint);
    }

    final strokePaint = Paint()
      ..color = AppColors.darkNavy
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2;
    canvas.drawPath(topPath, strokePaint);
    canvas.drawOval(dotRect, strokePaint);
  }

  @override
  bool shouldRepaint(covariant _OutlineExclamationPainter oldDelegate) =>
      oldDelegate.fillColor != fillColor;
}

class DiagnosisResultScreen extends StatefulWidget {
  final String initialNickname;
  final ValueChanged<String> onDone;

  const DiagnosisResultScreen({
    super.key,
    required this.initialNickname,
    required this.onDone,
  });

  @override
  State<DiagnosisResultScreen> createState() => _DiagnosisResultScreenState();
}

class _DiagnosisResultScreenState extends State<DiagnosisResultScreen> {
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialNickname);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Column(
          children: [
            const SizedBox(height: 36),
            SizedBox(
              height: 110,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CustomPaint(
                    size: const Size(300, 110),
                    painter: _ResultConfettiPainter(),
                  ),
                  const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '診断結果',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.darkNavy,
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        'あなたのiタイプは...',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkNavy,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Spacer(),
            const Text(
              'ひらめき探求型',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: AppColors.darkNavy,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              '好奇心が強く、\n新しいものにワクワクするタイプ',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.bold,
                color: AppColors.darkNavy,
                height: 1.6,
              ),
            ),
            const Spacer(),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
              decoration: BoxDecoration(
                color: AppColors.softLavender,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                children: [
                  const Text(
                    'ニックネームを設定しよう！',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkNavy,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    height: 46,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: TextField(
                      controller: _nameController,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkNavy,
                      ),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 36),
            PrimaryPillButton(
              label: 'この名前ではじめる',
              width: 195,
              height: 44,
              onPressed: () => widget.onDone(_nameController.text),
            ),
            const SizedBox(height: 52),
          ],
        ),
      ),
    );
  }
}

class _ResultConfettiPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final blue = Paint()..color = AppColors.royalBlue;
    final red = Paint()..color = AppColors.crimsonRed;

    canvas.save();
    canvas.translate(45, 22);
    canvas.rotate(-0.35);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 0, 6, 18),
        const Radius.circular(3),
      ),
      blue,
    );
    canvas.restore();

    canvas.save();
    canvas.translate(30, 68);
    canvas.rotate(-0.7);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 0, 6, 22),
        const Radius.circular(3),
      ),
      red,
    );
    canvas.restore();

    canvas.save();
    canvas.translate(255, 16);
    canvas.rotate(0.4);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 0, 6, 20),
        const Radius.circular(3),
      ),
      red,
    );
    canvas.drawCircle(const Offset(3, 27), 3.2, red);
    canvas.restore();

    canvas.save();
    canvas.translate(262, 74);
    canvas.rotate(0.75);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 0, 6, 18),
        const Radius.circular(3),
      ),
      blue,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}