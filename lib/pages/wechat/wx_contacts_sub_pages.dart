import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../widgets/common/ui.dart';
import '../../res/dark_assets.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../res/secure_assets.dart';

/// 通讯录二级页（原版星图实测 2026-12-19）：
/// - 群聊：无分组标题，空态居中两行提示「你可以通过群聊中的“保存到通讯录”选项，将其保存到这里」
/// - 标签：左上分组标题「通讯录标签」，空态居中「暂无标签」
/// - 公众号：左上「公众号」，空态「暂无账号」
/// - 服务号：左上「服务号」，空态「暂无账号」
/// 整页底色 #EDEDED（含导航栏），导航标题 18sp Medium #111 居中，返回箭头左 14dp。
enum WxContactsSubKind { group, label, publicAccount, service }

class WxContactsSubPage extends StatelessWidget {
  final WxContactsSubKind kind;
  const WxContactsSubPage({super.key, required this.kind});

  String get _title {
    switch (kind) {
      case WxContactsSubKind.group:
        return '群聊';
      case WxContactsSubKind.label:
        return '标签';
      case WxContactsSubKind.publicAccount:
        return '公众号';
      case WxContactsSubKind.service:
        return '服务号';
    }
  }

  String? get _sectionLabel {
    switch (kind) {
      case WxContactsSubKind.group:
        return null;
      case WxContactsSubKind.label:
        return '通讯录标签';
      case WxContactsSubKind.publicAccount:
        return '公众号';
      case WxContactsSubKind.service:
        return '服务号';
    }
  }

  String get _empty {
    return kind == WxContactsSubKind.label ? '暂无标签' : '暂无账号';
  }

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      child: Scaffold(
        backgroundColor: dc(0xFFEDEDED),
        body: Column(
          children: [
            StatusBarSpacer(color: dc(0xFFEDEDED)),
            SizedBox(
              height: 52.4,
              child: Stack(
                children: [
                  Center(
                    child: Text(_title,
                        style: TextStyle(
                            fontSize: 18,
                            height: 1.0,
                            fontWeight: FontWeight.w500,
                            color: dc(0xFF111111),
                            fontFamily: 'SourceHanSans')),
                  ),
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        Navigator.of(context).pop();
                      },
                      child: Container(
                        width: 52,
                        alignment: Alignment.centerLeft,
                        padding: const EdgeInsets.only(left: 16),
                        child: SecureImage.asset(da(RImg.wxNavBack),
                            width: 17, height: 17, fit: BoxFit.contain),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (_sectionLabel != null)
              Padding(
                padding: const EdgeInsets.only(left: 15.7, top: 7.8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(_sectionLabel!,
                      style: TextStyle(
                          fontSize: 13,
                          height: 1.2,
                          color: dc(0xFF7F7F7F),
                          fontFamily: 'SourceHanSans')),
                ),
              ),
            Expanded(
              child: kind == WxContactsSubKind.group
                  ? Align(
                      alignment: Alignment.topCenter,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 241.7, left: 30, right: 30),
                        child: Text(
                          '你可以通过群聊中的“保存到通讯录”选项，将其保存到这里',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 14,
                              height: 1.17,
                              color: dc(0xFF999999),
                              fontFamily: 'SourceHanSans'),
                        ),
                      ),
                    )
                  : Align(
                      alignment: Alignment.topCenter,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 61.7),
                        child: Text(_empty,
                            style: TextStyle(
                                fontSize: 14,
                                height: 1.2,
                                color: dc(0xFF999999),
                                fontFamily: 'SourceHanSans')),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
