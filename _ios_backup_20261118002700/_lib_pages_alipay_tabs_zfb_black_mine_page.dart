import 'dart:io';
import '../../../data/ios_preview_flag.dart';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../data/zfb_theme_store.dart';
import '../../../res/r_img.dart';
import '../../../widgets/common/ui.dart';
import '../../wechat/wx_create_dialogs.dart';
import '../zfb_ant_credit_pay_page.dart';
import '../zfb_balance_page.dart';
import '../zfb_bank_edit_page.dart';
import '../zfb_bill_list_page.dart';
import '../zfb_borrow_money_page.dart';
import '../zfb_setting_page.dart';
import '../zfb_total_assets_new_page.dart';
import '../zfb_vip_grade_page.dart';
import '../zfb_yuebao_page.dart';
import '../zfb_zhima_credit_page.dart';

/// 支付宝黑金版"我的"页（zfb_fm_zfb_main_4_black.xml + ZfbMain4BlackFragment）
class ZfbBlackMinePage extends StatefulWidget {
  const ZfbBlackMinePage({super.key});

  @override
  State<ZfbBlackMinePage> createState() => _ZfbBlackMinePageState();
}

class _ZfbBlackMinePageState extends State<ZfbBlackMinePage> {
  ZfbThemeStore get store => ZfbThemeStore.instance;

  @override
  void initState() {
    super.initState();
    // 对标 getData()：无用户时随机生成一个入库（本地直接预置）
    if (store.blackMineName.isEmpty) {
      final u = buildRandomUsers(1, idPrefix: 'zfbMine').first;
      store.blackMineHead = u.avatar;
      store.blackMineName = u.name;
    }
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
            // 背景：iOS 原IPA整图 194pt（V形完整、含星星装饰）；安卓 top1+top2 拼接
            // 注意：Stack 内不能用 Expanded，需包 Positioned.fill + Column
            if (Platform.isIOS || kIosPreview)
              Positioned.fill(
                child: Column(
                  children: [
                    // 原APK官方切图（无烧字），按194pt比例分段拉伸
                    SizedBox(
                      height: 76,
                      width: double.infinity,
                      child: Image.asset(RImg.iconAlipayBlackMineTop1Bg,
                          fit: BoxFit.fill),
                    ),
                    SizedBox(
                      height: 115,
                      width: double.infinity,
                      child: Image.asset(RImg.iconAlipayBlackMineTop2Bg,
                          fit: BoxFit.fill),
                    ),
                    const Expanded(
                        child: ColoredBox(color: Color(0xFFF5F5F5))),
                  ],
                ),
              )
            else
              Column(
                children: [
                  SizedBox(
                    height: 76,
                    width: double.infinity,
                    child: Image.asset(RImg.iconAlipayBlackMineTop1Bg,
                        fit: BoxFit.fill),
                  ),
                  SizedBox(
                    height: 97,
                    width: double.infinity,
                    child: Image.asset(RImg.iconAlipayBlackMineTop2Bg,
                        fit: BoxFit.fill),
                  ),
                  const Expanded(
                      child: ColoredBox(color: Color(0xFFF5F5F5))),
                ],
              ),
            // 原IPA（iOS）：用户信息区固定在标题栏下方不随内容滚动，
            // 仅白色内容区滚动；区块位置 = 标题栏底→白卡顶（78dp，无16间距）
            if (Platform.isIOS || kIosPreview)
              Column(
                children: [
                  const StatusBarSpacer(color: Colors.transparent),
                  _titleRow(),
                  _userBlock(),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, cons) => SingleChildScrollView(
                        padding: const EdgeInsets.only(bottom: 59),
                        physics: const ClampingScrollPhysics(),
                        child: _graySection(cons.maxHeight - 59),
                      ),
                    ),
                  ),
                ],
              )
            else ...[
              // 滚动内容（NestedScrollView marginBottom59 + fillViewport）
              Positioned.fill(
                child: LayoutBuilder(
                  builder: (context, cons) {
                    final topH = MediaQuery.of(context).padding.top + 50;
                    return SingleChildScrollView(
                      padding: const EdgeInsets.only(bottom: 59),
                      physics: const ClampingScrollPhysics(),
                      child: ConstrainedBox(
                        constraints:
                            BoxConstraints(minHeight: cons.maxHeight - 59),
                        child: Column(
                          children: [
                            SizedBox(height: topH),
                            const SizedBox(height: 16), // v_top_space2
                            _userBlock(),
                            _graySection(cons.maxHeight - 59 - topH - 16 - 78),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              // 悬浮顶栏 cl_title
              _floatingTitle(),
            ],
          ],
        );
      },
    );
  }

  // cl_title：status_bar + 50dp 行（整行上移 4）
  Widget _floatingTitle() {
    return Column(
      children: [
        const StatusBarSpacer(color: Colors.transparent),
        Transform.translate(offset: const Offset(0, -4), child: _titleRow()),
      ],
    );
  }

  /// 50dp 标题行：左 用户保护中心 / 右 新版切换+客服+设置
  Widget _titleRow() {
    return SizedBox(
      height: 50,
      child: Stack(
        children: [
              // ll_title_left：用户保护中心（无点击事件）
              Positioned(
                left: 15,
                top: 0,
                bottom: 0,
                child: Row(
                  children: [
                    const Text('用户保护中心',
                        style: TextStyle(
                            fontSize: 14,
                            color: Colors.white,
                            fontFamily: 'SourceHanSans')),
                    const SizedBox(width: 3),
                    Image.asset(RImg.icZhiRightMineBg,
                        width: 7,
                        height: 12,
                        color: Colors.white,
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
                    // img_right 设置
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _push(const ZfbSettingPage(jumpType: 2)),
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
    );
  }

  // cl_user：头像 + 名字 + 手机号 + 证件 + 右箭头（整区点击→编辑弹窗）
  // 原IPA（iOS）实测：头像60@left27/top3、名字left95/top8、胶囊行left95/top64
  // （电话胶囊+证件胶囊同行 y161-182pt，底色 #224A9D，高21pt）
  Widget _userBlock() {
    final ios = Platform.isIOS || kIosPreview;
    final avatarSize = ios ? 54.0 : 55.0;
    final avatarLeft = ios ? 24.0 : 20.0;
    final textLeft = ios ? 85.0 : 87.0;
    final capH = ios ? 21.0 : 20.0;
    final capColor = ios ? const Color(0xFF3D7BF0) : const Color(0xFF0E4CA3);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _showUserInfoDialog,
      child: Container(
        height: ios ? 80 : 78,
        padding: EdgeInsets.only(top: ios ? 0 : 5),
        color: Colors.transparent,
        child: Stack(
          children: [
            // 头像 55@left20/top1（iOS 60@left27/top3）
            Positioned(
              left: avatarLeft,
              top: ios ? 0 : 1,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(ios ? 7 : 6),
                child: store.blackMineHead.isEmpty
                    ? Image.asset(RImg.iconWechatDefaultHeadImage,
                        width: avatarSize, height: avatarSize, fit: BoxFit.cover)
                    : avatarImage(store.blackMineHead,
                        width: avatarSize, height: avatarSize),
              ),
            ),
            // 名字 17sp bold 白 marginTop6 marginStart12（iOS按原IPA再上移）
            Positioned(
              left: textLeft,
              top: ios ? 5 : 1 + 6,
              child: Text(store.blackMineName,
                  style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontFamily: 'SourceHanSans')),
            ),
            // 手机号胶囊 marginTop4 marginStart8（iOS top64 色实测 #224A9D）
            // 原IPA（图3）：电话白色文字无底，右侧证件亮蓝胶囊；安卓双胶囊对标原APK
            Positioned(
              left: textLeft,
              top: ios ? 32 : 1 + 6 + 23 + 4,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    height: ios ? capH : capH,
                    padding: ios
                        ? EdgeInsets.zero
                        : const EdgeInsets.only(left: 8, right: 6),
                    decoration: ios
                        ? null
                        : BoxDecoration(
                            color: capColor,
                            borderRadius: BorderRadius.circular(capH / 2),
                          ),
                    alignment: Alignment.center,
                    child: Text(_phoneMask,
                        style: TextStyle(
                            fontSize: ios ? 13 : 12,
                            color: Colors.white,
                            fontFamily: 'SourceHanSans')),
                  ),
                  SizedBox(width: ios ? 6 : 3),
                  // 证件胶囊 ll_document_holder（22.apk 结构：左图标+文字+右箭头；
                  // 尺寸按用户要求整体缩一档，与电话文本中线对齐）
                  Container(
                    height: 17,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: BoxDecoration(
                      color: capColor,
                      borderRadius: BorderRadius.circular(8.5),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset(RImg.iconAlipayMineDocumentHolderBg1,
                            width: 9, height: 9, fit: BoxFit.contain),
                        const SizedBox(width: 2),
                        const Text('证件',
                            style: TextStyle(
                                fontSize: 10.5,
                                color: Colors.white,
                                fontFamily: 'SourceHanSans')),
                        const SizedBox(width: 3),
                        Image.asset(RImg.iconAlipayMineBackWhite,
                            width: 5.5, height: 9.5, fit: BoxFit.contain),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // img_forward 6.76×12.4 right24 top27
            Positioned(
              right: 24,
              top: ios ? 30 : 5 + 27,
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
    final cardH = store.blackIsBusiness ? 85.0 : 42.0;
    final gradZoneH = cardH + 8 > 45 ? cardH + 8 : 45.0;
    return Container(
      constraints: BoxConstraints(minHeight: minHeight > 0 ? minHeight : 0),
      decoration: const BoxDecoration(
        color: Color(0xFFF5F5F5),
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      clipBehavior: Clip.hardEdge,
      child: Column(
        children: [
          // 渐变区 + 会员卡（marginTop7 → 上移到 marginTop2）
          Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: 45,
                child: Container(
                  decoration: const BoxDecoration(
                    borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                    color: Color(0xFFF5F5F5),
                  ),
                ),
              ),
              SizedBox(
                height: gradZoneH,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(7, 8, 7, 0),
                  child: _vipCard(),
                ),
              ),
            ],
          ),
          // ll_bill（对标参考图3：账单独立白卡，新旧版都显示）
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
                  const SizedBox(width: 8),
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

  // recy_items 列表（旧版对标参考图3：账单独立白卡 + 4 行资产列表）
  Widget _recyItems() {
    const icons = [
      RImg.iconAlipayMine2, // 总资产
      RImg.iconAlipayMine3, // 余额
      RImg.iconAlipayMine4, // 余额宝
      RImg.iconAlipayMine5, // 花呗
    ];
    const names = ['总资产', '余额', '余额宝', '花呗'];
    const routes = [1, 2, 3, 4]; // 对应 _onItemTap(isNew=false) 的 case
    return Column(
      children: [
        for (var i = 0; i < names.length; i++)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _onItemTap(false, routes[i]),
            child: Column(
              children: [
                _plainRow(
                  icon: icons[i],
                  title: names[i],
                  hint: (i == 0) ? '账号安全保障中' : null,
                  hintColor:
                      (i == 0) ? const Color(0xFF0BA194) : null,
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

  // ll_old：8 宫格 + 民生保障 + 底部 logo（对标参考图3）
  Widget _llOld() {
    const gridIcons = [
      RImg.iconAlipayMine9,  // 蚂蚁保
      RImg.iconAlipayMine10, // 借呗
      RImg.iconAlipayMine8,  // 芝麻信用
      RImg.iconAlipayMine7,  // 银行卡
      RImg.iconAlipayMine15, // 余利宝
      RImg.iconAlipayMine11, // 网商银行
      RImg.iconAlipayMine72, // 数字人民币（暂用占位）
      RImg.iconAlipayMine16, // 我的信用卡（暂用商家服务占位）
    ];
    const gridNames = ['蚂蚁保', '借呗', '芝麻信用', '银行卡', '余利宝', '网商银行', '数字人民币', '我的信用卡'];
    const gridRoutes = ['ant', 'borrow', 'zhima', 'bank', 'yulibao', 'wangshang', 'digital', 'credit'];

    const msIcons = [
      RImg.iconAlipayMine122, // 医保（暂用占位）
      RImg.iconAlipayMine72,  // 社保（暂用占位）
      RImg.iconAlipayMine14,  // 住房公积金（暂用占位）
      RImg.iconAlipayMine13,  // 就业（暂用占位）
    ];
    const msNames = ['医保', '社保', '住房公积金', '就业'];

    return Column(
      children: [
        // 8 宫格白卡
        _whiteCard(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(7, 12, 7, 12),
            child: GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 4,
              mainAxisSpacing: 14,
              crossAxisSpacing: 0,
              children: List.generate(8, (idx) {
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _onGridTap(gridRoutes[idx]),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(gridIcons[idx],
                          width: 36, height: 36, fit: BoxFit.contain),
                      const SizedBox(height: 6),
                      Text(gridNames[idx],
                          style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF3E3E3E),
                              fontFamily: 'SourceHanSans')),
                    ],
                  ),
                );
              }),
            ),
          ),
        ),
        // 民生保障白卡
        _whiteCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(14, 14, 0, 8),
                child: Text('民生保障',
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF3E3E3E),
                        fontFamily: 'SourceHanSans')),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(7, 6, 7, 12),
                child: GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 4,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 0,
                  children: List.generate(4, (idx) {
                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        showAppToast(context, '${msNames[idx]} 暂未开放');
                      },
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: const Color(0xFFEAF2FF),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Image.asset(msIcons[idx],
                                width: 24, height: 24, fit: BoxFit.contain),
                          ),
                          const SizedBox(height: 6),
                          Text(msNames[idx],
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF3E3E3E),
                                  fontFamily: 'SourceHanSans')),
                        ],
                      ),
                    );
                  }),
                ),
              ),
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

  // 8 宫格跳转（参考图3）
  void _onGridTap(String key) {
    switch (key) {
      case 'ant': // 蚂蚁保
      case 'borrow': // 借呗
      case 'zhima':
        _push(const ZfbZhimaCreditPage());
        break;
      case 'bank':
        _push(const ZfbBankEditPage());
        break;
      case 'yulibao':
      case 'wangshang':
      case 'digital':
      case 'credit':
        showAppToast(context, '该功能暂未开放');
        break;
    }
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

  // cp2 用户信息编辑弹窗（dialog_zfb_user_info.xml）
  void _showUserInfoDialog() => showZfbUserInfoDialog(context);
}

/// cp2 用户信息编辑弹窗（dialog_zfb_user_info.xml），黑金/正常两版共用
Future<void> showZfbUserInfoDialog(BuildContext context) {
  final store = ZfbThemeStore.instance;
  return showDialog(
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
                              ? Image.asset(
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
                                child: Image.asset(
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
                                child: Image.asset(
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
