import 'package:flutter/material.dart';
import '../../../widgets/common/ui.dart';
import '../../res/dark_colors.dart';

/// 位置结果（原 LocationActivity 返回的 jc2：place + way）
class WxLocationResult {
  final String name;
  final String addr;
  final double? lat;
  final double? lng;
  const WxLocationResult(this.name, this.addr, [this.lat, this.lng]);
}

/// 微信「发送位置」页（wei_act_location_web_view.xml）
/// 原 APK 用腾讯地图 MapView + WebView，属真实联网功能；
/// 本模拟器按约束用静态占位（无真实定位/地图），「发送」返回内置位置数据。
class WxLocationWebViewPage extends StatelessWidget {
  const WxLocationWebViewPage({super.key});

  /// 内置位置数据（与 WxData 中预置的位置消息一致）
  static const WxLocationResult fixed = WxLocationResult(
    '阳门小康家园-北区',
    '江西省南昌市南昌县艾溪湖四路与创新大道交叉口',
  );

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: Scaffold(
        backgroundColor: dc(0xFFEDEDED),
        body: Column(
          children: [
            StatusBarSpacer(color: dcCard),
            _titleBar(context),
            Expanded(
              child: Container(
                color: dc(0xFFE6F0E6),
                alignment: Alignment.center,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.location_on, size: 48, color: Color(0xFF07C160)),
                    SizedBox(height: 12),
                    Text('地图位置（静态演示，无真实定位）',
                        style: TextStyle(
                            fontSize: 14,
                            color: dc(0xFF999999),
                            fontFamily: 'SourceHanSans')),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _titleBar(BuildContext context) {
    return Container(
      color: dcCard,
      height: 50,
      child: Row(
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.maybePop(context),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 15, vertical: 13),
              child: Text('取消',
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: dc(0xFF333333),
                      fontFamily: 'SourceHanSans')),
            ),
          ),
          const Spacer(),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.of(context).pop(fixed),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 13),
              child: Text('发送',
                  style: TextStyle(
                      fontSize: 14,
                      color: dc(0xFF333333),
                      fontFamily: 'SourceHanSans')),
            ),
          ),
        ],
      ),
    );
  }

}
