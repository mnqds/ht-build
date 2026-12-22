import 'package:flutter/material.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 微信-零钱提现详情（对标 wei_act_change_draw_detail.xml）
class WxChangeDrawDetailPage extends StatelessWidget {
  const WxChangeDrawDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      child: Scaffold(
        backgroundColor: dcCard,
        body: Column(
          children: [
            AppTitleBar(
              title: '零钱提现',
              bg: dcCard,
              titleColor: dc(0xFF000000),
            ),
            Container(height: 1, color: dc(0xFFECECEC)),
            Expanded(
              child: Column(
                children: [
                  const SizedBox(height: 40),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(width: 0),
                      Padding(
                        padding: const EdgeInsets.only(left: 20),
                        child: SecureImage.asset(RImg.iconWechatDrawDetail,
                            width: 66, height: 182, fit: BoxFit.contain),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SizedBox(
                          height: 182,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('发起提现申请',
                                  style: TextStyle(
                                      fontSize: 15,
                                      color: dc(0xFF888888),
                                      fontFamily: 'SourceHanSans')),
                              const Spacer(),
                              Text('银行处理中',
                                  style: TextStyle(
                                      fontSize: 15,
                                      color: dc(0xFF000000),
                                      fontFamily: 'SourceHanSans')),
                              const SizedBox(height: 2),
                              Text('预计2019-12-18 17:27到账',
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: dc(0xFF888888),
                                      fontFamily: 'SourceHanSans')),
                              const Spacer(),
                              Padding(
                                padding: EdgeInsets.only(bottom: 4),
                                child: Text('到账成功',
                                    style: TextStyle(
                                        fontSize: 15,
                                        color: dc(0xFFB5B5B5),
                                        fontFamily: 'SourceHanSans')),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Container(height: 1, color: dc(0xFFCCCCCC)),
                  ),
                  const SizedBox(height: 15),
                  _row('提现金额', '¥--'),
                  _row('到账银行卡', '邮储银行 尾号9216'),
                  _row('服务费', '¥0.10'),
                  const Spacer(),
                  Center(
                    child: Container(
                      width: 165,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: dc(0xFFF1F2F3),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text('完成',
                          style: TextStyle(
                              fontSize: 15,
                              color: Color(0xFF19AE57),
                              fontFamily: 'SourceHanSans')),
                    ),
                  ),
                  const SizedBox(height: 87),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: SizedBox(
        height: 30,
        child: Row(
          children: [
            Text(label,
                style: TextStyle(
                    fontSize: 13,
                    color: dc(0xFF939393),
                    fontFamily: 'SourceHanSans')),
            const Spacer(),
            Text(value,
                style: TextStyle(
                    fontSize: 13,
                    color: dc(0xFF000000),
                    fontFamily: 'SourceHanSans')),
          ],
        ),
      ),
    );
  }
}
