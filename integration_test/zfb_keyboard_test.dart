// 临时诊断 v2：iOS 模拟器上验证系统键盘是否真实弹起（记录 4 秒内的最大 inset）。
// 跑完即删。
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:social_simulator/data/zfb_data.dart';
import 'package:social_simulator/models/chat.dart';
import 'package:social_simulator/pages/alipay/zfb_address_book_page.dart';
import 'package:social_simulator/pages/alipay/zfb_chat_detail_page.dart';
import 'package:social_simulator/widgets/common/app_scale.dart';

/// 轮询 4 秒，返回期间出现的最大 inset（键盘完全升起后应远大于 0）。
Future<double> maxInset(WidgetTester tester) async {
  var maxV = 0.0;
  await tester.runAsync(() async {
    for (var i = 0; i < 20; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 200));
      final v = tester.view.viewInsets.bottom;
      if (v > maxV) maxV = v;
    }
  });
  return maxV;
}

bool hasPrimary(WidgetTester tester) => tester
    .widget<EditableText>(find.byType(EditableText).first)
    .focusNode
    .hasPrimaryFocus;

const double kRealKeyboardMin = 200; // 真键盘至少 200pt，过小视为未弹起

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('A-baseline: bare TextField raises keyboard', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: Center(child: TextField())),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(EditableText));
    final inset = await maxInset(tester);
    debugPrint('KB_RESULT A baseline maxInset=$inset');
    expect(inset, greaterThan(kRealKeyboardMin),
        reason: 'baseline keyboard did not show (env problem)');
  });

  testWidgets('B-zfb chat: input raises keyboard', (tester) async {
    final c = Contact(
      id: 'u_kb_chat',
      name: '好友测试',
      wxId: 'wxid_kb_chat',
      isAdded: true,
      avatar: 'assets/img/icon_wechat_default_head_image.webp',
    );
    ZfbData.runtimeContacts.add(c);
    addTearDown(() => ZfbData.runtimeContacts.removeWhere((e) => e.id == c.id));
    final session = ChatSession(
        id: 's_kb_chat', contactId: c.id, timeText: '13:06', lastDigest: '');

    await tester.pumpWidget(MaterialApp(
      builder: (context, child) => AppScale(child: child!),
      home: ZfbChatDetailPage(session: session),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(EditableText).first, warnIfMissed: false);
    await tester.pump();
    final focused = hasPrimary(tester);
    final inset = await maxInset(tester);
    debugPrint('KB_RESULT B chat focused=$focused maxInset=$inset');
    expect(focused, isTrue);
    expect(inset, greaterThan(kRealKeyboardMin),
        reason: 'zfb chat keyboard did not show');
  });

  testWidgets('C-zfb address book: search box opens search page + keyboard',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      builder: (context, child) => AppScale(child: child!),
      home: const ZfbAddressBookPage(),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('搜索').first, warnIfMissed: false);
    await tester.pumpAndSettle();
    final focused = hasPrimary(tester);
    final inset = await maxInset(tester);
    debugPrint('KB_RESULT C addressBook focused=$focused maxInset=$inset');
    expect(find.text('取消'), findsOneWidget);
    expect(focused, isTrue);
    expect(inset, greaterThan(kRealKeyboardMin),
        reason: 'zfb friend search page keyboard did not show');
  });
}
