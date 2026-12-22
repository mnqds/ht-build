import 'package:flutter/material.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 兑换VIP页，对应 home_act_exchange_vip.xml（背景 bg_exchange_vip，edge-to-edge）。
class ExchangeVipPage extends StatelessWidget {
  const ExchangeVipPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: false,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          fit: StackFit.expand,
          children: [
            SecureImage.asset(RImg.bgExchangeVip, fit: BoxFit.fill),
            Positioned(
              top: MediaQuery.of(context).padding.top + 40,
              left: 10,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.maybePop(context),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: SecureImage.asset(RImg.iconBackWhite,
                      width: 20, height: 20, fit: BoxFit.contain),
                ),
              ),
            ),
            Center(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 30),
                padding: const EdgeInsets.fromLTRB(0, 35, 0, 40),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _input(),
                    _exchangeButton(),
                    const Padding(
                      padding: EdgeInsets.only(top: 10),
                      child: Text('兑换成功后VIP会员将立即生效',
                          style: TextStyle(
                              fontSize: 10,
                              color: Color(0xFF8BABFF),
                              fontFamily: 'SourceHanSans')),
                    ),
                    const Padding(
                      padding: EdgeInsets.only(top: 30),
                      child: Text('如何获取兑换码',
                          style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF545454),
                              fontFamily: 'SourceHanSans')),
                    ),
                    const Padding(
                      padding: EdgeInsets.fromLTRB(35, 15, 35, 0),
                      child: Text(
                        '1、多多关注官方发布的活动，踊跃参加，会有授权码奖励哦\n\n2、可以向代理商购买授权码，申请成为代理商请联系客服',
                        style: TextStyle(
                            fontSize: 10,
                            color: Color(0xFF757575),
                            fontFamily: 'SourceHanSans'),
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

  Widget _input() {
    return Container(
      height: 40,
      margin: const EdgeInsets.symmetric(horizontal: 35),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFF283149), width: 1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Text('请输入授权码',
          style: TextStyle(
              fontSize: 15, color: Color(0xFFC1C1C1), fontFamily: 'SourceHanSans')),
    );
  }

  Widget _exchangeButton() {
    return Container(
      height: 40,
      margin: const EdgeInsets.fromLTRB(35, 24, 35, 0),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFF283149),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Text('立即兑换',
          style: TextStyle(
              fontSize: 17, color: Colors.white, fontFamily: 'SourceHanSans')),
    );
  }
}
