import 'package:flutter/material.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 微信-账单详情（对标 wei_act_bill_detail.xml + BillDetailActivity.updateBillInfo）
class WxBillDetailPage extends StatelessWidget {
  /// 账单类型：1=红包 2=转账 4=二维码收付款 5=商户消费
  final int type;

  /// 0=支出 1=收入
  final int changeType;

  /// 标题（微信红包-发给X / 转账-转给X / 扫二维码付款-给X / 原样）
  final String title;

  /// 金额（分）
  final int moneyCents;

  /// 图标资源（type2/4/5 = 对方头像 circleCrop；type1 = hongbao）
  final String? peerAvatar;

  /// 转账说明（type2，默认「微信转账」）
  final String explain;

  /// 支付方式（默认「零钱」）
  final String payMethodText;

  /// 转账/支付时间
  final DateTime transferTime;

  /// 收款时间（type2 显示）
  final DateTime? collectTime;

  /// 单号（空则按时间生成）
  final String orderNo;

  /// 收款方备注（type4/5）
  final String remark;

  /// 商品（type5）
  final String goodsName;

  /// 商户全称（type5）
  final String shopName;

  const WxBillDetailPage({
    super.key,
    required this.type,
    required this.changeType,
    required this.title,
    required this.moneyCents,
    this.peerAvatar,
    this.explain = '微信转账',
    this.payMethodText = '零钱',
    required this.transferTime,
    this.collectTime,
    this.orderNo = '',
    this.remark = '',
    this.goodsName = '',
    this.shopName = '',
  });

  bool get _out => changeType == 0;

  /// 当前状态（updateBillInfo z1）
  String get _status {
    switch (type) {
      case 1:
        return _out ? '支付成功' : '已存入零钱';
      case 2:
        return _out ? '对方已收钱' : '已存入零钱';
      case 4:
        return _out ? '支付成功' : '已收钱';
      default:
        return _out ? '支付成功' : '已存入零钱';
    }
  }

  /// 单号标签（E1）：type1/5=交易单号，type2/4=转账单号
  String get _orderLabel => (type == 1 || type == 5) ? '交易单号' : '转账单号';

  /// 时间行标签（o1）：type1/5=支付时间，type2/4=转账时间
  String get _timeLabel => (type == 1 || type == 5) ? '支付时间' : '转账时间';

  /// 账单服务（updateBillInfo 各 type 分支）
  List<(String, String)> get _services {
    switch (type) {
      case 1:
        return _out ? [('对订单有疑惑', RImg.icBillMenuBg1)] : const [];
      case 2:
        return _out
            ? const [
                ('对订单有疑惑', RImg.icBillMenuBg1),
                ('定位到聊天位置', RImg.icBillMenuBg2),
                ('申请转账电子凭证', RImg.icBillMenuBg3),
                ('查看往来转账', RImg.icBillMenuBg4),
              ]
            : const [
                ('定位到聊天位置', RImg.icBillMenuBg2),
                ('申请转账电子凭证', RImg.icBillMenuBg3),
                ('查看往来转账', RImg.icBillMenuBg4),
              ];
      case 4:
        return _out
            ? const [
                ('对订单有疑惑', RImg.icBillMenuBg1),
                ('发起群收款', RImg.icBillMenuBg5),
                ('申请电子凭证', RImg.icBillMenuBg3),
              ]
            : const [('申请电子凭证', RImg.icBillMenuBg3)];
      case 5:
        return _out
            ? const [
                ('对订单有疑惑', RImg.icBillMenuBg1),
                ('发起群收款', RImg.icBillMenuBg5),
                ('在此商户的交易', RImg.icBillMenuBg8),
                ('申请电子凭证', RImg.icBillMenuBg3),
              ]
            : const [
                ('发起群收款', RImg.icBillMenuBg5),
                ('在此商户的交易', RImg.icBillMenuBg8),
                ('申请电子凭证', RImg.icBillMenuBg3),
              ];
      default:
        return const [];
    }
  }

  /// 单号（对标 BillDetailActivity：31+ 位长数字，按 tv_order_number 宽度自然折行）
  String _chainNo(String head) {
    final t = transferTime;
    String p2(int v) => v.toString().padLeft(2, '0');
    return '$head${t.year}${p2(t.month)}${p2(t.day)}'
        '${t.millisecondsSinceEpoch}';
  }

  String get _orderNoText =>
      orderNo.isNotEmpty ? orderNo : _chainNo('10000500012');

  /// 商户单号（type1 红包 out / type5 商户消费）
  String get _merchantNoText => _chainNo('10000500012');

  @override
  Widget build(BuildContext context) {
    final sign = _out ? '-' : '+';
    final amount = '$sign${(moneyCents / 100).toStringAsFixed(2)}';
    final rows = <Widget>[
      _row('当前状态', _status),
      if (type == 1)
        _row('红包详情', '查看', valueColor: dc(0xFF5D6C93)),
      // type2 字段顺序对标原APK实际渲染（截图）：
      // 当前状态 → 转账说明 → 转账时间 → 收款时间 → 支付方式 → 转账单号
      if (type == 2) ...[
        _row('转账说明', explain),
        _row('转账时间', _fmt(transferTime)),
        _row('收款时间', _fmt(collectTime ?? transferTime)),
      ],
      if (type == 5 && goodsName.isNotEmpty) _row('商品', goodsName),
      if (type == 5 && shopName.isNotEmpty) _row('商户全称', shopName),
      // 时间行（type1/5 在支付方式前，type4 在支付方式后）
      if (type == 1 || type == 5) _row(_timeLabel, _fmt(transferTime)),
      if (type == 4 && _out && remark.isNotEmpty) _row('收款方备注', remark),
      _row('支付方式', payMethodText),
      if (type == 4) _row(_timeLabel, _fmt(transferTime)),
      _row(_orderLabel, _orderNoText),
      // 商户单号（对标 ll_commercial_tenant，红包/商户消费显示）
      if (type == 1 || type == 5) _row('商户单号', _merchantNoText),
    ];

    return PageAnnotated(
      child: Scaffold(
        backgroundColor: dc(0xFFEFEFEF), // we_chat_top
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              _topBar(context),
              Container(height: 1, color: dc(0xFFEDEDED)),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // 白色内容卡（we_chat_mine_frame）
                    Container(
                      width: double.infinity,
                      color: dcCard,
                      child: Column(
                        children: [
                          const SizedBox(height: 22),
                          Center(child: _icon()),
                          const SizedBox(height: 9),
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 28),
                            child: Text(title,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    fontSize: 15,
                                    color: dc(0xFF333333),
                                    fontFamily: 'SourceHanSans')),
                          ),
                          const SizedBox(height: 26),
                          Text(amount,
                              style: TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                  color: dc(0xFF333333),
                                  fontFamily: 'SourceHanSans')),
                          const SizedBox(height: 45),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 28),
                            child: Container(
                                height: 1, color: dc(0xFFEDEDED)),
                          ),
                          const SizedBox(height: 21),
                          ...rows,
                          const SizedBox(height: 40),
                          // 账单服务（ll_bill_sever，服务列表为空时不显示）
                          if (_services.isNotEmpty) _billService(),
                        ],
                      ),
                    ),
                    // 底部灰区（对标 tv_bottom：background we_chat_top）
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.only(top: 25, bottom: 18),
                      child: Text('本服务由财付通提供',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 11,
                              color: dc(0xFFA6A6A6),
                              fontFamily: 'SourceHanSans')),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }

  /// 账单图标（updateBillInfo：type1=hongbao，其余=billHead 头像 circleCrop）
  Widget _icon() {
    if (type == 1) {
      return SecureImage.asset(RImg.hongbao, width: 43, height: 43, fit: BoxFit.fill);
    }
    return ClipOval(
      child: avatarImage(
          peerAvatar ?? RImg.iconWechatDefaultHeadImage,
          width: 43,
          height: 43,
          fit: BoxFit.cover),
    );
  }

  /// 时间格式对标 k12.getTimeText5：SimpleDateFormat("yyyy年M月d日 HH:mm:ss")
  String _fmt(DateTime? d) {
    if (d == null) return '';
    String p2(int v) => v.toString().padLeft(2, '0');
    return '${d.year}年${d.month}月${d.day}日'
        ' ${p2(d.hour)}:${p2(d.minute)}:${p2(d.second)}';
  }

  Widget _row(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.only(left: 28, right: 28, top: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 70,
            child: Text(label,
                style: TextStyle(
                    fontSize: 12,
                    color: dc(0xFF8A8A8A),
                    fontFamily: 'SourceHanSans')),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(value,
                style: TextStyle(
                    fontSize: 12,
                    color: valueColor ?? dc(0xFF333333),
                    fontFamily: 'SourceHanSans')),
          ),
        ],
      ),
    );
  }

  /// 账单服务区域：原版 BillDetailActivity 用 GridLayoutManager(this, 2)
  /// 两列横排（item_bill_detail_sever.xml），奇数个时最后一行左列
  Widget _billService() {
    final services = _services;
    final rows = <Widget>[];
    for (var i = 0; i < services.length; i += 2) {
      final a = services[i];
      final b = i + 1 < services.length ? services[i + 1] : null;
      rows.add(Row(
        children: [
          Expanded(child: _serviceItem(a.$1, a.$2)),
          if (b != null) Expanded(child: _serviceItem(b.$1, b.$2)),
          if (b == null) const Spacer(),
        ],
      ));
    }
    return Container(
      width: double.infinity,
      color: dcCard,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(height: 10, color: dc(0xFFEFEFEF)),
          Padding(
            padding: EdgeInsets.only(left: 28, top: 14),
            child: Text('账单服务',
                style: TextStyle(
                    fontSize: 12,
                    color: dc(0xFF333333),
                    fontFamily: 'SourceHanSans')),
          ),
          Container(
            height: 1,
            color: dc(0xFFEDEDED),
            margin: const EdgeInsets.only(left: 28, right: 28, top: 14),
          ),
          ...rows,
        ],
      ),
    );
  }

  /// item_bill_detail_sever.xml：icon 13×13 marginStart10 + 文字 12sp #596F91
  /// marginStart7 marginEnd15，上下 space 11dp
  Widget _serviceItem(String name, String icon) {
    return InkWell(
      onTap: () {},
      child: Container(
        padding:
            const EdgeInsets.only(left: 10, right: 15, top: 11, bottom: 11),
        child: Row(
          children: [
            SecureImage.asset(icon, width: 13, height: 13, fit: BoxFit.contain),
            const SizedBox(width: 7),
            Flexible(
              child: Text(name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 12,
                      color: dc(0xFF596F91),
                      fontFamily: 'SourceHanSans')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _topBar(BuildContext context) {
    return Column(
      children: [
        StatusBarSpacer(color: dcCard),
        // 标题栏白底（原版顶部整段白色，否则 Scaffold 灰底会透出灰带）
        Container(
          color: dcCard,
          width: double.infinity,
          height: 45,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // 标题（dp_16 #ff333333 居中）
              Text('账单',
                  style: TextStyle(
                      fontSize: 17,
                      color: dc(0xFF333333),
                      fontFamily: 'SourceHanSans')),
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.maybePop(context),
                  child: Container(
                    width: 40,
                    height: 45,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 10),
                    alignment: Alignment.center,
                    child: SecureImage.asset(RImg.iconWechatClose,
                        fit: BoxFit.contain),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
