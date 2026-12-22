import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../widgets/common/wx_edit_dialog.dart';
import '../../res/secure_assets.dart';

/// 微信「视频通话」页（对应 wei_act_video_call.xml + VideoCallActivity）
/// 返回 int 类型通话秒数（对标 setResult extra "time"）
class WxVideoCallPage extends StatefulWidget {
  final String peerName;
  final String peerAvatar;
  const WxVideoCallPage({
    super.key,
    this.peerName = '',
    this.peerAvatar = '',
  });

  @override
  State<WxVideoCallPage> createState() => _WxVideoCallPageState();
}

class _WxVideoCallPageState extends State<WxVideoCallPage> {
  int _videoTime = 0;
  bool _micOff = false;
  bool _speakerOff = false;
  bool _cameraOff = false;

  String get _timeText {
    final s = _videoTime;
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
    setState(() => _videoTime = n);
  }

  void _hangUp() {
    Navigator.of(context).pop(_videoTime);
  }

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: false,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            Positioned.fill(
              child: SecureImage.asset(RImg.iconVideoCallBg, fit: BoxFit.cover),
            ),
            Positioned(
              top: 40,
              left: 13,
              child: SecureImage.asset(RImg.icWechatVideocallTopBg,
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
            Positioned(
              top: 30,
              right: 10,
              child: Container(
                width: 100,
                height: 200,
                decoration: BoxDecoration(
                  color: const Color(0x33000000),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            Center(
              child: widget.peerAvatar.isEmpty
                  ? SecureImage.asset(RImg.iconPlusSign,
                      width: 100, height: 100, fit: BoxFit.contain)
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: avatarImage(widget.peerAvatar,
                          width: 100, height: 200, fit: BoxFit.cover),
                    ),
            ),
            // 点击顶部时长弹「发送时间」对话框（原 T 按钮）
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
            Positioned(
              left: 0,
              right: 0,
              bottom: 50,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _btn(
                          _micOff
                              ? RImg.icSilenceSelected
                              : RImg.icSilenceSelected,
                          _micOff ? '麦克风已关' : '麦克风已开',
                          onTap: () => setState(() => _micOff = !_micOff)),
                      _btn(
                          _speakerOff ? RImg.icMuteSelect : RImg.icMuteSelect,
                          _speakerOff ? '扬声器已关' : '扬声器已开',
                          onTap: () => setState(() => _speakerOff = !_speakerOff)),
                      _btn(
                          _cameraOff
                              ? RImg.icCameraVideocallSelectBg
                              : RImg.icCameraVideocallSelectBg,
                          _cameraOff ? '摄像头已关' : '摄像头已开',
                          onTap: () => setState(() => _cameraOff = !_cameraOff)),
                    ],
                  ),
                  const SizedBox(height: 38),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SecureImage.asset(RImg.icWechatVideocallLeftBg,
                          width: 26, height: 26, fit: BoxFit.contain),
                      const SizedBox(width: 30),
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: _hangUp,
                        child: SecureImage.asset(RImg.iconHangUp,
                            width: 70, height: 70, fit: BoxFit.contain),
                      ),
                      const SizedBox(width: 30),
                      SecureImage.asset(RImg.icWechatVideocallRightBg,
                          width: 25, height: 20, fit: BoxFit.contain),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _btn(String icon, String label, {VoidCallback? onTap}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SecureImage.asset(icon, width: 40, height: 40, fit: BoxFit.contain),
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
