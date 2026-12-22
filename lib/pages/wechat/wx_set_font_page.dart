import 'package:flutter/material.dart';
import '../../res/colors.dart';
import '../../res/dark_assets.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 微信「字体大小」页（对应 wei_act_set_font.xml）
class WxSetFontPage extends StatefulWidget {
  const WxSetFontPage({super.key});

  @override
  State<WxSetFontPage> createState() => _WxSetFontPageState();
}

class _WxSetFontPageState extends State<WxSetFontPage> {
  double _value = 17;

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: Scaffold(
        backgroundColor: dcCard,
        body: Column(
          children: [
            StatusBarSpacer(color: dcCard),
            _titleBar(context),
            SizedBox(
              height: 140,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Slider(
                  value: _value,
                  min: 13,
                  max: 25,
                  onChanged: (v) => setState(() => _value = v),
                ),
              ),
            ),
            SizedBox(height: 10, child: ColoredBox(color: dc(0xFFEDEDED))),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 20),
                    child: Text('关怀模式\n（账单详情以及\n微信支付字体更大）:',
                        style: TextStyle(
                            fontSize: 18,
                            height: 1.4,
                            color: dc(0xFF333333),
                            fontFamily: 'SourceHanSans')),
                  ),
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.only(right: 20),
                    child: Transform.scale(
                      scale: 0.75,
                      child: Switch(
                        value: false,
                        onChanged: (_) {},
                        activeTrackColor: C.wxGreen,
                        activeColor: Colors.white,
                        inactiveThumbColor: Colors.white,
                        inactiveTrackColor: dc(0xFFE5E5E5),
                        materialTapTargetSize:
                            MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _titleBar(BuildContext context) {
    return SizedBox(
      height: 50,
      child: Stack(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.maybePop(context),
              child: Container(
                width: 40,
                height: 30,
                margin: const EdgeInsets.only(left: 10),
                padding: const EdgeInsets.all(5),
                child: SecureImage.asset(da(RImg.icBack),
                    width: 20, height: 20, fit: BoxFit.contain),
              ),
            ),
          ),
          Center(
            child: Text('字体大小',
                style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: dc(0xFF171717),
                    fontFamily: 'SourceHanSans')),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Container(
              width: 60,
              height: 30,
              margin: const EdgeInsets.only(right: 10),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFF40C9C0),
                borderRadius: BorderRadius.circular(5),
              ),
              child: const Text('完成',
                  style: TextStyle(
                      fontSize: 17,
                      color: Colors.white,
                      fontFamily: 'SourceHanSans')),
            ),
          ),
        ],
      ),
    );
  }
}
