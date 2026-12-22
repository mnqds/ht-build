import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../data/zfb_theme_store.dart';
import '../../../res/r_img.dart';
import '../../../widgets/common/ui.dart';
import '../../wechat/wx_create_dialogs.dart';
import '../zfb_alipay_settings_page.dart';
import '../zfb_ant_credit_pay_page.dart';
import '../zfb_balance_page.dart';
import '../zfb_bank_cards_page.dart';
import '../zfb_bill_list_page.dart';
import '../zfb_borrow_money_page.dart';
import '../zfb_id_cards_page.dart';
import '../zfb_merchant_service_page.dart';
import '../zfb_total_assets_new_page.dart';
import '../zfb_vip_grade_page.dart';
import '../zfb_yuebao_page.dart';
import '../zfb_zhima_credit_page.dart';
import 'zfb_black_licai_page.dart' show showZfbBlackLevelMenu;
import '../../../res/app_transitions.dart';
import '../../../res/secure_assets.dart';

/// 设计稿基准宽度（1206px @3x = 402dp），页面内所有尺寸均按 402dp 等比缩放
const double _designW = 402;

/// 灰底（原版实测 #EFF3F5，不是 F5F5F5）
const Color _cGray = Color(0xFFEFF3F5);
const Color _cText = Color(0xFF3E3E3E);
const Color _cHint = Color(0xFFACACAC);
const Color _cLine = Color(0xFFEEF0F1);

/// 支付宝黑金版"我的"页（zfb_fm_zfb_main_4_black.xml + ZfbMain4BlackFragment）
class ZfbBlackMinePage extends StatefulWidget {
  const ZfbBlackMinePage({super.key});

  @override
  State<ZfbBlackMinePage> createState() => _ZfbBlackMinePageState();
}

class _ZfbBlackMinePageState extends State<ZfbBlackMinePage> {
  ZfbThemeStore get store => ZfbThemeStore.instance;

  double _k = 1;
  double _s(double v) => v * _k;
  final ScrollController _scroll = ScrollController();
  double _headerShift = 0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      final shift = _scroll.offset.clamp(0.0, _s(79)).toDouble();
      if ((shift - _headerShift).abs() > 0.1) {
        setState(() => _headerShift = shift);
      }
    });
    // 对标 getData()：无用户时随机生成一个入库（本地直接预置）
    if (store.blackMineName.isEmpty) {
      final u = buildRandomUsers(1, idPrefix: 'zfbMine').first;
      store.blackMineHead = u.avatar;
      store.blackMineName = u.name;
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// 手机号脱敏：>=5 位 → 前3******后2，否则 188******88
  String get _phoneMask {
    final p = store.blackMinePhone;
    if (p.isNotEmpty && p.length >= 5) {
      return '${p.substring(0, 3)}******${p.substring(p.length - 2)}';
    }
    return '188******88';
  }

  /// 会员行角标：随财富黑卡等级切换（原版实测：V1先享版→成长版，V1→V1，V3→V3，V2及S1/S2→V2）
  String get _wealthBadge {
    final lv = store.blackLevel;
    if (lv == 1) return 'assets/img/xingtu_ali_wealth_badge-v0.png';
    if (lv == 3) return 'assets/img/xingtu_ali_wealth_badge-v3.png';
    if (lv == 0) return 'assets/img/xingtu_ali_wealth_badge-v1.png';
    return 'assets/img/xingtu_ali_wealth_badge-v2.png';
  }

  void _push(Widget page) =>
      Navigator.of(context).push(AppPageRoute(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        _k = MediaQuery.sizeOf(context).width / _designW;
        // 异形屏/刘海屏安全区比模拟器状态栏(24dp)更高，内容整体下移差额
        final extraTop =
            (MediaQuery.paddingOf(context).top - 24.0).clamp(0.0, 999.0);
        // 原版灰区顶 = 156dp（原版截图实测 420px / 1080 * 402）
        final grayTop = _s(150.4);
        return SizedBox.expand(
          child: Stack(
            fit: StackFit.expand,
            children: [
              // 背景：原版 my-bg.jpg 按 402×240dp 填充，灰区盖住下缘
              Positioned.fill(
                child: Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: _s(240),
                      child: SecureImage.asset(RImg.iconAlipayBlackMineMyBg,
                          fit: BoxFit.fill,
                          alignment: Alignment.topCenter),
                    ),
                    Expanded(child: Container(color: _cGray)),
                  ],
                ),
              ),
              // 用户区固定在背景上，灰区上滑到 106dp 后停住并覆盖用户区
              _userBlock(extraTop),
              Positioned(
                top: grayTop + extraTop - _headerShift,
                left: 0,
                right: 0,
                bottom: 0,
                child: ClipRRect(
                  borderRadius:
                      BorderRadius.vertical(top: Radius.circular(_s(16))),
                  child: Container(
                    color: _cGray,
                    child: SingleChildScrollView(
                      controller: _scroll,
                      padding: EdgeInsets.only(
                          bottom:
                              _s(20) + 59 + MediaQuery.paddingOf(context).bottom),
                      physics: const ClampingScrollPhysics(),
                      child: _graySection(),
                    ),
                  ),
                ),
              ),
              // 悬浮图标行（客服 / 设置，无「返回旧版」胶囊）
              Positioned(
                  top: extraTop, left: 0, right: 0, child: _titleRow()),
          ],
          ),
        );
      },
    );
  }

  /// 右上图标：客服 + 设置，图标中心 84dp，边长 19.7dp
  Widget _titleRow() {
    final centerY = _s(48);
    final size = _s(19.7);
    return SizedBox(
      height: centerY + size / 2,
      child: Stack(
        children: [
          Positioned(
            right: _s(14.7),
            top: centerY - size / 2,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _push(const ZfbAlipaySettingsPage()),
              // 原版无版本切换按钮，长按设置图标切换新旧版
              onLongPress: () => store.setBlackMine(isNew: !store.blackIsNew),
              child: SizedBox(
                width: size,
                height: size,
                child: SecureImage.asset(RImg.iconSettingAli, fit: BoxFit.contain),
              ),
            ),
          ),
          Positioned(
            right: _s(47.3),
            top: centerY - size / 2,
            child: SizedBox(
              width: size,
              height: size,
              child: SecureImage.asset(RImg.iconAlipayMineServiceBg,
                  fit: BoxFit.contain),
            ),
          ),
        ],
      ),
    );
  }

  /// 点击用户区 → 用户信息编辑弹窗
  Widget _userBlock(double extraTop) {
    final grayTop = _s(185);
    if (store.blackIsNew) {
      // 新版：头像 66.7dp@(12.7,106) + 昵称 + 「卡包 ›」胶囊
      return Positioned(
        top: extraTop,
        left: 0,
        right: 0,
        height: grayTop,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _showUserInfoDialog,
          child: Stack(
            children: [
              // 原版实测（1080×2344 UI dump）：头像 [34,191]-[215,372] → 67.3D
              Positioned(
                left: _s(12.65),
                top: _s(71.1),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(_s(8)),
                  child: store.blackMineHead.isEmpty
                      ? SecureImage.asset(RImg.iconWechatDefaultHeadImage,
                          width: _s(67.3), height: _s(67.3), fit: BoxFit.cover)
                      : avatarImage(store.blackMineHead,
                          width: _s(67.3), height: _s(67.3)),
                ),
              ),
              // 原版实测：昵称文字左上 256px/191px，字形顶 217px
              Positioned(
                left: _s(95.3),
                top: _s(77.2),
                child: Text(store.blackMineName,
                    style: TextStyle(
                        fontSize: _s(18.5),
                        height: 1.0,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        fontFamily: 'SourceHanSans')),
              ),
              // 证件 / 银行卡 胶囊（原版实测：证件 [256,287]-[456,352]，银行卡 [472,287]-[656,352]）
              Positioned(
                left: _s(95.29),
                top: _s(106.83),
                child: Row(
                  children: [
                    _mineHeaderPill(
                      '证件',
                      onTap: () => _push(const ZfbIdCardsPage()),
                      withCardIcon: true,
                    ),
                    SizedBox(width: _s(5.96)),
                    _mineHeaderPill(
                      '银行卡',
                      onTap: () => _push(const ZfbBankCardsPage()),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }
    // 旧版：头像 + 昵称 + 手机号 / 证件 胶囊 + 右箭头
    return Positioned(
      top: extraTop,
      left: 0,
      right: 0,
      height: grayTop,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _showUserInfoDialog,
        child: Stack(
          children: [
            Positioned(
              left: 20,
              top: 31,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: store.blackMineHead.isEmpty
                    ? SecureImage.asset(RImg.iconWechatDefaultHeadImage,
                        width: 55, height: 55, fit: BoxFit.cover)
                    : avatarImage(store.blackMineHead, width: 55, height: 55),
              ),
            ),
            Positioned(
              left: 87,
              top: 37,
              child: Text(store.blackMineName,
                  style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontFamily: 'SourceHanSans')),
            ),
            Positioned(
              left: 87,
              top: 65,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    height: 20,
                    padding: const EdgeInsets.only(left: 8, right: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0E4CA3),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: Text(_phoneMask,
                        style: const TextStyle(
                            fontSize: 12,
                            color: Colors.white,
                            fontFamily: 'SourceHanSans')),
                  ),
                  const SizedBox(width: 3),
                  Container(
                    height: 17,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0E4CA3),
                      borderRadius: BorderRadius.circular(8.5),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SecureImage.asset(RImg.meCardbag,
                            width: 9, height: 9, fit: BoxFit.contain),
                        const SizedBox(width: 2),
                        const Text('证件',
                            style: TextStyle(
                                fontSize: 10.5,
                                color: Colors.white,
                                fontFamily: 'SourceHanSans')),
                        const SizedBox(width: 3),
                        SecureImage.asset(RImg.iconAlipayMineBackWhite,
                            width: 5.5, height: 9.5, fit: BoxFit.contain),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              right: 24,
              top: 36,
              child: SecureImage.asset(RImg.iconAlipayMineBackWhite,
                  width: 6.76, height: 12.4, fit: BoxFit.contain),
            ),
          ],
        ),
      ),
    );
  }

  Widget _mineHeaderPill(String label,
      {VoidCallback? onTap, bool withCardIcon = false}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        // 原版实测：胶囊高 65px（24.2D）、全圆角；纯白 16% 平铺（非高光渐变）
        height: _s(24.2),
        padding: EdgeInsets.only(left: _s(8.2), right: _s(7.8)),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(_s(12.1)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (withCardIcon) ...[
              // 原版证件图标 43×43px（16D）
              ColorFiltered(
                colorFilter:
                    const ColorFilter.mode(Colors.white, BlendMode.srcIn),
                child: SecureImage.asset('assets/img/ali_certificate.png',
                    width: _s(16), height: _s(16), fit: BoxFit.contain),
              ),
              SizedBox(width: _s(3.2)),
            ],
            Text(label,
                style: TextStyle(
                    fontSize: _s(14),
                    height: 1.0,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    fontFamily: 'SourceHanSans')),
            SizedBox(width: _s(4)),
            // 原版箭头 19×30px（7×11.2D），约 60% 白
            SecureImage.asset(RImg.saiSetChevron,
                width: _s(7),
                height: _s(11.2),
                fit: BoxFit.fill,
                color: const Color(0x99FFFFFF)),
          ],
        ),
      ),
    );
  }

  // ==================== 灰区内容 ====================
  Widget _graySection() {
    return Column(
      children: [
        SizedBox(height: _s(9)),
        // 会员卡（独立卡，单行 48.3dp）
        _whiteCard(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _push(const ZfbVipGradePage()),
            onLongPress: () => showZfbBlackLevelMenu(context),
            child: _vipRow(),
          ),
        ),
        SizedBox(height: _s(9)),
        // 商家服务卡（行 48.3 + 分隔线 + 今日收款/商家积分 87.3）
        _whiteCard(child: _merchantCard()),
        SizedBox(height: _s(9)),
        // 账单卡
        _whiteCard(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _push(const ZfbBillListPage()),
            child: _plainRow(icon: RImg.meZhangdan, title: '账单'),
          ),
        ),
        if (store.blackIsNew) ...[
          SizedBox(height: _s(9)),
          _whiteCard(child: _recyItems()),
          SizedBox(height: _s(9)),
          _whiteCard(child: _newGridCard()),
          SizedBox(height: _s(9)),
          _sectionCard('我的民生保障', [
            _gridItem(RImg.meYibao, '医保'),
            _gridItem(RImg.meShebao, '社保'),
            _gridItem(RImg.meZhufanggjj, '公积金'),
            _gridItem(RImg.meJiuye, '就业', sub: '你的资料待完善'),
          ], hasSub: true),
          SizedBox(height: _s(9)),
          _sectionCard('企业服务', [
            _gridItem(RImg.meQiyexy, '芝麻企业信用'),
            _gridItem(RImg.meZhengce, '政策信息'),
            _gridItem(RImg.meBanshi, '办事指南'),
            _gridItem(RImg.meQiyejy, '企业经营'),
          ]),
          SizedBox(height: _s(9)),
          _sectionCard('我的订单', [
            _gridItem(RImg.meDaifukuan, '待付款'),
            _gridItem(RImg.meJinxingzhong, '进行中/待使用'),
            _gridItem(RImg.meTuikuan, '退款/售后'),
            _gridItem(RImg.meQuanbudd, '全部订单'),
          ]),
          _moreServices(),
        ] else
          _llOldList(),
      ],
    );
  }

  // 会员行：图标 + 支付宝会员 + 财富黑卡角标 + 积分 + 箭头
  Widget _vipRow() {
    return SizedBox(
      height: _s(48.3),
      child: Row(
        children: [
          SizedBox(width: _s(17)),
          SizedBox(
            width: _s(24),
            height: _s(24),
            child: SecureImage.asset(RImg.meMember, fit: BoxFit.contain),
          ),
          SizedBox(width: _s(14.7)),
          Text('支付宝会员',
              style: TextStyle(
                  fontSize: _s(18),
                  color: _cText,
                  fontFamily: 'SourceHanSans')),
          SizedBox(width: _s(4.3)),
          SecureImage.asset(_wealthBadge,
              width: _s(68.7), height: _s(14.7), fit: BoxFit.fill),
          const Spacer(),
          Text('${store.blackJifen}积分待领取',
              style: TextStyle(
                  fontSize: _s(16.5),
                  color: _cHint,
                  fontFamily: 'SourceHanSans')),
          SizedBox(width: _s(4)),
          SecureImage.asset(RImg.iconAlipayMineBackBlack,
              width: _s(7.8), height: _s(13.4), fit: BoxFit.contain),
          SizedBox(width: _s(20)),
        ],
      ),
    );
  }

  // 商家服务卡：行 + 分隔线 + 两列数据
  Widget _merchantCard() {
    return Column(
      children: [
        SizedBox(
          height: _s(48.3),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _push(const ZfbMerchantServicePage()),
            child: Row(
              children: [
                SizedBox(width: _s(17)),
                SizedBox(
                  width: _s(24),
                  height: _s(24),
                  child: SecureImage.asset(RImg.meMerchant, fit: BoxFit.contain),
                ),
                SizedBox(width: _s(14.7)),
                Text('商家服务',
                    style: TextStyle(
                        fontSize: _s(18),
                        color: _cText,
                        fontFamily: 'SourceHanSans')),
                const Spacer(),
                SecureImage.asset(RImg.iconAlipayMineBackBlack,
                    width: _s(7.8), height: _s(13.4), fit: BoxFit.contain),
                SizedBox(width: _s(20)),
              ],
            ),
          ),
        ),
        Container(
            height: 0.5,
            margin: EdgeInsets.only(left: _s(51), right: _s(16)),
            color: _cLine),
        SizedBox(
          height: _s(87.3),
          child: Row(
            children: [
              Expanded(
                  child: _merchantCol('今日收款(元)',
                      (store.blackMerchantTodayFen / 100).toStringAsFixed(2))),
              Container(
                  width: 0.5, height: _s(22), color: const Color(0xFFF0F0F0)),
              Expanded(
                  child: _merchantCol(
                      '商家积分', '${store.blackMerchantPoints}')),
            ],
          ),
        ),
      ],
    );
  }

  Widget _merchantCol(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(top: _s(24)),
      child: Column(
        children: [
          Text(label,
              style: TextStyle(
                  fontSize: _s(16),
                  color: _cHint,
                  height: 1.15,
                  fontWeight: FontWeight.w500,
                  fontFamily: 'SourceHanSans')),
          SizedBox(height: _s(9.3)),
          Text(value,
              style: TextStyle(
                  fontSize: _s(17),
                  color: _cText,
                  height: 1.2,
                  fontFamily: 'SourceHanSans')),
        ],
      ),
    );
  }

  // 新版资产 4 行（总资产/余额/余额宝/花呗|信用购）
  Widget _recyItems() {
    const icons = [
      RImg.meZonzichan,
      RImg.meYue,
      RImg.meYuebao,
      RImg.meHuabe,
    ];
    const names = ['总资产', '余额', '余额宝', '花呗 | 信用购'];
    return Column(
      children: [
        for (var i = 0; i < names.length; i++)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _onItemTap(true, i),
            child: Column(
              children: [
                _plainRow(
                  icon: icons[i],
                  title: names[i],
                  hint: (i == 0) ? '查看账户余额' : null,
                ),
                if (i != names.length - 1)
                  Container(
                      height: 0.5,
                      margin: EdgeInsets.only(left: _s(47), right: _s(16)),
                      color: _cLine),
              ],
            ),
          ),
      ],
    );
  }

  // xo2 点击路由：旧版 0账单f 1总资产l 2余额m 3余额宝p 4花呗q；新版 0l 1m 2p 3q
  void _onItemTap(bool isNew, int i) {
    if (isNew) {
      switch (i) {
        case 0:
          _push(const ZfbTotalAssetsNewPage());
          break;
        case 1:
          _push(const ZfbBalancePage());
          break;
        case 2:
          _push(const ZfbYuebaoPage());
          break;
        case 3:
          _push(const ZfbAntCreditPayPage());
          break;
      }
      return;
    }
    switch (i) {
      case 0:
        _push(const ZfbBillListPage());
        break;
      case 1:
        _push(const ZfbTotalAssetsNewPage());
        break;
      case 2:
        _push(const ZfbBalancePage());
        break;
      case 3:
        _push(const ZfbYuebaoPage());
        break;
      case 4:
        _push(const ZfbAntCreditPayPage());
        break;
    }
  }

  // ===== 旧版：资产清单（原版「返回旧版」布局）=====
  Widget _llOldList() {
    const rowIcons1 = [
      RImg.meZonzichan, RImg.meYue, RImg.meYuebao, RImg.meHuabe,
      RImg.meYulibao, RImg.meShuzirmb, RImg.meYinhangka, RImg.meWodexyk,
    ];
    const rowNames1 = ['总资产', '余额', '余额宝', '花呗', '余利宝', '数字人民币', '银行卡', '我的信用卡'];
    const rowHints1 = <String?>['查看账户余额', null, null, null, null, null, null, null];

    const rowIcons2 = [
      RImg.meZimaxy, RImg.meMayibao, RImg.meJiebe, RImg.meWangshangdai,
      RImg.meWangshangyh,
    ];
    const rowNames2 = ['芝麻信用', '蚂蚁保', '借呗', '网商贷', '网商银行'];
    const rowHints2 = <String?>['额度剩¥6000', null, '分期还款可用', null, null];

    final rowTaps1 = <VoidCallback>[
      () => _push(const ZfbTotalAssetsNewPage()),
      () => _push(const ZfbBalancePage()),
      () => _push(const ZfbYuebaoPage()),
      () => _push(const ZfbAntCreditPayPage()),
      () => showAppToast(context, '余利宝 暂未开放'),
      () => showAppToast(context, '数字人民币 暂未开放'),
      () => _push(const ZfbBankCardsPage()),
      () => showAppToast(context, '我的信用卡 暂未开放'),
    ];
    final rowTaps2 = <VoidCallback>[
      () => _push(const ZfbZhimaCreditPage()),
      () => showAppToast(context, '蚂蚁保 暂未开放'),
      () => _push(const ZfbBorrowMoneyPage()),
      () => showAppToast(context, '网商贷 暂未开放'),
      () => showAppToast(context, '网商银行 暂未开放'),
    ];

    return Column(
      children: [
        SizedBox(height: _s(9)),
        _whiteCard(
            child: _rowList(rowIcons1, rowNames1, rowHints1, rowTaps1)),
        SizedBox(height: _s(9)),
        _whiteCard(
            child: _rowList(rowIcons2, rowNames2, rowHints2, rowTaps2)),
        SizedBox(height: _s(9)),
        _whiteCard(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => showAppToast(context, '公益 暂未开放'),
            child:
                _plainRow(icon: RImg.meGongyi, title: '公益', hint: '长按可编辑'),
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(vertical: _s(34)),
          child: SecureImage.asset(RImg.iconAliMineBottom,
              width: _s(89), height: _s(13), fit: BoxFit.contain),
        ),
      ],
    );
  }

  Widget _rowList(List<String> icons, List<String> names,
      List<String?> hints, List<VoidCallback> taps) {
    return Column(
      children: [
        for (var i = 0; i < names.length; i++)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: taps[i],
            child: Column(
              children: [
                _plainRow(icon: icons[i], title: names[i], hint: hints[i]),
                if (i != names.length - 1)
                  Container(
                      height: 0.5,
                      margin: EdgeInsets.only(left: _s(47), right: _s(16)),
                      color: _cLine),
              ],
            ),
          ),
      ],
    );
  }

  // ===== 新版：9宫格卡 =====
  Widget _newGridCard() {
    return Padding(
      padding: EdgeInsets.only(top: _s(18.3), bottom: _s(4)),
      child: _iconGrid([
        _gridItem(RImg.meMayibao, '蚂蚁保',
            onTap: () => showAppToast(context, '蚂蚁保 暂未开放')),
        _gridItem(RImg.meJiebe, '借呗 | 信用贷',
            sub: '分期还款可用',
            onTap: () => _push(const ZfbBorrowMoneyPage())),
        _gridItem(RImg.meZimaxy, '芝麻信用',
            sub: '额度剩¥6000',
            onTap: () => _push(const ZfbZhimaCreditPage())),
        _gridItem(RImg.meYinhangka, '银行卡',
            onTap: () => _push(const ZfbBankCardsPage())),
        _gridItem(RImg.meYulibao, '余利宝',
            onTap: () => showAppToast(context, '余利宝 暂未开放')),
        _gridItem(RImg.meWangshangdai, '网商贷',
            onTap: () => showAppToast(context, '网商贷 暂未开放')),
        _gridItem(RImg.meWangshangyh, '网商银行',
            onTap: () => showAppToast(context, '网商银行 暂未开放')),
        _gridItem(RImg.meShuzirmb, '数字人民币',
            onTap: () => showAppToast(context, '数字人民币 暂未开放')),
        _gridItem(RImg.meWodexyk, '我的信用卡',
            onTap: () => showAppToast(context, '我的信用卡 暂未开放')),
      ]),
    );
  }

  // 宫格：行距 70.5dp（原版实测）
  Widget _iconGrid(List<Widget> items) {
    final rows = (items.length + 3) ~/ 4;
    return Column(
      children: [
        for (var r = 0; r < rows; r++)
          SizedBox(
            height: _s(72),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var c = 0; c < 4; c++)
                  Expanded(
                    child: r * 4 + c < items.length
                        ? items[r * 4 + c]
                        : const SizedBox.shrink(),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _gridItem(String icon, String name,
      {String? sub,
      Color? subColor,
      VoidCallback? onTap,
      double iconSize = 28}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap ?? () => showAppToast(context, '$name 暂未开放'),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
              width: _s(iconSize),
              height: _s(iconSize),
              child: SecureImage.asset(icon, fit: BoxFit.contain)),
          SizedBox(height: _s(4.5)),
          Text(name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: _s(16),
                  color: _cText,
                  height: 1.2,
                  fontFamily: 'SourceHanSans')),
          if (sub != null) ...[
            SizedBox(height: _s(1)),
            Text(sub,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: _s(11.5),
                    color: subColor ?? const Color(0xFF569CFF),
                    height: 1.2,
                    fontFamily: 'SourceHanSans')),
          ],
        ],
      ),
    );
  }

  // 分区块卡（我的民生保障 / 企业服务 / 我的订单），卡高 116dp
  Widget _sectionCard(String title, List<Widget> items,
      {bool hasSub = false}) {
    return _whiteCard(
      child: Padding(
        padding: EdgeInsets.only(
            top: _s(8), bottom: _s(hasSub ? 8.5 : 22.5)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(left: _s(17.3)),
              child: Text(title,
                  style: TextStyle(
                      fontSize: _s(16.5),
                      fontWeight: FontWeight.w600,
                      color: _cText,
                      fontFamily: 'SourceHanSans')),
            ),
            SizedBox(height: _s(12.5)),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var c = 0; c < 4; c++)
                  Expanded(
                    child: c < items.length
                        ? items[c]
                        : const SizedBox.shrink(),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // 更多服务：长辈守护中心 / 我的公益 / 我的皮肤
  Widget _moreServices() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(_s(8.3), _s(14.7), _s(8.3), _s(8)),
          child: Text('更多服务',
              style: TextStyle(
                  fontSize: _s(13),
                  color: const Color(0xFF9A9A9A),
                  fontFamily: 'SourceHanSans')),
        ),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(left: _s(8.3)),
                  child: _guardCard(),
                ),
              ),
              SizedBox(width: _s(8.7)),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: _s(8.3)),
                  child: _charityCard(),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(_s(8.3), _s(9), _s(8.3), 0),
          child: _skinCard(),
        ),
      ],
    );
  }

  Widget _moreCardBox(Widget child) {
    return Container(
      padding: EdgeInsets.all(_s(14)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(_s(8)),
      ),
      child: child,
    );
  }

  Widget _moreCardTitle(String t) => Text(t,
      style: TextStyle(
          fontSize: _s(18),
          fontWeight: FontWeight.w600,
          color: _cText,
          fontFamily: 'SourceHanSans'));

  Widget _guardCard() {
    return _moreCardBox(Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _moreCardTitle('长辈守护中心'),
        SizedBox(height: _s(16)),
        Text('—',
            style: TextStyle(
                fontSize: _s(20),
                color: _cText,
                fontFamily: 'SourceHanSans')),
        SizedBox(height: _s(4)),
        Text('已守护天数',
            style: TextStyle(
                fontSize: _s(12),
                color: const Color(0xFF9A9A9A),
                fontFamily: 'SourceHanSans')),
        SizedBox(height: _s(12)),
        SizedBox(
            width: _s(26),
            height: _s(26),
            child: SecureImage.asset(RImg.meGuardPlus, fit: BoxFit.contain)),
        SizedBox(height: _s(8)),
        Row(
          children: [
            Text('开启防诈骗功能',
                style: TextStyle(
                    fontSize: _s(11),
                    color: const Color(0xFF9A9A9A),
                    fontFamily: 'SourceHanSans')),
            SizedBox(width: _s(2)),
            Icon(Icons.chevron_right, size: _s(13),
                color: const Color(0xFF9A9A9A)),
          ],
        ),
      ],
    ));
  }

  Widget _charityCard() {
    return _moreCardBox(Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _moreCardTitle('我的公益'),
        SizedBox(height: _s(16)),
        Text('3',
            style: TextStyle(
                fontSize: _s(20),
                color: _cText,
                fontFamily: 'SourceHanSans')),
        SizedBox(height: _s(4)),
        Text('爱心行为（次）',
            style: TextStyle(
                fontSize: _s(12),
                color: const Color(0xFF9A9A9A),
                fontFamily: 'SourceHanSans')),
        SizedBox(height: _s(10)),
        SecureImage.asset(RImg.meCharityDemo,
            height: _s(44), fit: BoxFit.contain,
            alignment: Alignment.centerLeft),
        SizedBox(height: _s(8)),
        Row(
          children: [
            Text('查看最新公益项目',
                style: TextStyle(
                    fontSize: _s(11),
                    color: const Color(0xFF9A9A9A),
                    fontFamily: 'SourceHanSans')),
            SizedBox(width: _s(2)),
            Icon(Icons.chevron_right, size: _s(13),
                color: const Color(0xFF9A9A9A)),
          ],
        ),
      ],
    ));
  }

  Widget _skinCard() {
    return _moreCardBox(Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _moreCardTitle('我的皮肤'),
        SizedBox(height: _s(12)),
        Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(_s(12)),
              child: SecureImage.asset(RImg.meSkinPreview,
                  width: _s(62), height: _s(62), fit: BoxFit.cover),
            ),
            SizedBox(width: _s(10)),
            Container(
              width: _s(62),
              height: _s(62),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(_s(12)),
              ),
              alignment: Alignment.center,
              child: Icon(Icons.add, size: _s(20),
                  color: const Color(0xFFBFBFBF)),
            ),
          ],
        ),
        SizedBox(height: _s(10)),
        Text('你共有1套主题皮肤',
            style: TextStyle(
                fontSize: _s(12),
                color: const Color(0xFF9A9A9A),
                fontFamily: 'SourceHanSans')),
      ],
    ));
  }

  Widget _whiteCard({required Widget child}) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: _s(8.3)),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(_s(12)),
        ),
        clipBehavior: Clip.hardEdge,
        child: child,
      ),
    );
  }

  Widget _plainRow({
    required String icon,
    required String title,
    String? hint,
    Color? hintColor,
  }) {
    return SizedBox(
      height: _s(48.3),
      child: Row(
        children: [
          SizedBox(width: _s(17)),
          SizedBox(
              width: _s(24),
              height: _s(24),
              child: SecureImage.asset(icon, fit: BoxFit.contain)),
          SizedBox(width: _s(14.7)),
          Text(title,
              style: TextStyle(
                  fontSize: _s(18),
                  color: _cText,
                  fontFamily: 'SourceHanSans')),
          const Spacer(),
          if (hint != null)
            Text(hint,
                style: TextStyle(
                    fontSize: _s(16.5),
                    color: hintColor ?? _cHint,
                    fontFamily: 'SourceHanSans')),
          SizedBox(width: _s(4)),
          SecureImage.asset(RImg.iconAlipayMineBackBlack,
              width: _s(7.8), height: _s(13.4), fit: BoxFit.contain),
          SizedBox(width: _s(20)),
        ],
      ),
    );
  }

  // cp2 用户信息编辑弹窗（dialog_zfb_user_info.xml）
  void _showUserInfoDialog() => showZfbUserInfoDialog(context);
}

/// cp2 用户信息编辑弹窗（dialog_zfb_user_info.xml），黑金/正常两版共用
Future<void> showZfbUserInfoDialog(BuildContext context) {
  final store = ZfbThemeStore.instance;
  return showAppDialog(
    context: context,
    builder: (_) => _UserInfoDialog(
      head: store.blackMineHead,
      name: store.blackMineName,
      phone: store.blackMinePhone,
      onSave: (head, name, phone) {
        store.setBlackMine(head: head, name: name, phone: phone);
      },
    ),
  );
}

/// cp2 编辑弹窗：校验顺序 头像→昵称→手机号
class _UserInfoDialog extends StatefulWidget {
  final String head;
  final String name;
  final String phone;
  final void Function(String head, String name, String phone) onSave;

  const _UserInfoDialog({
    required this.head,
    required this.name,
    required this.phone,
    required this.onSave,
  });

  @override
  State<_UserInfoDialog> createState() => _UserInfoDialogState();
}

class _UserInfoDialogState extends State<_UserInfoDialog> {
  late String _head = widget.head;
  late final TextEditingController _nameCtrl =
      TextEditingController(text: widget.name);
  late final TextEditingController _phoneCtrl =
      TextEditingController(text: widget.phone);

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  // getNetInfo：随机头像+昵称回填（手机号不变）
  void _autoFill() {
    final u = buildRandomUsers(1, idPrefix: 'zfbMineDlg').first;
    setState(() {
      _head = u.avatar;
      _nameCtrl.text = u.name;
    });
  }

  // getLocalImg：从相册选择
  Future<void> _pickLocal() async {
    final x = await ImagePicker()
        .pickImage(source: ImageSource.gallery, imageQuality: 90);
    if (x != null) setState(() => _head = x.path);
  }

  void _confirm() {
    if (_head.isEmpty) {
      showAppToast(context, '请选择头像');
      return;
    }
    if (_nameCtrl.text.isEmpty) {
      showAppToast(context, '请输入昵称');
      return;
    }
    if (_phoneCtrl.text.isEmpty) {
      showAppToast(context, '请输入手机号');
      return;
    }
    widget.onSave(_head, _nameCtrl.text, _phoneCtrl.text);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // cl_info：固定 203dp（name@120 phone@170）
            SizedBox(
              height: 203,
              child: LayoutBuilder(
                builder: (context, cons) {
                  final w = cons.maxWidth;
                  // img_net：parent start ↔ img_icon start 区间 bias 0.3222
                  final netLeft = 0.3222 * ((w - 80) / 2 - 39);
                  // img_local：img_icon end ↔ parent end 区间 bias 0.6778
                  final localLeft =
                      (w + 80) / 2 + 0.6778 * ((w - 80) / 2 - 39);
                  return Stack(
                    children: [
                      // img_icon 80×80 marginTop16
                      Positioned(
                        top: 16,
                        left: (w - 80) / 2,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: _head.isEmpty
                              ? SecureImage.asset(
                                  RImg.iconWechatDefaultHeadImage,
                                  width: 80,
                                  height: 80,
                                  fit: BoxFit.cover)
                              : avatarImage(_head, width: 80, height: 80),
                        ),
                      ),
                      // img_net 39×39 marginTop26 + 自动获取 9sp
                      Positioned(
                        top: 26,
                        left: netLeft,
                        child: Column(
                          children: [
                            GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: _autoFill,
                              child: Container(
                                width: 39,
                                height: 39,
                                padding: const EdgeInsets.all(8),
                                decoration: const BoxDecoration(
                                  color: Color(0xFFF1F1F1),
                                  shape: BoxShape.circle,
                                ),
                                child: SecureImage.asset(
                                    RImg.iconWechatCompilePersonalNetImage,
                                    fit: BoxFit.contain),
                              ),
                            ),
                            const SizedBox(height: 2),
                            const Text('自动获取',
                                style: TextStyle(
                                    fontSize: 9,
                                    color: Color(0xFF959595),
                                    fontFamily: 'SourceHanSans')),
                          ],
                        ),
                      ),
                      // img_local 39×39 marginTop26 + 从相册选择 10sp
                      Positioned(
                        top: 26,
                        left: localLeft,
                        child: Column(
                          children: [
                            GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: _pickLocal,
                              child: Container(
                                width: 39,
                                height: 39,
                                padding: const EdgeInsets.all(8),
                                decoration: const BoxDecoration(
                                  color: Color(0xFFF1F1F1),
                                  shape: BoxShape.circle,
                                ),
                                child: SecureImage.asset(
                                    RImg.iconWechatCompilePersonalLocalImage,
                                    fit: BoxFit.contain),
                              ),
                            ),
                            const SizedBox(height: 2),
                            const Text('从相册选择',
                                style: TextStyle(
                                    fontSize: 10,
                                    color: Color(0xFF959595),
                                    fontFamily: 'SourceHanSans')),
                          ],
                        ),
                      ),
                      // 昵称行 marginH50 top120 h33
                      Positioned(
                        top: 120,
                        left: 50,
                        right: 50,
                        height: 33,
                        child: _inputRow('昵称：', _nameCtrl, '请输入昵称',
                            number: false),
                      ),
                      // 手机号行 marginH50 top170 h33
                      Positioned(
                        top: 170,
                        left: 50,
                        right: 50,
                        height: 33,
                        child: _inputRow(
                            '手机号：', _phoneCtrl, '请输入11位手机号',
                            number: true),
                      ),
                    ],
                  );
                },
              ),
            ),
            // v_bg_h
            Container(
                height: 0.33,
                margin: const EdgeInsets.only(left: 9, right: 9, top: 15),
                color: const Color(0xFFEEEEEE)),
            // 取消 / 确定
            SizedBox(
              height: 48,
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        alignment: Alignment.center,
                        color: Colors.transparent,
                        child: const Text('取消',
                            style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFFCBCBCB),
                                fontFamily: 'SourceHanSans')),
                      ),
                    ),
                  ),
                  Container(
                      width: 0.33,
                      height: 32.65,
                      color: const Color(0xFFEEEEEE)),
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _confirm,
                      child: Container(
                        alignment: Alignment.center,
                        color: Colors.transparent,
                        child: const Text('确定',
                            style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFF42CAC1),
                                fontFamily: 'SourceHanSans')),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _inputRow(
      String label, TextEditingController ctrl, String hint,
      {required bool number}) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: const Color(0xFF707070), width: 0.5),
      ),
      child: Row(
        children: [
          const SizedBox(width: 4),
          Text(label,
              style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF333333),
                  fontFamily: 'SourceHanSans')),
          Expanded(
            child: TextField(
              controller: ctrl,
              keyboardType:
                  number ? TextInputType.number : TextInputType.text,
              style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF333333),
                  fontFamily: 'SourceHanSans'),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFFCCCCCC),
                    fontFamily: 'SourceHanSans'),
                border: InputBorder.none,
                isDense: true,
                contentPadding:
                    const EdgeInsets.only(right: 7, top: 8, bottom: 8),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
