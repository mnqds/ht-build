import 'package:flutter/material.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import 'zfb_scale.dart';

/// 基金（zfb_act_fund_main.xml）
class ZfbFundMainPage extends StatefulWidget {
  const ZfbFundMainPage({super.key});

  @override
  State<ZfbFundMainPage> createState() => _ZfbFundMainPageState();
}

class _ZfbFundMainPageState extends State<ZfbFundMainPage> {
  int _index = 0;

  static const _icons = [
    [RImg.iconAlipayFundAppbarChecked0, RImg.iconAlipayFundAppbarUnchecked0],
    [RImg.iconAlipayFundAppbarChecked1, RImg.iconAlipayFundAppbarUnchecked1],
    [RImg.iconAlipayFundAppbarChecked2, RImg.iconAlipayFundAppbarUnchecked2],
  ];
  static const _labels = ['市场', '自选', '持有'];

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      child: ZfbScale(
        child: Scaffold(
          backgroundColor: const Color(0xFFF5F5F5),
          body: Column(
            children: [
              const StatusBarSpacer(color: Color(0xFFF5F5F5)),
              Expanded(
                child: Center(
                  child: Container(
                    color: const Color(0xFFF5F5F5),
                  ),
                ),
              ),
              _bottomBar(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bottomBar() {
    return Container(
      height: 50,
      color: const Color(0xFFFEFFFE),
      child: Row(
        children: [
          for (var i = 0; i < 3; i++)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _index = i),
                child: Column(
                  children: [
                    const SizedBox(height: 10),
                    Image.asset(
                        _icons[i][_index == i ? 0 : 1],
                        width: 19,
                        height: 19,
                        fit: BoxFit.contain),
                    const SizedBox(height: 4),
                    Text(_labels[i],
                        style: TextStyle(
                            fontSize: 10,
                            color: _index == i
                                ? const Color(0xFF1678FF)
                                : const Color(0xFF98999A),
                            fontFamily: 'SourceHanSans')),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
