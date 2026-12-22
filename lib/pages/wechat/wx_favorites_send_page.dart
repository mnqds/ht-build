import 'package:flutter/material.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

enum WxFavoriteKind { image, video, note, link, chatRecord }

class WxFavoriteItem {
  final WxFavoriteKind kind;
  final String title;
  final String desc;
  final String image;
  final String source;
  final String date;
  const WxFavoriteItem({
    required this.kind,
    this.title = '',
    this.desc = '',
    this.image = '',
    this.source = '',
    this.date = '',
  });
}

/// 微信「发送收藏」（原版星图：最近使用 / 图片与视频 / 链接 / 文件 / 聊天记录）
class WxFavoritesSendPage extends StatefulWidget {
  const WxFavoritesSendPage({super.key});

  @override
  State<WxFavoritesSendPage> createState() => _WxFavoritesSendPageState();
}

class _WxFavoritesSendPageState extends State<WxFavoritesSendPage> {
  int _tab = 0;
  static const _tabs = ['最近使用', '图片与视频', '链接', '文件', '聊天记录'];

  static const _items = <WxFavoriteItem>[
    WxFavoriteItem(
      kind: WxFavoriteKind.image,
      image: RImg.wxFavItem1,
      source: '示例好友1',
      date: '星期三',
    ),
    WxFavoriteItem(
      kind: WxFavoriteKind.note,
      title: '周末徒步路线',
      desc: '本周六早上8点集合，路线全长12公里，适合新手。',
      source: '我',
      date: '星期一',
    ),
    WxFavoriteItem(
      kind: WxFavoriteKind.video,
      image: RImg.wxFavItem1,
      source: '文件传输助手',
      date: '11月22日',
    ),
    WxFavoriteItem(
      kind: WxFavoriteKind.link,
      title: '新手手冲咖啡入门指南',
      desc: 'example.com/coffee/guide',
      image: RImg.wxFavItem2,
      source: '咖啡研究所',
      date: '11月9日',
    ),
    WxFavoriteItem(
      kind: WxFavoriteKind.chatRecord,
      title: '示例好友1和我的聊天记录',
      desc: '示例好友1：周末一起爬山吗？\n我：好啊，几点出发？',
      source: '文件传输助手',
      date: '10月20日',
    ),
  ];

  List<WxFavoriteItem> get _filtered {
    switch (_tab) {
      case 1:
        return _items
            .where((e) =>
                e.kind == WxFavoriteKind.image || e.kind == WxFavoriteKind.video)
            .toList();
      case 2:
        return _items.where((e) => e.kind == WxFavoriteKind.link).toList();
      case 3:
        return _items.where((e) => e.kind == WxFavoriteKind.video).toList();
      case 4:
        return _items
            .where((e) => e.kind == WxFavoriteKind.chatRecord)
            .toList();
      default:
        return _items;
    }
  }

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      child: Scaffold(
        backgroundColor: dc(0xFFEDEDED),
        body: Column(
          children: [
            StatusBarSpacer(color: dc(0xFFEDEDED)),
            // 顶栏：× + 发送收藏
            SizedBox(
              height: 50,
              child: Stack(
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => Navigator.maybePop(context),
                      child: Container(
                        width: 44,
                        height: 50,
                        alignment: Alignment.center,
                        child: SecureImage.asset(RImg.wxPayClose,
                            width: 20, height: 20, fit: BoxFit.contain),
                      ),
                    ),
                  ),
                  Center(
                    child: Text('发送收藏',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: dc(0xFF111111),
                            fontFamily: 'SourceHanSans')),
                  ),
                ],
              ),
            ),
            // 搜索框
            Container(
              height: 36,
              margin: const EdgeInsets.only(left: 10, right: 10, top: 4),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: dcCard,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.search, size: 18, color: Color(0xFFB2B2B2)),
                  const SizedBox(width: 6),
                  Text('搜索',
                      style: TextStyle(
                          fontSize: 15,
                          color: dc(0xFFB2B2B2),
                          fontFamily: 'SourceHanSans')),
                ],
              ),
            ),
            // 分类 tabs
            SizedBox(
              height: 48,
              child: Row(
                children: [
                  const SizedBox(width: 6),
                  for (var i = 0; i < _tabs.length; i++)
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => setState(() => _tab = i),
                        child: Center(
                          child: Text(_tabs[i],
                              maxLines: 1,
                              style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: _tab == i
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                  color: _tab == i
                                      ? dc(0xFF111111)
                                      : dc(0xFF888888),
                                  fontFamily: 'SourceHanSans')),
                        ),
                      ),
                    ),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {},
                    child: Container(
                      width: 30,
                      height: 30,
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        color: dcCard,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: SecureImage.asset(RImg.wxQrChevronDown,
                          width: 16, height: 16, fit: BoxFit.contain),
                    ),
                  ),
                ],
              ),
            ),
            // 卡片列表
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.only(left: 7, right: 7, bottom: 20),
                itemCount: _filtered.length,
                itemBuilder: (_, i) => _card(_filtered[i]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card(WxFavoriteItem it) {
    final Widget body;
    switch (it.kind) {
      case WxFavoriteKind.image:
      case WxFavoriteKind.video:
        body = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: SecureImage.asset(it.image,
                      width: 132, height: 132, fit: BoxFit.cover),
                ),
                if (it.kind == WxFavoriteKind.video)
                  Container(
                    width: 46,
                    height: 46,
                    decoration: const BoxDecoration(
                        color: Color(0xCC000000), shape: BoxShape.circle),
                    alignment: Alignment.center,
                    child: SecureImage.asset(RImg.wxFavPlay,
                        width: 24, height: 24, fit: BoxFit.contain),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text('${it.source}    ${it.date}',
                style: TextStyle(
                    fontSize: 13,
                    color: dc(0xFF999999),
                    fontFamily: 'SourceHanSans')),
          ],
        );
        break;
      case WxFavoriteKind.note:
        body = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(it.title,
                style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: dc(0xFF111111),
                    fontFamily: 'SourceHanSans')),
            const SizedBox(height: 8),
            Text(it.desc,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: 15,
                    height: 1.4,
                    color: dc(0xFF666666),
                    fontFamily: 'SourceHanSans')),
            const SizedBox(height: 12),
            Text('${it.source}    ${it.date}',
                style: TextStyle(
                    fontSize: 13,
                    color: dc(0xFF999999),
                    fontFamily: 'SourceHanSans')),
          ],
        );
        break;
      case WxFavoriteKind.link:
        body = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(it.title,
                          style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                              color: dc(0xFF111111),
                              fontFamily: 'SourceHanSans')),
                      const SizedBox(height: 6),
                      Text(it.desc,
                          style: TextStyle(
                              fontSize: 15,
                              color: dc(0xFF888888),
                              fontFamily: 'SourceHanSans')),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: SecureImage.asset(it.image,
                      width: 64, height: 64, fit: BoxFit.cover),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text('${it.source}    ${it.date}',
                style: TextStyle(
                    fontSize: 13,
                    color: dc(0xFF999999),
                    fontFamily: 'SourceHanSans')),
          ],
        );
        break;
      case WxFavoriteKind.chatRecord:
        body = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(it.title,
                style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: dc(0xFF111111),
                    fontFamily: 'SourceHanSans')),
            const SizedBox(height: 8),
            Text(it.desc,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: 15,
                    height: 1.4,
                    color: dc(0xFF666666),
                    fontFamily: 'SourceHanSans')),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text('${it.source}    ${it.date}',
                      style: TextStyle(
                          fontSize: 13,
                          color: dc(0xFF999999),
                          fontFamily: 'SourceHanSans')),
                ),
                SecureImage.asset(RImg.wxFavChevron,
                    width: 12, height: 12, fit: BoxFit.contain),
              ],
            ),
          ],
        );
        break;
    }
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => Navigator.of(context).pop(it),
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: dcCard,
          borderRadius: BorderRadius.circular(8),
        ),
        child: body,
      ),
    );
  }
}
