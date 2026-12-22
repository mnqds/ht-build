import 'package:flutter/material.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 微信「我的状态」页（对应 wei_act_mine_state.xml）
class WxMineStatePage extends StatelessWidget {
  const WxMineStatePage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: false,
      child: Scaffold(
        backgroundColor: const Color(0xFF1A1A1A),
        body: Stack(
          children: [
            Positioned(
              left: 17,
              top: MediaQuery.of(context).padding.top + 32,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.maybePop(context),
                child: Container(
                  width: 37,
                  height: 37,
                  padding: const EdgeInsets.all(5),
                  child: SecureImage.asset(RImg.iconStateLeft,
                      width: 27, height: 27, fit: BoxFit.contain),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 68),
              child: const Center(
                child: Text('我的状态',
                    style: TextStyle(
                        fontSize: 20,
                        color: Color(0xFFE9E9EA),
                        fontFamily: 'SourceHanSans')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
