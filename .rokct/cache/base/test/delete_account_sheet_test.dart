// Copyright (c) 2026 ROKCT INTELLIGENCE (PTY) LTD
// SPDX-License-Identifier: AGPL-3.0-only

import 'package:base_sdk/src/presentation/components/delete_account_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  Widget host(VoidCallback onHeld) => ScreenUtilInit(
    designSize: const Size(375, 812),
    builder: (_, __) => MaterialApp(
      home: Scaffold(
        body: HoldToDeleteButton(
          key: const ValueKey('hold'),
          label: 'Hold to delete account',
          onHeld: onHeld,
        ),
      ),
    ),
  );

  testWidgets('a tap alone never deletes', (t) async {
    var held = 0;
    await t.pumpWidget(host(() => held++));
    await t.tap(find.byKey(const ValueKey('hold')));
    await t.pumpAndSettle();
    expect(held, 0);
  });

  testWidgets('holding until full deletes once', (t) async {
    var held = 0;
    await t.pumpWidget(host(() => held++));
    final g = await t.startGesture(
      t.getCenter(find.byKey(const ValueKey('hold'))),
    );
    for (var i = 0; i < 20; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    await g.up();
    await t.pumpAndSettle();
    expect(held, 1);
  });
}
