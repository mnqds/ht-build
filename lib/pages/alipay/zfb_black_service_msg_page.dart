import 'package:flutter/material.dart';

import '../../../res/app_transitions.dart';
import '../../../widgets/common/ui.dart';

/// 服务消息页（原版 zfb 消息盒子 → 服务消息 / 支付消息）
class ZfbBlackServiceMsgPage extends StatefulWidget {
  const ZfbBlackServiceMsgPage({super.key});

  @override
  State<ZfbBlackServiceMsgPage> createState() => _ZfbBlackServiceMsgPageState();
}

class _ZfbBlackServiceMsgPageState extends State<ZfbBlackServiceMsgPage> {
  int _tab = 0;
  bool _unsubscribed = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F4F4),
      body: Column(
        children: [
          const StatusBarSpacer(color: Colors.white),
          _header(),
          Expanded(
            child: _tab == 0 ? _serviceList() : _payList(),
          ),
        ],
      ),
    );
  }

  Widget _header() {
    return Container(
      height: 43,
      color: Colors.white,
      child: Row(
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.pop(context),
            child: const SizedBox(
              width: 46,
              height: 43,
              child: Center(
                  child: Icon(Icons.arrow_back_ios_new,
                      size: 18, color: Color(0xFF333333))),
            ),
          ),
          const SizedBox(width: 34),
          _tabItem('服务消息', 0),
          _tabItem('支付消息', 1),
          const Spacer(),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => showAppToast(context, '搜索'),
            child: const SizedBox(
              width: 37,
              height: 43,
              child: Center(
                  child: Icon(Icons.search,
                      size: 21, color: Color(0xFF333333))),
            ),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => showAppToast(context, '更多'),
            child: const SizedBox(
              width: 37,
              height: 43,
              child: Center(
                  child: Icon(Icons.menu,
                      size: 21, color: Color(0xFF333333))),
            ),
          ),
          const SizedBox(width: 2),
        ],
      ),
    );
  }

  Widget _tabItem(String text, int i) {
    final active = _tab == i;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _tab = i),
      child: SizedBox(
        width: 100,
        height: 43,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(text,
                style: TextStyle(
                    fontSize: 17,
                    color: active
                        ? const Color(0xFF1677FF)
                        : const Color(0xFF333333),
                    fontWeight:
                        active ? FontWeight.w500 : FontWeight.normal,
                    fontFamily: 'SourceHanSans')),
            const SizedBox(height: 3),
            Container(
              width: 68,
              height: 2,
              color: active ? const Color(0xFF1677FF) : Colors.transparent,
            ),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------ 服务消息

  Widget _serviceList() {
    return ListView(
      padding: const EdgeInsets.only(bottom: 16),
      children: [
        Container(
          height: 30,
          padding: const EdgeInsets.only(left: 24, top: 9),
          child: const Text('常看   |   需关注',
              style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF9A9A9A),
                  fontFamily: 'SourceHanSans')),
        ),
        _cardOne(),
        const SizedBox(height: 10),
        _cardServiceCenter(),
        const SizedBox(height: 10),
        _cardFortune(),
      ],
    );
  }

  Widget _cardWrap({required Widget child, EdgeInsets? padding}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      padding: padding ?? const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: child,
    );
  }

  /// 需关注 | 支付宝卡包
  Widget _cardOne() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFCE9E7), Color(0xFFFFFFFF)],
          stops: [0, 0.42],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: Row(
              children: [
                const Text('需关注',
                    style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFFE9564C),
                        fontFamily: 'SourceHanSans')),
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  width: 1,
                  height: 12,
                  color: const Color(0xFFE9564C),
                ),
                const Text('支付宝卡包',
                    style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFFE9564C),
                        fontFamily: 'SourceHanSans')),
                const Spacer(),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => showAppToast(context, '查看更多'),
                  child: const Row(
                    children: [
                      Text('查看更多',
                          style: TextStyle(
                              fontSize: 13,
                              color: Color(0xFF666666),
                              fontFamily: 'SourceHanSans')),
                      Icon(Icons.chevron_right,
                          size: 16, color: Color(0xFF999999)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 14, 12, 16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('你的红包待使用',
                          style: TextStyle(
                              fontSize: 17,
                              color: Color(0xFF222222),
                              fontWeight: FontWeight.w500,
                              fontFamily: 'SourceHanSans')),
                      const SizedBox(height: 8),
                      const Text('红包提醒    线下支付立减',
                          style: TextStyle(
                              fontSize: 13,
                              color: Color(0xFF999999),
                              fontFamily: 'SourceHanSans')),
                    ],
                  ),
                ),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => showAppToast(context, '查看详情'),
                  child: Container(
                    height: 32,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF6F6F6),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Text('查看详情',
                        style: TextStyle(
                            fontSize: 13,
                            color: Color(0xFF333333),
                            fontFamily: 'SourceHanSans')),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _cardHeader(String avatar, String name, String time,
      {bool imageAvatar = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipOval(
          child: imageAvatar
              ? Image.asset(avatar, width: 40, height: 40, fit: BoxFit.cover)
              : Container(
                  width: 40,
                  height: 40,
                  color: const Color(0xFF1677FF),
                  child: const Icon(Icons.sync,
                      size: 22, color: Colors.white),
                ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name,
                  style: const TextStyle(
                      fontSize: 16,
                      color: Color(0xFF222222),
                      fontFamily: 'SourceHanSans')),
              const SizedBox(height: 3),
              Text(time,
                  style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF999999),
                      fontFamily: 'SourceHanSans')),
            ],
          ),
        ),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => setState(() => _unsubscribed = true),
          child: Row(
            children: [
              const Text('退订',
                  style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF1677FF),
                      fontFamily: 'SourceHanSans')),
              const SizedBox(width: 10),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => showAppToast(context, '更多'),
                child: const Text('···',
                    style: TextStyle(
                        fontSize: 15,
                        height: 1.0,
                        color: Color(0xFF333333),
                        fontFamily: 'SourceHanSans')),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _cardServiceCenter() {
    return _cardWrap(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader('assets/img/icon_alipay_ant.jpg', '支付宝服务中心', '周五 22:49',
              imageAvatar: true),
          const SizedBox(height: 14),
          const Text('银行卡收款通知',
              style: TextStyle(
                  fontSize: 17,
                  color: Color(0xFF222222),
                  fontWeight: FontWeight.w500,
                  fontFamily: 'SourceHanSans')),
          const SizedBox(height: 12),
          const Text(
              '到账通知  **华通过支付宝向你的银行卡（尾号8888）转账50.00元已到账，如有疑问请咨询银行确认。',
              style: TextStyle(
                  fontSize: 14,
                  height: 1.8,
                  color: Color(0xFF666666),
                  fontFamily: 'SourceHanSans')),
          const SizedBox(height: 12),
          const Divider(height: 1, color: Color(0xFFEFEFEF)),
          const SizedBox(height: 12),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => showAppToast(context, '我也要转账'),
            child: const Row(
              children: [
                Text('我也要转账',
                    style: TextStyle(
                        fontSize: 15,
                        color: Color(0xFF333333),
                        fontFamily: 'SourceHanSans')),
                Spacer(),
                Icon(Icons.chevron_right, size: 18, color: Color(0xFFBBBBBB)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _cardFortune() {
    Widget col(String label, String value) => Expanded(
          child: Column(
            children: [
              Text(label,
                  style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF999999),
                      fontFamily: 'SourceHanSans')),
              const SizedBox(height: 6),
              Text(value,
                  style: const TextStyle(
                      fontSize: 17,
                      color: Color(0xFF222222),
                      fontFamily: 'SourceHanSans')),
            ],
          ),
        );
    return _cardWrap(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader('assets/img/zfb_service_wealth.png', '蚂蚁财富', '周五 22:16',
              imageAvatar: true),
          const SizedBox(height: 12),
          const Center(
            child: Text('昨日收益',
                style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF999999),
                    fontFamily: 'SourceHanSans')),
          ),
          const SizedBox(height: 4),
          const Center(
            child: Text('+266.66',
                style: TextStyle(
                    fontSize: 28,
                    color: Color(0xFF222222),
                    fontFamily: 'SourceHanSans')),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              col('灵活取用', '+100.00'),
              col('稳健理财', '+66.66'),
              col('进阶理财', '+100.00'),
            ],
          ),
          const SizedBox(height: 14),
          const Text('收益日期    2026-09-04 总资产收益已更新',
              style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF999999),
                  fontFamily: 'SourceHanSans')),
          const SizedBox(height: 8),
          Row(
            children: [
              const Expanded(
                child: Text('本次奖励',
                    style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF999999),
                        fontFamily: 'SourceHanSans')),
              ),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => showAppToast(context, '查看详情'),
                child: const Text('查看详情',
                    style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF1677FF),
                        fontFamily: 'SourceHanSans')),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Expanded(
                child: Text('本次奖励',
                    style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF999999),
                        fontFamily: 'SourceHanSans')),
              ),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => showAppToast(context, '去领取'),
                child: const Text('去领取',
                    style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF1677FF),
                        fontFamily: 'SourceHanSans')),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------ 支付消息

  Widget _payList() {
    return ListView(
      padding: const EdgeInsets.only(top: 10, bottom: 16),
      children: [
        _cardStats(),
        const SizedBox(height: 10),
        _cardMerchant(),
        const SizedBox(height: 10),
        _cardTransfer(),
      ],
    );
  }

  Widget _cardStats() {
    Widget stat(String num, String label) => Expanded(
          child: Column(
            children: [
              Text(num,
                  style: const TextStyle(
                      fontSize: 24,
                      color: Color(0xFF222222),
                      fontFamily: 'SourceHanSans')),
              const SizedBox(height: 6),
              Text(label,
                  style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF666666),
                      fontFamily: 'SourceHanSans')),
            ],
          ),
        );
    return _cardWrap(
      child: Column(
        children: [
          Row(
            children: [
              const Text('12月统计支出',
                  style: TextStyle(
                      fontSize: 15,
                      color: Color(0xFF222222),
                      fontFamily: 'SourceHanSans')),
              const Spacer(),
              const Text('本月支出 ...  较上月降低',
                  style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF999999),
                      fontFamily: 'SourceHanSans')),
              const Icon(Icons.chevron_right, size: 16, color: Color(0xFFBBBBBB)),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              stat('6', '大额消费'),
              stat('7', '自动扣款'),
              stat('8', '先用后付'),
              stat('9', '分期付款'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _cardMerchant() {
    return _cardWrap(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader('assets/img/zfb_msg_box_avatar.png', '支付宝商家服务',
              '周五 22:49',
              imageAvatar: true),
          const SizedBox(height: 16),
          const Text('收款金额',
              style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF999999),
                  fontFamily: 'SourceHanSans')),
          const SizedBox(height: 4),
          const Text('¥200.00',
              style: TextStyle(
                  fontSize: 32,
                  color: Color(0xFF222222),
                  fontFamily: 'SourceHanSans')),
          const SizedBox(height: 14),
          _kv('经营数据', '今日第1笔收入，共计¥200.00'),
          const SizedBox(height: 10),
          _kv('经营信息', '点击可查看今日收款情况'),
          const SizedBox(height: 10),
          _kv('备注', '支付宝收钱，安全有保障'),
          const SizedBox(height: 14),
          const Divider(height: 1, color: Color(0xFFEFEFEF)),
          const SizedBox(height: 10),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => showAppToast(context, '查看该笔收款详情'),
            child: const Row(
              children: [
                Text('查看该笔收款详情',
                    style: TextStyle(
                        fontSize: 15,
                        color: Color(0xFF333333),
                        fontFamily: 'SourceHanSans')),
                Spacer(),
                Icon(Icons.chevron_right, size: 18, color: Color(0xFFBBBBBB)),
              ],
            ),
          ),
          const SizedBox(height: 8),
          const Divider(height: 1, color: Color(0xFFEFEFEF)),
          const SizedBox(height: 10),
          Row(
            children: [
              const Expanded(
                child: Text('收款奖励',
                    style: TextStyle(
                        fontSize: 15,
                        color: Color(0xFF333333),
                        fontFamily: 'SourceHanSans')),
              ),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => showAppToast(context, '去领取0.5元话费券'),
                child: Container(
                  height: 30,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF3E6),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Row(
                    children: [
                      Text('去领取0.5元话费券',
                          style: TextStyle(
                              fontSize: 13,
                              color: Color(0xFFE9812E),
                              fontFamily: 'SourceHanSans')),
                      Icon(Icons.chevron_right, size: 16, color: Color(0xFFE9812E)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _kv(String k, String v) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 72,
            child: Text(k,
                style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF999999),
                    fontFamily: 'SourceHanSans')),
          ),
          Expanded(
            child: Text(v,
                style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF333333),
                    fontFamily: 'SourceHanSans')),
          ),
        ],
      );

  Widget _cardTransfer() {
    return _cardWrap(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Image.asset('assets/img/zfb_msg_avatar_transfer.png',
                  width: 40, height: 40),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text('转账',
                        style: TextStyle(
                            fontSize: 16,
                            color: Color(0xFF222222),
                            fontFamily: 'SourceHanSans')),
                    SizedBox(height: 3),
                    Text('周五 22:16',
                        style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF999999),
                            fontFamily: 'SourceHanSans')),
                  ],
                ),
              ),
              const Text('退订',
                  style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF1677FF),
                      fontFamily: 'SourceHanSans')),
              const SizedBox(width: 10),
              const Text('···',
                  style: TextStyle(
                      fontSize: 15,
                      height: 1.0,
                      color: Color(0xFF333333),
                      fontFamily: 'SourceHanSans')),
            ],
          ),
          const SizedBox(height: 18),
          const Center(
            child: Text('收到一笔转账',
                style: TextStyle(
                    fontSize: 13,
                    color: Color(0xFF999999),
                    fontFamily: 'SourceHanSans')),
          ),
          const SizedBox(height: 6),
          const Center(
            child: Text('¥66.66',
                style: TextStyle(
                    fontSize: 32,
                    color: Color(0xFF222222),
                    fontFamily: 'SourceHanSans')),
          ),
          const SizedBox(height: 20),
          Row(
            children: const [
              SizedBox(
                width: 72,
                child: Text('付款人',
                    style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF999999),
                        fontFamily: 'SourceHanSans')),
              ),
              Text('林小华  138******00',
                  style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFF333333),
                      fontFamily: 'SourceHanSans')),
            ],
          ),
        ],
      ),
    );
  }
}

/// 供其它页面跳转
Future<void> pushZfbBlackServiceMsg(BuildContext context) {
  return Navigator.of(context)
      .push(AppPageRoute(builder: (_) => const ZfbBlackServiceMsgPage()));
}
