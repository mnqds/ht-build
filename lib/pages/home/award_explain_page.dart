import 'package:flutter/material.dart';
import '../../widgets/common/ui.dart';

/// 奖励说明页，对应 home_act_award_explain.xml。
class AwardExplainPage extends StatelessWidget {
  const AwardExplainPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F6FA),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AppTitleBar(title: '奖励说明'),
            Container(
              margin: const EdgeInsets.all(15),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('邀请奖励规则',
                      style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFF283149),
                          fontFamily: 'SourceHanSans')),
                  Padding(
                    padding: EdgeInsets.only(top: 13),
                    child: Text('1、下级用户开通会员，则享受下级用户的消费返利；',
                        style: TextStyle(
                            fontSize: 10,
                            color: Color(0xFF6F6F6F),
                            fontFamily: 'SourceHanSans')),
                  ),
                  Padding(
                    padding: EdgeInsets.only(top: 10),
                    child: Text('2、若通过非法手段邀请新用户，平台一经监控，将有权永久封禁账户；',
                        style: TextStyle(
                            fontSize: 10,
                            color: Color(0xFF6F6F6F),
                            fontFamily: 'SourceHanSans')),
                  ),
                  Padding(
                    padding: EdgeInsets.only(top: 10),
                    child: Text(
                        '2、推荐返利仅限会员用户，推荐内购月卡返利8元、推荐年卡返利18元，推荐永久卡返利48元，多推多的，满100可提现至支付宝账户      和银行卡账户！！！',
                        style: TextStyle(
                            fontSize: 10,
                            color: Color(0xFF6F6F6F),
                            fontFamily: 'SourceHanSans')),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
