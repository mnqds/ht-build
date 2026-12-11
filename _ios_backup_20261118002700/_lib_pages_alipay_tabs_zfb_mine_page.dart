import 'package:flutter/material.dart';

import '../../../data/zfb_theme_store.dart';
import '../../../res/r_img.dart';
import '../../../widgets/common/ui.dart';
import '../../wechat/wx_create_dialogs.dart';
import '../zfb_ant_credit_pay_page.dart';
import '../zfb_balance_page.dart';
import '../zfb_bill_list_page.dart';
import '../zfb_borrow_money_page.dart';
import '../zfb_setting_page.dart';
import '../zfb_total_assets_new_page.dart';
import '../zfb_vip_grade_page.dart';
import '../zfb_yuebao_page.dart';
import '../zfb_zhima_credit_page.dart';
import 'zfb_black_mine_page.dart' show showZfbUserInfoDialog;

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
                padding: const EdgeInsets.only(bottom: 59),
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
                                fontSize: 14,
                                color: Color(0xFFABD7FF),
                                fontFamily: 'SourceHanSans')),
                        const SizedBox(width: 3),
                        Image.asset(RImg.icZhiRightMineBg,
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
                        child: Image.asset(RImg.iconAlipayMineServiceBg,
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
                            child: Image.asset(RImg.iconSettingAli,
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
                    ? Image.asset(RImg.iconWechatDefaultHeadImage,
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
                        Image.asset(RImg.iconAlipayMineDocumentHolderBg1,
                            width: 11, height: 11, fit: BoxFit.contain),
                        const SizedBox(width: 2),
                        const Text('证件',
                            style: TextStyle(
                                fontSize: 12,
                                color: Colors.white,
                                fontFamily: 'SourceHanSans')),
                        const SizedBox(width: 3),
                        Image.asset(RImg.iconAlipayMineBackWhite,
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
              child: Image.asset(RImg.iconAlipayMineBackWhite,
                  width: 6.76, height: 12.4, fit: BoxFit.contain),
            ),
          ],
        ),
      ),
    );
  }

  // 灰区（radius_f5f5f5_16_top + 顶部 45dp 渐变）
  Widget _graySection(double minHeight) {
    final cardH = store.blackIsBusiness ? 84.0 : 42.0;
    final gradZoneH = cardH + 7 > 45 ? cardH + 7 : 45.0;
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
          // ll_bill（isNew 时可见）
          if (store.blackIsNew)
            _whiteCard(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _push(const ZfbBillListPage()),
                child: _plainRow(icon: RImg.iconAlipayMine1, title: '账单'),
              ),
            ),
          // recy_items
          _whiteCard(child: _recyItems()),
          // ll_old / ll_new
          if (store.blackIsNew) _llNew() else _llOld(),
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
                  Image.asset(RImg.iconAlipayMine0,
                      width: 25, height: 25, fit: BoxFit.contain),
                  const SizedBox(width: 10),
                  const Text('支付宝会员',
                      style: TextStyle(
                          fontSize: 16,
                          color: Color(0xFF3E3E3E),
                          fontFamily: 'SourceHanSans')),
                  const SizedBox(width: 10),
                  Image.asset(_gradeImg,
                      width: 53, height: 15, fit: BoxFit.fill),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text('${store.blackJifen}积分待领取',
                        textAlign: TextAlign.end,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFFACACAC),
                            fontFamily: 'SourceHanSans')),
                  ),
                  const SizedBox(width: 5),
                  Image.asset(RImg.iconAlipayMineBackBlack,
                      width: 7, height: 12, fit: BoxFit.contain),
                  const SizedBox(width: 10),
                ],
              ),
            ),
            // v_tab1_line + ll_merchant1（isBusiness 控制）
            if (store.blackIsBusiness) ...[
              Container(
                  height: 1,
                  margin: const EdgeInsets.only(left: 40),
                  color: const Color(0xFFF5F5F5)),
              SizedBox(
                height: 42,
                child: Row(
                  children: [
                    const SizedBox(width: 10),
                    Padding(
                      padding: const EdgeInsets.all(1),
                      child: Image.asset(RImg.iconAlipayMine16,
                          width: 23, height: 23, fit: BoxFit.contain),
                    ),
                    const SizedBox(width: 10),
                    const Text('商家服务',
                        style: TextStyle(
                            fontSize: 16,
                            color: Color(0xFF3E3E3E),
                            fontFamily: 'SourceHanSans')),
                    const SizedBox(width: 10),
                    const SizedBox(width: 53, height: 15),
                    const SizedBox(width: 10),
                    const Spacer(),
                    const SizedBox(width: 5),
                    Image.asset(RImg.iconAlipayMineBackBlack,
                        width: 7, height: 12, fit: BoxFit.contain),
                    const SizedBox(width: 10),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // recy_items 列表
  Widget _recyItems() {
    final isNew = store.blackIsNew;
    final icons = isNew
        ? const [
            RImg.iconAlipayMine2,
            RImg.iconAlipayMine3,
            RImg.iconAlipayMine4,
            RImg.iconAlipayMine5,
          ]
        : const [
            RImg.iconAlipayMine1,
            RImg.iconAlipayMine2,
            RImg.iconAlipayMine3,
            RImg.iconAlipayMine4,
            RImg.iconAlipayMine5,
            RImg.icYulibao,
            RImg.iconAlipayMine15,
            RImg.iconAlipayMine7,
          ];
    final names = isNew
        ? const ['总资产', '余额', '余额宝', '花呗']
        : const ['账单', '总资产', '余额', '余额宝', '花呗', '余利宝', '数字人民币', '银行卡'];
    return Column(
      children: [
        for (var i = 0; i < names.length; i++)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _onItemTap(isNew, i),
            child: Column(
              children: [
                _plainRow(
                  icon: icons[i],
                  title: names[i],
                  hint: (!isNew && i == 1) ? '账号安全保障中' : null,
                  hintColor:
                      (!isNew && i == 1) ? const Color(0xFF0BA194) : null,
                ),
                Container(
                    height: 1,
                    margin: const EdgeInsets.only(left: 40),
                    color: const Color(0xFFF5F5F5)),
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

  // ll_old：双卡 + 底部图
  Widget _llOld() {
    return Column(
      children: [
        _whiteCard(
          child: Column(
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _push(const ZfbZhimaCreditPage()),
                child: _plainRow(
                    icon: RImg.iconAlipayMine8, title: '芝麻信用'),
              ),
              _line(),
              _plainRow(icon: RImg.iconAlipayMine9, title: '蚂蚁保'),
              _line(),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _push(const ZfbBorrowMoneyPage()),
                child:
                    _plainRow(icon: RImg.iconAlipayMine10, title: '借呗'),
              ),
              _line(),
              _plainRow(icon: RImg.iconAlipayMine11, title: '网商银行'),
            ],
          ),
        ),
        _whiteCard(
          child: Column(
            children: [
              _plainRow(icon: RImg.iconAlipayMine12, title: '我的小程序'),
              _line(),
              _plainRow(icon: RImg.iconAlipayMine13, title: '支付宝公益'),
              _line(),
              _plainRow(icon: RImg.iconAlipayMine14, title: '我的客服'),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 34),
          child: Image.asset(RImg.iconAliMineBottom,
              width: 89, height: 13, fit: BoxFit.contain),
        ),
      ],
    );
  }

  // ll_new：新版表格图（iv_table1..6）
  Widget _llNew() {
    return Column(
      children: [
        // iv_table1 134dp + 4 等分点击区（v_tab2→借呗 v_tab3→芝麻信用）
        Padding(
          padding: const EdgeInsets.fromLTRB(7, 7, 7, 0),
          child: Stack(
            children: [
              Image.asset(RImg.iconAlipayMineNewTable1,
                  width: double.infinity, height: 134, fit: BoxFit.fill),
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: 67,
                child: Row(
                  children: [
                    const Expanded(child: SizedBox()),
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _push(const ZfbBorrowMoneyPage()),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _push(const ZfbZhimaCreditPage()),
                      ),
                    ),
                    const Expanded(child: SizedBox()),
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(7, 7, 7, 0),
          child: Image.asset(RImg.iconAlipayMineNewTable2,
              width: double.infinity, height: 97, fit: BoxFit.fill),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(7, 7, 7, 0),
          child: Image.asset(RImg.iconAlipayMineNewTable3,
              width: double.infinity, height: 97, fit: BoxFit.fill),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.only(left: 7, top: 6),
            child: Image.asset(RImg.iconAlipayMineNewTable4,
                width: 45, height: 15, fit: BoxFit.contain),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 7),
                  child: Image.asset(RImg.iconAlipayMineNewTable5,
                      height: 145, fit: BoxFit.fill),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 7),
                  child: Image.asset(RImg.iconAlipayMineNewTable6,
                      height: 145, fit: BoxFit.fill),
                ),
              ),
            ],
          ),
        ),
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
          Image.asset(icon, width: 25, height: 25, fit: BoxFit.contain),
          const SizedBox(width: 10),
          Text(title,
              style: const TextStyle(
                  fontSize: 16,
                  color: Color(0xFF3E3E3E),
                  fontFamily: 'SourceHanSans')),
          const Spacer(),
          if (hint != null)
            Text(hint,
                style: TextStyle(
                    fontSize: 14,
                    color: hintColor ?? const Color(0xFFACACAC),
                    fontFamily: 'SourceHanSans')),
          const SizedBox(width: 5),
          Image.asset(RImg.iconAlipayMineBackBlack,
              width: 7, height: 12, fit: BoxFit.contain),
          const SizedBox(width: 10),
        ],
      ),
    );
  }
}
