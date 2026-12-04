/*
 * Author: Anton Ustinoff <https://github.com/ziqq> | <a.a.ustinoff@gmail.com>
 * Date: 01 December 2026
 */

import 'package:flutter/widgets.dart';
import 'package:flutter_simple_country_picker/src/util/util.dart';
import 'package:flutter_test/flutter_test.dart';

void main() => group('util -', () {
  group('computeTextHeight -', () {
    testWidgets('matches wrapping, scaling and ellipsis in RTL text', (
      tester,
    ) async {
      const label = 'مرحبا Flutter ١٢٣ مرحبا Flutter ١٢٣ مرحبا Flutter ١٢٣';
      const style = TextStyle(fontWeight: .w600);
      const width = 130.0;
      await tester.pumpWidget(
        const MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(1.5)),
          child: Directionality(
            textDirection: .rtl,
            child: Center(
              child: SizedBox(
                width: width,
                child: DefaultTextStyle(
                  style: TextStyle(fontSize: 18, height: 1.4),
                  maxLines: 2,
                  overflow: .ellipsis,
                  child: Text(label, style: style),
                ),
              ),
            ),
          ),
        ),
      );

      final text = find.text(label);
      final context = tester.element(text);
      final height = computeTextHeight(context, style, label, maxWidth: width);

      expect(height, tester.getSize(text).height);
      expect(height, greaterThan(computeTextHeight(context, style, null)));
    });

    testWidgets('matches text without wrapping for clip and ellipsis', (
      tester,
    ) async {
      const label = 'A label longer than the available width';
      const style = TextStyle(fontSize: 18);
      const width = 72.0;
      for (final overflow in [TextOverflow.clip, TextOverflow.ellipsis]) {
        await tester.pumpWidget(
          Directionality(
            textDirection: .ltr,
            child: Center(
              child: SizedBox(
                width: width,
                child: Text(
                  label,
                  style: style,
                  softWrap: false,
                  overflow: overflow,
                ),
              ),
            ),
          ),
        );

        final text = find.text(label);
        final height = computeTextHeight(
          tester.element(text),
          style,
          label,
          maxWidth: width,
          softWrap: false,
          overflow: overflow,
        );
        expect(height, tester.getSize(text).height);
      }
    });
  });

  group('computeMaxTextHeight -', () {
    testWidgets('returns the height of the tallest rendered label', (
      tester,
    ) async {
      const longStyle = TextStyle(fontSize: 20, height: 1.3);
      const shortStyle = TextStyle(fontSize: 12);
      const short = 'Short';
      const long = 'Tall';
      await tester.pumpWidget(
        const Directionality(
          textDirection: .ltr,
          child: Column(
            children: [
              Text(short, style: shortStyle),
              Text(long, style: longStyle),
            ],
          ),
        ),
      );

      final context = tester.element(find.text(short));
      expect(
        computeMaxTextHeight(context, const [
          (shortStyle, short),
          (longStyle, long),
        ]),
        tester.getSize(find.text(long)).height,
      );
      expect(computeMaxTextHeight(context, const []), 0);
    });
  });
});
