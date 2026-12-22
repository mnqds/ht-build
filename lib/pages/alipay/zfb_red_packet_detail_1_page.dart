import 'dart:math';

import 'package:flutter/material.dart';
import '../../models/chat.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import 'zfb_scale.dart';
import '../../res/secure_assets.dart';

/// 红包详情1（zfb_act_red_packet_detail_1.xml + ZfbRedPackageDetail1Activity）
/// 本人发出的红包：顶部发送者信息 + 领取记录行 + 红包编号。
class ZfbRedPacketDetail1Page extends StatelessWidget {
  const ZfbRedPacketDetail1Page({super.key, required this.record, required this.sender});

  /// 已领取的红包消息（amount/祝福语/领取记录存 linkTitle/linkImage/transTime）
  final ChatMessage record;
  final Contact sender;

  /// 原 String.format("%d.%02d", fen/100, fen%100)
  String get _fenText {
    final fen = ((double.tryParse(record.amount) ?? 0) * 100).round();
    return '${fen ~/ 100}.${(fen % 100).toString().padLeft(2, '0')}';
  }

  /// 红包编号：yyyyMMdd + 26 位随机数字（原 getRandom(26)，每次进入重新生成）
  String get _redPacketNo {
    final now = DateTime.now();
    final ymd = '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
    final r = Random();
    final buf = StringBuffer();
    for (var i = 0; i < 26; i++) {
      buf.write(r.nextInt(10));
    }
    return ymd + buf.toString();
  }

  /// 领取时间：原 SimpleDateFormat("MM-dd HH-mm-ss")
  String get _receiveTime {
    final t = record.transTime;
    if (t == null) return '';
    String p(int v) => v.toString().padLeft(2, '0');
    return '${p(t.month)}-${p(t.day)} '
        '${p(t.hour)}-${p(t.minute)}-${p(t.second)}';
  }

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: false,
      child: ZfbScale(
        child: Scaffold(
          backgroundColor: Colors.white,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _top(context),
              const SizedBox(height: 14),
              // tv_name：18sp textBlack 居中
              Center(
                child: Text(sender.displayName,
                    style: const TextStyle(
                        fontSize: 18,
                        color: Colors.black,
                        fontFamily: 'SourceHanSans')),
              ),
              // tv_title：13sp #a5a5a5 居中（祝福语，原样，无额外间距）
              Center(
                child: Text(record.redPacketGreeting ?? '',
                    style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFFA5A5A5),
                        fontFamily: 'SourceHanSans')),
              ),
              // tv_left_content：13sp #999999 ml17 mt30
              Padding(
                padding: const EdgeInsets.fromLTRB(17, 30, 0, 0),
                child: Text('1人已领取，共$_fenText元',
                    style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF999999),
                        fontFamily: 'SourceHanSans')),
              ),
              const SizedBox(height: 16),
              Container(height: 1, color: const Color(0xFFF5F5F5)),
              _recipientRow(),
              const Spacer(),
              const Center(
                child: Text('查看红包记录',
                    style: TextStyle(
                        fontSize: 17,
                        color: Color(0xFF118EEA),
                        fontFamily: 'SourceHanSans')),
              ),
              const SizedBox(height: 11),
              // tv_time_num：12sp #a9a9a9 居中 mb10
              Center(
                child: Text('红包编号：$_redPacketNo',
                    style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFFA9A9A9),
                        fontFamily: 'SourceHanSans')),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }

  /// rl_top 170dp：红包顶图138 + 状态栏遮罩27 + 返回条 + 发送者头像60（底部居中）
  Widget _top(BuildContext context) {
    final extraTop = iosTopExtra(context);
    return SizedBox(
      height: 170 + extraTop,
      child: Stack(
        children: [
          SecureImage.asset(RImg.iconAliRedPackageTop,
              width: double.infinity, height: 138 + extraTop, fit: BoxFit.fill),
          Positioned(
            top: extraTop,
            left: 0,
            right: 0,
            child: Container(
              height: 27,
              color: const Color(0x73000000),
            ),
          ),
          // img_back：全宽 29dp 返回条（原 Q 绑定区域，此处对标 iv_close 40×30 点击区）
          Positioned(
            left: 18,
            top: extraTop + 10 + 27,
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
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Center(
              child: ClipOval(
                child: avatarImage(sender.avatar,
                    width: 60, height: 60, fit: BoxFit.cover),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 领取记录行 64dp：头像43圆形 ml16 + 名字15sp + 金额16sp右 + 时间13sp#b9b9b9
  Widget _recipientRow() {
    return SizedBox(
      height: 64,
      child: Stack(
        children: [
          Row(
            children: [
              const SizedBox(width: 16),
              ClipOval(
                child: avatarImage(record.linkImage ?? RImg.iconWechatDefaultHeadImage,
                    width: 43, height: 43, fit: BoxFit.cover),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 16, right: 8),
                  child: Text(record.linkTitle ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 15,
                          color: Color(0xFF050505),
                          fontFamily: 'SourceHanSans')),
                ),
              ),
              const SizedBox(width: 8),
              Text('$_fenText元',
                  style: const TextStyle(
                      fontSize: 17,
                      color: Color(0xFF050505),
                      fontFamily: 'SourceHanSans')),
              const SizedBox(width: 17),
            ],
          ),
          // tv_content：13sp #b9b9b9 右下 mr17 mb12
          Positioned(
            right: 17,
            bottom: 12,
            child: Text(_receiveTime,
                style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFFB9B9B9),
                    fontFamily: 'SourceHanSans')),
          ),
          // v_line：1dp #f5f5f5 ml69 贴行底
          Positioned(
            left: 69,
            right: 0,
            bottom: 0,
            child: Container(height: 1, color: const Color(0xFFF5F5F5)),
          ),
        ],
      ),
    );
  }
}
