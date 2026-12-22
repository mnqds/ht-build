import 'package:flutter/material.dart';
import '../../data/wx_wallet_store.dart';
import '../../res/dark_assets.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import 'wx_bill_create_page.dart';
import 'wx_bill_detail_page.dart';
import 'wx_bill_statistics_page.dart';
import '../../res/app_transitions.dart';
import '../../res/secure_assets.dart';

/// 微信-账单列表（对标 wei_act_bill_list.xml + BillListActivity）
class WxBillListPage extends StatefulWidget {
  const WxBillListPage({super.key});

  @override
  State<WxBillListPage> createState() => _WxBillListPageState();
}

class _WxBillListPageState extends State<WxBillListPage> {
  int _filter = 0; // 0=全部，其余见 _typeValues

  static const List<String> _typeNames = [
    '全部', '红包', '转账', '群收款', '二维码收付款', '商户消费', '充值提现', '信用卡还款', '有退款',
  ];
  static const List<int> _typeValues = [0, 1, 2, 3, 4, 5, 8, 9, 10];

  /// 对标 onItemSelect：全部 → "全部账单"，其余 → 类型原名
  String get _filterName {
    if (_filter == 0) return '全部账单';
    return _typeNames[_typeValues.indexOf(_filter)];
  }

  /// 筛选弹窗（对标 dialog_bill_type.xml + dialog_bill_type_item.xml，3 列网格）
  void _pickFilter() {
    showAppDialog<void>(
      context: context,
      barrierColor: const Color(0x66000000),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        insetPadding: EdgeInsets.zero,
        alignment: Alignment.bottomCenter,
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: dcCard,
            borderRadius: BorderRadius.vertical(top: Radius.circular(13)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 头部 60dp：× + 标题
              SizedBox(
                height: 60,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Text('选择筛选项',
                        style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: dc(0xFF2D2D2E),
                            fontFamily: 'SourceHanSans')),
                    Positioned(
                      left: 19,
                      top: 0,
                      bottom: 0,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => Navigator.pop(ctx),
                        child: Padding(
                          padding: const EdgeInsets.all(5),
                          child: SecureImage.asset(RImg.icBillClose,
                              width: 18, height: 18, fit: BoxFit.contain),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // 网格：3 列，每格 58dp + margin3（对标 dialog_bill_type_item.xml）
              Padding(
                padding: const EdgeInsets.only(left: 19, right: 19, bottom: 19),
                child: Column(
                  children: [
                    for (var r = 0; r < 3; r++)
                      Row(
                        children: [
                          for (var c = 0; c < 3; c++)
                            Expanded(
                              child: _gridItem(ctx, _typeNames[r * 3 + c],
                                  _typeValues[r * 3 + c]),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _gridItem(BuildContext ctx, String name, int value) {
    final selected = _filter == value;
    return Padding(
      padding: const EdgeInsets.all(3),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          Navigator.pop(ctx);
          setState(() => _filter = value);
        },
        child: Container(
          height: 58,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color:
                selected ? dc(0xFFE4FAEF) : dc(0xFFF1F2F3),
            borderRadius: BorderRadius.circular(3),
            border: Border.all(
                color: selected
                    ? const Color(0xFF34BE77)
                    : Colors.transparent,
                width: 1),
          ),
          child: Padding(
            padding: const EdgeInsets.all(3),
            child: Text(name,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: TextStyle(
                    fontSize: 13,
                    color: selected
                        ? const Color(0xFF11B762)
                        : dc(0xFF1E1F21),
                    fontFamily: 'SourceHanSans')),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      child: Scaffold(
        backgroundColor: dc(0xFFEFEFEF),
        body: Column(
          children: [
            _titleBar(context),
            _filterBar(context),
            Container(height: 1, color: dc(0xFFEDEDED)),
            Expanded(
              child: ListenableBuilder(
                listenable: WxWalletStore.instance,
                builder: (context, _) {
                  final all = WxWalletStore.instance.bills;
                  final list = _filter == 0
                      ? all
                      : all.where((b) => b.type == _filter).toList();
                  if (list.isEmpty) {
                    return Center(
                      child: Text('暂无账单',
                          style: TextStyle(
                              fontSize: 15,
                              color: dc(0xFFA5A5A5),
                              fontFamily: 'SourceHanSans')),
                    );
                  }
                  return ListView(
                    padding: EdgeInsets.zero,
                    children: _buildRows(list),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 按月份分组：每组先插一条月份头（item_bill_list_type_head），再排账单项
  List<Widget> _buildRows(List<BillDetail> list) {
    final rows = <Widget>[];
    int? curYear, curMonth;
    var headerIdx = -1; // 当前月份头在 rows 中的下标
    var outMoney = 0, inMoney = 0;
    for (var i = 0; i < list.length; i++) {
      final b = list[i];
      if (curYear != b.time.year || curMonth != b.time.month) {
        // 结算上一组累计，回填月份头
        if (headerIdx >= 0) {
          rows[headerIdx] = _monthHead(curYear!, curMonth!, outMoney, inMoney);
        }
        curYear = b.time.year;
        curMonth = b.time.month;
        outMoney = 0;
        inMoney = 0;
        headerIdx = rows.length;
        rows.add(const SizedBox()); // 占位，稍后替换为带累计的头
      }
      if (b.changeType == 0) {
        outMoney += b.money;
      } else {
        inMoney += b.money;
      }
      rows.add(_item(b));
    }
    if (headerIdx >= 0) {
      rows[headerIdx] = _monthHead(curYear!, curMonth!, outMoney, inMoney);
    }
    return rows;
  }

  String _money(int cents) => (cents / 100).toStringAsFixed(2);

  Widget _monthHead(int year, int month, int outMoney, int inMoney) {
    // 二维码收付款筛选时用「转出/收到」（对标 setTopInfo）
    final isQr = _filter == 4;
    final label1 = isQr ? '转出' : '支出';
    final label2 = isQr ? '收到' : '收入';
    final hasData = outMoney > 0 || inMoney > 0;
    return Container(
      height: 50,
      color: dc(0xFFEFEFEF),
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Row(
        children: [
          Text('$year年$month月',
              style: TextStyle(
                  fontSize: 17,
                  color: dc(0xFF333333),
                  fontFamily: 'SourceHanSans')),
          const SizedBox(width: 5),
          SecureImage.asset(RImg.icBillArrowDown,
              width: 10, height: 7, fit: BoxFit.contain),
          const Spacer(),
          if (hasData)
            Text('$label1¥${_money(outMoney)} $label2¥${_money(inMoney)}',
                style: TextStyle(
                    fontSize: 12,
                    color: dc(0xFF868686),
                    fontFamily: 'SourceHanSans')),
        ],
      ),
    );
  }

  Widget _item(BillDetail b) {
    final out = b.changeType == 0;
    final sign = out ? '-' : '+';
    // 原 BillListActivity$a：点击账单项 → BillDetailActivity 详情页
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        Navigator.of(context).push(AppPageRoute(
          builder: (_) => WxBillDetailPage(
            type: b.type,
            changeType: b.changeType,
            title: _title(b),
            moneyCents: b.money,
            peerAvatar: b.peerAvatar,
            transferTime: b.time,
            collectTime: b.time,
          ),
        ));
      },
      child: Container(
        height: 73,
        color: dcCard,
        child: Stack(
          children: [
            Row(
              children: [
                const SizedBox(width: 15),
                _head(b),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 15),
                      Row(
                        children: [
                          Expanded(
                            child: Text(_title(b),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    fontSize: 15,
                                    color: dc(0xFF333333),
                                    fontFamily: 'SourceHanSans')),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(left: 5, right: 15),
                            child: Text(
                                '$sign${(b.money / 100).toStringAsFixed(2)}',
                                style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                    color: out
                                        ? dc(0xFF333333)
                                        : const Color(0xFFEFB129),
                                    fontFamily: 'WeChatSans',
                                    fontFamilyFallback: const [
                                      'SourceHanSans'
                                    ])),
                          ),
                        ],
                      ),
                      const SizedBox(height: 7),
                      Text(_timeText(b.time),
                          style: TextStyle(
                              fontSize: 13,
                              color: dc(0xFFA5A5A5),
                              fontFamily: 'SourceHanSans')),
                    ],
                  ),
                ),
              ],
            ),
            Positioned(
              left: 74,
              right: 0,
              bottom: 0,
              child: SizedBox(
                  height: 0.5, child: ColoredBox(color: dc(0xFFE5E5E5))),
            ),
          ],
        ),
      ),
    );
  }

  /// 账单头（对标 adapter：按 billHead 圆形裁切；红包=hongbao，转账=对方头像）
  Widget _head(BillDetail b) {
    if (b.type == 1) {
      return ClipOval(
        child: SecureImage.asset(RImg.hongbao,
            width: 44, height: 44, fit: BoxFit.cover),
      );
    }
    if (b.type == 2) {
      return ClipOval(
        child: avatarImage(b.peerAvatar ?? RImg.iconWechatDefaultHeadImage,
            width: 44, height: 44, fit: BoxFit.cover),
      );
    }
    return _icon(b.type);
  }

  /// 账单标题（对标 adapter onBindViewHolder）
  String _title(BillDetail b) {
    final out = b.changeType == 0;
    switch (b.type) {
      case 1:
        return out ? '微信红包-发给${b.title}' : '微信红包-来自${b.title}';
      case 2:
        return out ? '转账-转给${b.title}' : '转账-来自${b.title}';
      case 3:
        return '群收款-${b.title}';
      case 4:
        return out ? '扫二维码付款-给${b.title}' : '二维码收款-来自${b.title}';
      default:
        return b.title;
    }
  }

  /// 账单类型图标（非 1/2 时用灰底类型图标）
  Widget _icon(int type) {
    String asset;
    switch (type) {
      case 1:
        asset = RImg.iconWechatDialog2; // 红包
        break;
      case 2:
        asset = RImg.iconWechatMoreboardTransMoney; // 转账
        break;
      case 5:
        asset = RImg.iconWechatMoreboardGift; // 商户消费
        break;
      case 8:
        asset = RImg.iconWechatLooseChange; // 充值提现
        break;
      default:
        asset = RImg.iconWechatPayDetailTop;
    }
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: dc(0xFFE5E5E5),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: SecureImage.asset(asset, width: 24, height: 24, fit: BoxFit.contain),
    );
  }

  /// 时间格式对标 c0.getTimeText1：M月d日 HH:mm
  String _timeText(DateTime t) {
    String p2(int v) => v.toString().padLeft(2, '0');
    return '${t.month}月${t.day}日 ${p2(t.hour)}:${p2(t.minute)}';
  }

  Widget _titleBar(BuildContext context) {
    return Column(
      children: [
        StatusBarSpacer(color: dc(0xFFEFEFEF)),
        SizedBox(
          height: 50,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Center(
                child: Text('账单',
                    style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: dc(0xFF333333),
                        fontFamily: 'WeChatSans',
                        fontFamilyFallback: ['SourceHanSans'])),
              ),
              // 左：关闭（icon_wechat_close 45dp / padding10）
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.maybePop(context),
                  child: Container(
                    width: 45,
                    height: 45,
                    padding: const EdgeInsets.all(10),
                    alignment: Alignment.center,
                    child: SecureImage.asset(RImg.iconWechatClose,
                        fit: BoxFit.contain),
                  ),
                ),
              ),
              // 右：更多（icon_more 50dp / padding15）→ 添加账单（对标 BillListActivity$b）
              Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    Navigator.of(context).push(AppPageRoute(
                      builder: (_) => const WxBillCreatePage(),
                    ));
                  },
                  child: Container(
                    width: 50,
                    height: 50,
                    padding: const EdgeInsets.all(15),
                    alignment: Alignment.center,
                    child: SecureImage.asset(da(RImg.iconMore), fit: BoxFit.contain),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// 筛选条（对标 rl_top：全部账单胶囊 + 查找交易 + 收支统计）
  Widget _filterBar(BuildContext context) {
    return Container(
      color: dc(0xFFEFEFEF),
      padding: const EdgeInsets.only(
          left: 15, right: 10, top: 16, bottom: 16),
      child: Row(
        children: [
          // tv_bill_type
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _pickFilter,
            child: Container(
              height: 33,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: dc(0xFFE4E4E4),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_filterName,
                      style: TextStyle(
                          fontSize: 13,
                          color: dc(0xFF333333),
                          fontFamily: 'SourceHanSans')),
                  const SizedBox(width: 5),
                  SecureImage.asset(RImg.icBillDown,
                      width: 9, height: 5, fit: BoxFit.contain),
                ],
              ),
            ),
          ),
          // line2 竖分割
          Container(
            width: 1,
            height: 14,
            margin: const EdgeInsets.symmetric(horizontal: 7),
            color: dc(0xFFEDEDED),
          ),
          // rcl_search 查找交易
          Container(
            height: 33,
            padding: const EdgeInsets.only(left: 14, right: 12),
            decoration: BoxDecoration(
              color: dc(0xFFE4E4E4),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SecureImage.asset(RImg.iconBottomSearch,
                    width: 13, height: 13, fit: BoxFit.contain),
                const SizedBox(width: 6),
                Text('查找交易',
                    style: TextStyle(
                        fontSize: 13,
                        color: dc(0xFF333333),
                        fontFamily: 'SourceHanSans')),
              ],
            ),
          ),
          const Spacer(),
          // tv_statistics 收支统计 + iv_right
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              Navigator.of(context).push(AppPageRoute(
                builder: (_) => const WxBillStatisticsPage(),
              ));
            },
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('收支统计',
                    style: TextStyle(
                        fontSize: 13,
                        color: dc(0xFF868686),
                        fontFamily: 'SourceHanSans')),
                const SizedBox(width: 3),
                SecureImage.asset(RImg.icBillRight,
                    width: 7, height: 10, fit: BoxFit.contain),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
