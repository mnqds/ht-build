import 'dart:io';
import 'dart:math' show pi;
import 'package:flutter/material.dart';
import '../../models/chat.dart';
import '../../res/colors.dart';
import '../../res/dark_assets.dart';
import '../../res/dark_colors.dart';
import '../../res/fonts.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';

/// 腾讯位置服务 key（与 wx_location_search_page 同一个，需开通 WebServiceAPI）
const String _kTencentMapKey = '3FRBZ-IIVOZ-H3HXC-75VR7-XOXRO-WTBPG';

/// 消息行：头像 + 气泡（含群昵称/三角尖）
class WxMessageItem extends StatelessWidget {
  final ChatMessage msg;
  final bool isSelf;
  final bool isGroup;
  final String senderName;
  final String avatar;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onAvatarTap;

  /// 该语音消息是否正在播放（对标 jy0.P / ItemVoiceBinding 切播放动画 GIF）
  final bool isPlaying;

  const WxMessageItem({
    super.key,
    required this.msg,
    required this.isSelf,
    required this.isGroup,
    required this.senderName,
    required this.avatar,
    this.onTap,
    this.onLongPress,
    this.onAvatarTap,
    this.isPlaying = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
        mainAxisAlignment:
            isSelf ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: isSelf
            ? [
                if (msg.sendFailed) _failIcon(),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _bubble(context),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                _avatar(),
                const SizedBox(width: 10),
              ]
            : [
                const SizedBox(width: 10),
                _avatar(),
                const SizedBox(width: 10),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (isGroup && msg.senderId != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 3, left: 2),
                          child: Text(senderName,
                              style: TextStyle(
                                  fontSize: 11,
                                  color: dc(0xFF878889),
                                  fontFamily: 'SourceHanSans')),
                        ),
                      _bubble(context),
                    ],
                  ),
                ),
                if (msg.sendFailed) _failIcon(),
              ],
        ),
      ),
    );
  }

  Widget _avatar() => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onAvatarTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: avatarImage(avatar, width: 36, height: 36),
        ),
      );

  /// 发送失败红色感叹号（原 IS_FAILED=1 时展示，icon_send_fail 20×20）
  Widget _failIcon() => Padding(
        padding: const EdgeInsets.only(top: 10, left: 4, right: 4),
        child: Image.asset(RImg.iconSendFail, width: 20, height: 20),
      );

  /// 是否带指向头像的小三角（仅文字气泡；图片消息无气泡尾巴，
  /// 对标 22.apk：图片右上角不出现绿色三角；语音在 _MessageContent 内自行处理）
  bool get _hasTriangle => msg.type == MsgType.text;

  Widget _wrapTriangle(Widget bubble, Color color) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5),
          child: bubble,
        ),
        Positioned(
          top: 10,
          left: isSelf ? null : 0,
          right: isSelf ? 0 : null,
          child: CustomPaint(
            size: const Size(10, 12),
            painter: _TrianglePainter(isSelf: isSelf, color: color),
          ),
        ),
      ],
    );
  }

  Widget _bubble(BuildContext context) {
    final bg = isSelf ? dshape(0xFF95EC69) : dshape(0xFFFFFFFF);

    final Widget inner;
    switch (msg.type) {
      case MsgType.text:
        inner = Container(
          constraints:
              BoxConstraints(maxWidth: MediaQuery.of(context).size.width - 120),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            msg.text,
            style: TextStyle(
              fontSize: 15,
              height: 1.35,
              color: dc(0xFF000000),
              fontFamily: 'SourceHanSans',
            ),
          ),
        );
        break;
      default:
        inner = _MessageContent(msg: msg, isSelf: isSelf, isPlaying: isPlaying);
    }

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: _hasTriangle ? _wrapTriangle(inner, bg) : inner,
    );
  }
}

/// 气泡三角小尖：宽 7 高 12，顶点指向头像
class _TrianglePainter extends CustomPainter {
  final bool isSelf;
  final Color color;
  _TrianglePainter({required this.isSelf, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final path = Path();
    if (isSelf) {
      // 顶点在右
      path.moveTo(0, 0);
      path.lineTo(size.width, size.height / 2);
      path.lineTo(0, size.height);
    } else {
      // 顶点在左
      path.moveTo(size.width, 0);
      path.lineTo(0, size.height / 2);
      path.lineTo(size.width, size.height);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _TrianglePainter oldDelegate) =>
      oldDelegate.isSelf != isSelf || oldDelegate.color != color;
}

/// 精确复刻 res/drawable/icon_wechat_chatting_trans_money_expired.xml
/// （40dp/viewport48 白色矢量：r21 圆环 stroke3.2 + 感叹号竖线 + 圆点）
class _TransExpiredIconPainter extends CustomPainter {
  const _TransExpiredIconPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final u = size.width / 48.0;
    final stroke = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2 * u
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    // M24,3 A21,21 0,1 0 24,45 A21,21 0,1 0 24,3（整圆）
    canvas.drawArc(
        Rect.fromCircle(
            center: Offset(24 * u, 24 * u), radius: 21 * u),
        -pi / 2, 2 * pi, false, stroke);
    // M24,13 L24,29
    canvas.drawLine(
        Offset(24 * u, 13 * u), Offset(24 * u, 29 * u), stroke);
    // m-2,0 a2,2 圆点
    final dot = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(24 * u, 34 * u), 2 * u, dot);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _MessageContent extends StatelessWidget {
  final ChatMessage msg;
  final bool isSelf;
  /// 语音播放中标记（对标 jy0.P == 当前项 → 切播放动画 GIF）
  final bool isPlaying;
  const _MessageContent(
      {required this.msg, required this.isSelf, this.isPlaying = false});

  Color get bubbleBg =>
      isSelf ? dshape(0xFF95EC69) : dshape(0xFFFFFFFF);

  @override
  Widget build(BuildContext context) {
    switch (msg.type) {
      case MsgType.redPacket:
        return _redPacket();
      case MsgType.transfer:
        return _transfer();
      case MsgType.file:
        return _file();
      case MsgType.location:
        return _location();
      case MsgType.voice:
        return _voice();
      case MsgType.image:
        return _image();
      case MsgType.videoCall:
        return _call();
      case MsgType.video:
        return _video();
      case MsgType.businessCard:
        return _card();
      case MsgType.link:
        return _link();
      case MsgType.miniApp:
        return _miniApp();
      case MsgType.sticker:
        return _sticker(context);
      default:
        return const SizedBox.shrink();
    }
  }

  // ---------------- 表情包 ----------------
  /// 对标 22.apk jy0.computeEmojiWidthHeight：屏宽 0.33 的正方形，
  /// Glide CenterCrop().override(w, w)；布局 item_wechat_chat_detail_emoji_image
  /// 无背景、无圆角。
  Widget _sticker(BuildContext context) {
    final src = msg.image ?? '';
    final w = MediaQuery.sizeOf(context).width * 0.33;
    return SizedBox(
      width: w,
      height: w,
      child: src.startsWith('assets/')
          ? Image.asset(src, fit: BoxFit.cover)
          : Image.file(File(src), fit: BoxFit.cover),
    );
  }

  // ---------------- 红包 ----------------
  Widget _redPacket() {
    final opened = msg.redState == RedPacketState.opened;
    final bg = opened ? dshape(0xFFFCCE9D) : dshape(0xFFFA9E3B);
    final triColor = opened ? dshape(0xFFFDE1C3) : dshape(0xFFFA9D3B);
    final footerColor =
        opened ? C.wxRedFooterReceived : C.wxRedFooterUnreceive;
    final icon = opened
        ? da(RImg.iconWechatChattingRedPackageReceived)
        : RImg.iconWechatCommonsRedPackage;

    // 副文案：原布局右侧「已被领完」/ 左侧「已领取」，未领取时 gone（#E6FFFFFF 13sp）
    final subText = opened ? (isSelf ? '已被领完' : '已领取') : null;

    final card = Container(
      width: 220,
      height: 77,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        children: [
          // 上区 55dp：图标(30x36 左距15) + 主/副文案
          SizedBox(
            height: 55,
            child: Row(
              children: [
                const SizedBox(width: 15),
                Image.asset(icon, width: 30, height: 36, fit: BoxFit.contain),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 15sp 常规体 单行
                      Text(
                        msg.redPacketGreeting ?? '恭喜发财，大吉大利',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.white,
                          fontFamily: F.han.first,
                        ),
                      ),
                      if (subText != null) ...[
                        const SizedBox(height: 5),
                        Text(subText,
                            style: TextStyle(
                                fontSize: 13,
                                color: C.wxRedStatus,
                                fontFamily: F.wx.first)),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 15),
              ],
            ),
          ),
          // 下区 22dp：「微信红包」10sp paddingTop2，无分隔线（原 XML 无 divider）
          Container(
            height: 22,
            width: double.infinity,
            margin: const EdgeInsets.symmetric(horizontal: 15),
            padding: const EdgeInsets.only(top: 2),
            alignment: Alignment.topLeft,
            child: Text('微信红包',
                style:
                    TextStyle(fontSize: 10, color: footerColor, fontFamily: F.wx.first)),
          ),
        ],
      ),
    );

    return _wrapCardTriangle(card, triColor, top: 10);
  }

  // ---------------- 转账 ----------------
  Widget _transfer() {
    final state = msg.transState;
    // 原 smali initTransMoney 的三态映射
    late final Color bg;
    late final Color triColor;
    late final Color mainColor;
    late final Color subColor;
    late final Color hintColor;
    late final String icon;
    late final String subText;

    if (state == TransferState.returned) {
      // readState==2 已退还（两侧文案相反：己方 duration!=1「已退还」/对方「已被退还」）
      bg = dshape(0xFFE9CFB4);
      triColor = dshape(0xFFE9CFB4);
      icon = da(RImg.iconWechatChattingTransMoneyRetrun);
      mainColor = C.wxTransMain;
      subColor = C.wxTransSub;
      hintColor = C.wxTransHint;
      subText = isSelf
          ? (msg.duration == 1 ? '已被退还' : '已退还')
          : (msg.duration == 1 ? '已退还' : '已被退还');
    } else if (state == TransferState.expired) {
      // readState==3 已过期：专属浅粉 #EACEB5 + 白色感叹号时钟矢量 + 专属三角
      bg = dshape(0xFFEACEB5);
      triColor = dshape(0xFFEACEB5);
      icon = RImg.iconWechatChattingTransMoneyRetrun; // expired 用矢量 painter，不走 asset
      mainColor = C.wxTransMain;
      subColor = C.wxTransSub;
      hintColor = C.wxTransHint;
      subText = '已过期';
    } else if (state == TransferState.collected) {
      // readState==1 已收款（两侧文案相反）
      bg = dshape(0xFFFCCD9C);
      triColor = dshape(0xFFFCCD9C);
      icon = da(RImg.iconWechatChattingTransMoneyReceivedTwo);
      mainColor = C.wxTransMain;
      subColor = C.wxTransSub;
      hintColor = C.wxTransHint;
      subText = isSelf
          ? (msg.duration == 1 ? '已被接收' : '已收款')
          : (msg.duration == 1 ? '已收款' : '已被接收');
    } else {
      // readState==0 待收款（对方「请收款」，己方「你发起了一笔转账」）
      bg = dshape(0xFFFA9E3B);
      triColor = dshape(0xFFFA9E3B);
      icon = RImg.iconWechatChattingTransMoneyUnreceive;
      mainColor = C.wxTransMainUnreceive;
      subColor = C.wxTransSubUnreceive;
      hintColor = C.wxTransHint;
      subText = (msg.text.isEmpty)
          ? (isSelf ? '你发起了一笔转账' : '请收款')
          : msg.text;
    }

    final card = Container(
      width: 220,
      height: 77,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        children: [
          // 上区：图标 39×39 + 主/副文案（垂直居中，对齐图标 top/bottom）
          Padding(
            padding: const EdgeInsets.only(top: 10, left: 10),
            child: Row(
              children: [
                state == TransferState.expired
                    ? const SizedBox(
                        width: 39,
                        height: 39,
                        child: CustomPaint(
                            painter: _TransExpiredIconPainter()),
                      )
                    : Image.asset(icon,
                        width: 39, height: 39, fit: BoxFit.contain),
                const SizedBox(width: 7),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('¥${msg.amount}',
                        style: TextStyle(
                            fontSize: 15,
                            color: mainColor,
                            fontFamily: F.wx.first)),
                    const SizedBox(height: 2),
                    SizedBox(
                      width: 155,
                      child: Text(subText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 12.5,
                              color: subColor,
                              fontFamily: F.wx.first)),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // 底部「转账」标签：paddingStart 10，填满剩余高度
          Expanded(
            child: Container(
              width: double.infinity,
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.only(
                  left: 10, top: 3, bottom: 3),
              child: Text('转账',
                  style: TextStyle(
                      fontSize: 10,
                      color: hintColor,
                      fontFamily: F.wx.first)),
            ),
          ),
        ],
      ),
    );

    return _wrapCardTriangle(card, triColor, top: 10);
  }

  /// 转账/红包卡片的左侧（对手）/右侧（自己）同色小三角：
  /// 原 v_opponent/v_myselfe 10×12dp，marginTop 10dp，右侧 rotationY=180
  Widget _wrapCardTriangle(Widget card, Color color, {double top = 10}) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Padding(
          padding: EdgeInsets.only(
              left: isSelf ? 0 : 10, right: isSelf ? 10 : 0),
          child: card,
        ),
        Positioned(
          top: top,
          left: isSelf ? null : 0,
          right: isSelf ? 0 : null,
          child: CustomPaint(
            size: const Size(10, 12),
            painter: _TrianglePainter(isSelf: isSelf, color: color),
          ),
        ),
      ],
    );
  }

  // ---------------- 文件 ----------------
  /// 原 APK item_wechat_chat_detail_file_left.xml：
  /// 三角 10×12 白(marginTop 10) + 卡片(bg_wechat_chat_text_ffffff 四角 4dp，
  /// paddingVertical 9)；左侧文字列 marginStart/End 10：文件名 15dip #000000
  /// maxLines 2、大小 13dip #A4A4A4 marginTop 3；右侧图标 35×43dp marginEnd 16
  Widget _file() {
    final name = msg.fileName ?? '';
    final ext = name.contains('.')
        ? name.split('.').last.toLowerCase()
        : '';
    return _wrapCardTriangle(
      Container(
        padding: const EdgeInsets.fromLTRB(10, 9, 16, 9),
        decoration: BoxDecoration(
          color: dshape(0xFFFFFFFF),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 155),
                    child: Text(name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 15,
                            height: 1.25,
                            color: dc(0xFF000000),
                            fontFamily: 'SourceHanSans')),
                  ),
                  const SizedBox(height: 3),
                  Text(msg.fileSize ?? '',
                      style: TextStyle(
                          fontSize: 13,
                          color: dc(0xFFA4A4A4),
                          fontFamily: 'SourceHanSans')),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Image.asset(_fileIcon(ext), width: 35, height: 43),
          ],
        ),
      ),
      dshape(0xFFFFFFFF),
    );
  }

  /// 原 APK hc2.I 文件类型图标映射（后缀 → drawable），未知后缀回落 txt
  static String _fileIcon(String ext) {
    switch (ext) {
      case 'ppt':
      case 'pptx':
        return RImg.iconFileTypePpt;
      case 'doc':
      case 'docx':
        return RImg.iconFileTypeDoc;
      case 'xls':
      case 'xlsx':
        return RImg.iconFileTypeXls;
      case 'zip':
      case 'rar':
        return RImg.iconFileTypeZip;
      case 'pdf':
        return RImg.iconFileTypePdf;
      default:
        return RImg.iconFileTypeTxt;
    }
  }

  // ---------------- 位置 ----------------
  /// 原 APK item_wechat_chat_detail_location_left.xml：
  /// 对标 item_wechat_chat_detail_location_left/right.xml：
  /// 卡片 230×152dp，三角 10×12 白 marginTop15；
  /// 上区 57dp 白底 padding(10,8,10,5)：标题 15sp #FF1A1A1A、地址 12sp #FF737373 marginTop2；
  /// 下区 230×95 地图快照 paddingH5 paddingBottom5 圆角3dp(左下右下)
  Widget _location() {
    final card = Container(
      width: 230,
      height: 152,
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            height: 57,
            width: 230,
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 5),
            decoration: BoxDecoration(
              color: dshape(0xFFFFFFFF),
              borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(4), topRight: Radius.circular(4)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(msg.locationName ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 15,
                        color: dc(0xFF1A1A1A),
                        fontFamily: 'SourceHanSans')),
                const SizedBox(height: 2),
                Text(msg.locationAddr ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 12,
                        color: dc(0xFF737373),
                        fontFamily: 'SourceHanSans')),
              ],
            ),
          ),
          // 原 APK：Glide 加载地图快照图(linkPic)，圆角左下右下3dp
          // Flutter 版：腾讯静态地图 API 生成真实地图快照（对标原版地图底图）
          Container(
            width: 230,
            height: 95,
            padding: const EdgeInsets.fromLTRB(5, 0, 5, 5),
            color: dc(0xFFE8ECEF),
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(3),
                  bottomRight: Radius.circular(3)),
              child: _buildMapSnapshot(),
            ),
          ),
        ],
      ),
    );
    // 位置三角 marginTop 15、左/右 5
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Padding(
          padding: EdgeInsets.only(left: isSelf ? 0 : 15, right: isSelf ? 15 : 0),
          child: card,
        ),
        Positioned(
          top: 15,
          left: isSelf ? null : 5,
          right: isSelf ? 5 : null,
          child: CustomPaint(
            size: const Size(10, 12),
            painter: _TrianglePainter(isSelf: isSelf, color: dshape(0xFFFFFFFF)),
          ),
        ),
      ],
    );
  }

  /// 腾讯静态地图快照（对标原版 Glide 加载的 linkPic 地图底图）
  Widget _buildMapSnapshot() {
    final lat = msg.locationLat ?? 39.908823;
    final lng = msg.locationLng ?? 116.397470;
    final url =
        'https://apis.map.qq.com/ws/staticmap/v2/?center=$lat,$lng&zoom=15&size=220*90&maptype=roadmap&markers=color:green|size:big|$lat,$lng&key=$_kTencentMapKey';
    return Image.network(
      url,
      width: 220,
      height: 90,
      fit: BoxFit.fill,
      errorBuilder: (_, __, ___) => Image.asset(
          da(RImg.iconWechatDetailSourceLocationBg),
          width: 220,
          height: 90,
          fit: BoxFit.fill),
    );
  }

  // ---------------- 语音 ----------------
  Widget _voice() {
    // 播放中切动画 GIF（对标 22.apk icon_wechat_record_{myself,opponent}_animation.gif；
    // 夜间资源仅 opponent 版存在，myself 版保持浅色资源）
    final icon = isPlaying
        ? (isSelf
            ? RImg.iconWechatRecordMyselfAnimation
            : da(RImg.iconWechatRecordOpponentAnimation))
        : (isSelf
            ? RImg.iconWechatRecordMyself
            : da(RImg.iconWechatRecordOpponent));
    // 对标原版：气泡宽度随时长线性增长，基础60dp + 每秒8dp，上限180dp
    final double voiceWidth =
        (60 + msg.voiceSeconds * 8).clamp(60.0, 180.0).toDouble();
    final bubble = Container(
      width: voiceWidth,
      height: 36,
      decoration: BoxDecoration(
        color: bubbleBg,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisAlignment:
            isSelf ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!isSelf) ...[
            const SizedBox(width: 10),
            Image.asset(icon, width: 16, height: 16),
            const SizedBox(width: 5),
            Text('${msg.voiceSeconds}″',
                style: TextStyle(
                    fontSize: 12,
                    color: dc(0xFF090909),
                    fontFamily: 'SourceHanSans')),
          ] else ...[
            Text('${msg.voiceSeconds}″',
                style: TextStyle(
                    fontSize: 13,
                    color: dc(0xFF090909),
                    fontFamily: 'SourceHanSans')),
            const SizedBox(width: 3),
            Image.asset(icon, width: 16, height: 16),
            const SizedBox(width: 10),
          ],
        ],
      ),
    );

    // 对方语音右侧附加：未读红点(8×8) + 「转文字」灰字气泡
    final List<Widget> extra = isSelf
        ? const []
        : [
            const SizedBox(width: 6),
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: C.wxRed,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
              decoration: BoxDecoration(
                color: const Color(0x196C6C6C),
                borderRadius: BorderRadius.circular(27),
              ),
              child: Text('转文字',
                  style: TextStyle(
                      fontSize: 11,
                      color: dc(0xFFA8A7A9),
                      fontFamily: 'SourceHanSans')),
            ),
          ];

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Padding(
          padding: EdgeInsets.only(
              left: isSelf ? 0 : 10, right: isSelf ? 10 : 0),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [bubble, ...extra],
          ),
        ),
        Positioned(
          top: 11,
          left: isSelf ? null : 0,
          right: isSelf ? 0 : null,
          child: CustomPaint(
            size: const Size(10, 12),
            painter: _TrianglePainter(isSelf: isSelf, color: bubbleBg),
          ),
        ),
      ],
    );
  }

  // ---------------- 图片 ----------------
  /// 图片消息（对标 22.apk：defpackage.jy0.computeWidthHeight + initImage）
  /// 尺寸规则（px，代码 setLayoutParams，不是 XML 定值）：
  /// 1) 长边 = 屏宽 * 0.5，短边按原图比例；
  /// 2) 短边（即宽）不足 屏宽*0.228 时补到 0.228 并等比放大；
  /// 3) 高不超过 屏宽*0.5；4) 未读到原图尺寸前用 3:4 占位。
  /// 外层背景对标 bg_wechat_image_border（圆角 10px、1px #D8D8D8、padding 1px），
  /// 图片本身无气泡尾巴。
  Widget _image() => _AdaptiveChatImage(src: msg.image ?? '');

  // ---------------- 通话 ----------------
  /// 对标 ac2.onBindViewHolder：msgContent="已接听" 时显示"通话时长 MM:ss"，
  /// 其他状态直接显示 msgContent 文案；
  /// 通话图标：i3=1 (postType 4) 语音 → icon_wechatchatting_voicecall；
  /// i3=2 (postType 6) 视频 → icon_wechat_chatting_videocall。
  Widget _call() {
    final isVideo = msg.callIsVideo;
    final suffix = msg.callSuffix ?? '已接听';
    final text = suffix == '已接听'
        ? '通话时长 ${(msg.voiceSeconds ~/ 60).toString().padLeft(2, '0')}:${(msg.voiceSeconds % 60).toString().padLeft(2, '0')}'
        : suffix;
    final icon = isVideo
        ? da(RImg.iconWechatChattingVideocall)
        : (isSelf
            ? RImg.iconWechatchattingVoicecallMine
            : da(RImg.iconWechatchattingVoicecall));
    final bubble = Container(
      height: 36,
      padding: EdgeInsets.only(
          left: isSelf ? 10 : 0, right: isSelf ? 0 : 10),
      decoration: BoxDecoration(
        color: bubbleBg,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!isSelf) ...[
            const SizedBox(width: 10),
            Image.asset(icon, width: 20, height: 20),
            const SizedBox(width: 5),
          ],
          Text(text,
              style: TextStyle(
                  fontSize: 15,
                  color: dc(0xFF090909),
                  fontFamily: 'SourceHanSans')),
          if (isSelf) ...[
            const SizedBox(width: 5),
            Image.asset(icon, width: 20, height: 20),
            const SizedBox(width: 10),
          ],
        ],
      ),
    );

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Padding(
          padding: EdgeInsets.only(
              left: isSelf ? 0 : 10, right: isSelf ? 10 : 0),
          child: bubble,
        ),
        Positioned(
          top: 13,
          left: isSelf ? null : 0,
          right: isSelf ? 0 : null,
          child: CustomPaint(
            size: const Size(10, 12),
            painter: _TrianglePainter(isSelf: isSelf, color: bubbleBg),
          ),
        ),
      ],
    );
  }

  // ---------------- 视频 ----------------
  /// 原 item_wechat_chat_detail_video_left.xml：
  /// 封面图(min 50×70) + 居中播放图标 41×41 + 右下角时长 10sp 白 marginRight 15
  Widget _video() {
    final sec = msg.duration;
    final durationText = '${sec ~/ 60}:${(sec % 60).toString().padLeft(2, '0')}';
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: Stack(
        children: [
          avatarImage(msg.image ?? da(RImg.iconWechatInputbarImageTipBg),
              width: 100, height: 140, fit: BoxFit.cover),
          Positioned.fill(
            child: Center(
              child: Image.asset(RImg.iconVideoCenter,
                  width: 41, height: 41, fit: BoxFit.contain),
            ),
          ),
          Positioned(
            right: 8,
            bottom: 4,
            child: Text(durationText,
                style: const TextStyle(
                    fontSize: 10,
                    color: Colors.white,
                    fontFamily: 'SourceHanSans')),
          ),
        ],
      ),
    );
  }

  // ---------------- 名片 ----------------
  Widget _card() {
    return Container(
      width: 213,
      height: 77,
      decoration: BoxDecoration(
        color: dshape(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 52,
            child: Padding(
              padding: const EdgeInsets.only(left: 12),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: avatarImage(
                        msg.linkImage ?? RImg.iconWechatDefaultHeadImage,
                        width: 37,
                        height: 37),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(msg.cardName ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 17,
                            color: dc(0xFF191919),
                            fontFamily: 'SourceHanSans')),
                  ),
                ],
              ),
            ),
          ),
          Container(
            height: 0.5,
            margin: const EdgeInsets.only(left: 14, right: 11),
            color: dc(0xFFE5E5E5),
          ),
          SizedBox(
            height: 18,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(left: 15),
                child: Text('个人名片',
                    style: TextStyle(
                        fontSize: 9,
                        color: dc(0xFF808080),
                        fontFamily: F.wx.first)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- 链接 ----------------
  /// 对标 item_wechat_chat_detail_link_left.xml + ac2.initLink：
  /// - 主标题 tv_chattings_text_left (15sp #000000 maxLines 2)
  /// - 描述 tv_chattings_text_left_2 (13sp #747474 minLines 3 maxLines 3)
  /// - 链接预览图 iv_chattings_image_left (1:1 比例，centerCrop，MSG_CONTENT_3)
  /// - 若有 app：底部 D/A/t 行可见（app 图标 + app 名称）
  /// 字段映射：text=主标题，linkDesc=描述，linkImage=链接预览图，
  ///         image=app 图标（LINK_PIC），linkTitle=app 名称
  Widget _link() {
    final hasAppIcon = msg.image != null && msg.image!.isNotEmpty;
    final hasAppName = msg.linkTitle != null && msg.linkTitle!.isNotEmpty;
    final hasApp = hasAppIcon || hasAppName;
    return Container(
      width: 235,
      padding: const EdgeInsets.fromLTRB(9, 9, 8, 9),
      decoration: BoxDecoration(
        color: dshape(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(msg.text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: 15,
                  height: 1.3,
                  color: dc(0xFF000000),
                  fontFamily: 'SourceHanSans')),
          const SizedBox(height: 2),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(msg.linkDesc ?? '',
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 13,
                        color: dc(0xFF747474),
                        fontFamily: 'SourceHanSans')),
              ),
              if (msg.linkImage != null) ...[
                const SizedBox(width: 7),
                ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: avatarImage(msg.linkImage!,
                      width: 51, height: 51, fit: BoxFit.cover),
                ),
              ],
            ],
          ),
          if (hasApp) ...[
            const SizedBox(height: 8),
            Container(
              height: 0.1,
              color: dc(0xFFE5E5E5),
              margin: const EdgeInsets.symmetric(horizontal: 2),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                if (hasAppIcon) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: avatarImage(msg.image!,
                        width: 11, height: 11, fit: BoxFit.cover),
                  ),
                  const SizedBox(width: 1),
                ],
                if (hasAppName)
                  Text(msg.linkTitle ?? '',
                      style: TextStyle(
                          fontSize: 9,
                          color: dc(0xFF747474),
                          fontFamily: 'SourceHanSans')),
              ],
            ),
            const SizedBox(height: 6),
          ],
        ],
      ),
    );
  }

  // ---------------- 小程序 ----------------
  /// 对标 item_wechat_chat_detail_mini_app_left.xml + ac2.initMiniApp：
  /// - 顶部行：18x18 圆形 app 图标 + 11sp 灰字 app 名称 + 交易保障徽章
  /// - 主标题 tv_chattings_text_left_2 (15sp #000000 maxLines 2)
  /// - 大图 iv_chattings_image_left_2 (full width × 173dp centerCrop，MSG_CONTENT_3)
  /// - 底部：分割线 + 11x11 mini app 图标 + 9sp 灰字「小程序」
  Widget _miniApp() {
    return Container(
      width: 235,
      padding: const EdgeInsets.fromLTRB(9, 9, 9, 3),
      decoration: BoxDecoration(
        color: dshape(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 顶部行：app 图标 + app 名称 + 交易保障
          SizedBox(
            height: 18,
            child: Row(
              children: [
                if (msg.image != null)
                  ClipOval(
                    child: avatarImage(msg.image!,
                        width: 18, height: 18, fit: BoxFit.cover),
                  ),
                const SizedBox(width: 5),
                Text(msg.linkTitle ?? '',
                    style: TextStyle(
                        fontSize: 11,
                        color: dc(0xFF747474),
                        fontFamily: 'SourceHanSans')),
                const SizedBox(width: 5),
                Image.asset(RImg.iconWechatChatDetailPayTipBg,
                    width: 10, height: 11, fit: BoxFit.contain),
                const SizedBox(width: 18),
                const Text('交易保障',
                    style: TextStyle(
                        fontSize: 10,
                        color: Color(0xFF26C270),
                        fontFamily: 'SourceHanSans')),
              ],
            ),
          ),
          const SizedBox(height: 7),
          // 主标题
          Text(msg.text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: 15,
                  color: dc(0xFF000000),
                  fontFamily: 'SourceHanSans')),
          // 大图
          if (msg.linkImage != null) ...[
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: avatarImage(msg.linkImage!,
                  width: double.infinity,
                  height: 120,
                  fit: BoxFit.cover),
            ),
          ],
          // 分割线
          Container(
            height: 0.1,
            color: dc(0xFFE5E5E5),
            margin: const EdgeInsets.only(top: 6, bottom: 3),
          ),
          // 底部：mini app 图标 + 「小程序」
          Row(
            children: [
              Image.asset(RImg.iconWechatChatDetailMiniAppBg,
                  width: 11, height: 11, fit: BoxFit.contain),
              const SizedBox(width: 1),
              Text('小程序',
                  style: TextStyle(
                      fontSize: 9,
                      color: dc(0xFF747474),
                      fontFamily: 'SourceHanSans')),
            ],
          ),
          const SizedBox(height: 3),
        ],
      ),
    );
  }
}

/// 对标 22.apk jy0.bindAdaptiveImagePreview / computeWidthHeight：
/// 先用 3:4 占位，读到原图宽高后重设尺寸；Glide CenterCrop + RoundedCorners(10px)，
/// 外层背景 bg_wechat_image_border（10px 圆角 + 1px #D8D8D8 描边）。
class _AdaptiveChatImage extends StatefulWidget {
  const _AdaptiveChatImage({required this.src});

  final String src;

  @override
  State<_AdaptiveChatImage> createState() => _AdaptiveChatImageState();
}

class _AdaptiveChatImageState extends State<_AdaptiveChatImage> {
  ImageStream? _stream;
  ImageStreamListener? _listener;
  double? _width;
  double? _height;

  bool get _isAsset => widget.src.startsWith('assets/');

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _resolveStream();
  }

  @override
  void dispose() {
    if (_stream != null && _listener != null) {
      _stream!.removeListener(_listener!);
    }
    super.dispose();
  }

  /// 对标 jy0.g.run → readImageSourceSize(inJustDecodeBounds) 后重设尺寸
  void _resolveStream() {
    if (widget.src.isEmpty) return;
    final ImageProvider provider =
        _isAsset ? AssetImage(widget.src) : FileImage(File(widget.src));
    final stream = provider.resolve(createLocalImageConfiguration(context));
    if (_stream == stream) return;
    if (_stream != null && _listener != null) {
      _stream!.removeListener(_listener!);
    }
    _listener = ImageStreamListener((info, _) {
      if (!mounted) return;
      final iw = info.image.width.toDouble();
      final ih = info.image.height.toDouble();
      if (iw <= 0 || ih <= 0) return;
      final size = _computeWidthHeight(context, iw, ih);
      setState(() {
        _width = size.width;
        _height = size.height;
      });
    }, onError: (_, __) {});
    _stream = stream;
    stream.addListener(_listener!);
  }

  /// 逐行对标 defpackage.jy0.computeWidthHeight（i2=原图宽，i3=原图高，单位 px）
  static Size _computeWidthHeight(
      BuildContext context, double i2, double i3) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    double w;
    double h;
    if (i2 >= i3) {
      // 横图：宽 = 屏宽 0.5，高按比例
      w = screenWidth * 0.5;
      h = screenWidth * 0.5 * i3 / i2;
    } else {
      // 竖图：高 = 屏宽 0.5，宽按比例
      w = screenWidth * 0.5 * i2 / i3;
      h = screenWidth * 0.5;
    }
    // 宽不足屏宽 0.228 → 补到 0.228 并等比放大
    if (w < screenWidth * 0.228) {
      final k = screenWidth * 0.228 / w;
      w = screenWidth * 0.228;
      h = h * k;
    }
    // 高不超过屏宽 0.5
    if (h > screenWidth * 0.5) h = screenWidth * 0.5;
    return Size(w, h);
  }

  @override
  Widget build(BuildContext context) {
    // 未读到原图前用 computeWidthHeight(3, 4) 占位
    final size = (_width != null && _height != null)
        ? Size(_width!, _height!)
        : _computeWidthHeight(context, 3, 4);
    return Container(
      width: size.width,
      height: size.height,
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFD8D8D8), width: 0.33),
        borderRadius: BorderRadius.circular(3.33),
      ),
      clipBehavior: Clip.antiAlias,
      child: _isAsset
          ? Image.asset(widget.src, fit: BoxFit.cover)
          : Image.file(File(widget.src), fit: BoxFit.cover),
    );
  }
}
