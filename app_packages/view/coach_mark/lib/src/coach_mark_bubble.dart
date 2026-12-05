import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:meta/meta.dart';

import 'coach_mark_dismiss_reason.dart';
import 'coach_mark_step.dart';

/// コーチマーク吹き出し（タイトル・本文・主／副ボタン）。
///
/// `tutorial_coach_mark` の [TargetContent] 子として使う。
///
/// Example:
/// ```dart
/// CoachMarkBubble(
///   step: CoachMarkStep(
///     targetId: CoachMarkTargetId.homePeriodTotals,
///     title: 't',
///     body: 'b',
///     primaryLabel: '次へ',
///   ),
///   onDismiss: (_) {},
/// );
/// ```
@internal
final class CoachMarkBubble extends StatelessWidget {
  /// [step] と閉じるコールバックを受け取る。
  ///
  /// Example:
  /// ```dart
  /// CoachMarkBubble(step: step, onDismiss: (_) {});
  /// ```
  const CoachMarkBubble({
    required this.step,
    required this.onDismiss,
    super.key,
  });

  /// 内容外周と要素間の余白（確認ダイアログなどと同値の 16）。
  static const double padding = 16;

  /// 表示内容。
  final CoachMarkStep step;

  /// 閉じたときの理由通知。
  final ValueChanged<CoachMarkDismissReason> onDismiss;

  /// 本文領域に最低限残す行数（タイトル＋本文の読み取り用）。
  static const int _minTextLines = 2;

  /// 文言と主／副ボタンを描く。
  ///
  /// 親帯の高さ上限と画面高さの約半分の小さい方に収める。
  /// ボタン列は実測の高さで下に固定し、本文だけをスクロールする。
  /// ボタン列が大きすぎるときも本文の最低高さは残し、ボタン列側をスクロールさせる。
  ///
  /// Example:
  /// ```dart
  /// bubble.build(context);
  /// ```
  @override
  Widget build(BuildContext context) {
    final secondary = step.secondaryLabel;
    final screen = MediaQuery.sizeOf(context);
    final textScaler = MediaQuery.textScalerOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = math.min(
          screen.width - padding * 2,
          constraints.maxWidth.isFinite
              ? constraints.maxWidth
              : screen.width - padding * 2,
        );
        final parentMax = constraints.hasBoundedHeight
            ? constraints.maxHeight
            : screen.height * 0.45;
        final outerMax = math.max(
          0.0,
          math.min(screen.height * 0.45, parentMax) - padding * 2,
        );
        final innerMax = math.max(0.0, outerMax - padding * 2);
        // 本文とボタン列の間隔を除いた配分可能高さ。極端に狭いときは本文とボタン列を半々にする。
        final available = math.max(0.0, innerMax - padding);
        final textReserve = math.min(
          textScaler.scale(24) * _minTextLines,
          available / 2,
        );
        final footerMax = available - textReserve;

        final buttons = <Widget>[
          if (secondary != null)
            FButton(
              variant: .secondary,
              onPress: () => onDismiss(CoachMarkDismissReason.secondary),
              child: Text(secondary),
            ),
          FButton(
            onPress: () => onDismiss(CoachMarkDismissReason.primary),
            child: Text(step.primaryLabel),
          ),
        ];

        return Semantics(
          label: step.title,
          liveRegion: true,
          child: Padding(
            padding: const EdgeInsets.all(padding),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: maxWidth,
                maxHeight: outerMax,
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: context.theme.colors.background,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(padding),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: padding,
                    children: [
                      Flexible(
                        child: SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: padding,
                            children: [Text(step.title), Text(step.body)],
                          ),
                        ),
                      ),
                      ConstrainedBox(
                        constraints: BoxConstraints(maxHeight: footerMax),
                        child: SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: padding,
                            children: buttons,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
