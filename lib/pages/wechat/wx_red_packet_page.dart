import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import 'wx_red_packet_detail_page.dart';
import '../../res/app_transitions.dart';
import '../../res/secure_assets.dart';

/// 微信红包拆开弹窗（对标 qc2 + dialog_wechat_red_package.xml）
/// 全屏透明 Dialog：CENTER gravity + MATCH_PARENT + setCanceledOnTouchOutside(false)
class WxRedPacketPage extends StatefulWidget {
  final String greeting;
  final String amount;
  final String fromName;
  final String fromAvatar;

  /// 对标 sz0.c.onImageClick：点开红包图（img_wechat_red_package）时回调，
  /// 原版在此把 READ_STATE 置 1（领取）并同步零钱入账，本回调对应同一时机。
  final VoidCallback? onImageClick;

  const WxRedPacketPage({
    super.key,
    required this.greeting,
    required this.amount,
    required this.fromName,
    required this.fromAvatar,
    this.onImageClick,
  });

  static Future<void> show(
    BuildContext context, {
    required String greeting,
    required String amount,
    required String fromName,
    required String fromAvatar,
    VoidCallback? onImageClick,
  }) {
    return showAppDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.6),
      builder: (_) => WxRedPacketPage(
        greeting: greeting,
        amount: amount,
        fromName: fromName,
        fromAvatar: fromAvatar,
        onImageClick: onImageClick,
      ),
    );
  }

  @override
  State<WxRedPacketPage> createState() => _WxRedPacketPageState();
}

/// hongbao_animation.xml 的帧序列，每帧 100ms
const List<String> _kHongbaoFrames = [
  RImg.bko,
  RImg.bkp,
  RImg.bkl,
  RImg.bkm,
  RImg.bkn,
  RImg.bkj,
  RImg.bki,
  RImg.bkk,
  RImg.bkl,
];

class _WxRedPacketPageState extends State<WxRedPacketPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;
  Timer? _timer;
  bool _opened = false;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 100 * _kHongbaoFrames.length),
    )..addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _timer?.cancel();
    _anim.dispose();
    super.dispose();
  }

  /// qc2$b.onClick：回调 onImageClick → 隐藏静态红包图 → 播 hongbao_animation
  /// → Timer(1000ms 延迟, 3000ms 周期) 首次触发时 dismiss + goToRedPackageDetail
  void _onPacketTap() {
    if (_opened) return;
    _opened = true;
    HapticFeedback.mediumImpact();
    // 对标 sz0.c.onImageClick：先回写已领取（READ_STATE=1）+ 零钱入账
    widget.onImageClick?.call();
    _anim.forward(from: 0);
    final navigator = Navigator.of(context);
    _timer = Timer(const Duration(milliseconds: 1000), () {
      if (!mounted) return;
      navigator.pop();
      navigator.push(AppPageRoute(
        builder: (_) => WxRedPacketDetailPage(
          greeting: widget.greeting,
          amount: widget.amount,
          fromName: widget.fromName,
          fromAvatar: widget.fromAvatar,
        ),
      ));
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    // qc2 onCreate 运行时按屏宽重算：宽 = 屏宽/7*5，高 = 宽*1.64
    final bgW = (screenW / 7 * 5).floorToDouble();
    final bgH = (bgW * 1.64).floorToDouble();
    // 红包图 / 动画图 = 屏宽/4；view_height = 屏宽/4 x 屏宽/4/5
    final img = (screenW / 4).floorToDouble();
    final animImg = _anim.value;
    final frame = _kHongbaoFrames[
        (animImg * _kHongbaoFrames.length).floor().clamp(0, _kHongbaoFrames.length - 1)];

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.zero,
      child: Stack(
        children: [
          Positioned.fill(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // ll_red_package_bg
                Container(
                  width: bgW,
                  height: bgH,
                  decoration: const BoxDecoration(
                    image: DecorationImage(
                      image: SecureAssetImage(RImg.iconWechatRedPackageBg),
                      fit: BoxFit.fill,
                    ),
                  ),
                  child: Column(
                    children: [
                      const SizedBox(height: 100),
                      // 头像 25x25 + "xxx的红包" 12sp #FAE3B7
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ClipOval(
                            child: avatarImage(widget.fromAvatar,
                                width: 25, height: 25),
                          ),
                          const SizedBox(width: 10),
                          Text('${widget.fromName}的红包',
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFFFAE3B7),
                                  fontFamily: 'WeChatSans',
                                  fontFamilyFallback: ['SourceHanSans'])),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(widget.greeting,
                          style: const TextStyle(
                              fontSize: 18,
                              color: Color(0xFFFAE3B7),
                              fontFamily: 'WeChatSans',
                              fontFamilyFallback: ['SourceHanSans'])),
                      // rl_anim_wechat_red_package：weight 1，红包图贴底
                      Expanded(
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: SizedBox(
                            width: img,
                            height: img,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                // img_wechat_red_package（点击后 INVISIBLE）
                                if (!_opened)
                                  GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: _onPacketTap,
                                    child: SecureImage.asset(RImg.bkp,
                                        width: img, height: img),
                                  ),
                                // img_anim_wechat_red_package
                                if (_opened)
                                  SecureImage.asset(frame, width: img, height: img),
                              ],
                            ),
                          ),
                        ),
                      ),
                      // view_height
                      SizedBox(width: img, height: img / 5),
                    ],
                  ),
                ),
                const SizedBox(height: 15),
                // img_close_dialog_wechat_red_package 46x46
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.of(context).maybePop(),
                  child: Container(
                    width: 46,
                    height: 46,
                    padding: const EdgeInsets.all(10),
                    child: SecureImage.asset(RImg.iconWechatRedPackageClose,
                        fit: BoxFit.contain),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
