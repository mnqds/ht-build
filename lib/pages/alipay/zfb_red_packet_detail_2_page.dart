import 'package:flutter/material.dart';
import '../../models/chat.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import 'zfb_scale.dart';
import '../../res/secure_assets.dart';

/// 红包详情2（zfb_act_red_packet_detail_2.xml + ZfbRedPackageDetail2Activity）
/// 他人发来的红包：白卡（头像/金额/祝福语）+ 展开收起交互 + 底部「领取」图。
class ZfbRedPacketDetail2Page extends StatefulWidget {
  const ZfbRedPacketDetail2Page({
    super.key,
    required this.sender,
    required this.amount,
    required this.greeting,
  });

  /// 红包发送者（原 userInfo）
  final Contact sender;
  final String amount;
  final String greeting;

  @override
  State<ZfbRedPacketDetail2Page> createState() =>
      _ZfbRedPacketDetail2PageState();
}

class _ZfbRedPacketDetail2PageState extends State<ZfbRedPacketDetail2Page> {
  bool _expanded = false;

  /// 原 String.format("%d.%02d", fen/100, fen%100)
  String get _fenText {
    final fen = ((double.tryParse(widget.amount) ?? 0) * 100).round();
    return '${fen ~/ 100}.${(fen % 100).toString().padLeft(2, '0')}';
  }

  void _expand() {
    // 原 b：S margins → (12,0,12,0)，img_unfold 可见
    setState(() => _expanded = true);
  }

  void _collapse() {
    // 原 c：S margins → (12,0,12,108)，img_unfold 隐藏
    setState(() => _expanded = false);
  }

  @override
  Widget build(BuildContext context) {
    final extraTop = iosTopExtra(context);
    return PageAnnotated(
      darkIcons: false,
      child: ZfbScale(
        child: Scaffold(
          backgroundColor: Colors.white,
          body: Stack(
            children: [
              // 背景图：全宽，高度 = 屏高 - 126（marginBottom），centerCrop
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                bottom: 126,
                child: SecureImage.asset(RImg.iconAliRedPackageDetailBg,
                    fit: BoxFit.cover),
              ),
              Positioned.fill(
                top: extraTop,
                child: Stack(
                  children: [
              // status_bar 27dp #73000000
              Container(
                width: double.infinity,
                height: 27,
                color: const Color(0x73000000),
              ),
              // img_back：全宽 29dp 返回条（原 Q 点击 finish）
              Positioned(
                left: 18,
                top: 10 + 27,
                right: 9,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.maybePop(context),
                  child: SizedBox(
                    width: double.infinity,
                    height: 29,
                    child: SecureImage.asset(RImg.iconAliRedPackageClose,
                        fit: BoxFit.fill),
                  ),
                ),
              ),
              // rl_red_package_card S：230dp，ml/mr12，bottom 108（展开后 0）
              Positioned(
                left: 12,
                right: 12,
                bottom: _expanded ? 0 : 108,
                height: 230,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // ll_card_detail R：白圆角卡，mt30；点击展开
                    Positioned(
                      top: 30,
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: _expand,
                        child: Container(
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.all(Radius.circular(8)),
                          ),
                          child: Column(
                            children: [
                              // tv_name：12sp #999999 mt40
                              Padding(
                                padding: const EdgeInsets.only(top: 40),
                                child: Text('${widget.sender.name}送你的红包',
                                    style: const TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF999999),
                                        fontFamily: 'SourceHanSans')),
                              ),
                              // 金额行 mt12：符号17×23(mt22) + 43sp #f84a32
                              Padding(
                                padding: const EdgeInsets.only(top: 12),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(top: 22),
                                      child: SecureImage.asset(
                                          RImg.iconAliRedPackageDetailSymbol,
                                          width: 17,
                                          height: 23,
                                          fit: BoxFit.contain),
                                    ),
                                    Text(_fenText,
                                        style: const TextStyle(
                                            fontSize: 43,
                                            color: Color(0xFFF84A32),
                                            fontFamily: 'SourceHanSans')),
                                  ],
                                ),
                              ),
                              // tv_title：12sp #a5a5a5 mt15（祝福语原样）
                              Padding(
                                padding: const EdgeInsets.only(top: 15),
                                child: Text(widget.greeting,
                                    style: const TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFFA5A5A5),
                                        fontFamily: 'SourceHanSans')),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // bg_circle 61 + img_icon 59（发送者头像 circleCrop，mt1）
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: SizedBox(
                          width: 61,
                          height: 61,
                          child: Stack(
                            children: [
                              Positioned.fill(
                                child: ClipOval(
                                  child: Container(color: Colors.white),
                                ),
                              ),
                              Positioned(
                                top: 1,
                                left: 1,
                                child: ClipOval(
                                  child: avatarImage(widget.sender.avatar,
                                      width: 59, height: 59, fit: BoxFit.cover),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // img_unfold P：24×26 右上 mr8，展开后可见，点击收起
                    if (_expanded)
                      Positioned(
                        top: 0,
                        right: 8,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: _collapse,
                          child: SecureImage.asset(RImg.iconAliRedPackageDetailUnfold,
                              width: 24, height: 26, fit: BoxFit.contain),
                        ),
                      ),
                  ],
                ),
              ),
              // 底部图：155dp 贴底
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 155,
                child: SecureImage.asset(RImg.iconAliRedPackageDetailBottom,
                    fit: BoxFit.fill),
              ),
              // img_acknowledge：180×65（gif），mb45 居中
              Positioned(
                left: 0,
                right: 0,
                bottom: 45,
                child: Center(
                  child: SecureImage.asset(RImg.iconRedPackageAcknowledge,
                      width: 180, height: 65, fit: BoxFit.contain),
                ),
              ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
