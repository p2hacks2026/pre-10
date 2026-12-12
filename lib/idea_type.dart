enum IdeaType {
  inspiration('ひらめき拡張タイプ'),
  empathy('共感・背景探究タイプ'),
  impact('瞬発インパクトタイプ'),
  analysis('構造・根拠分析タイプ');

  const IdeaType(this.label);
  final String label;

  static IdeaType fromPosition(num x, num y) {
    if (y >= 0) return x >= 0 ? inspiration : empathy;
    return x >= 0 ? impact : analysis;
  }

  static IdeaType? fromCode(Object? code) {
    for (final type in values) {
      if (type.name == code) return type;
    }
    return null;
  }

  IdeaType get opposite => switch (this) {
    inspiration => analysis,
    analysis => inspiration,
    empathy => impact,
    impact => empathy,
  };
}
