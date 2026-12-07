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
// FloatingNavNotice: a one-line notice INSIDE the floating nav (the
// subscription due / storage warning). In the tab pill it sits above the
// tabs and the pill grows up only; in the chat box it sits at the top.
// Absent by default; its action and close cross call back.

import 'package:base_sdk/base_sdk.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

FloatingNavTabsMode _tabs({FloatingNavNotice? notice}) {
  return FloatingNavTabsMode(
    tabs: const [
      FloatingNavTab(selectIcon: Icons.home, unSelectIcon: Icons.home_outlined, label: 'Home'),
      FloatingNavTab(selectIcon: Icons.star, unSelectIcon: Icons.star_border, label: 'Star'),
      FloatingNavTab(selectIcon: Icons.chat, unSelectIcon: Icons.chat_outlined, label: 'Chat'),
      FloatingNavTab(selectIcon: Icons.person, unSelectIcon: Icons.person_outline, label: 'Me'),
    ],
    currentIndex: 0,
    onSelect: (_) {},
    notice: notice,
  );
}

Widget _host(FloatingNavMode mode) {
  return ProviderScope(
    child: ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (context, _) => MaterialApp(
        home: Scaffold(
          body: Align(alignment: Alignment.bottomCenter, child: FloatingBottomNav(mode: mode)),
        ),
      ),
    ),
  );
}

const _strip = ValueKey('floating_nav.notice');

void main() {
  testWidgets('no notice by default', (tester) async {
    await tester.pumpWidget(_host(_tabs()));
    await tester.pumpAndSettle();
    expect(find.byKey(_strip), findsNothing);
  });

  testWidgets('notice sits above the pill and calls back', (tester) async {
    var acted = 0;
    var dismissed = 0;
    await tester.pumpWidget(_host(_tabs(
      notice: FloatingNavNotice(
        message: 'Your plan renews in 2 days',
        actionLabel: 'View plan',
        onAction: () => acted++,
        onDismiss: () => dismissed++,
      ),
    )));
    await tester.pumpAndSettle();
    expect(find.text('Your plan renews in 2 days'), findsOneWidget);
    final strip = tester.getRect(find.byKey(_strip));
    final tab = tester.getRect(find.byIcon(Icons.home));
    expect(strip.bottom, lessThanOrEqualTo(tab.top));
    await tester.tap(find.byKey(const ValueKey('floating_nav.notice.action')));
    await tester.tap(find.byKey(const ValueKey('floating_nav.notice.dismiss')));
    expect(acted, 1);
    expect(dismissed, 1);
  });

  testWidgets('the pill grows up only and the notice keeps one line', (tester) async {
    await tester.pumpWidget(_host(_tabs()));
    await tester.pumpAndSettle();
    final home = tester.getRect(find.byIcon(Icons.home));
    final star = tester.getRect(find.byIcon(Icons.star_border));
    await tester.pumpWidget(_host(_tabs(
      notice: FloatingNavNotice(
        message: 'A very long warning that would never fit on the pill in one line',
        actionLabel: 'Fix',
        onDismiss: () {},
      ),
    )));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    // Same tab positions sideways: the pill did not get wider.
    expect(tester.getRect(find.byIcon(Icons.home)).left, closeTo(home.left, 0.01));
    expect(tester.getRect(find.byIcon(Icons.star_border)).right, closeTo(star.right, 0.01));
    final text = tester.widget<Text>(find.textContaining('A very long warning'));
    expect(text.maxLines, 1);
  });

  testWidgets('the chat box carries the notice inside, above the field', (tester) async {
    var acted = 0;
    await tester.pumpWidget(_host(FloatingNavControlsMode(
      actions: const [],
      input: const FloatingNavInput(placeholder: 'Message'),
      notice: FloatingNavNotice(message: 'Subscription due', actionLabel: 'Renew', onAction: () => acted++),
    )));
    await tester.pumpAndSettle();
    final strip = tester.getRect(find.byKey(_strip));
    expect(strip.bottom, lessThanOrEqualTo(tester.getRect(find.byType(TextField)).top));
    await tester.tap(find.text('Renew'));
    expect(acted, 1);
  });
}
