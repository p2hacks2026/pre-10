import 'models.dart';

class DiagnosisAnswers {
  final int? q1ColorIndex;
  final String? q2Emotion;
  final String? q3Frequency;
  final String? q4Focus;
  final String? q5Frequency;
  final String? q6WhatItLooksLike;
  final String? q7WhyItLooksLikeThat;

  const DiagnosisAnswers({
    this.q1ColorIndex,
    this.q2Emotion,
    this.q3Frequency,
    this.q4Focus,
    this.q5Frequency,
    this.q6WhatItLooksLike,
    this.q7WhyItLooksLikeThat,
  });
}

class AiDiagnosisAdjustment {
  final double deltaX;
  final double deltaY;
  final String? typeTitle;
  final String? summaryComment;

  const AiDiagnosisAdjustment({
    this.deltaX = 0.0,
    this.deltaY = 0.0,
    this.typeTitle,
    this.summaryComment,
  });
}

class DiagnosisOutcome {
  final double x;
  final double y;
  final double baseX;
  final double baseY;
  final String typeTitle;
  final String summaryComment;
  final bool usedAi;

  const DiagnosisOutcome({
    required this.x,
    required this.y,
    required this.baseX,
    required this.baseY,
    required this.typeTitle,
    required this.summaryComment,
    required this.usedAi,
  });
}

class DiagnosisLogic {
  /// 軸（x = 0, y = 0）から最低限離す距離（-1.0 ~ 1.0 空間想定）
  static const double _minAxisOffset = 0.16;

  static Future<DiagnosisOutcome> resolve({
    required DiagnosisAnswers answers,
    Future<AiDiagnosisAdjustment?> Function(
      DiagnosisAnswers answers,
      double baseX,
      double baseY,
    )? aiAnalyzer,
  }) async {
    final double baseX = _avoidAxisLine(
      _calcBaseX(answers),
      fallbackSign: _fallbackSignForX(answers),
    );
    final double baseY = _avoidAxisLine(
      _calcBaseY(answers),
      fallbackSign: _fallbackSignForY(answers),
    );

    AiDiagnosisAdjustment? aiAdjustment;
    if (aiAnalyzer != null) {
      aiAdjustment = await aiAnalyzer(answers, baseX, baseY);
    }

    return evaluate(
      answers: answers,
      aiAdjustment: aiAdjustment,
      precomputedBaseX: baseX,
      precomputedBaseY: baseY,
    );
  }

  static DiagnosisOutcome evaluate({
    required DiagnosisAnswers answers,
    AiDiagnosisAdjustment? aiAdjustment,
    double? precomputedBaseX,
    double? precomputedBaseY,
  }) {
    final double baseX = precomputedBaseX ??
        _avoidAxisLine(
          _calcBaseX(answers),
          fallbackSign: _fallbackSignForX(answers),
        );
    final double baseY = precomputedBaseY ??
        _avoidAxisLine(
          _calcBaseY(answers),
          fallbackSign: _fallbackSignForY(answers),
        );

    double rawX = baseX + (aiAdjustment?.deltaX ?? 0.0);
    double rawY = baseY + (aiAdjustment?.deltaY ?? 0.0);

    // AI調整後も軸の真上（0付近）に来ないよう押し出す
    final double finalX = _avoidAxisLine(
      rawX,
      fallbackSign: _fallbackSignForX(answers),
    );
    final double finalY = _avoidAxisLine(
      rawY,
      fallbackSign: _fallbackSignForY(answers),
    );

    final String title = aiAdjustment?.typeTitle?.trim().isNotEmpty == true
        ? aiAdjustment!.typeTitle!.trim()
        : _buildTypeTitle(x: finalX, y: finalY);

    final String comment =
        aiAdjustment?.summaryComment?.trim().isNotEmpty == true
            ? aiAdjustment!.summaryComment!.trim()
            : 'あなたの回答から発想の傾向をまとめました。';

    return DiagnosisOutcome(
      x: finalX,
      y: finalY,
      baseX: baseX,
      baseY: baseY,
      typeTitle: title,
      summaryComment: comment,
      usedAi: aiAdjustment != null,
    );
  }

  /// 値が 0 付近（-_minAxisOffset 〜 +_minAxisOffset）に来ないよう押し出す
  static double _avoidAxisLine(double value, {required int fallbackSign}) {
    final double clamped = value.clamp(-0.92, 0.92).toDouble();

    if (clamped.abs() < _minAxisOffset) {
      final int sign = clamped > 0
          ? 1
          : (clamped < 0 ? -1 : (fallbackSign >= 0 ? 1 : -1));
      return sign * _minAxisOffset;
    }
    return clamped;
  }

  static int _fallbackSignForX(DiagnosisAnswers answers) {
    final int hash = (answers.q1ColorIndex ?? 0) + (answers.q2Emotion?.length ?? 0);
    return hash.isEven ? 1 : -1;
  }

  static int _fallbackSignForY(DiagnosisAnswers answers) {
    final int hash =
        (answers.q3Frequency?.length ?? 0) + (answers.q4Focus?.length ?? 0);
    return hash.isEven ? 1 : -1;
  }

  /// X軸: 現実的（マイナス）〜 抽象的（プラス）
  static double _calcBaseX(DiagnosisAnswers answers) {
    double score = 0.0;

    if (answers.q1ColorIndex != null) {
      // 色インデックスに応じて左右に散らす（0.0になりにくいようオフセット）
      score += ((answers.q1ColorIndex! % 5) - 2) * 0.22 + 0.05;
    }

    switch (answers.q4Focus) {
      case '発想の仕組み・理由':
        score -= 0.35;
        break;
      case '自分に活かせそうか':
        score -= 0.25;
        break;
      case 'どんな背景・気持ちか':
        score += 0.25;
        break;
      case 'そこから広がる世界':
        score += 0.42;
        break;
    }

    final q6Len = answers.q6WhatItLooksLike?.trim().length ?? 0;
    if (q6Len > 0) {
      score += q6Len >= 6 ? 0.14 : -0.14;
    }

    return score.clamp(-0.92, 0.92);
  }

  /// Y軸: ひらめき浅さ（マイナス）〜 ひらめき深さ（プラス）
  static double _calcBaseY(DiagnosisAnswers answers) {
    double score = 0.0;

    switch (answers.q3Frequency) {
      case 'よくつける':
        score -= 0.22;
        break;
      case 'ときどきつける':
        score -= 0.08;
        break;
      case 'あまりつけない':
        score += 0.18;
        break;
      case 'ほとんどつけない':
        score += 0.32;
        break;
    }

    final q5Len = answers.q5Frequency?.trim().length ?? 0;
    final q7Len = answers.q7WhyItLooksLikeThat?.trim().length ?? 0;
    final totalTextLen = q5Len + q7Len;

    if (totalTextLen >= 20) {
      score += 0.36;
    } else if (totalTextLen >= 8) {
      score += 0.18;
    } else {
      score -= 0.14;
    }

    return score.clamp(-0.92, 0.92);
  }

  static String _buildTypeTitle({required double x, required double y}) {
    final horiz = x >= 0 ? '抽象' : '現実';
    final vert = y >= 0 ? '深掘り' : '直感';
    return '$horiz×$vertタイプ';
  }
}