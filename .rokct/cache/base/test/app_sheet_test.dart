// Copyright (c) 2026 ROKCT INTELLIGENCE (PTY) LTD
// SPDX-License-Identifier: AGPL-3.0-only

import 'package:base_sdk/src/presentation/components/app_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  Widget host(Future<void> Function(BuildContext) open) => ScreenUtilInit(
    designSize: const Size(375, 812),
    builder: (_, __) => MaterialApp(
      home: Builder(
        builder: (ctx) => Scaffold(
          body: TextButton(
            key: const ValueKey('open'),
            onPressed: () => open(ctx),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );

  // The drag handle is the 32x4 bar the sheet draws at its top.
  final handle = find.byWidgetPredicate(
    (w) =>
        w is Container &&
        w.constraints == BoxConstraints.tightFor(width: 32, height: 4),
  );

  testWidgets('the drag handle is drawn inside the sheet paper', (t) async {
    await t.pumpWidget(
      host((ctx) => showAppSheet<void>(ctx, (_) => const Text('body'))),
    );
    await t.tap(find.byKey(const ValueKey('open')));
    await t.pumpAndSettle();

    final paper = find.ancestor(
      of: handle,
      matching: find.byWidgetPredicate(
        (w) =>
            w is Material &&
            w.color == AppSheetLook.fromAppStyle(Brightness.light).paper,
      ),
    );
    expect(handle, findsOneWidget);
    expect(paper, findsOneWidget);
    // The paper starts at or above the handle, so the handle is not on the backdrop.
    expect(t.getTopLeft(paper).dy <= t.getTopLeft(handle).dy, isTrue);
    expect(t.getBottomLeft(handle).dy <= t.getBottomLeft(paper).dy, isTrue);
  });

  testWidgets('a choice with leading draws it in place of the icon', (t) async {
    await t.pumpWidget(
      host(
        (ctx) => askAppMenu<int>(ctx, [
          const AppSheetChoice(
            1,
            Icons.map_outlined,
            'Logo map',
            leading: ColoredBox(key: ValueKey('logo'), color: Colors.red),
          ),
        ]),
      ),
    );
    await t.tap(find.byKey(const ValueKey('open')));
    await t.pumpAndSettle();

    expect(find.byKey(const ValueKey('logo')), findsOneWidget);
    expect(find.byIcon(Icons.map_outlined), findsNothing);
    expect(t.getSize(find.byKey(const ValueKey('logo'))), const Size(32, 32));
  });
}
