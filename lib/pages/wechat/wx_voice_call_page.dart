import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../widgets/common/wx_edit_dialog.dart';
import '../../res/secure_assets.dart';

/// 微信「语音通话」页（对应 wei_act_voice_call.xml + VoiceCallActivity）
/// 返回 int 类型通话秒数（对标 setResult extra "time"）
class WxVoiceCallPage extends StatefulWidget {
  final String peerName;
  final String peerAvatar;
  const WxVoiceCallPage({
    super.key,
    this.peerName = '',
    this.peerAvatar = '',
  });

  @override
  State<WxVoiceCallPage> createState() => _WxVoiceCallPageState();
}

class _WxVoiceCallPageState extends State<WxVoiceCallPage> {
  int _voiceTime = 0;
  bool _speakerOff = false;
  bool _micOff = false;

  String get _timeText {
    final s = _voiceTime;
    if (s < 3600) {
      return '${(s ~/ 60).toString().padLeft(2, '0')}:${(s % 60).toString().padLeft(2, '0')}';
    }
    return '${s ~/ 3600}:${((s ~/ 60) % 60).toString().padLeft(2, '0')}:${(s % 60).toString().padLeft(2, '0')}';
  }

  Future<void> _pickSendTime() async {
    HapticFeedback.selectionClick();
    final v = await showWxEditTextDialog(
      context,
      title: '发送时间',
      hint: '请输入通话秒数',
      keyboardType: TextInputType.number,
    );
    if (v == null || v.trim().isEmpty || !mounted) return;
    final n = int.tryParse(v.trim());
    if (n == null) return;
    setState(() => _voiceTime = n);
  }

  void _hangUp() {
    Navigator.of(context).pop(_voiceTime);
  }

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: false,
      child: Scaffold(
        backgroundColor: const Color(0xFF1A1A1A),
        body: Stack(
          children: [
            Positioned(
              top: 40,
              left: 13,
              child: SecureImage.asset(RImg.iconShouxiao,
                  width: 22, height: 22, fit: BoxFit.contain),
            ),
            Positioned(
              top: 40,
              left: 0,
              right: 0,
              child: Center(
                child: Text(_timeText,
                    style: const TextStyle(
                        fontSize: 15,
                        color: Colors.white,
                        fontFamily: 'SourceHanSans')),
              ),
            ),
            Align(
              alignment: const Alignment(0, -0.4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: widget.peerAvatar.isEmpty
                        ? SecureImage.asset(RImg.iconWechatDefaultHeadImage,
                            width: 91, height: 91, fit: BoxFit.cover)
                        : avatarImage(widget.peerAvatar,
                            width: 91, height: 91),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 20),
                    child: Text(widget.peerName,
                        style: const TextStyle(
                            fontSize: 21,
                            color: Color(0xFFD7DCE3),
                            fontFamily: 'SourceHanSans')),
                  ),
                ],
              ),
            ),
            Align(
              alignment: const Alignment(0, 0.8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _btn(
                    _micOff ? RImg.icSilenceSelected : RImg.icSilenceSelected,
                    _micOff ? '麦克风已关' : '麦克风已开',
                    onTap: () => setState(() => _micOff = !_micOff),
                  ),
                  _btn(RImg.iconHangUp, '挂断', onTap: _hangUp, isHangUp: true),
                  _btn(
                    _speakerOff ? RImg.icMuteSelect : RImg.icMuteSelect,
                    _speakerOff ? '扬声器已关' : '扬声器已开',
                    onTap: () => setState(() => _speakerOff = !_speakerOff),
                  ),
                ],
              ),
            ),
            // 点击时长区域弹出「发送时间」对话框（原 T 按钮）
            Positioned(
              top: 36,
              left: 0,
              right: 0,
              height: 28,
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: _pickSendTime,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _btn(String icon, String label,
      {VoidCallback? onTap, bool isHangUp = false}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SecureImage.asset(icon,
              width: isHangUp ? 70 : 40,
              height: isHangUp ? 70 : 40,
              fit: BoxFit.contain),
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(label,
                style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFFD7DCE3),
                    fontFamily: 'SourceHanSans')),
          ),
        ],
      ),
    );
  }
}
