import 'package:flutter/material.dart';
import 'idea_type.dart';

/// 診断の回答データ
class DiagnosisAnswers {
  final int? q1ColorIndex;
  final String? q2Emotion;
  final String? q3Frequency;
  final String? q4Focus;
  final String? q5Frequency;
  final String q6WhatItLooksLike;
  final String q7WhyItLooksLikeThat;

  const DiagnosisAnswers({
    this.q1ColorIndex,
    this.q2Emotion,
    this.q3Frequency,
    this.q4Focus,
    this.q5Frequency,
    this.q6WhatItLooksLike = '',
    this.q7WhyItLooksLikeThat = '',
  });
}

/// AIから返してもらう補正・言語化データ
class AiDiagnosisAdjustment {
  /// Q1〜Q4のベース座標に対する補正値（例: -0.3 〜 +0.3）
  final double deltaX;
  final double deltaY;
  final String? summaryComment;

  const AiDiagnosisAdjustment({
    this.deltaX = 0.0,
    this.deltaY = 0.0,
    this.summaryComment,
  });
}

/// 2軸マップ・結果画面に渡す最終結果
class DiagnosisOutcome {
  /// -1.0 〜 +1.0 の範囲に正規化した座標
  final double x;
  final double y;
  final double baseX;
  final double baseY;
  final String summaryComment;
  final bool usedAi;

  String get typeName => IdeaType.fromPosition(x, y).label;

  const DiagnosisOutcome({
    required this.x,
    required this.y,
    required this.baseX,
    required this.baseY,
    required this.summaryComment,
    required this.usedAi,
  });
}

/// Q1〜Q4のルール計算と、Q5〜Q7のAI補正をまとめるエンジン
class DiagnosisLogic {
  /// AIが1回で動かせる座標補正の最大幅（極端な飛びすぎを防止）
  static const double maxAiDelta = 0.50;

  /// Q1〜Q4からベース座標（-1.0 〜 +1.0）を計算する
  static ({double x, double y}) calculateBaseCoordinates(
    DiagnosisAnswers answers,
  ) {
    // V2: 各設問の選択肢を同じ頻度で選んだ場合に平均が原点になる配点。
    final emotion = switch (answers.q2Emotion?.trim()) {
      'びっくり' || '驚き' => (0.25, 0.25),
      'うれしい' => (0.25, 0.45),
      '危険' || '焦り' => (-0.30, -0.25),
      'ショック' || '怒り' => (0.05, -0.10),
      _ => (0.0, 0.0),
    };
    final focus = switch (answers.q4Focus?.trim()) {
      '発想の仕組み・理由' => (-0.50, -0.50),
      'どんな背景・気持ちか' => (0.10, 0.40),
      '自分に活かせそうか' => (-0.15, 0.05),
      'そこから広がる世界' => (0.55, 0.05),
      _ => (0.0, 0.0),
    };
    final color = answers.q1ColorIndex ?? -1;
    final valid = color >= 0 && color < 10;
    final cx = valid ? ((color % 5) - 2) * 0.06 : 0.0;
    final cy = valid ? (color < 5 ? 0.05 : -0.05) : 0.0;
    final freq = _frequencyWeight(answers.q3Frequency?.trim());
    // Q5〜7はAIによる内容の評価だけを使う。
    return (
      x: _clampCoord(emotion.$1 + focus.$1 + 0.40 * freq + cx),
      y: _clampCoord(emotion.$2 + focus.$2 + cy),
    );
  }

  // 元のAI出力範囲 ±0.30 を維持し、寄与だけを最大 ±0.50 にする。
  static double _weightedDelta(double delta) =>
      delta.clamp(-0.30, 0.30).toDouble() * (maxAiDelta / 0.30);

  // 単調な曲線。0と±1を固定し、中心付近の傾きを1.45倍にする。
  static double _spread(double value) {
    final v = _clampCoord(value);
    return 1.45 * v / (1.0 + 0.45 * v.abs());
  }

  /// Q1〜Q4のベース座標 + Q5/Q6/Q7のAI補正を統合して最終結果を返す
  static Future<DiagnosisOutcome> resolve({
    required DiagnosisAnswers answers,
    Future<AiDiagnosisAdjustment?> Function(
      DiagnosisAnswers answers,
      double baseX,
      double baseY,
    )? aiAnalyzer,
  }) async {
    final base = calculateBaseCoordinates(answers);
    final hasQ5Text = (answers.q5Frequency ?? '').trim().isNotEmpty;
    final hasFreeText = hasQ5Text ||
        answers.q6WhatItLooksLike.trim().isNotEmpty ||
        answers.q7WhyItLooksLikeThat.trim().isNotEmpty;

    if (aiAnalyzer != null && hasFreeText) {
      try {
        final ai = await aiAnalyzer(answers, base.x, base.y);
        if (ai != null && ai.deltaX.isFinite && ai.deltaY.isFinite) {
          debugPrint('Diagnosis V2 usedAi=true');
          final clampedDx = _weightedDelta(ai.deltaX);
          final clampedDy = _weightedDelta(ai.deltaY);

          final finalX = _spread(base.x + clampedDx);
          final finalY = _spread(base.y + clampedDy);

          return DiagnosisOutcome(
            x: finalX,
            y: finalY,
            baseX: base.x,
            baseY: base.y,
            summaryComment:
                (ai.summaryComment != null && ai.summaryComment!.trim().isNotEmpty)
                    ? ai.summaryComment!.trim()
                    : _defaultComment(answers),
            usedAi: true,
          );
        }
      } catch (e, st) {
        debugPrint('AI diagnosis failed, falling back to rule scores: $e');
        debugPrint('$st');
      }
    }

    debugPrint('Diagnosis V2 usedAi=false');
    return DiagnosisOutcome(
      x: _spread(base.x),
      y: _spread(base.y),
      baseX: base.x,
      baseY: base.y,
      summaryComment: _defaultComment(answers),
      usedAi: false,
    );
  }

  static double _frequencyWeight(String? freq) {
    switch (freq) {
      case 'よくつける':
        return 1.0;
      case 'ときどきつける':
        return 0.4;
      case 'あまりつけない':
        return -0.4;
      case 'ほとんどつけない':
        return -1.0;
      default:
        return 0.0;
    }
  }

  static double _clampCoord(double value) => value.clamp(-1.0, 1.0).toDouble();

  static String _defaultComment(DiagnosisAnswers answers) {
    final q5 = (answers.q5Frequency ?? '').trim();
    final q6 = answers.q6WhatItLooksLike.trim();
    final q7 = answers.q7WhyItLooksLikeThat.trim();

    if (q6.isNotEmpty && q7.isNotEmpty) {
      return '「$q6」と感じた理由（$q7）から、あなたならではの着眼点がうかがえます。';
    }
    if (q6.isNotEmpty) {
      return '「$q6」と捉えた視点から、独自の「！」の受け止め方が見えてきました。';
    }
    if (q5.isNotEmpty) {
      return '抜けた点の行方を「$q5」と描いた発想から、自由なイメージの広がりが感じられます。';
    }
    return '質問への回答から、あなたの発想の方向性を整理しました。';
  }
}
