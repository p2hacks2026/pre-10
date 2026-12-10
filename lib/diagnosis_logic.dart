import 'package:flutter/material.dart';

/// 診断の回答データ（既存の DiagnosisAnswers がある場合はそちらに揃えてください）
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
  /// Q1〜Q5のベース座標に対する補正値（例: -0.3 〜 +0.3）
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

/// 2軸マップ・結果画面に渡す最終結果
class DiagnosisOutcome {
  /// -1.0 〜 +1.0 の範囲に正規化した座標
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

/// Q1〜Q5のルール計算と、Q5〜Q7のAI補正をまとめるエンジン
class DiagnosisLogic {
  /// AIが1回で動かせる座標補正の最大幅（極端な飛びすぎを防止）
  static const double maxAiDelta = 0.30;

  /// Q1〜Q5からベース座標（-1.0 〜 +1.0）を計算する
  static ({double x, double y}) calculateBaseCoordinates(
    DiagnosisAnswers answers,
  ) {
    double rawX = 0.0;
    double rawY = 0.0;

    // Q2: 真っ先に浮かぶ感情
    switch (answers.q2Emotion) {
      case 'びっくり':
        rawX += 0.35;
        rawY += 0.25;
        break;
      case 'うれしい':
        rawX += 0.35;
        rawY += 0.45;
        break;
      case '危険':
      case '焦り':
        rawY -= 0.45;
        break;
      case 'ショック':
      case '怒り':
        rawY -= 0.25;
        rawX += 0.20;
        break;
    }

    // Q3: 語尾につける頻度
    rawX += _frequencyWeight(answers.q3Frequency) * 0.35;

    // Q4: 作品に衝撃を受けたとき一番気になること
    switch (answers.q4Focus) {
      case '発想の仕組み・理由':
        rawX -= 0.45;
        rawY -= 0.25;
        break;
      case 'どんな背景・気持ちか':
        rawY += 0.45;
        break;
      case '自分に活かせそうか':
        rawX -= 0.25;
        rawY += 0.25;
        break;
      case 'そこから広がる世界':
        rawX += 0.55;
        rawY += 0.25;
        break;
    }

    // Q5: 「夜中に『!』の下の点が抜け出した。どこへ行った？」（自由記述）
    // 記述量・広がり感で軽く補正（メインの解釈は aiAnalyzer 側で行う想定）
    final q5Text = (answers.q5Frequency ?? '').trim();
    if (q5Text.isNotEmpty) {
      rawY += 0.10;
      if (q5Text.runes.length >= 12) {
        rawX += 0.12;
      }
    }

    // Q1: 色（10色想定：行・列で微調整）
    if (answers.q1ColorIndex != null) {
      final colOffset = ((answers.q1ColorIndex! % 5) - 2) * 0.06;
      final rowOffset = (answers.q1ColorIndex! < 5) ? 0.05 : -0.05;
      rawX += colOffset;
      rawY += rowOffset;
    }

    return (
      x: _clampCoord(rawX),
      y: _clampCoord(rawY),
    );
  }

  /// Q1〜Q5のベース座標 + Q5/Q6/Q7のAI補正を統合して最終結果を返す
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
        if (ai != null) {
          final clampedDx = ai.deltaX.clamp(-maxAiDelta, maxAiDelta);
          final clampedDy = ai.deltaY.clamp(-maxAiDelta, maxAiDelta);

          final finalX = _clampCoord(base.x + clampedDx);
          final finalY = _clampCoord(base.y + clampedDy);

          return DiagnosisOutcome(
            x: finalX,
            y: finalY,
            baseX: base.x,
            baseY: base.y,
            typeTitle: (ai.typeTitle != null && ai.typeTitle!.trim().isNotEmpty)
                ? ai.typeTitle!.trim()
                : _defaultTypeTitle(finalX, finalY),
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

    return DiagnosisOutcome(
      x: base.x,
      y: base.y,
      baseX: base.x,
      baseY: base.y,
      typeTitle: _defaultTypeTitle(base.x, base.y),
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

  static String _defaultTypeTitle(double x, double y) {
    if (x >= 0 && y >= 0) return 'ひらめき拡張タイプ';
    if (x < 0 && y >= 0) return '共感・背景探究タイプ';
    if (x < 0 && y < 0) return '構造・根拠分析タイプ';
    return '瞬発インパクトタイプ';
  }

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