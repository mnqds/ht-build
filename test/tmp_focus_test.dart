import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:social_simulator/data/zfb_data.dart';
import 'package:social_simulator/models/chat.dart';
import 'package:social_simulator/pages/alipay/zfb_chat_detail_page.dart';
import 'package:social_simulator/widgets/common/app_scale.dart';

FocusNode _editableFocus(WidgetTester tester) =>
    tester.widget<EditableText>(find.byType(EditableText).first).focusNode!;

void main() {
  testWidgets('B: real zfb chat page', (tester) async {
    void log(String s) {
      stdout.writeln('>>> $s');
    }

    tester.view.devicePixelRatio = 3;
    tester.view.physicalSize = const Size(393 * 3, 852 * 3);
    addTearDown(tester.view.reset);

    final c = Contact(
      id: 'u_tmp',
      name: '睡觉充值卡',
      wxId: 'wxid_tmp',
      isAdded: false,
      avatar: 'assets/img/icon_wechat_default_head_image.webp',
    );
    ZfbData.runtimeContacts.add(c);
    final session = ChatSession(
        id: 's_tmp', contactId: 'u_tmp', timeText: '13:06', lastDigest: '');

    log('STEP0 before pumpWidget');
    await tester.pumpWidget(MaterialApp(
      builder: (context, child) => AppScale(child: child!),
      home: ZfbChatDetailPage(session: session),
    ));
    log('STEP1 after pumpWidget exc=${tester.takeException()}');
    await tester.pump();
    log('STEP2 after pump exc=${tester.takeException()}');

    final et = find.byType(EditableText);
    log('STEP3 editable count=${et.evaluate().length}');

    await tester.tap(et.first, warnIfMissed: false);
    await tester.pump();
    log('STEP4 after tap exc=${tester.takeException()} '
        'primary=${_editableFocus(tester).hasPrimaryFocus}');

    tester.view.viewInsets =
        const FakeViewPadding(left: 0, top: 0, right: 0, bottom: 1008);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    log('STEP5 after inset exc=${tester.takeException()} '
        'primary=${_editableFocus(tester).hasPrimaryFocus}');
    expect(_editableFocus(tester).hasPrimaryFocus, isTrue);

    ZfbData.runtimeContacts.removeWhere((e) => e.id == 'u_tmp');
    log('STEP6 done');
  }, timeout: const Timeout(Duration(seconds: 25)));
}
