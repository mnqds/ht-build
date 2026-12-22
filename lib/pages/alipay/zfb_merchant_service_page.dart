import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/zfb_theme_store.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import 'zfb_merchant_balance_page.dart';
import 'zfb_receipt_records_page.dart';
import 'zfb_scale.dart';
import '../../res/secure_assets.dart';

/// 商家服务（原版 星图自媒体 · 商家收款首页，ali-receipts 资源）
/// 实测：顶部渐变背景 + 固定头部 78dp + 蓝色收款卡 + 积分/工具/服务/助手/全部服务列表
class ZfbMerchantServicePage extends StatefulWidget {
  const ZfbMerchantServicePage({super.key});

  @override
  State<ZfbMerchantServicePage> createState() => _ZfbMerchantServicePageState();
}

class _ZfbMerchantServicePageState extends State<ZfbMerchantServicePage> {
  static const Color _blue = Color(0xFF1677FF);
  static const Color _text = Color(0xFF222222);
  static const Color _hint = Color(0xFF999999);
  static const String _font = 'SourceHanSans';

  /// 门店面板折叠状态（原版：点「经营分析」或箭头切换）
  bool _collapsed = true;

  final _s = ZfbThemeStore.instance;

  @override
  void initState() {
    super.initState();
    _s.addListener(_onStore);
  }

  @override
  void dispose() {
    _s.removeListener(_onStore);
    super.dispose();
  }

  void _onStore() {
    if (mounted) setState(() {});
  }

  String _fmt(int fen) => (fen / 100).toStringAsFixed(2);

  Future<void> _editText({
    required String title,
    required String initial,
    required ValueChanged<String> onSure,
  }) async {
    final result = await _editDialog(title: title, initial: initial);
    if (result != null && result.isNotEmpty) onSure(result);
  }

  Future<void> _editNumber({
    required String title,
    required String initial,
    bool decimal = false,
    required ValueChanged<int> onSure,
  }) async {
    final result = await _editDialog(
        title: title, initial: initial, decimal: decimal);
    if (result == null || result.isEmpty) return;
    if (decimal) {
      final v = double.tryParse(result);
      if (v != null && v >= 0) onSure((v * 100).round());
    } else {
      final v = int.tryParse(result);
      if (v != null && v >= 0) onSure(v);
    }
  }

  Future<String?> _editDialog({
    required String title,
    required String initial,
    bool decimal = false,
  }) async {
    final ctrl = TextEditingController(text: initial);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) {
        final w = MediaQuery.sizeOf(ctx).width;
        return Dialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          insetPadding: EdgeInsets.symmetric(horizontal: 120 * w / 1080),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22 * w / 1080)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: 44 * w / 1080),
              Text(title,
                  style: TextStyle(
                      fontSize: 36 * w / 1080,
                      height: 1.2,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF302D2B),
                      fontFamily: _font)),
              SizedBox(height: 30 * w / 1080),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 44 * w / 1080),
                child: Container(
                  height: 78 * w / 1080,
                  padding: EdgeInsets.symmetric(horizontal: 16 * w / 1080),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7F7F7),
                    borderRadius: BorderRadius.circular(12 * w / 1080),
                  ),
                  child: TextField(
                    controller: ctrl,
                    autofocus: true,
                    onTap: () => ctrl.selection = TextSelection(
                        baseOffset: 0, extentOffset: ctrl.text.length),
                    keyboardType: decimal
                        ? const TextInputType.numberWithOptions(decimal: true)
                        : (title.contains('名称') ||
                                title.contains('时间') ||
                                title.contains('文案')
                            ? TextInputType.text
                            : TextInputType.number),
                    style: TextStyle(
                        fontSize: 34 * w / 1080,
                        color: const Color(0xFF373230),
                        fontFamily: _font),
                    decoration: const InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 26 * w / 1080),
              Container(height: 1, color: const Color(0xFFF0EFEE)),
              SizedBox(
                height: 86 * w / 1080,
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => Navigator.pop(ctx),
                        child: Center(
                          child: Text('取消',
                              style: TextStyle(
                                  fontSize: 32 * w / 1080,
                                  color: const Color(0xFF8C8682),
                                  fontFamily: _font)),
                        ),
                      ),
                    ),
                    Container(
                        width: 1,
                        height: 40 * w / 1080,
                        color: const Color(0xFFF0EFEE)),
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => Navigator.pop(ctx, ctrl.text.trim()),
                        child: Center(
                          child: Text('确定',
                              style: TextStyle(
                                  fontSize: 32 * w / 1080,
                                  fontWeight: FontWeight.w600,
                                  color: _blue,
                                  fontFamily: _font)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
    // 等对话框退出动画结束、TextField 解除监听后再释放 controller。
    Future.delayed(const Duration(milliseconds: 400), ctrl.dispose);
    return result;
  }

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: ZfbScale(
        child: Scaffold(
          backgroundColor: const Color(0xFFEFF3F6),
          body: Stack(
            children: [
              // 背景：竖向渐变 #C8DFFB → #EFF3F6
              Positioned.fill(
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFC8DFFB), Color(0xFFEFF3F6)],
                    ),
                  ),
                ),
              ),
              Column(
                children: [
                  SizedBox(height: MediaQuery.paddingOf(context).top),
                  _header(context),
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const ClampingScrollPhysics(),
                      child: Column(
                        children: [
                          _blueCard(),
                          const SizedBox(height: 8),
                          _pointsCard(),
                          const SizedBox(height: 8),
                          _toolsCard(),
                          const SizedBox(height: 8),
                          _serviceCard(),
                          const SizedBox(height: 16.4),
                          _tabs(),
                          const SizedBox(height: 18.4),
                          _listCard('收钱管理', const [
                            _RowData(RImg.receiptsListQr, '收钱码', '双码收款工具更方便'),
                            _RowData(RImg.receiptsListTouch, '碰一下收款', '便捷收款赚激励'),
                            _RowData(RImg.receiptsListOrders, '经营收款单', null),
                            _RowData(RImg.receiptsListScan, '扫码收钱', null),
                            _RowData(RImg.receiptsListHuabei, '花呗收钱', null),
                          ]),
                          const SizedBox(height: 8),
                          _listCard('顾客营销', const [
                            _RowData(RImg.receiptsListMember, '会员卡', '宣传海报待领取'),
                            _RowData(
                                RImg.receiptsListOrderAssistant, '点单助手', '店铺下单必备'),
                            _RowData(RImg.receiptsListRecharge, '充值卡', null),
                            _RowData(RImg.receiptsListGift, '满就送', null),
                            _RowData(RImg.receiptsListCart, '付款顺手买', null),
                          ]),
                          const SizedBox(height: 36),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ───────────────────────── 头部 ─────────────────────────
  Widget _header(BuildContext context) {
    return SizedBox(
      height: 54,
      child: Stack(
        children: [
          // 返回：点击区 0..88，箭头 10×15.7 位于 left 15.7 / top 12
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 88,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.maybePop(context),
              child: Padding(
                padding: const EdgeInsets.only(left: 18, top: 10.4),
                child: Align(
                  alignment: Alignment.topLeft,
                  child: CustomPaint(
                    size: const Size(10.7, 20.3),
                    painter: _ChevronPainter(
                        color: _text, stroke: 1.7, left: true),
                  ),
                ),
              ),
            ),
          ),
          // 头像 24 + 红点
          Positioned(
            left: 106.5,
            top: 7.2,
            child: SizedBox(
              width: 32,
              height: 32,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: 0,
                    top: 0,
                    child: SecureImage.asset(RImg.receiptsAvatarEmpty,
                        width: 24.3, height: 24.3, fit: BoxFit.contain),
                  ),
                  Positioned(
                    left: 21.5,
                    top: 0.5,
                    child: Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFF3B30),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // 标题（可点击修改商家账号名）
          Positioned(
            left: 139,
            top: 9,
            height: 24,
            width: 96,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _editText(
                title: '修改商家名称',
                initial: _s.blackMerchantAccountName,
                onSure: (v) => _s.setMerchant(accountName: v),
              ),
              child: Text(_s.blackMerchantAccountName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 18,
                      height: 1.3,
                      fontWeight: FontWeight.w600,
                      color: _text,
                      fontFamily: _font)),
            ),
          ),
          // 编辑笔
          Positioned(
            left: 237.7,
            top: 6,
            width: 28,
            height: 32,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _editText(
                title: '修改商家名称',
                initial: _s.blackMerchantAccountName,
                onSure: (v) => _s.setMerchant(accountName: v),
              ),
              child: Padding(
                padding: const EdgeInsets.only(top: 6.5),
                child: SecureImage.asset(RImg.receiptsEditPen,
                    width: 18.7, height: 19.3, fit: BoxFit.contain),
              ),
            ),
          ),
          // 扫码
          Positioned(
            left: 285.7,
            top: 9.3,
            child: SecureImage.asset(RImg.receiptsScan,
                width: 22.7, height: 22.7, fit: BoxFit.contain),
          ),
          // 设置
          Positioned(
            left: 320.3,
            top: 8,
            child: SecureImage.asset(RImg.receiptsGear,
                width: 25.3, height: 25.3, fit: BoxFit.contain),
          ),
          // 未完善信息行（可点击修改提示文案）
          Positioned(
            left: 72.4,
            top: 32,
            height: 18,
            child: Row(
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _editText(
                    title: '修改提示文案',
                    initial: _s.blackMerchantInfoTip,
                    onSure: (v) => _s.setMerchant(infoTip: v),
                  ),
                  child: Text(_s.blackMerchantInfoTip,
                      style: const TextStyle(
                          fontSize: 12.4,
                          height: 1.2,
                          color: _blue,
                          fontFamily: _font)),
                ),
                const SizedBox(width: 0.7),
                Container(
                  width: 5.3,
                  height: 5.3,
                  decoration: const BoxDecoration(
                      color: Color(0xFFFF3B30), shape: BoxShape.circle),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ───────────────────────── 蓝色收款卡 ─────────────────────────
  Widget _blueCard() {
    return Container(
      margin: const EdgeInsets.fromLTRB(8, 8, 8, 0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFA9D6FD), width: 0.7),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2457E6), Color(0xFF1C3ADA)],
        ),
      ),
      clipBehavior: Clip.hardEdge,
      child: Column(
        children: [
          SizedBox(
            height: _collapsed ? 146 : 272.7,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // 活动中心（越过卡片上沿 8dp）
                Positioned(
                  top: -11.4,
                  right: -3,
                  width: 134.7,
                  height: 42.7,
                  child: SecureImage.asset(RImg.receiptsActivityTab,
                      fit: BoxFit.fill),
                ),
                // 今日收款 + 徽章 + 喇叭
                Positioned(
                  left: 19,
                  top: 13,
                  height: 22,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Text('今日收款',
                          style: TextStyle(
                              fontSize: 14.5,
                              height: 1.1,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                              fontFamily: _font)),
                      const SizedBox(width: 9),
                      _vipPill(),
                      const SizedBox(width: 9),
                      _speaker(),
                    ],
                  ),
                ),
                // 金额
                Positioned(
                  left: 18.3,
                  top: 39.5,
                  height: 48,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _editNumber(
                          title: '修改今日收款金额',
                          initial: _fmt(_s.blackMerchantTodayFen),
                          decimal: true,
                          onSure: (v) => _s.setMerchant(todayFen: v),
                        ),
                        child: Text(_fmt(_s.blackMerchantTodayFen),
                            style: const TextStyle(
                                fontSize: 37,
                                height: 1.0,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                fontFamily: 'WeChatSans')),
                      ),
                      const SizedBox(width: 12),
                      const Padding(
                        padding: EdgeInsets.only(bottom: 6),
                        child: Text('元',
                            style: TextStyle(
                                fontSize: 14,
                                height: 1.0,
                                color: Colors.white,
                                fontFamily: _font)),
                      ),
                      const SizedBox(width: 6),
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _editNumber(
                          title: '修改今日收款笔数',
                          initial: '${_s.blackMerchantTodayCount}',
                          onSure: (v) => _s.setMerchant(todayCount: v),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            children: [
                              Text('共${_s.blackMerchantTodayCount}笔',
                                  style: const TextStyle(
                                      fontSize: 12.2,
                                      height: 1.0,
                                      color: Color(0xCCFFFFFF),
                                      fontFamily: _font)),
                              const SizedBox(width: 7),
                              const CustomPaint(
                                size: Size(7, 10),
                                painter: _ChevronPainter(
                                    color: Color(0xCCFFFFFF), stroke: 1.1),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // 三列
                Positioned(
                  left: 1,
                  right: 1,
                  top: 92,
                  height: 36,
                  child: Row(
                    children: [
                      _blueCol('收款记录',
                          onTap: () => Navigator.of(context).push(
                              ZfbSlideRoute(
                                  builder: (_) => const ZfbReceiptRecordsPage()))),
                      _blueDivider(),
                      _blueCol('经营分析',
                          onTap: () =>
                              setState(() => _collapsed = !_collapsed)),
                      _blueDivider(),
                      _blueCol('我的余额',
                          onTap: () => Navigator.of(context).push(
                              ZfbSlideRoute(
                                  builder: (_) => const ZfbMerchantBalancePage()))),
                    ],
                  ),
                ),
                // 收起/展开箭头
                Positioned(
                  left: 0,
                  right: 0,
                  top: _collapsed ? 131 : 128,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => setState(() => _collapsed = !_collapsed),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Center(
                        child: Transform.rotate(
                          angle: _collapsed ? 3.1415926 : 0,
                          child: SecureImage.asset(RImg.receiptsChevronUp,
                              width: 13, height: 9, fit: BoxFit.contain),
                        ),
                      ),
                    ),
                  ),
                ),
                // 门店面板
                if (!_collapsed)
                  Positioned(
                    left: 13.3,
                    right: 13.3,
                    top: 145.7,
                    height: 111.6,
                    child: _storePanel(),
                  ),
              ],
            ),
          ),
          // 升级碰一下收款
          Container(
            height: 45,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [Color(0xFFCDE9FB), Color(0xFFC1E6FB)],
              ),
            ),
            padding: const EdgeInsets.only(left: 13.7, right: 13),
            child: Row(
              children: [
                const Text('升级碰一下收款，',
                    style: TextStyle(
                        fontSize: 14.5,
                        height: 1.2,
                        fontWeight: FontWeight.w600,
                        color: _text,
                        fontFamily: _font)),
                const Text('支持扫微信',
                    style: TextStyle(
                        fontSize: 14.5,
                        height: 1.2,
                        fontWeight: FontWeight.w600,
                        color: _blue,
                        fontFamily: _font)),
                const Spacer(),
                Container(
                  height: 36,
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Text('去升级',
                      style: TextStyle(
                          fontSize: 15,
                          height: 1.2,
                          fontWeight: FontWeight.w600,
                          color: _blue,
                          fontFamily: _font)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _vipPill() {
    return Container(
      height: 20.7,
      padding: const EdgeInsets.symmetric(horizontal: 3.5),
      decoration: BoxDecoration(
        color: const Color(0x1AFFFFFF),
        borderRadius: BorderRadius.circular(10.4),
        border: Border.all(color: const Color(0x40FFFFFF), width: 0.6),
      ),
      child: Row(
        children: [
          SecureImage.asset(RImg.receiptsShieldBadge,
              width: 11, height: 12.5, fit: BoxFit.contain),
          const SizedBox(width: 2.7),
          const Text('尊享保障中',
              style: TextStyle(
                  fontSize: 12.1,
                  height: 1.1,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFF9E1B6),
                  fontFamily: _font)),
        ],
      ),
    );
  }

  Widget _speaker() {
    return Container(
      width: 16,
      height: 16,
      decoration: const BoxDecoration(
          color: Color(0x1FFFFFFF), shape: BoxShape.circle),
      alignment: Alignment.center,
      child: SecureImage.asset(RImg.receiptsSpeaker,
          width: 13, height: 11, fit: BoxFit.contain),
    );
  }

  Widget _blueCol(String text, {VoidCallback? onTap}) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Center(
          child: Text(text,
              style: const TextStyle(
                  fontSize: 15,
                  height: 1.1,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                  fontFamily: _font)),
        ),
      ),
    );
  }

  Widget _blueDivider() {
    return Container(width: 0.6, height: 8, color: const Color(0x40FFFFFF));
  }

  Widget _storePanel() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFF355FE4), Color(0xFF3350DC)],
        ),
      ),
      padding: const EdgeInsets.fromLTRB(8.7, 12.3, 9.4, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 小牛 主店 >
          Row(
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _editText(
                  title: '修改门店名称',
                  initial: _s.blackMerchantName,
                  onSure: (v) => _s.setMerchant(name: v),
                ),
                child: Text(_s.blackMerchantName,
                    style: const TextStyle(
                        fontSize: 16.5,
                        height: 1.2,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        fontFamily: _font)),
              ),
              const SizedBox(width: 9.3),
              Container(
                height: 22,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFF5679E8),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text('主店',
                    style: TextStyle(
                        fontSize: 12.3,
                        height: 1.1,
                        color: Colors.white,
                        fontFamily: _font)),
              ),
              const SizedBox(width: 4),
              const CustomPaint(
                size: Size(6, 9),
                painter: _ChevronPainter(color: Color(0xCCFFFFFF), stroke: 1),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // 收款金额 / 收款笔数
          Row(
            children: [
              SizedBox(
                width: 191,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text('收款金额(元)',
                        style: TextStyle(
                            fontSize: 14.5,
                            height: 1.0,
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                            fontFamily: _font)),
                    const SizedBox(width: 6),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _editNumber(
                        title: '修改门店收款金额',
                        initial: _fmt(_s.blackMerchantStoreFen),
                        decimal: true,
                        onSure: (v) => _s.setMerchant(storeFen: v),
                      ),
                      child: Text(_fmt(_s.blackMerchantStoreFen),
                          style: const TextStyle(
                              fontSize: 18,
                              height: 1.0,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                              fontFamily: _font)),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text('收款笔数',
                        style: TextStyle(
                            fontSize: 14.5,
                            height: 1.0,
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                            fontFamily: _font)),
                    const SizedBox(width: 6),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _editNumber(
                        title: '修改门店收款笔数',
                        initial: '${_s.blackMerchantStoreCount}',
                        onSure: (v) => _s.setMerchant(storeCount: v),
                      ),
                      child: Text('${_s.blackMerchantStoreCount}',
                          style: const TextStyle(
                              fontSize: 18,
                              height: 1.0,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                              fontFamily: _font)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Spacer(),
          // 添加新门店
          Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Text('+',
                    style: TextStyle(
                        fontSize: 18,
                        height: 1.0,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        fontFamily: _font)),
                SizedBox(width: 6),
                Text('添加新门店',
                    style: TextStyle(
                        fontSize: 14.3,
                        height: 1.0,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        fontFamily: _font)),
              ],
            ),
          ),
          const SizedBox(height: 2.3),
        ],
      ),
    );
  }

  // ───────────────────────── 商家积分 ─────────────────────────
  // ───────────────────────── 商家积分 ─────────────────────────
  Widget _pointsCard() {
    return _card(
      height: 111.3,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12.6, 12.7, 0),
            child: Row(
              children: [
                const Text('商家积分',
                    style: TextStyle(
                        fontSize: 15.5,
                        height: 1.2,
                        fontWeight: FontWeight.w600,
                        color: _text,
                        fontFamily: _font)),
                const SizedBox(width: 4),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _editNumber(
                    title: '修改商家积分',
                    initial: '${_s.blackMerchantPoints}',
                    onSure: (v) => _s.setMerchant(points: v),
                  ),
                  child: Text('${_s.blackMerchantPoints}',
                      style: const TextStyle(
                          fontSize: 17,
                          height: 1.1,
                          fontWeight: FontWeight.w600,
                          color: _blue,
                          fontFamily: _font)),
                ),
                const Spacer(),
                const Text('可兑换收款免费额度',
                    style: TextStyle(
                        fontSize: 13.5,
                        height: 1.2,
                        color: _hint,
                        fontFamily: _font)),
                const SizedBox(width: 17.5),
                Container(
                  width: 6.7,
                  height: 6.7,
                  decoration: const BoxDecoration(
                      color: Color(0xFFFF3B30), shape: BoxShape.circle),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 20, right: 8, top: 11),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _pointItem(RImg.receiptsCoin30, '收钱积分'),
                const SizedBox(width: 16.5),
                _pointItem(RImg.receiptsCoin1, '今日签到'),
                const SizedBox(width: 16.5),
                _pointItem(RImg.receiptsCoinGift, '收钱1笔'),
                const Spacer(),
                Container(
                  margin: const EdgeInsets.only(top: 9.3),
                  height: 28,
                  padding: const EdgeInsets.symmetric(horizontal: 11.75),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _blue, width: 1.3),
                  ),
                  child: const Text('一键领取',
                      style: TextStyle(
                          fontSize: 15,
                          height: 1.1,
                          fontWeight: FontWeight.w600,
                          color: _blue,
                          fontFamily: _font)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _pointItem(String icon, String label) {
    return Column(
      children: [
        SecureImage.asset(icon, width: 40, height: 40, fit: BoxFit.contain),
        const SizedBox(height: 0),
        Text(label,
            style: const TextStyle(
                fontSize: 11.8,
                height: 1.1,
                fontWeight: FontWeight.w600,
                color: _hint,
                fontFamily: _font)),
      ],
    );
  }

  // ───────────────────────── 我的收钱工具 ─────────────────────────
  Widget _toolsCard() {
    return _card(
      height: 54,
      child: Padding(
        padding: const EdgeInsets.only(top: 2.6, left: 12, right: 12),
        child: Row(
          children: [
            const Text('我的收钱工具',
                style: TextStyle(
                    fontSize: 15.5,
                    height: 1.2,
                    fontWeight: FontWeight.w600,
                    color: _text,
                    fontFamily: _font)),
            const Spacer(),
            const Text('收钱二维码',
                style: TextStyle(
                    fontSize: 14, height: 1.2, color: _hint, fontFamily: _font)),
            const SizedBox(width: 3),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _editNumber(
                title: '修改收钱二维码数量',
                initial: '${_s.blackMerchantToolCount}',
                onSure: (v) => _s.setMerchant(toolCount: v),
              ),
              child: Text('${_s.blackMerchantToolCount}个',
                  style: const TextStyle(
                      fontSize: 14,
                      height: 1.2,
                      color: _blue,
                      fontFamily: _font)),
            ),
            const SizedBox(width: 7),
            Container(width: 0.6, height: 13, color: const Color(0xFFE5E5E5)),
            const SizedBox(width: 8),
            const Text('管理',
                style: TextStyle(
                    fontSize: 14, height: 1.2, color: _text, fontFamily: _font)),
            const SizedBox(width: 6),
            const CustomPaint(
              size: Size(7, 11),
              painter: _ChevronPainter(color: Color(0xFFCCCCCC), stroke: 1.1),
            ),
          ],
        ),
      ),
    );
  }

  // ───────────────────────── 我的服务 ─────────────────────────
  Widget _serviceCard() {
    return _card(
      height: 253.7,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 6, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 7.2),
                  child: Text('我的服务',
                      style: TextStyle(
                          fontSize: 15.5,
                          height: 1.2,
                          fontWeight: FontWeight.w600,
                          color: _text,
                          fontFamily: _font)),
                ),
                const Spacer(),
                Container(
                  height: 36,
                  padding: const EdgeInsets.only(left: 2, right: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F6FD),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      SecureImage.asset(RImg.receiptsServiceAvatar,
                          width: 30.7, height: 30.7, fit: BoxFit.contain),
                      const SizedBox(width: 5),
                      const Text('查询物流地址',
                          style: TextStyle(
                              fontSize: 14.2,
                              height: 1.2,
                              fontWeight: FontWeight.w600,
                              color: _blue,
                              fontFamily: _font)),
                      const SizedBox(width: 4),
                      const CustomPaint(
                        size: Size(7, 11),
                        painter: _ChevronPainter(
                            color: Color(0xFFCCCCCC), stroke: 1.1),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 9.5),
          SizedBox(
            height: 76.3,
            child: Row(
              children: [
                _serviceItem(RImg.receiptsSvcQr, '收钱码'),
                _serviceItem(RImg.receiptsSvcTools, '收钱工具'),
                _serviceItem(RImg.receiptsSvcHuabei, '花呗收钱'),
                _serviceItem(RImg.receiptsSvcShop, '经营码', sub: '可减手续费'),
                _serviceItem(RImg.receiptsSvcLoan, '借钱'),
              ],
            ),
          ),
          SizedBox(
            height: 76.3,
            child: Row(
              children: [
                _serviceItem(RImg.receiptsSvcOrders, '经营收款单'),
                const Spacer(),
              ],
            ),
          ),
          Container(height: 0.67, color: const Color(0xFFF2F2F2)),
          SizedBox(height: 49.0, child: _assistantRow()),
        ],
      ),
    );
  }

  Widget _serviceItem(String icon, String label, {String? sub}) {
    return SizedBox(
      width: 68.8,
      child: Column(
        children: [
          SecureImage.asset(icon, width: 43, height: 43, fit: BoxFit.contain),
          const SizedBox(height: 1),
          Text(label,
              softWrap: false,
              style: const TextStyle(
                  fontSize: 14,
                  height: 1.15,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF333333),
                  fontFamily: _font)),
          if (sub != null)
            Text(sub,
                style: const TextStyle(
                    fontSize: 11.5,
                    height: 1.1,
                    color: _blue,
                    fontFamily: _font)),
        ],
      ),
    );
  }

  // ───────────────────────── 服务助手（我的服务卡末行） ─────────────────────────
  Widget _assistantRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          const Text('服务助手',
              style: TextStyle(
                  fontSize: 15.5,
                  height: 1.2,
                  fontWeight: FontWeight.w600,
                  color: _text,
                  fontFamily: _font)),
          const SizedBox(width: 7),
          const Text('收款到账',
              style: TextStyle(
                  fontSize: 13.5, height: 1.2, color: _hint, fontFamily: _font)),
          const Spacer(),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _editText(
              title: '修改服务助手时间',
              initial: _s.blackMerchantAssistantTime,
              onSure: (v) => _s.setMerchant(assistantTime: v),
            ),
            child: Text(_s.blackMerchantAssistantTime,
                style: const TextStyle(
                    fontSize: 13,
                    height: 1.2,
                    color: _hint,
                    fontFamily: _font)),
          ),
          const SizedBox(width: 6),
          Container(
            width: 5.3,
            height: 5.3,
            decoration: const BoxDecoration(
                color: Color(0xFFFF3B30), shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          const CustomPaint(
            size: Size(7, 11),
            painter: _ChevronPainter(color: Color(0xFFCCCCCC), stroke: 1.1),
          ),
          const SizedBox(width: 3),
        ],
      ),
    );
  }

  // ───────────────────────── 全部服务 tabs ─────────────────────────
  Widget _tabs() {
    return Padding(
      padding: const EdgeInsets.only(left: 8, right: 16.45),
      child: SizedBox(
        height: 25,
        child: Row(
          children: [
            const Padding(
              padding: EdgeInsets.only(left: 12),
              child: Text('全部服务',
                  style: TextStyle(
                      fontSize: 15.5,
                      height: 1.2,
                      fontWeight: FontWeight.w600,
                      color: _text,
                      fontFamily: _font)),
            ),
            const Spacer(),
            _tab('收钱', true),
            _tab('营销', false),
            _tab('物料', false),
            _tab('经营', false),
          ],
        ),
      ),
    );
  }

  Widget _tab(String text, bool active) {
    return Container(
      width: 57.7,
      margin: const EdgeInsets.only(left: 1.3, right: 1.3),
      alignment: Alignment.center,
      decoration: active
          ? BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12.5),
            )
          : null,
      child: Text(text,
          style: TextStyle(
              fontSize: 14,
              height: 1.2,
              fontWeight: active ? FontWeight.w600 : FontWeight.w400,
              color: active ? _text : const Color(0xFF666666),
              fontFamily: _font)),
    );
  }

  // ───────────────────────── 列表卡 ─────────────────────────
  Widget _listCard(String title, List<_RowData> rows) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 2),
            child: Text(title,
                style: const TextStyle(
                    fontSize: 14, height: 1.2, color: _hint, fontFamily: _font)),
          ),
          for (var i = 0; i < rows.length; i++)
            SizedBox(
              height: 65.7,
              child: Row(
                children: [
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 45.3,
                    height: 45.3,
                    child: SecureImage.asset(rows[i].icon, fit: BoxFit.contain),
                  ),
                  const SizedBox(width: 7.7),
                  Text(rows[i].title,
                      style: const TextStyle(
                          fontSize: 15.5,
                          height: 1.2,
                          fontWeight: FontWeight.w500,
                          color: _text,
                          fontFamily: _font)),
                  const Spacer(),
                  if (rows[i].subtitle != null)
                    Text(rows[i].subtitle!,
                        style: const TextStyle(
                            fontSize: 13.7,
                            height: 1.2,
                            color: _hint,
                            fontFamily: _font)),
                  const SizedBox(width: 6),
                  const CustomPaint(
                    size: Size(7, 11),
                    painter:
                        _ChevronPainter(color: Color(0xFFCCCCCC), stroke: 1.1),
                  ),
                  const SizedBox(width: 12),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _card({required double height, required Widget child}) {
    return Container(
      height: height,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: child,
    );
  }
}

class _RowData {
  final String icon;
  final String title;
  final String? subtitle;
  const _RowData(this.icon, this.title, this.subtitle);
}

/// 细线箭头（right / left）
class _ChevronPainter extends CustomPainter {
  final Color color;
  final double stroke;
  final bool left;
  const _ChevronPainter(
      {required this.color, required this.stroke, this.left = false});

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    final path = Path();
    if (left) {
      path.moveTo(size.width, 0);
      path.lineTo(0, size.height / 2);
      path.lineTo(size.width, size.height);
    } else {
      path.moveTo(0, 0);
      path.lineTo(size.width, size.height / 2);
      path.lineTo(0, size.height);
    }
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(covariant _ChevronPainter old) =>
      old.color != color || old.stroke != stroke || old.left != left;
}
