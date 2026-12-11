import 'package:flutter/material.dart';
import '../../../data/zfb_theme_store.dart';
import '../../../res/r_img.dart';

/// 支付宝黑金版首页（对标22.apk zfb_fm_zfb_main_0_black.xml）
/// 原布局：NestedScrollView(overScroll=never) 内整张大图 fitWidth 自适应高度
/// （状态栏/搜索框/扫一扫/内容全在图内），代码仅叠加左上角地址+天气。
class ZfbBlackHomePage extends StatelessWidget {
  const ZfbBlackHomePage({super.key});

  static const Color _bg = Color(0xFF081533);

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    return Container(
      color: _bg,
      child: SingleChildScrollView(
        padding: EdgeInsets.zero,
        physics: const ClampingScrollPhysics(),
        child: Stack(
          children: [
            // 整图（1284×4462）：fitWidth 等比高度，可滚动
            Image.asset(RImg.iconAlipayBlackHomeBgIos,
                width: w, fit: BoxFit.fitWidth),
            // 地址浮层（对标原IPA截图像素级实测：地区+天气块 x≈0.0348w、y≈0.0606h 起，
            // 位于搜索框（左缘≈0.2023w）左侧垂直居中）
            Positioned(
              left: w * 0.035,
              top: w * 0.127,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _showWeatherDialog(context),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        ListenableBuilder(
                          listenable: ZfbThemeStore.instance,
                          builder: (context, _) => Text(
                            ZfbThemeStore.instance.blackAddress,
                            style: const TextStyle(
                                fontSize: 12,
                                color: Colors.white,
                                fontFamily: 'SourceHanSans'),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Image.asset(RImg.iconAlipayDownBg,
                            width: 9, height: 6, fit: BoxFit.contain),
                      ],
                    ),
                    ListenableBuilder(
                      listenable: ZfbThemeStore.instance,
                      builder: (context, _) => Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(ZfbThemeStore.instance.blackWeather,
                              style: const TextStyle(
                                  fontSize: 6,
                                  color: Colors.white,
                                  fontFamily: 'SourceHanSans')),
                          const SizedBox(width: 2),
                          Text('${ZfbThemeStore.instance.blackTemp}℃',
                              style: const TextStyle(
                                  fontSize: 6,
                                  color: Colors.white,
                                  fontFamily: 'SourceHanSans')),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 天气设置弹窗（dialog_zfb_weather.xml）
  void _showWeatherDialog(BuildContext context) {
    final store = ZfbThemeStore.instance;
    final addrC = TextEditingController(text: store.blackAddress);
    final weatherC = TextEditingController(text: store.blackWeather);
    final tempC = TextEditingController(text: '${store.blackTemp}');
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 10),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              _fieldRow('地址:', addrC, '请输入地址', top: 10),
              _fieldRow('天气:', weatherC, '请输入天气'),
              _fieldRow('温度:', tempC, '请输入温度', number: true),
              Padding(
                padding: const EdgeInsets.only(top: 20, bottom: 10),
                child: Row(
                  children: [
                    const SizedBox(width: 18),
                    Expanded(
                      child: _dialogBtn('取消', const Color(0xFFF6F6F6),
                          const Color(0xFF7B7B7B), () => Navigator.pop(ctx)),
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      child: _dialogBtn(
                          '确定', const Color(0xFF2DA9E0), Colors.white, () {
                        final temp = int.tryParse(tempC.text.trim());
                        store.setBlackWeather(
                          addrC.text.trim(),
                          weatherC.text.trim(),
                          temp ?? store.blackTemp,
                        );
                        Navigator.pop(ctx);
                      }),
                    ),
                    const SizedBox(width: 18),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _fieldRow(
      String label, TextEditingController c, String hint,
      {bool number = false, double top = 10}) {
    return Container(
      margin: EdgeInsets.only(left: 20, right: 20, top: top),
      constraints: const BoxConstraints(minHeight: 35),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFF707070), width: 1),
        borderRadius: BorderRadius.circular(4),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF333333),
                  fontFamily: 'SourceHanSans')),
          const SizedBox(width: 4),
          Expanded(
            child: TextField(
              controller: c,
              keyboardType:
                  number ? TextInputType.number : TextInputType.text,
              style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF333333),
                  fontFamily: 'SourceHanSans'),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF999999),
                    fontFamily: 'SourceHanSans'),
                border: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _dialogBtn(
      String t, Color bg, Color fg, VoidCallback onTap) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Text(t,
            style: TextStyle(
                fontSize: 12, color: fg, fontFamily: 'SourceHanSans')),
      ),
    );
  }
}
