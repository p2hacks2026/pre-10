import 'package:flutter/material.dart';
import 'models.dart';
//import 'common_widgets.dart';
import 'diagnosis_ai.dart';
import 'diagnosis_logic.dart';

class DiagnosisScreen extends StatefulWidget {
  final AppStore? store;
  final VoidCallback onCompleted;
  final Future<AiDiagnosisAdjustment?> Function(
    DiagnosisAnswers answers,
    double baseX,
    double baseY,
  )? aiAnalyzer;

  const DiagnosisScreen({
    super.key,
    this.store,
    required this.onCompleted,
    this.aiAnalyzer = analyzeDiagnosis,
  });

  @override
  State<DiagnosisScreen> createState() => _DiagnosisScreenState();
}

class _DiagnosisScreenState extends State<DiagnosisScreen> {
  // 0: スタート, 1〜7: Q1〜Q7, 8: 診断結果＆ニックネーム設定, 9: 最初の投稿プレビュー
  int _step = 0;

  int? _q1ColorIndex;
  String? _q2Emotion;
  String? _q3Frequency;
  String? _q4Focus;

  final TextEditingController _q5Controller = TextEditingController();
  final TextEditingController _q6Controller = TextEditingController();
  final TextEditingController _q7Controller = TextEditingController();
  final TextEditingController _nicknameController =
      TextEditingController(text: 'あなた');

  DiagnosisOutcome? _outcome;
  bool _isEvaluating = false;
  bool _isSaving = false; // 二重投稿を防ぐ

  // Q1 10色（上段5色・下段5色・濃いめ）
  static const List<Color> _paletteColors = [
    Color(0xFFE5484D), // 赤
    Color(0xFF2563EB), // 青
    Color(0xFFEAB308), // 黄
    Color(0xFF16A34A), // 緑
    Color(0xFF7C3AED), // 紫
    Color(0xFFEA580C), // オレンジ
    Color(0xFFDB2777), // ピンク
    Color(0xFF0891B2), // 水色
    Color(0xFFFFFFFF), // 白
    Color(0xFF475569), // グレー
  ];

  // Q2 6感情（2列×3行）
  static const List<String> _q2Options = [
    '危険',
    'びっくり',
    'うれしい',
    'ショック',
    '怒り',
    '焦り',
  ];

  // Q3 頻度4択
  static const List<String> _frequencyOptions = [
    'よくつける',
    'ときどきつける',
    'あまりつけない',
    'ほとんどつけない',
  ];

  // Q4 4択
  static const List<String> _q4Options = [
    '発想の仕組み・理由',
    'どんな背景・気持ちか',
    '自分に活かせそうか',
    'そこから広がる世界',
  ];

  @override
  void dispose() {
    _q5Controller.dispose();
    _q6Controller.dispose();
    _q7Controller.dispose();
    _nicknameController.dispose();
    super.dispose();
  }

  DiagnosisAnswers _collectAnswers() {
    return DiagnosisAnswers(
      q1ColorIndex: _q1ColorIndex,
      q2Emotion: _q2Emotion,
      q3Frequency: _q3Frequency,
      q4Focus: _q4Focus,
      q5Frequency: _q5Controller.text,
      q6WhatItLooksLike: _q6Controller.text,
      q7WhyItLooksLikeThat: _q7Controller.text,
    );
  }

  Future<void> _submitDiagnosis() async {
    if (_isEvaluating) return;
    setState(() => _isEvaluating = true);

    final answers = _collectAnswers();
    final outcome = await DiagnosisLogic.resolve(
      answers: answers,
      aiAnalyzer: widget.aiAnalyzer,
    );

    if (!mounted) return;
    setState(() {
      _outcome = outcome;
      _isEvaluating = false;
      _step = 8;
    });
  }

  void _goBack() {
    if (_step == 9) {
      setState(() => _step = 8);
    } else if (_step > 0) {
      setState(() => _step--);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            if (_step >= 1 && _step <= 7)
              _StepProgressBar(
                currentStep: _step,
                totalSteps: 7,
                onBack: _goBack,
              ),
            Expanded(
              child: _buildBody(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    switch (_step) {
      case 0:
        return _StartView(
          onStart: () => setState(() => _step = 1),
        );
      case 1:
        return _Q1ColorView(
          selectedIndex: _q1ColorIndex,
          paletteColors: _paletteColors,
          onSelect: (idx) => setState(() => _q1ColorIndex = idx),
          onBack: _goBack,
          onNext: () => setState(() => _step = 2),
        );
      case 2:
        return _Q2EmotionGridView(
          options: _q2Options,
          selectedValue: _q2Emotion,
          onSelect: (val) => setState(() => _q2Emotion = val),
          onBack: _goBack,
          onNext: () => setState(() => _step = 3),
        );
      case 3:
        return _SingleColumnChoiceView(
          badgeText: 'Q3',
          questionText: '「!」をSNSの投稿や\nメッセージの語尾によくつける？',
          illustrationAsset: 'assets/images/q3.png',
          illustrationHeight: 240,
          options: _frequencyOptions,
          selectedValue: _q3Frequency,
          onSelect: (val) => setState(() => _q3Frequency = val),
          onBack: _goBack,
          onNext: () => setState(() => _step = 4),
        );
      case 4:
        return _SingleColumnChoiceView(
          badgeText: 'Q4',
          questionText: '誰かの作品に「!」と衝撃を\n受けたとき、一番気になるのは？',
          illustrationAsset: 'assets/images/q4.png',
          illustrationHeight: 240,
          options: _q4Options,
          selectedValue: _q4Focus,
          onSelect: (val) => setState(() => _q4Focus = val),
          onBack: _goBack,
          onNext: () => setState(() => _step = 5),
        );
      case 5:
        return _Q5FreeTextView(
          controller: _q5Controller,
          onBack: _goBack,
          onNext: () => setState(() => _step = 6),
        );
      case 6:
        return _Q6ShapeView(
          controller: _q6Controller,
          fillColor: Colors.transparent,
          onBack: _goBack,
          onNext: () => setState(() => _step = 7),
        );
      case 7:
        return _Q7ReasonView(
          controller: _q7Controller,
          isEvaluating: _isEvaluating,
          onBack: _goBack,
          onSubmit: _submitDiagnosis,
        );
      case 8:
        final outcome = _outcome ??
            const DiagnosisOutcome(
              x: -0.25,
              y: 0.45,
              baseX: -0.25,
              baseY: 0.45,
              summaryComment: 'あなたの回答から発想の傾向をまとめました。',
              usedAi: false,
            );
        return _DiagnosisResultView(
          outcome: outcome,
          nicknameController: _nicknameController,
          onNext: () => setState(() => _step = 9),
        );
      case 9:
      default:
        final nickname = _nicknameController.text.trim().isEmpty
            ? 'あなた'
            : _nicknameController.text.trim();
        return _FirstPostPreviewView(
          nickname: nickname,
          q6Text: _q6Controller.text.trim(),
          q7Text: _q7Controller.text.trim(),
          onPostAndStart: () async {
            if (_isSaving) return;
            _isSaving = true;

            final store = widget.store;
            final outcome = _outcome;
            if (store != null && outcome != null) {
              final answers = _collectAnswers();
              final q6 = answers.q6WhatItLooksLike.trim();
              final q7 = answers.q7WhyItLooksLikeThat.trim();

              // 1. ニックネームと診断結果を保存
              store.updateNickname(nickname);
              await store.saveDiagnosis(
                x: outcome.x,
                y: outcome.y,
                summaryComment: outcome.summaryComment,
                q1ColorIndex: answers.q1ColorIndex,
                q2: answers.q2Emotion,
                q3: answers.q3Frequency,
                q4: answers.q4Focus,
                q5: answers.q5Frequency ?? '',
                q6: q6,
                q7: q7,
              );

              // 2. Q6の回答を最初の投稿にする
              if (q6.isNotEmpty) {
                await store.addPost(
                  promptTitle: '「！」この形、何に見える？',
                  discoveryText: q6,
                  focusNote: q7.isEmpty ? 'ここに目をつけて発想したよ！' : q7,
                );
              }
            }

            if (!mounted) return;
            widget.onCompleted();
          },
        );
    }
  }
}

/// スタート画面（「さあ、はじめよう！」＋四隅の赤・青円＋applogo画像）
class _StartView extends StatelessWidget {
  final VoidCallback onStart;

  const _StartView({required this.onStart});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          top: -36,
          left: -48,
          child: Container(
            width: 130,
            height: 130,
            decoration: const BoxDecoration(
              color: Color(0xFF1D4ED8),
              shape: BoxShape.circle,
            ),
          ),
        ),
        Positioned(
          bottom: -24,
          left: -28,
          child: Container(
            width: 96,
            height: 96,
            decoration: const BoxDecoration(
              color: Color(0xFF1D4ED8),
              shape: BoxShape.circle,
            ),
          ),
        ),
        Positioned(
          bottom: -36,
          right: -32,
          child: Container(
            width: 124,
            height: 124,
            decoration: const BoxDecoration(
              color: Color(0xFFE12B38),
              shape: BoxShape.circle,
            ),
          ),
        ),
        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const _BurstExclamationMark(),
                const SizedBox(height: 22),
                const Text(
                  'さあ、はじめよう！',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  '「!」についての質問で、\n自分の「!」タイプを診断しよう！',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF334155),
                    height: 1.65,
                  ),
                ),
                const SizedBox(height: 36),
                SizedBox(
                  width: 124,
                  height: 36,
                  child: ElevatedButton(
                    onPressed: onStart,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1D4ED8),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: EdgeInsets.zero,
                      shape: const StadiumBorder(),
                    ),
                    child: const Text(
                      '診断をはじめる',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// 保存した applogo 画像をそのまま表示するウィジェット
class _BurstExclamationMark extends StatelessWidget {
  const _BurstExclamationMark();

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/logo.png',
      width: 150,
      height: 140,
      fit: BoxFit.contain,
    );
  }
}

/// 質問画面の共通フレーム
class _StepProgressBar extends StatelessWidget {
  final int currentStep;
  final int totalSteps;
  final VoidCallback onBack;

  const _StepProgressBar({
    required this.currentStep,
    required this.totalSteps,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 10, 22, 6),
      child: Row(
        children: [
          SizedBox(
            width: 32,
            height: 32,
            child: IconButton(
              padding: EdgeInsets.zero,
              onPressed: onBack,
              icon: const Icon(
                Icons.chevron_left,
                size: 22,
                color: Color(0xFF1E293B),
              ),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Row(
              children: List.generate(totalSteps, (index) {
                final active = index < currentStep;
                return Expanded(
                  child: Container(
                    height: 5,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(
                      color: active
                          ? const Color(0xFF1D4ED8)
                          : const Color(0xFFD8DCE2),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuestionScaffold extends StatelessWidget {
  final String badgeText;
  final String questionText;
  final String? illustrationAsset;
  final double illustrationHeight;
  final Widget content;
  final VoidCallback onNext;
  final VoidCallback? onBack;
  final bool showBackButton;
  final bool canProceed;
  final String buttonText;
  final Color buttonColor;

  const _QuestionScaffold({
    required this.badgeText,
    required this.questionText,
    this.illustrationAsset,
    this.illustrationHeight = 100,
    required this.content,
    required this.onNext,
    this.onBack,
    this.showBackButton = true,
    this.canProceed = true,
    this.buttonText = 'つぎへ',
    this.buttonColor = const Color(0xFF1D4ED8),
  });

  @override
  Widget build(BuildContext context) {
    final hasIllustration = illustrationAsset != null;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      child: Column(
        children: [
          const SizedBox(height: 2),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF1D4ED8),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              badgeText,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          SizedBox(height: hasIllustration ? 8 : 14),
          Text(
            questionText,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1E293B),
              height: 1.45,
            ),
          ),
          if (hasIllustration) ...[
            const SizedBox(height: 18),
            Image.asset(
              illustrationAsset!,
              height: illustrationHeight,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => SizedBox(height: illustrationHeight),
            ),
            const SizedBox(height: 4),
          ],
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    // 回答欄の拡大率（文字も枠もまとめて変わる）
                    final scale =
                        const ['Q2', 'Q3', 'Q4', 'Q5'].contains(badgeText)
                            ? 1.25
                            : 1.0;
                    return SizedBox(
                      width: constraints.maxWidth,
                      child: FittedBox(
                        fit: BoxFit.fitWidth,
                        child: SizedBox(
                          width: constraints.maxWidth / scale,
                          child: content,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (showBackButton && onBack != null)
                SizedBox(
                  width: 86,
                  height: 32,
                  child: ElevatedButton(
                    onPressed: onBack,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE8EEF8),
                      foregroundColor: const Color(0xFF1D4ED8),
                      elevation: 0,
                      padding: EdgeInsets.zero,
                      shape: const StadiumBorder(),
                    ),
                    child: const Text(
                      'もどる',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                )
              else
                const SizedBox.shrink(),
              SizedBox(
                width: buttonText == '診断結果を見る' ? 116 : 86,
                height: 32,
                child: ElevatedButton(
                  onPressed: canProceed ? onNext : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: buttonColor,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: buttonColor.withOpacity(0.45),
                    disabledForegroundColor: Colors.white70,
                    elevation: 0,
                    padding: EdgeInsets.zero,
                    shape: const StadiumBorder(),
                  ),
                  child: Text(
                    buttonText,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}

/// Q1: 上の文字と下の大きめ10色パレットの間で「!」を配置
class _Q1ColorView extends StatelessWidget {
  final int? selectedIndex;
  final List<Color> paletteColors;
  final ValueChanged<int> onSelect;
  final VoidCallback onBack;
  final VoidCallback onNext;

  const _Q1ColorView({
    required this.selectedIndex,
    required this.paletteColors,
    required this.onSelect,
    required this.onBack,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final fillColor =
        selectedIndex != null ? paletteColors[selectedIndex!] : Colors.transparent;

    return _QuestionScaffold(
      badgeText: 'Q1',
      questionText: '「!」に色を塗るとしたら\n何色？',
      canProceed: selectedIndex != null,
      onBack: onBack,
      onNext: onNext,
      content: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 4),
          _Q1ExclamationMark(
            fillColor: fillColor,
            width: 112,
            height: 176,
            strokeWidth: 10.0,
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: 280,
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: List.generate(paletteColors.length, (index) {
                final isSelected = selectedIndex == index;
                final color = paletteColors[index];
                return GestureDetector(
                  onTap: () => onSelect(index),
                  child: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFF1D4ED8)
                            : const Color(0xFF94A3B8),
                        width: isSelected ? 3.0 : 1.4,
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}

/// Q1専用：参考画像に近い「太めの枠線＋上部が丸く広がり下へ向かってすぼまる縦棒＋下のリング」の「！」
class _Q1ExclamationMark extends StatelessWidget {
  final Color fillColor;
  final double width;
  final double height;
  final double strokeWidth;

  const _Q1ExclamationMark({
    required this.fillColor,
    this.width = 112,
    this.height = 176,
    this.strokeWidth = 10.0,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(width, height),
      painter: _Q1ExclamationPainter(
        fillColor: fillColor,
        strokeWidth: strokeWidth,
      ),
    );
  }
}

class _Q1ExclamationPainter extends CustomPainter {
  final Color fillColor;
  final double strokeWidth;

  const _Q1ExclamationPainter({
    required this.fillColor,
    required this.strokeWidth,
  });

  Path _buildStemPath(Size size, double inset, double ringTopY) {
    final centerX = size.width / 2;

    // 上部の半円半径と、下端（すぼまった先）の半幅
    final topRadius =
        ((size.width * 0.36) - inset).clamp(12.0, size.width * 0.42);
    final bottomHalfWidth =
        ((size.width * 0.105) - inset).clamp(5.0, topRadius * 0.55);

    final topArcCenterY = topRadius + inset;
    final gap = (size.height * 0.06).clamp(8.0, 14.0);
    final stemBottomY = (ringTopY - gap).clamp(
      topArcCenterY + 14.0,
      ringTopY - 8.0,
    );

    final leftTopX = centerX - topRadius;
    final rightTopX = centerX + topRadius;
    final leftBottomX = centerX - bottomHalfWidth;
    final rightBottomX = centerX + bottomHalfWidth;

    // 上部半円から下端まで、折れ目なくすぼまる輪郭パス
    return Path()
      ..moveTo(leftTopX, topArcCenterY)
      ..arcToPoint(
        Offset(rightTopX, topArcCenterY),
        radius: Radius.circular(topRadius),
        clockwise: true,
      )
      ..lineTo(rightBottomX, stemBottomY)
      ..quadraticBezierTo(
        centerX,
        stemBottomY + (bottomHalfWidth * 0.35),
        leftBottomX,
        stemBottomY,
      )
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final inset = strokeWidth / 2;

    // 下のリング
    final ringRadius =
        ((size.width * 0.23) - inset).clamp(10.0, size.width * 0.35);
    final ringCenter = Offset(size.width / 2, size.height - ringRadius - inset);
    final ringTopY = ringCenter.dy - ringRadius;

    final stemPath = _buildStemPath(size, inset, ringTopY);

    // 内側の塗りつぶし（色選択時）
    if (fillColor != Colors.transparent) {
      final fillPaint = Paint()
        ..color = fillColor
        ..style = PaintingStyle.fill;

      canvas.drawPath(stemPath, fillPaint);

      final innerRingRadius = (ringRadius - inset).clamp(0.0, ringRadius);
      if (innerRingRadius > 0) {
        canvas.drawCircle(ringCenter, innerRingRadius, fillPaint);
      }
    }

    // 濃紺の枠線
    final strokePaint = Paint()
      ..color = const Color(0xFF14192C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(stemPath, strokePaint);
    canvas.drawCircle(ringCenter, ringRadius, strokePaint);
  }

  @override
  bool shouldRepaint(covariant _Q1ExclamationPainter oldDelegate) {
    return oldDelegate.fillColor != fillColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}

/// Q6用の輪郭「!」シェイプ（細めの黒枠）
class _OutlinedExclamationShape extends StatelessWidget {
  final Color fillColor;
  final double width;
  final double height;

  const _OutlinedExclamationShape({
    required this.fillColor,
    this.width = 80,
    this.height = 130,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _OutlinedExclamationPainter(fillColor: fillColor),
      ),
    );
  }
}

class _OutlinedExclamationPainter extends CustomPainter {
  final Color fillColor;

  const _OutlinedExclamationPainter({required this.fillColor});

  @override
  void paint(Canvas canvas, Size size) {
    final fillPaint = Paint()
      ..color = fillColor
      ..style = PaintingStyle.fill;

    final strokePaint = Paint()
      ..color = const Color(0xFF1E293B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeJoin = StrokeJoin.round;

    final stemRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.34,
        size.height * 0.08,
        size.width * 0.32,
        size.height * 0.62,
      ),
      const Radius.circular(14),
    );

    final dotCenter = Offset(size.width * 0.50, size.height * 0.84);
    const dotRadius = 14.0;

    if (fillColor != Colors.transparent) {
      canvas.drawRRect(stemRect, fillPaint);
      canvas.drawCircle(dotCenter, dotRadius, fillPaint);
    }
    canvas.drawRRect(stemRect, strokePaint);
    canvas.drawCircle(dotCenter, dotRadius, strokePaint);
  }

  @override
  bool shouldRepaint(covariant _OutlinedExclamationPainter oldDelegate) {
    return oldDelegate.fillColor != fillColor;
  }
}

/// Q2: 2列×3行の感情ピルボタン
class _Q2EmotionGridView extends StatelessWidget {
  final List<String> options;
  final String? selectedValue;
  final ValueChanged<String> onSelect;
  final VoidCallback onBack;
  final VoidCallback onNext;

  const _Q2EmotionGridView({
    required this.options,
    required this.selectedValue,
    required this.onSelect,
    required this.onBack,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return _QuestionScaffold(
      badgeText: 'Q2',
      questionText: '「!」をみたときに\n真っ先に思い浮かぶ感情は？',
      illustrationAsset: 'assets/images/q2.png',
      illustrationHeight: 240,
      canProceed: selectedValue != null,
      onBack: onBack,
      onNext: onNext,
      content: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Wrap(
            spacing: 12,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: options.map((option) {
              final isSelected = selectedValue == option;
              return SizedBox(
                width: 118,
                height: 40,
                child: OutlinedButton(
                  onPressed: () => onSelect(option),
                  style: OutlinedButton.styleFrom(
                    backgroundColor:
                        isSelected ? const Color(0xFFE8EEF8) : Colors.white,
                    side: BorderSide(
                      color: isSelected
                          ? const Color(0xFF1D4ED8)
                          : const Color(0xFFCBD5E1),
                      width: isSelected ? 1.8 : 1.0,
                    ),
                    shape: const StadiumBorder(),
                    padding: EdgeInsets.zero,
                  ),
                  child: Text(
                    option,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight:
                          isSelected ? FontWeight.w800 : FontWeight.w600,
                      color: const Color(0xFF1E293B),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

/// Q3・Q4: 縦並び4つのピルボタン
class _SingleColumnChoiceView extends StatelessWidget {
  final String badgeText;
  final String questionText;
  final String? illustrationAsset;
  final double illustrationHeight;
  final List<String> options;
  final String? selectedValue;
  final ValueChanged<String> onSelect;
  final VoidCallback onBack;
  final VoidCallback onNext;

  const _SingleColumnChoiceView({
    required this.badgeText,
    required this.questionText,
    this.illustrationAsset,
    this.illustrationHeight = 100,
    required this.options,
    required this.selectedValue,
    required this.onSelect,
    required this.onBack,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return _QuestionScaffold(
      badgeText: badgeText,
      questionText: questionText,
      illustrationAsset: illustrationAsset,
      illustrationHeight: illustrationHeight,
      canProceed: selectedValue != null,
      onBack: onBack,
      onNext: onNext,
      content: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: options.map((option) {
            final isSelected = selectedValue == option;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SizedBox(
                width: 216,
                height: 38,
                child: OutlinedButton(
                  onPressed: () => onSelect(option),
                  style: OutlinedButton.styleFrom(
                    backgroundColor:
                        isSelected ? const Color(0xFFE8EEF8) : Colors.white,
                    side: BorderSide(
                      color: isSelected
                          ? const Color(0xFF1D4ED8)
                          : const Color(0xFFCBD5E1),
                      width: isSelected ? 1.8 : 1.0,
                    ),
                    shape: const StadiumBorder(),
                    padding: EdgeInsets.zero,
                  ),
                  child: Text(
                    option,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight:
                          isSelected ? FontWeight.w800 : FontWeight.w600,
                      color: const Color(0xFF1E293B),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

/// Q5: 「夜中に『!』の下の点が抜け出した。どこへ行った？」＋中央イラスト＋自由記述
class _Q5FreeTextView extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onBack;
  final VoidCallback onNext;

  const _Q5FreeTextView({
    required this.controller,
    required this.onBack,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return _QuestionScaffold(
      badgeText: 'Q5',
      questionText: '夜中に「！」の下の点が抜け出した。\nどこへ行った？',
      canProceed: true,
      onBack: onBack,
      onNext: onNext,
      content: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 6),
            Image.asset(
              'assets/images/q5.png',
              height: 180,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const SizedBox(height: 132),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: 232,
              height: 138,
              child: TextField(
                controller: controller,
                maxLines: 5,
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF1E293B),
                  height: 1.5,
                ),
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.all(14),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: const BorderSide(
                      color: Color(0xFF1D4ED8),
                      width: 1.6,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Q6: 輪郭「!」＋1行入力ピル枠
class _Q6ShapeView extends StatelessWidget {
  final TextEditingController controller;
  final Color fillColor;
  final VoidCallback onBack;
  final VoidCallback onNext;

  const _Q6ShapeView({
    required this.controller,
    required this.fillColor,
    required this.onBack,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return _QuestionScaffold(
      badgeText: 'Q6',
      questionText: '「!」この形、何に見える？',
      canProceed: true,
      onBack: onBack,
      onNext: onNext,
      content: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 16),
            _OutlinedExclamationShape(
              fillColor: fillColor,
              width: 80,
              height: 130,
            ),
            const SizedBox(height: 36),
            SizedBox(
              width: 224,
              height: 46,
              child: TextField(
                controller: controller,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF1E293B),
                ),
                decoration: InputDecoration(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(23),
                    borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(23),
                    borderSide: const BorderSide(
                      color: Color(0xFF1D4ED8),
                      width: 1.6,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Q7: 自由記述の角丸ボックス＋赤い「診断結果を見る」ボタン
class _Q7ReasonView extends StatelessWidget {
  final TextEditingController controller;
  final bool isEvaluating;
  final VoidCallback onBack;
  final VoidCallback onSubmit;

  const _Q7ReasonView({
    required this.controller,
    required this.isEvaluating,
    required this.onBack,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return _QuestionScaffold(
      badgeText: 'Q7',
      questionText: 'Q6でそう見えたのは、\nどうして？',
      canProceed: !isEvaluating,
      buttonText: isEvaluating ? '分析中...' : '診断結果を見る',
      buttonColor: const Color(0xFFD9232E),
      onBack: onBack,
      onNext: onSubmit,
      content: Center(
        child: Padding(
          padding: const EdgeInsets.only(top: 28),
          child: SizedBox(
            width: 232,
            height: 156,
            child: TextField(
              controller: controller,
              maxLines: 6,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF1E293B),
                height: 1.5,
              ),
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.all(14),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: const BorderSide(
                    color: Color(0xFF1D4ED8),
                    width: 1.6,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 診断結果画面（blue_i.png と red_exclamation.png の装飾、2軸マップ、ニックネームカード）
class _DiagnosisResultView extends StatefulWidget {
  final DiagnosisOutcome outcome;
  final TextEditingController nicknameController;
  final VoidCallback onNext;

  const _DiagnosisResultView({
    required this.outcome,
    required this.nicknameController,
    required this.onNext,
  });

  @override
  State<_DiagnosisResultView> createState() => _DiagnosisResultViewState();
}

class _DiagnosisResultViewState extends State<_DiagnosisResultView> {
  static const int _maxNicknameLength = 8;

  @override
  void initState() {
    super.initState();
    widget.nicknameController.addListener(_handleNicknameChanged);
  }

  @override
  void dispose() {
    widget.nicknameController.removeListener(_handleNicknameChanged);
    super.dispose();
  }

  void _handleNicknameChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final alignX = widget.outcome.x.clamp(-1.0, 1.0);
    final alignY = (-widget.outcome.y).clamp(-1.0, 1.0);

    final nicknameText = widget.nicknameController.text.trim();
    final isOverLimit = nicknameText.length > _maxNicknameLength;
    final canProceed = !isOverLimit;

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight:
                  (constraints.maxHeight - 40).clamp(0.0, double.infinity),
            ),
            child: SizedBox(
              width: double.infinity,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const _ResultHeaderBurst(),
                  const SizedBox(height: 14),
                  Container(
                    width: 260,
                    height: 232,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEBF1FA),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const SizedBox(
                          height: 16,
                          child: Center(
                            child: Text(
                              'イマジネーション',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                const SizedBox(
                                  width: 36,
                                  child: Text(
                                    '論理',
                                    textAlign: TextAlign.left,
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF1E293B),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Padding(
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 8),
                                    child: Stack(
                                      clipBehavior: Clip.none,
                                      children: [
                                        Positioned.fill(
                                          child: CustomPaint(
                                            painter: _AxisCrossPainter(),
                                          ),
                                        ),
                                        Align(
                                          alignment: Alignment(alignX, alignY),
                                          child: Stack(
                                            clipBehavior: Clip.none,
                                            alignment: Alignment.center,
                                            children: [
                                              Container(
                                                width: 11,
                                                height: 11,
                                                decoration: const BoxDecoration(
                                                  color: Color(0xFF1D4ED8),
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                              const Positioned(
                                                top: 13,
                                                child: Text(
                                                  'あなた',
                                                  style: TextStyle(
                                                    fontSize: 9.5,
                                                    fontWeight: FontWeight.w700,
                                                    color: Color(0xFF1E293B),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(
                                  width: 36,
                                  child: Text(
                                    '直感',
                                    textAlign: TextAlign.right,
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF1E293B),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(
                          height: 16,
                          child: Center(
                            child: Text(
                              'リアル',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(widget.outcome.typeName,
                      style: Theme.of(context).textTheme.titleMedium),
                  Text(widget.outcome.usedAi ? 'AI診断' : '回答スコアによる診断'),
                  const SizedBox(height: 6),
                  Text(widget.outcome.summaryComment,
                      textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  Container(
                    width: 260,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 15),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEBF1FA),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'ニックネームを設定しよう！(8文字以内)',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          height: 38,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(19),
                            border: isOverLimit
                                ? Border.all(
                                    color: const Color(0xFFD9232E),
                                    width: 1.5,
                                  )
                                : null,
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              const Positioned(
                                left: 14,
                                child: Icon(
                                  Icons.edit,
                                  size: 15,
                                  color: Color(0xFF475569),
                                ),
                              ),
                              TextField(
                                controller: widget.nicknameController,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: Color(0xFF1E293B),
                                ),
                                decoration: const InputDecoration(
                                  border: InputBorder.none,
                                  isDense: true,
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 36,
                                    vertical: 10,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (isOverLimit) ...[
                          const SizedBox(height: 8),
                          Text(
                            'ニックネームは8文字以内で入力してください（現在${nicknameText.length}文字）',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFD9232E),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: 88,
                    height: 32,
                    child: ElevatedButton(
                      onPressed: canProceed ? widget.onNext : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1D4ED8),
                        foregroundColor: Colors.white,
                        disabledBackgroundColor:
                            const Color(0xFF1D4ED8).withOpacity(0.45),
                        disabledForegroundColor: Colors.white70,
                        elevation: 0,
                        padding: EdgeInsets.zero,
                        shape: const StadiumBorder(),
                      ),
                      child: const Text(
                        'つぎへ',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// blue_i.png と red_exclamation.png を診断結果タイトル周りに配置するヘッダー
class _ResultHeaderBurst extends StatelessWidget {
  const _ResultHeaderBurst();

  Widget _buildMark({
    required String assetPath,
    required double width,
    required double height,
    required double angle,
  }) {
    return Transform.rotate(
      angle: angle,
      child: Image.asset(
        assetPath,
        width: width,
        height: height,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => SizedBox(width: width, height: height),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 290,
      height: 156,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Positioned(
            left: 16,
            top: 22,
            child: _buildMark(
              assetPath: 'assets/images/blue_i.png',
              width: 28,
              height: 40,
              angle: -0.18,
            ),
          ),
          Positioned(
            left: 76,
            top: 4,
            child: _buildMark(
              assetPath: 'assets/images/red_exclamation.png',
              width: 18,
              height: 28,
              angle: -0.35,
            ),
          ),
          Positioned(
            right: 88,
            top: 4,
            child: _buildMark(
              assetPath: 'assets/images/blue_i.png',
              width: 18,
              height: 26,
              angle: 0.25,
            ),
          ),
          Positioned(
            right: 46,
            top: 8,
            child: _buildMark(
              assetPath: 'assets/images/red_exclamation.png',
              width: 34,
              height: 48,
              angle: 0.34,
            ),
          ),
          Positioned(
            right: 16,
            top: 52,
            child: _buildMark(
              assetPath: 'assets/images/blue_i.png',
              width: 22,
              height: 32,
              angle: 0.28,
            ),
          ),
          Positioned(
            left: 4,
            bottom: 18,
            child: _buildMark(
              assetPath: 'assets/images/red_exclamation.png',
              width: 34,
              height: 48,
              angle: -0.45,
            ),
          ),
          Positioned(
            left: 72,
            bottom: 4,
            child: _buildMark(
              assetPath: 'assets/images/red_exclamation.png',
              width: 18,
              height: 28,
              angle: 0.22,
            ),
          ),
          Positioned(
            right: 54,
            bottom: 4,
            child: _buildMark(
              assetPath: 'assets/images/blue_i.png',
              width: 20,
              height: 30,
              angle: -0.16,
            ),
          ),
          const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: 10),
              Text(
                '診断結果',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0F172A),
                ),
              ),
              SizedBox(height: 6),
              Text(
                'あなたのiタイプは...',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0F172A),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AxisCrossPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF1E293B)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    final midX = size.width / 2;
    final midY = size.height / 2;

    canvas.drawLine(Offset(midX, 0), Offset(midX, size.height), paint);
    canvas.drawLine(Offset(0, midY), Offset(size.width, midY), paint);

    canvas.drawLine(Offset(midX, 0), Offset(midX - 4, 5), paint);
    canvas.drawLine(Offset(midX, 0), Offset(midX + 4, 5), paint);

    canvas.drawLine(
        Offset(midX, size.height), Offset(midX - 4, size.height - 5), paint);
    canvas.drawLine(
        Offset(midX, size.height), Offset(midX + 4, size.height - 5), paint);

    canvas.drawLine(Offset(0, midY), Offset(5, midY - 4), paint);
    canvas.drawLine(Offset(0, midY), Offset(5, midY + 4), paint);

    canvas.drawLine(
        Offset(size.width, midY), Offset(size.width - 5, midY - 4), paint);
    canvas.drawLine(
        Offset(size.width, midY), Offset(size.width - 5, midY + 4), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// 最後の画面（「これが、あなたの最初の投稿になります！」＋Q6・Q7カード＋「投稿して始める！」）
class _FirstPostPreviewView extends StatelessWidget {
  final String nickname;
  final String q6Text;
  final String q7Text;
  final VoidCallback onPostAndStart;

  const _FirstPostPreviewView({
    required this.nickname,
    required this.q6Text,
    required this.q7Text,
    required this.onPostAndStart,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight:
                  (constraints.maxHeight - 72).clamp(0.0, double.infinity),
            ),
            child: SizedBox(
              width: double.infinity,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const _BurstExclamationMark(),
                  const SizedBox(height: 16),
                  RichText(
                    textAlign: TextAlign.center,
                    text: const TextSpan(
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1E293B),
                        height: 1.5,
                      ),
                      children: [
                        TextSpan(text: 'これが、あなたの\n'),
                        TextSpan(
                          text: '最初の投稿',
                          style: TextStyle(
                            color: Color(0xFF1D4ED8),
                          ),
                        ),
                        TextSpan(text: 'になります！'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  _PreviewAnswerCard(
                    badgeText: 'Q6',
                    question: '「!」この形、\n何に見える？',
                    answer: q6Text,
                  ),
                  const SizedBox(height: 16),
                  _PreviewAnswerCard(
                    badgeText: 'Q7',
                    question: 'Q6でそう見えたのは、\nどうして？',
                    answer: q7Text,
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'みんながどんな形に見えたのか、\nさっそく投稿を見てみよう！',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF64748B),
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: 146,
                    height: 38,
                    child: ElevatedButton(
                      onPressed: onPostAndStart,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1D4ED8),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: EdgeInsets.zero,
                        shape: const StadiumBorder(),
                      ),
                      child: const Text(
                        '投稿して始める！',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PreviewAnswerCard extends StatelessWidget {
  final String badgeText;
  final String question;
  final String answer;

  const _PreviewAnswerCard({
    required this.badgeText,
    required this.question,
    required this.answer,
  });

  @override
  Widget build(BuildContext context) {
    final hasAnswer = answer.trim().isNotEmpty;

    return Container(
      width: 276,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFCBD5E1),
          width: 1.4,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFF1D4ED8),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              badgeText,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  question,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1E293B),
                    height: 1.45,
                  ),
                ),
                if (hasAnswer) ...[
                  const SizedBox(height: 6),
                  Text(
                    answer,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF334155),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}