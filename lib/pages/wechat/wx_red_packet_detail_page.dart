import 'package:flutter/material.dart';
import '../../res/dark_assets.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 微信红包详情页（对标 wei_act_red_package_detail.xml + RedPackageDetailActivity）
class WxRedPacketDetailPage extends StatelessWidget {
  final String greeting;
  final String amount;
  final String fromName;
  final String fromAvatar;

  const WxRedPacketDetailPage({
    super.key,
    required this.greeting,
    required this.amount,
    required this.fromName,
    required this.fromAvatar,
  });

  @override
  Widget build(BuildContext context) {
    final topH = MediaQuery.of(context).padding.top;
    return PageAnnotated(
      darkIcons: false,
      child: Scaffold(
        backgroundColor: dcCard,
        body: Stack(
          children: [
            Column(
              children: [
                // space 88dp
                SizedBox(height: topH + 88),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    child: Column(
                      children: [
                        // ll_name marginTop 29：头像 22x22 + "xxx的红包" 18sp bold
                        Padding(
                          padding: const EdgeInsets.only(top: 29),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: avatarImage(fromAvatar,
                                    width: 22, height: 22),
                              ),
                              const SizedBox(width: 5),
                              Text('$fromName的红包',
                                  style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: dc(0xFF000000),
                                      fontFamily: 'WeChatSans',
                                      fontFamilyFallback: [
                                        'SourceHanSans'
                                      ])),
                            ],
                          ),
                        ),
                        // tv_title marginTop 14，12sp #B2B2B2
                        Padding(
                          padding: const EdgeInsets.only(top: 14),
                          child: Text(greeting,
                              style: TextStyle(
                                  fontSize: 12,
                                  color: dc(0xFFB2B2B2),
                                  fontFamily: 'WeChatSans',
                                  fontFamilyFallback: ['SourceHanSans'])),
                        ),
                        // ll_money marginTop 30：金额 54sp #CEAC75 + "元" 16sp
                        Padding(
                          padding: const EdgeInsets.only(top: 30),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(amount,
                                  style: const TextStyle(
                                      fontSize: 54,
                                      height: 1.0,
                                      color: Color(0xFFCEAC75),
                                      fontFamily: 'WeChatSans',
                                      fontFamilyFallback: ['SourceHanSans'])),
                              Padding(
                                padding: const EdgeInsets.only(left: 5, top: 8),
                                child: const Text('元',
                                    style: TextStyle(
                                        fontSize: 17,
                                        color: Color(0xFFCEAC75),
                                        fontFamily: 'WeChatSans',
                                        fontFamilyFallback: [
                                            'SourceHanSans'
                                        ])),
                              ),
                            ],
                          ),
                        ),
                        // ll_text marginTop 3："已存入零钱，可直接提现" 13sp #CEAC75 + 箭头
                        Padding(
                          padding: const EdgeInsets.only(top: 3),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text('已存入零钱，可直接提现',
                                  style: TextStyle(
                                      fontSize: 13,
                                      color: Color(0xFFCEAC75),
                                      fontFamily: 'WeChatSans',
                                      fontFamilyFallback: [
                                          'SourceHanSans'
                                      ])),
                              const SizedBox(width: 6),
                              SecureImage.asset(RImg.iconWechatRedPackageDetail3,
                                  width: 5.4,
                                  height: 9.6,
                                  fit: BoxFit.contain),
                            ],
                          ),
                        ),
                        // v_line marginTop 32：#E5E5E5 0.5 / #F2F2F2 8 / #E5E5E5 0.5
                        Container(
                          margin: const EdgeInsets.only(top: 32),
                          height: 9,
                          child: Column(
                            children: [
                              Expanded(
                                flex: 1,
                                child: ColoredBox(color: dc(0xFFE5E5E5)),
                              ),
                              Expanded(
                                flex: 16,
                                child: ColoredBox(color: dc(0xFFF2F2F2)),
                              ),
                              Expanded(
                                flex: 1,
                                child: ColoredBox(color: dc(0xFFE5E5E5)),
                              ),
                            ],
                          ),
                        ),
                        // ll_face marginTop 20，144x43，背景 icon_wechat_red_package_huifu_bg
                        Padding(
                          padding: const EdgeInsets.only(top: 20),
                          child: Container(
                            width: 144,
                            height: 43,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              image: DecorationImage(
                                image: SecureAssetImage(
                                    da(RImg.iconWechatRedPackageHuifuBg)),
                                fit: BoxFit.fill,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SecureImage.asset(RImg.iconWechatRedPackageFace,
                                    width: 18, height: 18),
                                const SizedBox(width: 10),
                                const Text('回复表情到聊天',
                                    style: TextStyle(
                                        fontSize: 13,
                                        color: Color(0xFFC3A46E),
                                        fontFamily: 'WeChatSans',
                                        fontFamilyFallback: [
                                            'SourceHanSans'
                                        ])),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),
                        // tv_joiner 汇总文案 12dip #ADADAD paddingLeft 16
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.only(left: 16),
                          alignment: Alignment.centerLeft,
                          child: Text('1个红包共$amount元',
                              style: TextStyle(
                                  fontSize: 12,
                                  color: dc(0xFFADADAD),
                                  fontFamily: 'SourceHanSans')),
                        ),
                        const SizedBox(height: 4),
                        // recycle_view 领取人列表（item_wechat_red_package_detail.xml）
                        _receiverItem(fromAvatar, fromName, '刚刚', '$amount元'),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            // iv_top：icon_wechat_red_package_top fitXY 撑满 status + space
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: topH + 88,
              child: SecureImage.asset(RImg.iconWechatRedPackageTop,
                  width: double.infinity,
                  height: topH + 88,
                  fit: BoxFit.fill),
            ),
            // img_back 43x43 marginTop 1
            Positioned(
              left: 0,
              top: topH + 1,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.maybePop(context),
                child: Container(
                  width: 43,
                  height: 43,
                  padding: const EdgeInsets.all(10),
                  child: SecureImage.asset(RImg.iconBackWhite, fit: BoxFit.contain),
                ),
              ),
            ),
            // 右上 46x46 marginTop 3
            Positioned(
              right: 0,
              top: topH + 3,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => showAppToast(context, '暂无更多'),
                child: Container(
                  width: 46,
                  height: 46,
                  padding: const EdgeInsets.all(10),
                  child:
                      SecureImage.asset(RImg.iconWechatMoreWhite, fit: BoxFit.contain),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 领取人项（对标 item_wechat_red_package_detail.xml：高 71，头像 43 + 昵称/时间 + 金额 + 分割线）
  Widget _receiverItem(String avatar, String name, String time, String money) {
    return Container(
      height: 71,
      color: dc(0xFFF5F5F5),
      child: Column(
        children: [
          Expanded(
            child: Row(
              children: [
                const SizedBox(width: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: avatarImage(avatar, width: 43, height: 43),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 17,
                              color: dc(0xFF050505),
                              fontFamily: 'SourceHanSans')),
                      const SizedBox(height: 2),
                      Text(time,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 13,
                              color: dc(0xFFB9B9B9),
                              fontFamily: 'SourceHanSans')),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 17),
                  child: Text(money,
                      style: TextStyle(
                          fontSize: 17,
                          color: dc(0xFF050505),
                          fontFamily: 'SourceHanSans')),
                ),
              ],
            ),
          ),
          Divider(
              height: 1, thickness: 1, color: dc(0xFFE4E5E6)),
        ],
      ),
    );
  }
}
