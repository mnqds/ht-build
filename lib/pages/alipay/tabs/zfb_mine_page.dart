import 'package:flutter/material.dart';

import '../../../data/zfb_theme_store.dart';
import '../../../res/r_img.dart';
import '../../../widgets/common/ui.dart';
import '../../wechat/wx_create_dialogs.dart';
import '../zfb_ant_credit_pay_page.dart';
import '../zfb_balance_page.dart';
import '../zfb_bill_list_page.dart';
import '../zfb_borrow_money_page.dart';
import '../zfb_merchant_service_page.dart';
import '../zfb_setting_page.dart';
import '../zfb_total_assets_new_page.dart';
import '../zfb_vip_grade_page.dart';
import '../zfb_yuebao_page.dart';
import '../zfb_zhima_credit_page.dart';
import 'zfb_black_licai_page.dart' show showZfbBlackLevelMenu;
import 'zfb_black_mine_page.dart' show showZfbUserInfoDialog;
import 'zfb_mine_sections.dart';
import '../../../res/secure_assets.dart';

/// 支付宝正常版"我的"页（zfb_fm_zfb_main_4.xml + ZfbMain4Fragment）
/// isUINew(no1.d.e0) 默认 false 且无切换入口，仅实现默认蓝色分支
class ZfbMinePage extends StatefulWidget {
  const ZfbMinePage({super.key});

  @override
  State<ZfbMinePage> createState() => _ZfbMinePageState();
}

class _ZfbMinePageState extends State<ZfbMinePage> {
  static const Color _blue = Color(0xFF1678FD);

  ZfbThemeStore get store => ZfbThemeStore.instance;

  final ScrollController _scroll = ScrollController();

  /// v_top_back 透明度：scrollY/30dp 封顶 1
  double _titleAlpha = 0;

  @override
  void initState() {
    super.initState();
    // 对标 getData()：无用户时随机生成一个入库（本地直接预置）
    if (store.blackMineName.isEmpty) {
      final u = buildRandomUsers(1, idPrefix: 'zfbMine').first;
      store.blackMineHead = u.avatar;
      store.blackMineName = u.name;
    }
    _scroll.addListener(() {
      final a = (_scroll.offset / 30).clamp(0.0, 1.0);
      if (a != _titleAlpha) setState(() => _titleAlpha = a);
    });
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

  String get _gradeImg {
    final j = store.blackGrade;
    if (j <= 1) return RImg.iconAlipayGrade1;
    if (j == 2) return RImg.iconAlipayGrade2;
    if (j == 3) return RImg.iconAlipayGrade3;
    return RImg.iconAlipayGrade4;
  }

  void _push(Widget page) =>
      Navigator.of(context).push(AppPageRoute(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        return Stack(
          children: [
            // 背景：蓝 #1678FD
            const Positioned.fill(child: ColoredBox(color: _blue)),
            // NestedScrollView（marginBottom 59 + fillViewport）
            Positioned.fill(
              child: Padding(
                padding: EdgeInsets.only(
                    bottom: 59 + MediaQuery.paddingOf(context).bottom),
                child: LayoutBuilder(
                  builder: (ctx, cons) {
                    final topH = MediaQuery.of(ctx).padding.top + 34 +
                        (store.blackIsNew ? 0 : 16) + 78;
                    return SingleChildScrollView(
                      controller: _scroll,
                      physics: const ClampingScrollPhysics(),
                      child: ConstrainedBox(
                        constraints:
                            BoxConstraints(minHeight: cons.maxHeight),
                        child: Column(
                          children: [
                            // status_bar（透明，蓝色由背景提供）
                            const StatusBarSpacer(
                                color: Colors.transparent),
                            const SizedBox(height: 34), // v_top_space1
                            // v_top_space2（isNew 时 GONE）
                            if (!store.blackIsNew)
                              const SizedBox(height: 16),
                            _userBlock(),
                            _graySection(cons.maxHeight - topH),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            // 悬浮顶栏 cl_title
            _floatingTitle(),
          ],
        );
      },
    );
  }

  // cl_title：status_bar2 + v_top_back（蓝底随滚动渐显）+ 50dp 行
  Widget _floatingTitle() {
    return Container(
      color: _blue.withOpacity(_titleAlpha),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const StatusBarSpacer(color: Colors.transparent),
          SizedBox(
            height: 50,
            child: Stack(
              children: [
                // ll_title_left：用户保护中心（isNew 时 GONE，无点击事件）
                if (!store.blackIsNew)
                  Positioned(
                    left: 15,
                    top: 0,
                    bottom: 0,
                    child: Row(
                      children: [
                        const Text('用户保护中心',
                            style: TextStyle(
                                fontSize: 15,
                                color: Color(0xFFABD7FF),
                                fontFamily: 'SourceHanSans')),
                        const SizedBox(width: 3),
                        SecureImage.asset(RImg.icZhiRightMineBg,
                            width: 7,
                            height: 12,
                            color: const Color(0xFFABD7FF),
                            fit: BoxFit.contain),
                      ],
                    ),
                  ),
                // 右侧：tv_new + img_center + img_right
                Positioned(
                  right: 0,
                  top: 0,
                  bottom: 0,
                  child: Row(
                    children: [
                      // tv_new 体验新版/返回旧版
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () =>
                            store.setBlackMine(isNew: !store.blackIsNew),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border:
                                Border.all(color: Colors.white, width: 1),
                          ),
                          child: Text(
                              store.blackIsNew ? '返回旧版' : '体验新版',
                              style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.white,
                                  fontFamily: 'SourceHanSans')),
                        ),
                      ),
                      const SizedBox(width: 10),
                      // img_center 客服图标（无点击事件）
                      SizedBox(
                        width: 23,
                        height: 50,
                        child: SecureImage.asset(RImg.iconAlipayMineServiceBg,
                            fit: BoxFit.contain),
                      ),
                      const SizedBox(width: 9),
                      // img_right 设置（jumpType 默认 1 普通）
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _push(const ZfbSettingPage()),
                        child: Container(
                          width: 43,
                          height: 43,
                          alignment: Alignment.center,
                          child: SizedBox(
                            width: 23,
                            height: 23,
                            child: SecureImage.asset(RImg.iconSettingAli,
                                fit: BoxFit.contain),
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // cl_user 78dp：头像 + 名字 + 手机号 + 证件 + 右箭头（整区点击→编辑弹窗）
  Widget _userBlock() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => showZfbUserInfoDialog(context),
      child: Container(
        height: 78,
        padding: const EdgeInsets.only(top: 5),
        color: Colors.transparent,
        child: Stack(
          children: [
            // 头像 55@left20/top1
            Positioned(
              left: 20,
              top: 1,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: store.blackMineHead.isEmpty
                    ? SecureImage.asset(RImg.iconWechatDefaultHeadImage,
                        width: 55, height: 55, fit: BoxFit.cover)
                    : avatarImage(store.blackMineHead,
                        width: 55, height: 55),
              ),
            ),
            // 名字 17sp bold 白 marginTop6 marginStart12
            Positioned(
              left: 87,
              top: 1 + 6,
              child: Text(store.blackMineName,
                  style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontFamily: 'SourceHanSans')),
            ),
            // 手机号胶囊 marginTop4 marginStart8 + 证件胶囊 marginStart3
            Positioned(
              left: 83,
              top: 1 + 6 + 23 + 4,
              child: Row(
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
                    height: 20,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0E4CA3),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SecureImage.asset(RImg.iconAlipayMineDocumentHolderBg1,
                            width: 11, height: 11, fit: BoxFit.contain),
                        const SizedBox(width: 2),
                        const Text('证件',
                            style: TextStyle(
                                fontSize: 12,
                                color: Colors.white,
                                fontFamily: 'SourceHanSans')),
                        const SizedBox(width: 3),
                        SecureImage.asset(RImg.iconAlipayMineBackWhite,
                            width: 7, height: 12, fit: BoxFit.contain),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // img_forward 6.76×12.4 right24 top27
            Positioned(
              right: 24,
              top: 27,
              child: SecureImage.asset(RImg.iconAlipayMineBackWhite,
                  width: 6.76, height: 12.4, fit: BoxFit.contain),
            ),
          ],
        ),
      ),
    );
  }

  // 灰区（radius_f5f5f5_16_top + 顶部 45dp 渐变）
  Widget _graySection(double minHeight) {
    // 会员行 42 + 商家服务行 42 + 今日收款/商家积分 52
    const cardH = 137.0;
    const gradZoneH = cardH + 7;
    return Container(
      constraints: BoxConstraints(minHeight: minHeight > 0 ? minHeight : 0),
      decoration: const BoxDecoration(
        color: Color(0xFFF5F5F5),
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      clipBehavior: Clip.hardEdge,
      child: Column(
        children: [
          // 渐变区 + 会员卡（marginTop7 浮在渐变上）
          Stack(
            children: [
              // shape_f0f6fc_f5f5f5_16_top：45dp 顶部渐变
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: 45,
                child: Container(
                  decoration: const BoxDecoration(
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(16)),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFF0F6FC), Color(0xFFF5F5F5)],
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: gradZoneH,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(7, 7, 7, 0),
                  child: _vipCard(),
                ),
              ),
            ],
          ),
          // ll_bill（账单独立白卡，新旧版都显示）
          _whiteCard(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _push(const ZfbBillListPage()),
              child: _plainRow(icon: RImg.meZhangdan, title: '账单'),
            ),
          ),
          // 新版：资产 4 行 + 各区块；旧版：整列资产清单
          if (store.blackIsNew) ...[
            _whiteCard(child: _recyItems()),
            _llNew(),
          ] else
            _llOld(),
          const SizedBox(height: 7),
        ],
      ),
    );
  }

  // ll_alipay_vip 会员卡（整卡点击→会员等级页）
  Widget _vipCard() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _push(const ZfbVipGradePage()),
      onLongPress: () => showZfbBlackLevelMenu(context),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
        ),
        clipBehavior: Clip.hardEdge,
        child: Column(
          children: [
            // ll_tab1 42dp
            SizedBox(
              height: 42,
              child: Row(
                children: [
                  const SizedBox(width: 10),
                  SecureImage.asset(RImg.iconAlipayMine0,
                      width: 25, height: 25, fit: BoxFit.contain),
                  const SizedBox(width: 10),
                  const Text('支付宝会员',
                      style: TextStyle(
                          fontSize: 17,
                          color: Color(0xFF3E3E3E),
                          fontFamily: 'SourceHanSans')),
                  const SizedBox(width: 10),
                  SecureImage.asset(_gradeImg,
                      width: 53, height: 15, fit: BoxFit.fill),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text('${store.blackJifen}积分待领取',
                        textAlign: TextAlign.end,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 15,
                            color: Color(0xFFACACAC),
                            fontFamily: 'SourceHanSans')),
                  ),
                  const SizedBox(width: 5),
                  SecureImage.asset(RImg.iconAlipayMineBackBlack,
                      width: 7, height: 12, fit: BoxFit.contain),
                  const SizedBox(width: 10),
                ],
              ),
            ),
            // v_tab1_line + ll_merchant1（商家服务，展开显示收款/积分）
            Container(
                height: 1,
                margin: const EdgeInsets.only(left: 40),
                color: const Color(0xFFF5F5F5)),
            SizedBox(
              height: 42,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _push(const ZfbMerchantServicePage()),
                child: Row(
                  children: [
                    const SizedBox(width: 10),
                    Padding(
                      padding: const EdgeInsets.all(1),
                      child: SecureImage.asset(RImg.meMerchant,
                          width: 23, height: 23, fit: BoxFit.contain),
                    ),
                    const SizedBox(width: 10),
                    const Text('商家服务',
                        style: TextStyle(
                            fontSize: 17,
                            color: Color(0xFF3E3E3E),
                            fontFamily: 'SourceHanSans')),
                    const Spacer(),
                    const SizedBox(width: 5),
                    SecureImage.asset(RImg.iconAlipayMineBackBlack,
                        width: 7, height: 12, fit: BoxFit.contain),
                    const SizedBox(width: 10),
                  ],
                ),
              ),
            ),
            SizedBox(
              height: 52,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Text('今日收款(元)',
                            style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFFACACAC),
                                fontFamily: 'SourceHanSans')),
                        SizedBox(height: 3),
                        Text('0.00',
                            style: TextStyle(
                                fontSize: 16,
                                color: Color(0xFF3E3E3E),
                                fontFamily: 'SourceHanSans')),
                      ],
                    ),
                  ),
                  Container(
                      width: 1, height: 22, color: const Color(0xFFF0F0F0)),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Text('商家积分',
                            style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFFACACAC),
                                fontFamily: 'SourceHanSans')),
                        SizedBox(height: 3),
                        Text('0',
                            style: TextStyle(
                                fontSize: 16,
                                color: Color(0xFF3E3E3E),
                                fontFamily: 'SourceHanSans')),
                      ],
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

  // 新版资产 4 行（总资产/余额/余额宝/花呗|信用购）
  Widget _recyItems() {
    const icons = [RImg.meZonzichan, RImg.meYue, RImg.meYuebao, RImg.meHuabe];
    const names = ['总资产', '余额', '余额宝', '花呗|信用购'];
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
                if (i != names.length - 1) _line(),
              ],
            ),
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
                if (i != names.length - 1) _line(),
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

  // ll_old：资产清单（原版「返回旧版」布局）
  Widget _llOld() {
    const icons1 = [
      RImg.meZonzichan, RImg.meYue, RImg.meYuebao, RImg.meHuabe,
      RImg.meYulibao, RImg.meShuzirmb, RImg.meYinhangka, RImg.meWodexyk,
    ];
    const names1 = ['总资产', '余额', '余额宝', '花呗', '余利宝', '数字人民币', '银行卡', '我的信用卡'];
    const hints1 = <String?>['查看账户余额', null, null, null, null, null, null, null];

    const icons2 = [
      RImg.meZimaxy, RImg.meMayibao, RImg.meJiebe, RImg.meWangshangdai,
      RImg.meWangshangyh,
    ];
    const names2 = ['芝麻信用', '蚂蚁保', '借呗', '网商贷', '网商银行'];
    const hints2 = <String?>['额度剩¥6000', null, '分期还款可用', null, null];

    final taps1 = <VoidCallback>[
      () => _push(const ZfbTotalAssetsNewPage()),
      () => _push(const ZfbBalancePage()),
      () => _push(const ZfbYuebaoPage()),
      () => _push(const ZfbAntCreditPayPage()),
      () => showAppToast(context, '余利宝 暂未开放'),
      () => showAppToast(context, '数字人民币 暂未开放'),
      () => showAppToast(context, '银行卡 暂未开放'),
      () => showAppToast(context, '我的信用卡 暂未开放'),
    ];
    final taps2 = <VoidCallback>[
      () => _push(const ZfbZhimaCreditPage()),
      () => showAppToast(context, '蚂蚁保 暂未开放'),
      () => _push(const ZfbBorrowMoneyPage()),
      () => showAppToast(context, '网商贷 暂未开放'),
      () => showAppToast(context, '网商银行 暂未开放'),
    ];

    return Column(
      children: [
        _whiteCard(child: _rowList(icons1, names1, hints1, taps1)),
        _whiteCard(child: _rowList(icons2, names2, hints2, taps2)),
        _whiteCard(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => showAppToast(context, '公益 暂未开放'),
            child:
                _plainRow(icon: RImg.meGongyi, title: '公益', hint: '长按可编辑'),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 34),
          child: SecureImage.asset(RImg.iconAliMineBottom,
              width: 89, height: 13, fit: BoxFit.contain),
        ),
      ],
    );
  }

  // ll_new：宫格 + 我的民生保障 / 企业服务 / 我的订单 / 更多服务
  Widget _llNew() {
    return Column(
      children: [
        _whiteCard(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(7, 14, 7, 4),
            child: zfbMineIconGrid([
              zfbMineGridItem(context, RImg.meMayibao, '蚂蚁保'),
              zfbMineGridItem(context, RImg.meJiebe, '借呗|信用贷',
                  sub: '分期还款可用',
                  subColor: const Color(0xFFFF8A00),
                  onTap: () => _push(const ZfbBorrowMoneyPage())),
              zfbMineGridItem(context, RImg.meZimaxy, '芝麻信用',
                  sub: '额度到¥6000',
                  onTap: () => _push(const ZfbZhimaCreditPage())),
              zfbMineGridItem(context, RImg.meYinhangka, '银行卡'),
              zfbMineGridItem(context, RImg.meYulibao, '余利宝'),
              zfbMineGridItem(context, RImg.meWangshangdai, '网商贷'),
              zfbMineGridItem(context, RImg.meWangshangyh, '网商银行'),
              zfbMineGridItem(context, RImg.meShuzirmb, '数字人民币'),
              zfbMineGridItem(context, RImg.meWodexyk, '我的信用卡'),
            ]),
          ),
        ),
        zfbMineSectionCard('我的民生保障', [
          zfbMineGridItem(context, RImg.meYibao, '医保'),
          zfbMineGridItem(context, RImg.meShebao, '社保'),
          zfbMineGridItem(context, RImg.meZhufanggjj, '公积金'),
          zfbMineGridItem(context, RImg.meJiuye, '就业',
              sub: '你的资料待完善', subColor: const Color(0xFF4C8DFF)),
        ]),
        zfbMineSectionCard('企业服务', [
          zfbMineGridItem(context, RImg.meQiyexy, '芝麻企业信用'),
          zfbMineGridItem(context, RImg.meZhengce, '政策信息'),
          zfbMineGridItem(context, RImg.meBanshi, '办事指南'),
          zfbMineGridItem(context, RImg.meQiyejy, '企业经营'),
        ]),
        zfbMineSectionCard('我的订单', [
          zfbMineGridItem(context, RImg.meDaifukuan, '待付款'),
          zfbMineGridItem(context, RImg.meJinxingzhong, '进行中/待使用'),
          zfbMineGridItem(context, RImg.meTuikuan, '退款/售后'),
          zfbMineGridItem(context, RImg.meQuanbudd, '全部订单'),
        ]),
        zfbMineMoreServices(),
      ],
    );
  }

  Widget _whiteCard({required Widget child}) {
    return Container(
      margin: const EdgeInsets.fromLTRB(7, 7, 7, 0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      clipBehavior: Clip.hardEdge,
      child: child,
    );
  }

  Widget _line() => Container(
      height: 1,
      margin: const EdgeInsets.only(left: 40),
      color: const Color(0xFFF5F5F5));

  // item_zfb_mine 42dp 行
  Widget _plainRow({
    required String icon,
    required String title,
    String? hint,
    Color? hintColor,
  }) {
    return SizedBox(
      height: 42,
      child: Row(
        children: [
          const SizedBox(width: 10),
          SecureImage.asset(icon, width: 25, height: 25, fit: BoxFit.contain),
          const SizedBox(width: 10),
          Text(title,
              style: const TextStyle(
                  fontSize: 17,
                  color: Color(0xFF3E3E3E),
                  fontFamily: 'SourceHanSans')),
          const Spacer(),
          if (hint != null)
            Text(hint,
                style: TextStyle(
                    fontSize: 15,
                    color: hintColor ?? const Color(0xFFACACAC),
                    fontFamily: 'SourceHanSans')),
          const SizedBox(width: 5),
          SecureImage.asset(RImg.iconAlipayMineBackBlack,
              width: 7, height: 12, fit: BoxFit.contain),
          const SizedBox(width: 10),
        ],
      ),
    );
  }
}
