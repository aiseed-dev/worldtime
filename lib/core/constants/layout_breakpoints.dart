/// レイアウトのブレークポイント定数
///
/// 開発憲法9章（Responsive Design）で定めた幅クラスの境界値。
/// レイアウト分岐は必ずこの定数を使い、値を直書きしない。
/// 判定はLayoutBuilderのconstraints.maxWidthで行うこと（デバイス種別での分岐は禁止）。
library;

/// expanded（タブレット・デスクトップ・Web）の下限
const double kBreakpointExpanded = 600.0;

/// 3カラム等、さらに広いレイアウトに切り替える下限
const double kBreakpointWide = 1000.0;

/// 単一コンテンツを中央寄せする際の最大幅（間延び防止）
const double kContentMaxWidth = 640.0;
