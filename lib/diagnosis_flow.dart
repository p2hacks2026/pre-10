import 'package:flutter/material.dart';
import 'models.dart';
import 'common_widgets.dart';

class DiagnosisScreen extends StatefulWidget {
  final AppStore store;
  final VoidCallback onCompleted;

  const DiagnosisScreen({
    super.key,
    required this.store,
    required this.onCompleted,
  });

  @override
  State<DiagnosisScreen> createState() => _DiagnosisScreenState();
}

class _DiagnosisScreenState extends State<DiagnosisScreen> {
  int _step = 0;

  late final TextEditingController _q6Controller;
  late final TextEditingController _q7Controller;
  late final TextEditingController _nickController;

  static const List _paletteColors = [
    Color(0xFFFADBD8),
    Color(0xFFD6EAF8),
    Color(0xFFFCF3CF),
    Color(0xFFD5F5E3),
    Color(0xFFE8DAEF),
    Color(0xFFFDEBD0),
    Color(0xFFF06292),
    Color(0xFFB3E5FC),
    Color(0xFFFFFFFF),
    Color(0xFFBDBDBD),
  ];

  @override
  void initState() {
    super.initState();
    _q6Controller = TextEditingController(text: widget.store.diagnosis.q6Text);
    _q7Controller = TextEditingController(text: widget.store.diagnosis.q7Text);
    _nickController =
        TextEditingController(text: widget.store.diagnosis.nickname);
  }

  @override
  void dispose() {
    _q6Controller.dispose();
    _q7Controller.dispose();
    _nickController.dispose();
    super.dispose();
  }

  void _nextStep() {
    setState(() {
      if (_step == 6 && _q6Controller.text.trim().isNotEmpty) {
        widget.store.diagnosis.q6Text = _q6Controller.text.trim();
      }
      if (_step == 7 && _q7Controller.text.trim().isNotEmpty) {
        widget.store.diagnosis.q7Text = _q7Controller.text.trim();
      }
      if (_step < 9) {
        _step++;
      } else {
        widget.store.updateNickname(_nickController.text);
        widget.onCompleted();
      }
    });
  }

  void _prevStep() {
    if (_step > 0) {
      setState(() => _step--);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_step == 0) {
      return CornerDecoratedScaffold(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const IExclamationLogo(size: 72, showConfetti: true),
                const SizedBox(height: 16),
                const Text(
                  'さあ、はじめよう！',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                const Text(
                  '「！」についての質問で、\n自分の「i」タイプを診断しよう！',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, height: 1.6),
                ),
                const SizedBox(height: 36),
                PrimaryPillButton(
                  label: '診断をはじめる',
                  onPressed: _nextStep,
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_step >= 1 && _step <= 7) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.chevron_left),
                      onPressed: _prevStep,
                    ),
                    Expanded(
                      child: Row(
                        children: List.generate(7, (idx) {
                          final filled = idx < _step;
                          return Expanded(
                            child: Container(
                              height: 5,
                              margin: const EdgeInsets.symmetric(horizontal: 2),
                              decoration: BoxDecoration(
                                color: filled
                                    ? AppColors.primaryBlue
                                    : AppColors.borderGray,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                    const SizedBox(width: 24),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 22, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlue,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Q$_step',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Expanded(child: _buildQuestionBody(_step)),
                PrimaryPillButton(
                  label: _step == 7 ? '診断結果を見る' : 'つぎへ',
                  backgroundColor: _step == 7
                      ? AppColors.accentRed
                      : AppColors.primaryBlue,
                  onPressed: _nextStep,
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_step == 8) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const SizedBox(height: 8),
                const Text(
                  '診断結果',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                const Text(
                  'あなたのiタイプは...',
                  style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
                const SizedBox(height: 20),
                QuadrantMapCard(position: widget.store.diagnosis.position),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.softBlueBg,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'ニックネームを設定しよう',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _nickController,
                        textAlign: TextAlign.center,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding:
                              const EdgeInsets.symmetric(horizontal: 12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                PrimaryPillButton(label: 'つぎへ', onPressed: _nextStep),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const IExclamationLogo(size: 64, showConfetti: true),
              const SizedBox(height: 14),
              const Text(
                'これが、あなたの',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              const Text(
                '最初の投稿になります！',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryBlue,
                ),
              ),
              const SizedBox(height: 22),
              _PreviewCard(
                badge: 'Q6',
                question: '「！」この形、何に見える？',
                answer: _q6Controller.text,
              ),
              const SizedBox(height: 14),
              _PreviewCard(
                badge: 'Q7',
                question: 'Q6でそう答えたのは、どうして？',
                answer: _q7Controller.text,
              ),
              const SizedBox(height: 22),
              const Text(
                'あなたの「！」が誰かの発見になる！\nさっそく投稿してみよう！',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
              const SizedBox(height: 22),
              PrimaryPillButton(
                label: '投稿してはじめる',
                onPressed: _nextStep,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuestionBody(int step) {
    final diag = widget.store.diagnosis;

    switch (step) {
      case 1:
        final pickedColor = _paletteColors[diag.selectedColorIndex] as Color;
        return Column(
          children: [
            const Text(
              '「！」に色を塗るとしたら\n何色？',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 170,
              width: 120,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (pickedColor != Colors.white)
                    Container(
                      width: 84,
                      height: 155,
                      decoration: BoxDecoration(
                        color: pickedColor.withAlpha(140),
                        borderRadius: BorderRadius.circular(42),
                      ),
                    ),
                  Image.asset(
                    'assets/images/exclamation_outline.png',
                    height: 165,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 54,
                          height: 105,
                          decoration: BoxDecoration(
                            color: pickedColor,
                            borderRadius: BorderRadius.circular(28),
                            border:
                                Border.all(color: AppColors.textDark, width: 6),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: pickedColor,
                            shape: BoxShape.circle,
                            border:
                                Border.all(color: AppColors.textDark, width: 6),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 14,
              runSpacing: 14,
              alignment: WrapAlignment.center,
              children: List.generate(_paletteColors.length, (i) {
                final selected = diag.selectedColorIndex == i;
                final color = _paletteColors[i] as Color;
                return GestureDetector(
                  onTap: () => setState(() => diag.selectedColorIndex = i),
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected
                            ? AppColors.primaryBlue
                            : AppColors.borderGray,
                        width: selected ? 2.5 : 1.2,
                      ),
                    ),
                  ),
                );
              }),
            ),
          ],
        );

      case 2:
        const words = ['驚き', 'びっくり', 'ひらめき', '発見', '怒り', '注意'];
        return Column(
          children: [
            const Text(
              '「！」を見たときに\n思い浮かぶ言葉は？',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 36),
            Wrap(
              spacing: 12,
              runSpacing: 14,
              alignment: WrapAlignment.center,
              children: words.map((w) {
                return _ChoiceChipBox(
                  label: w,
                  width: 130,
                  selected: diag.q2Word == w,
                  onTap: () => setState(() => diag.q2Word = w),
                );
              }).toList(),
            ),
          ],
        );

      case 3:
        const choices = ['よくつける', 'ときどきつける', 'あまりつけない', 'ほとんどつけない'];
        return _SingleColumnChoices(
          title: '「！」を自分の文章や\nメッセージの文末につける？',
          choices: choices,
          selectedValue: diag.q3Choice,
          onSelect: (v) => setState(() => diag.q3Choice = v),
        );

      case 4:
        const choices = [
          '情報の強調・整理',
          '感情や共感の表現',
          '自分の考えのきっかけ',
          'そこから広がる発想',
        ];
        return _SingleColumnChoices(
          title: '自分の文章に「！」を\n使うときの役割は？',
          choices: choices,
          selectedValue: diag.q4Choice,
          onSelect: (v) => setState(() => diag.q4Choice = v),
        );

      case 5:
        const choices = ['よくつける', 'ときどきつける', 'あまりつけない', 'ほとんどつけない'];
        return _SingleColumnChoices(
          title: '「！」をつけた文章や\nメッセージを友達にも送る？',
          choices: choices,
          selectedValue: diag.q5Choice,
          onSelect: (v) => setState(() => diag.q5Choice = v),
        );

      case 6:
        return Column(
          children: [
            const Text(
              '「！」この形、何に見える？',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            const Text(
              '!',
              style: TextStyle(fontSize: 110, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _q6Controller,
              decoration: InputDecoration(
                hintText: '例：お花に見えた！',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        );

      default:
        return Column(
          children: [
            const Text(
              'Q6でそう答えたのは、\nどうして？',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 28),
            TextField(
              controller: _q7Controller,
              maxLines: 5,
              decoration: InputDecoration(
                hintText: '理由を自由に書いてみよう',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ],
        );
    }
  }
}

class _SingleColumnChoices extends StatelessWidget {
  final String title;
  final List choices;
  final String selectedValue;
  final ValueChanged<String> onSelect;

  const _SingleColumnChoices({
    required this.title,
    required this.choices,
    required this.selectedValue,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 32),
        ...choices.map(
          (raw) {
            final c = raw as String;
            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: _ChoiceChipBox(
                label: c,
                width: 240,
                selected: selectedValue == c,
                onTap: () => onSelect(c),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _ChoiceChipBox extends StatelessWidget {
  final String label;
  final double width;
  final bool selected;
  final VoidCallback onTap;

  const _ChoiceChipBox({
    required this.label,
    required this.width,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          color: selected ? AppColors.softBlueBg : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: selected ? AppColors.primaryBlue : AppColors.borderGray,
            width: selected ? 1.8 : 1.0,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
            color: AppColors.textDark,
          ),
        ),
      ),
    );
  }
}

class _PreviewCard extends StatelessWidget {
  final String badge;
  final String question;
  final String answer;

  const _PreviewCard({
    required this.badge,
    required this.question,
    required this.answer,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderGray),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.primaryBlue,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              badge,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  question,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (answer.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    answer,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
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
