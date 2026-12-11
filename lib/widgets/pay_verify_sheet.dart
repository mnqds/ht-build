import 'package:flutter/material.dart';
import 'package:local_auth/error_codes.dart' as auth_error;
import 'package:local_auth/local_auth.dart';

import '../data/pay_verify_store.dart';
import '../res/dark_colors.dart';
import '../res/app_transitions.dart';

/// 支付验证结果。
enum PayVerifyResult {
  /// 面容/指纹验证通过——调用方直接走「支付成功」后续逻辑。
  success,

  /// 调用方走原有模拟密码弹层（开关关闭、设备不支持、或用户主动选「使用密码」）。
  usePassword,

  /// 用户关闭弹层取消支付——调用方什么都不做。
  cancelled,
}

/// 转账/红包确认时的「面容验证」底部弹层。
///
/// 开关（PayVerifyStore.useFaceId）开启时：
/// 弹层出现即自动唤起系统 FaceID/指纹（真机系统框覆盖在弹层上方）；
/// 验证成功 → 打勾 0.6s → success；
/// 验证失败/被系统取消 → 弹层显示「重试面容」「使用密码」两个选择；
/// 点 X 关闭 → cancelled。
Future<PayVerifyResult> showPayFaceVerifySheet(
  BuildContext context, {
  required String money,
  required String title,
}) async {
  await PayVerifyStore.instance.ensureLoaded();
  if (!PayVerifyStore.instance.useFaceId) return PayVerifyResult.usePassword;
  if (!context.mounted) return PayVerifyResult.cancelled;
  final r = await showAppSheet<PayVerifyResult>(
    context: context,
    isDismissible: false,
    enableDrag: false,
    backgroundColor: dcCard,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
    ),
    builder: (_) => _PayFaceVerifySheet(money: money, title: title),
  );
  return r ?? PayVerifyResult.cancelled;
}

class _PayFaceVerifySheet extends StatefulWidget {
  final String money;
  final String title;
  const _PayFaceVerifySheet({required this.money, required this.title});

  @override
  State<_PayFaceVerifySheet> createState() => _PayFaceVerifySheetState();
}

enum _Phase { verifying, failed, success }

class _PayFaceVerifySheetState extends State<_PayFaceVerifySheet> {
  final _auth = LocalAuthentication();
  _Phase _phase = _Phase.verifying;
  String _failTip = '验证失败，请重试';
  bool _authInFlight = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _startAuth());
  }

  Future<void> _startAuth() async {
    if (_authInFlight) return;
    _authInFlight = true;
    try {
      final supported = await _auth.isDeviceSupported();
      if (!supported) {
        // 设备无任何生物识别/锁屏：回退原密码弹层
        if (mounted) Navigator.pop(context, PayVerifyResult.usePassword);
        return;
      }
      final ok = await _auth.authenticate(
        localizedReason: '请验证面容以完成支付',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: false, // 无生物识别时允许锁屏密码兜底
        ),
      );
      if (!mounted) return;
      if (ok) {
        setState(() => _phase = _Phase.success);
        await Future.delayed(const Duration(milliseconds: 600));
        if (mounted) Navigator.pop(context, PayVerifyResult.success);
      } else {
        setState(() {
          _phase = _Phase.failed;
          _failTip = '验证失败，请重试';
        });
      }
    } on Exception catch (e) {
      if (!mounted) return;
      final msg = e.toString();
      // 用户主动取消系统框：留在弹层让用户选择重试/密码
      setState(() {
        _phase = _Phase.failed;
        _failTip = msg.contains(auth_error.notAvailable)
            ? '设备未设置面容/指纹'
            : '已取消验证';
      });
    } finally {
      _authInFlight = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 顶栏：X 关闭 + 标题
          Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context, PayVerifyResult.cancelled),
                child: SizedBox(
                  width: 48,
                  height: 44,
                  child: Icon(Icons.close, size: 22, color: dc(0xFF333333)),
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(right: 48),
                child: Text('支付验证',
                    style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w500,
                        color: dc(0xFF111111),
                        fontFamily: 'SourceHanSans')),
              ),
              const Spacer(),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(widget.title,
                style: TextStyle(
                    fontSize: 15,
                    color: dc(0xFF888888),
                    fontFamily: 'SourceHanSans')),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text('¥${widget.money}',
                style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                    color: dc(0xFF111111),
                    fontFamily: 'SourceHanSans')),
          ),
          const SizedBox(height: 18),
          _phaseWidget(),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _phaseWidget() {
    switch (_phase) {
      case _Phase.verifying:
        return Column(
          children: [
            const SizedBox(
              width: 26,
              height: 26,
              child: CircularProgressIndicator(
                  strokeWidth: 2.4, color: Color(0xFF07C160)),
            ),
            const SizedBox(height: 12),
            Text('正在验证面容…',
                style: TextStyle(
                    fontSize: 15,
                    color: dc(0xFF666666),
                    fontFamily: 'SourceHanSans')),
            const SizedBox(height: 30),
          ],
        );
      case _Phase.success:
        return Column(
          children: [
            const Icon(Icons.check_circle, size: 44, color: Color(0xFF07C160)),
            const SizedBox(height: 8),
            Text('支付成功',
                style: TextStyle(
                    fontSize: 15,
                    color: dc(0xFF111111),
                    fontFamily: 'SourceHanSans')),
            const SizedBox(height: 30),
          ],
        );
      case _Phase.failed:
        return Column(
          children: [
            Text(_failTip,
                style: const TextStyle(
                    fontSize: 15,
                    color: Color(0xFFFA5151),
                    fontFamily: 'SourceHanSans')),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _btn('重试面容', () {
                  setState(() => _phase = _Phase.verifying);
                  _startAuth();
                }),
                const SizedBox(width: 14),
                _btn('使用密码',
                    () => Navigator.pop(context, PayVerifyResult.usePassword)),
              ],
            ),
            const SizedBox(height: 30),
          ],
        );
    }
  }

  Widget _btn(String text, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 120,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFF07C160), width: 1),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(text,
            style: const TextStyle(
                fontSize: 15,
                color: Color(0xFF07C160),
                fontFamily: 'SourceHanSans')),
      ),
    );
  }
}
