/*
 * Author: Anton Ustinoff <https://github.com/ziqq> | <a.a.ustinoff@gmail.com>
 * Date: 01 December 2026
 */

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:meta/meta.dart';

/// Returns the layout height of [text] in logical pixels using the text
/// settings inherited from [context].
///
/// Pass `null` as [text] to measure the typical height of one line for
/// placeholders. For known text, [maxWidth] is the available width of the
/// text itself. [maxLines], [softWrap], and [overflow] default to the same
/// inherited settings as [Text].
@internal
double computeTextHeight(
  BuildContext context,
  TextStyle textStyle,
  String? text, {
  int? maxLines,
  bool? softWrap,
  TextOverflow? overflow,
  double maxWidth = double.infinity,
}) {
  final defaultTextStyle = DefaultTextStyle.of(context);
  final effectiveStyle = defaultTextStyle.style
      .merge(textStyle)
      .copyWith(
        height: MediaQuery.maybeLineHeightScaleFactorOverrideOf(context),
        letterSpacing: MediaQuery.maybeLetterSpacingOverrideOf(context),
        wordSpacing: MediaQuery.maybeWordSpacingOverrideOf(context),
        fontWeight: MediaQuery.boldTextOf(context) ? .bold : null,
      );
  final effectiveOverflow =
      overflow ?? effectiveStyle.overflow ?? defaultTextStyle.overflow;
  final wraps = softWrap ?? defaultTextStyle.softWrap;
  final textPainter = TextPainter(
    textHeightBehavior:
        defaultTextStyle.textHeightBehavior ??
        DefaultTextHeightBehavior.maybeOf(context),
    ellipsis: effectiveOverflow == .ellipsis ? '…' : null,
    maxLines: maxLines ?? defaultTextStyle.maxLines,
    textScaler: MediaQuery.textScalerOf(context),
    locale: Localizations.maybeLocaleOf(context),
    textDirection: Directionality.of(context),
    text: TextSpan(text: text, style: effectiveStyle),
  );
  try {
    if (text == null) return textPainter.preferredLineHeight;
    textPainter.layout(
      maxWidth: wraps || effectiveOverflow == .ellipsis
          ? maxWidth
          : double.infinity,
    );
    return textPainter.height;
  } finally {
    textPainter.dispose();
  }
}

/// Returns the largest layout height of [labels] in logical pixels, or zero
/// when [labels] is empty.
///
/// Each label provides its own style and text. A `null` text uses the typical
/// height of one line. All labels share the same layout options.
@internal
double computeMaxTextHeight(
  BuildContext context,
  Iterable<(TextStyle, String?)> labels, {
  int? maxLines,
  bool? softWrap,
  TextOverflow? overflow,
  double maxWidth = double.infinity,
}) {
  var height = 0.0;
  for (final (style, text) in labels) {
    height = math.max(
      height,
      computeTextHeight(
        context,
        style,
        text,
        maxLines: maxLines,
        softWrap: softWrap,
        overflow: overflow,
        maxWidth: maxWidth,
      ),
    );
  }
  return height;
}
