import 'package:flutter/material.dart';

import 'data/zfb_data.dart';
import 'models/chat.dart';
import 'pages/alipay/zfb_bill_list_page.dart';
import 'pages/alipay/zfb_chat_detail_page.dart';
import 'pages/alipay/zfb_yuebao_page.dart';
import 'pages/home_page.dart';

/// 临时预览入口（仅 Windows 本地比对使用，打包前删除）。
/// 先显示首页再自动推入目标预览页，保证返回键可正常 pop。
class PreviewHost extends StatefulWidget {
  const PreviewHost({super.key});

  @override
  State<PreviewHost> createState() => _PreviewHostState();
}

class _PreviewHostState extends State<PreviewHost> {
  @override
  void initState() {
    super.initState();
    const sid = 'preview_chat';
    ZfbData.runtimeMessages[sid] = [
      ChatMessage(
        id: 'p1',
        senderId: ZfbData.self.id,
        type: MsgType.transfer,
        amount: '600.00',
        text: '模拟器',
      ),
    ];
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => const ZfbBillListPage(),
      ));
      Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => const ZfbYuebaoPage(),
      ));
      Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => const ZfbChatDetailPage(
          session:
              ChatSession(id: sid, contactId: 'zfb_zhangwei', timeText: '21:20'),
        ),
      ));
    });
  }

  @override
  Widget build(BuildContext context) => const HomePage();
}
