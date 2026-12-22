import 'package:flutter/material.dart';
import '../../models/chat.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import 'zfb_scale.dart';
import '../../res/secure_assets.dart';

/// 转账成功页（对标原版 Android 当前版本：
/// 蓝色渐变背景 + 回首页 + 转账成功 + 大金额 + 收款方/付款方式 +
/// 立即通知收款人卡片 + 两张优惠券 + 底部完成按钮）
class ZfbTransMoneySuccessPage extends StatelessWidget {
  const ZfbTransMoneySuccessPage({
    super.key,
    required this.receive,
    required this.amount,
  });

  /// 收款方（原 receiveInfo）
  final Contact receive;

  /// 转账金额（元）
  final String amount;

  String get _moneyText {
    final v = double.tryParse(amount) ?? 0;
    return v.toStringAsFixed(2);
  }

  /// 真实姓名脱敏：除最后一个字外全部为 *（原版：TestBZ(**思)）
  static String _maskRealName(String real) {
    if (real.isEmpty) return '';
    if (real.length == 1) return real;
    return '${'*' * (real.length - 1)}${real.substring(real.length - 1)}';
  }

  /// 展示名：备注优先 + 半角括号脱敏真实姓名
  String get _displayName {
    final n = receive.displayName;
    final real = (receive.realName ?? '').trim();
    if (real.isEmpty) return '$n($n)';
    return '$n(${_maskRealName(real)})';
  }

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: false,
      child: ZfbScale(
        child: Scaffold(
          backgroundColor: const Color(0xFF1677FF),
          body: Stack(
            children: [
              // 全屏蓝色渐变（采样自原版：顶部 #1677FF → 底部 #F4F4F4）
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0xFF1677FF),
                        Color(0xFF1E78FE),
                        Color(0xFF4A90FE),
                        Color(0xFF6AA3FE),
                        Color(0xFFAECCFD),
                        Color(0xFFDAE6FA),
                        Color(0xFFEEF1F7),
                        Color(0xFFF4F4F4),
                      ],
                      stops: [0, 0.12, 0.34, 0.45, 0.64, 0.77, 0.9, 1],
                    ),
                  ),
                ),
              ),
              SafeArea(
                top: false,
                bottom: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                        height: MediaQuery.paddingOf(context).top > 0
                            ? MediaQuery.paddingOf(context).top
                            : 24),
                    // 回首页
                    SizedBox(
                      height: 20,
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: Padding(
                          padding: const EdgeInsets.only(right: 14),
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => Navigator.of(context)
                                .popUntil((r) => r.isFirst),
                            child: const Text('回首页',
                                style: TextStyle(
                                    fontSize: 16.5,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                    fontFamily: 'SourceHanSans')),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    // 标题：对勾圈 + 转账成功
                    SizedBox(
                      height: 20,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 15,
                            height: 15,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border:
                                  Border.all(color: Colors.white, width: 1.4),
                            ),
                            child: const Icon(Icons.check,
                                size: 10, color: Colors.white),
                          ),
                          const SizedBox(width: 5),
                          const Text('转账成功',
                              style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                  fontFamily: 'SourceHanSans')),
                        ],
                      ),
                    ),
                    // 金额
                    Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: SizedBox(
                        height: 42,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text('¥',
                                  style: const TextStyle(
                                      fontSize: 27,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                      height: 1.0,
                                      fontFamily: 'AlipayNumber')),
                            ),
                            const SizedBox(width: 2),
                            Text(_moneyText,
                                style: const TextStyle(
                                    fontSize: 44,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                    height: 1.0,
                                    fontFamily: 'AlipayNumber')),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    // 收款方 / 付款方式
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.7),
                      child: Row(
                        children: [
                          const Text('收款方',
                              style: TextStyle(
                                  fontSize: 16,
                                  color: Color(0xE6FFFFFF),
                                  fontFamily: 'SourceHanSans')),
                          const Spacer(),
                          Text(_displayName,
                              style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                  fontFamily: 'SourceHanSans')),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.7),
                      child: Row(
                        children: const [
                          Text('付款方式',
                              style: TextStyle(
                                  fontSize: 16,
                                  color: Color(0xE6FFFFFF),
                                  fontFamily: 'SourceHanSans')),
                          Spacer(),
                          Text('账户余额',
                              style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                  fontFamily: 'SourceHanSans')),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12.3),
                    // 立即通知收款人卡片
                    _notifyCard(context),
                    const SizedBox(height: 8.3),
                    _couponCard(
                      context,
                      icon: Icons.eco,
                      iconColor: const Color(0xFF58C46A),
                      tag: '植物乐园趣味联盟',
                      limit: '满4元可用',
                      yuan: '2元',
                    ),
                    const SizedBox(height: 8.3),
                    _zqbCard(context),
                    const SizedBox(height: 8.3),
                    _couponCard(
                      context,
                      icon: Icons.flight_takeoff,
                      iconColor: const Color(0xFF3F8CFF),
                      tag: '飞行特价机票',
                      limit: '满0.1元可用',
                      yuan: '6元',
                    ),
                    const Spacer(),
                    // 完成
                    Center(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          width: 166.7,
                          height: 35.3,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.35),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                                color: const Color(0xFF1677FF), width: 1),
                          ),
                          child: const Text('完成',
                              style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF1677FF),
                                  fontFamily: 'SourceHanSans')),
                        ),
                      ),
                    ),
                    const SizedBox(height: 54),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _notifyCard(BuildContext context) {
    return Container(
      height: 116,
      margin: const EdgeInsets.symmetric(horizontal: 12.7),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 41,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  const Text('立即通知收款人',
                      style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF111111),
                          fontFamily: 'SourceHanSans')),
                  const Spacer(),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => showAppToast(context, '已预约转账提醒'),
                    child: Row(
                      children: [
                        const Text('预约转账',
                            style: TextStyle(
                                fontSize: 15,
                                color: Color(0xFF999999),
                                fontFamily: 'SourceHanSans')),
                        const SizedBox(width: 2),
                        SecureImage.asset(RImg.iconArrawRight,
                            width: 6,
                            height: 10,
                            fit: BoxFit.contain,
                            color: const Color(0xFFBBBBBB),
                            colorBlendMode: BlendMode.srcIn),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Container(
              margin: const EdgeInsets.fromLTRB(9.3, 0, 9.3, 6),
              padding: const EdgeInsets.symmetric(horizontal: 8.7),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFEDF4FC), Color(0xFFF5F8FD)],
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: avatarImage(receive.avatar,
                        width: 51, height: 51, fit: BoxFit.cover),
                  ),
                  const SizedBox(width: 8.7),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(_displayName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFF111111),
                                      fontFamily: 'SourceHanSans')),
                            ),
                            const SizedBox(width: 6),
                            const Text('备注',
                                style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFF1677FF),
                                    fontFamily: 'SourceHanSans')),
                          ],
                        ),
                        const SizedBox(height: 4),
                        const Text('信息准确，对账无忧',
                            style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFF999999),
                                fontFamily: 'SourceHanSans')),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => showAppToast(context, '已通知收款人'),
                    child: Container(
                      width: 61.7,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1677FF),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Text('通知TA',
                          style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                              fontFamily: 'SourceHanSans')),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 中间卡片：周期宝银行托管（原版转账成功页第二张卡）
  Widget _zqbCard(BuildContext context) {
    return Container(
      height: 70,
      margin: const EdgeInsets.symmetric(horizontal: 12.7),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: Color(0xFFFF8A00),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.savings, size: 20, color: Colors.white),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('周期宝银行托管',
                    style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF222222),
                        fontFamily: 'SourceHanSans')),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 4, vertical: 1.5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFE9E2),
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: const Text('周期宝',
                          style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFFFF6A3D),
                              fontFamily: 'SourceHanSans')),
                    ),
                    const SizedBox(width: 6),
                    const Text('五年定投记录可查',
                        style: TextStyle(
                            fontSize: 12.5,
                            color: Color(0xFF999999),
                            fontFamily: 'SourceHanSans')),
                  ],
                ),
              ],
            ),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => showAppToast(context, '周期宝银行托管'),
            child: Container(
              width: 57,
              height: 25,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFFFA2C2C),
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Text('去看看',
                  style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      fontFamily: 'SourceHanSans')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _couponCard(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String tag,
    required String limit,
    required String yuan,
  }) {
    return Container(
      height: 70,
      margin: const EdgeInsets.symmetric(horizontal: 12.7),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFFFFFDFC), Color(0xFFFFF1ED)],
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 19, color: iconColor),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('全场券',
                    style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF222222),
                        fontFamily: 'SourceHanSans')),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 4, vertical: 1.5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFE9E2),
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: Text(tag,
                          style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFFFF6A3D),
                              fontFamily: 'SourceHanSans')),
                    ),
                    const SizedBox(width: 6),
                    Text(limit,
                        style: const TextStyle(
                            fontSize: 12.5,
                            color: Color(0xFF999999),
                            fontFamily: 'SourceHanSans')),
                  ],
                ),
              ],
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(yuan,
                  style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFFF3B30),
                      height: 1.0,
                      fontFamily: 'SourceHanSans')),
              const SizedBox(height: 5),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => showAppToast(context, '已领取优惠券'),
                child: Container(
                  width: 57,
                  height: 25,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFA2C2C),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Text('免费领',
                      style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                          fontFamily: 'SourceHanSans')),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
