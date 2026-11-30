// Copyright (c) 2026 ROKCT INTELLIGENCE (PTY) LTD
//
// This program is free software: you can redistribute it and/or modify
// it under the terms of the GNU Affero General Public License as published
// by the Free Software Foundation, version 3.
//
// This program is distributed in the hope that it will be useful,
// but WITHOUT ANY WARRANTY; without even the implied warranty of
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
// GNU Affero General Public License for more details.
//
// You should have received a copy of the GNU Affero General Public License
// along with this program. If not, see <https://www.gnu.org/licenses/>.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shimmer/shimmer.dart';

import 'package:base_sdk/src/presentation/components/loading/skeleton.dart';

void main() {
  Widget host(Widget child, {Brightness b = Brightness.light}) => MaterialApp(
        theme: ThemeData(brightness: b),
        home: Scaffold(body: child),
      );

  testWidgets('SkeletonBox takes the real element size and shape',
      (WidgetTester tester) async {
    await tester.pumpWidget(host(const Center(
      child: SkeletonBox(width: 54, height: 54, radius: 14),
    )));
    expect(tester.getSize(find.byType(SkeletonBox)), const Size(54, 54));
    await tester.pumpWidget(host(const Center(child: SkeletonBox.circle(size: 40))));
    final Container c = tester.widget(find.descendant(
        of: find.byType(SkeletonBox), matching: find.byType(Container)));
    expect((c.decoration! as BoxDecoration).shape, BoxShape.circle);
  });

  testWidgets('SkeletonText keeps the line height of the real text',
      (WidgetTester tester) async {
    await tester.pumpWidget(host(const Center(
      child: SkeletonText(width: 80, fontSize: 12),
    )));
    expect(tester.getSize(find.byType(SkeletonText)).height, 16);
  });

  for (final Brightness b in Brightness.values) {
    testWidgets('SkeletonList.tiles shimmers rows of varied width ($b)',
        (WidgetTester tester) async {
      await tester.pumpWidget(host(SkeletonList.tiles(count: 3), b: b));
      expect(find.byType(Shimmer), findsOneWidget);
      expect(find.byType(SkeletonListTile), findsNWidgets(3));
      final List<double> widths = find
          .byType(SkeletonText)
          .evaluate()
          .map((Element e) => (e.widget as SkeletonText).width)
          .toList();
      expect(widths.toSet().length, greaterThan(1));
    });
  }
}
