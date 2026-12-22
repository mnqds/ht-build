import 'package:flutter/material.dart';

import '../../data/zfb_transfer_store.dart';
import '../../data/zfb_xiaohebao_store.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../widgets/common/wx_dialogs.dart';
import '../../widgets/common/wx_edit_dialog.dart';
import 'zfb_pay_widgets.dart';
import 'zfb_scale.dart';
import '../../res/secure_assets.dart';

/// 转账（原版 星图自媒体 · 商家版「转账」页，实测 1080×2344 @3x）
/// 浅蓝渐变头部 + 保障条/转账记录 + 搜索框 + 三个转账入口 + 工具卡 +
/// 最近一笔转账成功卡 + 最近/联系人/我的 分段 + 联系人列表 + 添加转账记录
class ZfbMerchantTransferPage extends StatefulWidget {
  const ZfbMerchantTransferPage({super.key});

  @override
  State<ZfbMerchantTransferPage> createState() =>
      _ZfbMerchantTransferPageState();
}

class _ZfbMerchantTransferPageState extends State<ZfbMerchantTransferPage> {
  static const Color _text = Color(0xFF222222);
  static const Color _hint = Color(0xFF999999);
  static const Color _blue = Color(0xFF1677FF);
  static const String _font = 'SourceHanSans';

  int _tab = 0;
  bool _toolsOpen = true;

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: ZfbScale(
        child: Scaffold(
          backgroundColor: const Color(0xFFF6F7F8),
          body: Stack(
            children: [
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0xFFCDE4FC),
                        Color(0xFFE9F3FE),
                        Color(0xFFF6F7F8),
                      ],
                      stops: [0.0, 0.17, 0.40],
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
                      child: ListenableBuilder(
                        listenable: ZfbTransferStore.instance,
                        builder: (context, _) => Column(
                          children: [
                            _safeRow(context),
                            const SizedBox(height: 9),
                            _searchBar(),
                            const SizedBox(height: 10),
                            _actions(context),
                            const SizedBox(height: 10),
                            _toolsCard(),
                            const SizedBox(height: 8),
                            _successCard(context),
                            const SizedBox(height: 5),
                            _tabs(),
                            _contactCard(),
                            const SizedBox(height: 26),
                          ],
                        ),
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

  Widget _header(BuildContext context) {
    return SizedBox(
      height: 44,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 39.7,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.maybePop(context),
              child: const Padding(
                padding: EdgeInsets.only(left: 21, top: 11),
                child: Align(
                  alignment: Alignment.topLeft,
                  child: CustomPaint(
                    size: Size(11, 20),
                    painter: _Chevron(color: _text, left: true, stroke: 1.9),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 39.7,
            top: 0,
            bottom: 0,
            child: Center(
              child: Text('转账',
                  style: TextStyle(
                      fontSize: 19.5,
                      height: 1.2,
                      fontWeight: FontWeight.w600,
                      color: _text,
                      fontFamily: _font)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _recordsPill() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => showAppToast(context, '开发中'),
      child: Container(
        height: 24,
        padding: const EdgeInsets.symmetric(horizontal: 9),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [
            BoxShadow(
                color: Color(0x0F000000), blurRadius: 4, offset: Offset(0, 1)),
          ],
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _RecordIcon(size: 12),
            SizedBox(width: 4),
            Text('转账记录',
                style: TextStyle(
                    fontSize: 12.5,
                    height: 1.2,
                    color: _text,
                    fontFamily: _font)),
          ],
        ),
      ),
    );
  }

  Widget _safeRow(BuildContext context) {
    return SizedBox(
      height: 36,
      child: Padding(
        padding: const EdgeInsets.only(left: 12.7, right: 12.7),
        child: Row(
          children: [
            SecureImage.asset(RImg.mbAnquan, width: 17, height: 17),
            const SizedBox(width: 4),
            const Text('转账保障中',
                style: TextStyle(
                    fontSize: 14,
                    height: 1.2,
                    fontWeight: FontWeight.w500,
                    color: _text,
                    fontFamily: _font)),
            const SizedBox(width: 3),
            Container(
              width: 5,
              height: 5,
              decoration: const BoxDecoration(
                  color: Color(0xFFFF4D2D), shape: BoxShape.circle),
            ),
            const SizedBox(width: 3),
            const CustomPaint(
              size: Size(4.5, 8),
              painter: _Chevron(color: Color(0xFFB5B5B5), stroke: 1.1),
            ),
            const Spacer(),
            _recordsPill(),
          ],
        ),
      ),
    );
  }

  Widget _searchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12.7),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => showAppToast(context, '开发中'),
        child: Container(
          height: 36,
          padding: const EdgeInsets.only(left: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: const [
              BoxShadow(
                  color: Color(0x0A000000),
                  blurRadius: 6,
                  offset: Offset(0, 1)),
            ],
          ),
          child: const Row(
            children: [
              Icon(Icons.search, size: 16, color: Color(0xFF9AA0A6)),
              SizedBox(width: 6),
              Text('输入手机号、银行卡号、联系人姓名转账',
                  style: TextStyle(
                      fontSize: 12.5,
                      height: 1.2,
                      color: Color(0xFFB0B3B8),
                      fontFamily: _font)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _actions(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12.7),
      child: SizedBox(
        height: 69.3,
        child: Row(
          children: [
            Expanded(
              child: _actionCard(
                const LinearGradient(
                    colors: [Color(0xFF2E86F7), Color(0xFF0F70F3)]),
                const _AliPayGlyph(),
                '转到支付宝',
                const _CardSubText('免收手续费'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _actionCard(
                const LinearGradient(
                    colors: [Color(0xFFFF9A2B), Color(0xFFFF7A00)]),
                const _BankCardIcon(),
                '转到银行卡',
                const _CardSubText('即刻到账'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _actionCard(
                const LinearGradient(
                    colors: [Color(0xFF1FC46C), Color(0xFF00A653)]),
                const _QrCardIcon(),
                '二维码转账',
                const _ChannelCircles(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 原版布局：图标与标题同一行（图标在左），第二行副标题/渠道圆圈，
  /// 整体在卡片内垂直居中，左内边距 10。
  Widget _actionCard(
      Gradient gradient, Widget icon, String title, Widget below) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => showAppToast(context, '开发中'),
      child: Container(
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(8),
        ),
        padding: const EdgeInsets.only(left: 9, right: 2),
        child: Center(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 18, height: 16.2, child: Center(child: icon)),
              const SizedBox(width: 7),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        maxLines: 1,
                        style: const TextStyle(
                            fontSize: 13.5,
                            height: 1.2,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                            fontFamily: _font)),
                    const SizedBox(height: 5),
                    below,
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _toolsCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12.7),
      padding: const EdgeInsets.only(top: 14, bottom: 9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 50.3,
            child: Row(
              children: [
                _toolItem(
                  const Icon(Icons.calendar_today_outlined,
                      size: 20, color: Color(0xFF333333)),
                  '预约转账',
                ),
                _toolItem(
                  const Icon(Icons.people_alt_outlined,
                      size: 21, color: Color(0xFF333333)),
                  '向多人转账',
                ),
                _toolItem(const _AaIcon(), 'AA收款'),
                _toolItem(
                  const Icon(Icons.favorite_border,
                      size: 21, color: Color(0xFF333333)),
                  '亲情卡',
                ),
                _toolItem(
                  const Icon(Icons.account_balance_wallet_outlined,
                      size: 21, color: Color(0xFF333333)),
                  '小荷包',
                  badge: '有红包',
                ),
              ],
            ),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _toolsOpen = !_toolsOpen),
            child: SizedBox(
              height: 31,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Text('收起工具',
                      style: TextStyle(
                          fontSize: 13,
                          height: 1.2,
                          color: Color(0xFF333333),
                          fontFamily: _font)),
                  const SizedBox(width: 3),
                  Transform.rotate(
                    angle: _toolsOpen ? -1.5708 : 1.5708,
                    child: const CustomPaint(
                      size: Size(8, 5),
                      painter: _Chevron(color: Color(0xFF999999), stroke: 1.1),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            width: 24,
            height: 3,
            margin: const EdgeInsets.only(top: 2),
            decoration: BoxDecoration(
              color: const Color(0xFFE7E7E7),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }

  Widget _toolItem(Widget icon, String label, {String? badge}) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => showAppToast(context, '开发中'),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Center(
              child: Column(
                children: [
                  SizedBox(width: 24, height: 24, child: Center(child: icon)),
                  const SizedBox(height: 7),
                  Text(label,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.visible,
                      style: const TextStyle(
                          fontSize: 13,
                          height: 1.2,
                          fontWeight: FontWeight.w500,
                          color: _text,
                          fontFamily: _font)),
                ],
              ),
            ),
            if (badge != null)
              Positioned(
                top: -6,
                right: 16,
                child: Container(
                  height: 13.3,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF4A3D),
                    borderRadius: BorderRadius.circular(6.7),
                  ),
                  child: Text(badge,
                      style: const TextStyle(
                          fontSize: 8.5,
                          height: 1.1,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                          fontFamily: _font)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _successCard(BuildContext context) {
    final r = ZfbTransferStore.instance.featured;
    final money =
        r == null ? '¥88.00' : '¥${ZfbTransferStore.fmtMoney(r.moneyCents)}';
    final date = r == null ? '12-11' : ZfbTransferStore.fmtMd(r.dateMs);
    final receiver = r == null ? 'TestBZ(**思)' : r.receiver;
    final avatar =
        r == null || r.avatar.isEmpty ? RImg.rrAvatarFriend : r.avatar;
    final note = r?.note ?? '';
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12.7),
      padding: const EdgeInsets.fromLTRB(13, 14, 13, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text('转账成功',
                        style: TextStyle(
                            fontSize: 15.5,
                            height: 1.2,
                            fontWeight: FontWeight.w600,
                            color: _text,
                            fontFamily: _font)),
                    const SizedBox(width: 6),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: r == null ? null : () => _editMoney(0),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Text(money,
                            style: const TextStyle(
                                fontSize: 17,
                                height: 1.2,
                                fontWeight: FontWeight.w600,
                                color: _text,
                                fontFamily: 'WeChatSans')),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: r == null ? null : () => _editDate(0),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Text(date,
                            style: const TextStyle(
                                fontSize: 12.5,
                                height: 1.2,
                                color: _hint,
                                fontFamily: _font)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Text('收款方：',
                        style: TextStyle(
                            fontSize: 12.5,
                            height: 1.2,
                            color: Color(0xFF666666),
                            fontFamily: _font)),
                    const SizedBox(width: 5),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: r == null ? null : () => _pickAvatar(0),
                      child: ClipOval(
                        child: avatarImage(avatar, width: 19, height: 19),
                      ),
                    ),
                    const SizedBox(width: 5),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: r == null ? null : () => _editReceiver(0),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Text(receiver,
                            style: const TextStyle(
                                fontSize: 13,
                                height: 1.2,
                                color: _text,
                                fontFamily: _font)),
                      ),
                    ),
                  ],
                ),
                if (note.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text('备注：$note',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 12,
                          height: 1.2,
                          color: _hint,
                          fontFamily: _font)),
                ],
              ],
            ),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: r == null ? null : () => _editNote(0),
            child: Container(
              height: 30,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: _blue,
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Text('给TA备注',
                  style: TextStyle(
                      fontSize: 12.5,
                      height: 1.2,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                      fontFamily: _font)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabs() {
    return SizedBox(
      height: 45,
      child: Padding(
        padding: const EdgeInsets.only(left: 12.7, right: 12.7, top: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _tabItem('最近', 0),
            const SizedBox(width: 14),
            _tabItem('联系人', 1),
            const SizedBox(width: 14),
            _tabItem('我的', 2),
            const Spacer(),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showAppToast(context, '开发中'),
              child: const Padding(
                padding: EdgeInsets.only(top: 2),
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: Center(
                    child: Image(
                        image: SecureAssetImage(RImg.mbEye), width: 20, height: 15),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tabItem(String label, int index) {
    final active = _tab == index;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _tab = index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label,
              style: TextStyle(
                  fontSize: 16,
                  height: 1.2,
                  fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                  color: active ? _text : const Color(0xFF666666),
                  fontFamily: _font)),
          const SizedBox(height: 5),
          Container(
            width: active ? 19 : 0,
            height: 3,
            decoration: BoxDecoration(
              color: _blue,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }

  Widget _contactCard() {
    final records = ZfbTransferStore.instance.records;
    final children = <Widget>[];
    for (var i = 0; i < records.length; i++) {
      final r = records[i];
      children.add(GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _recordMenu(i),
        onLongPress: () => _deleteRecord(i),
        child: SizedBox(
          height: 62.3,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                ClipOval(
                  child: avatarImage(
                      r.avatar.isEmpty ? RImg.rrAvatarFriend : r.avatar,
                      width: 30,
                      height: 30),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(r.receiver,
                          style: const TextStyle(
                              fontSize: 15,
                              height: 1.2,
                              fontWeight: FontWeight.w500,
                              color: _text,
                              fontFamily: _font)),
                      const SizedBox(height: 5),
                      Text(
                          '${ZfbTransferStore.fmtYmd(r.dateMs)} 转给TA ¥${ZfbTransferStore.fmtMoney(r.moneyCents)}',
                          style: const TextStyle(
                              fontSize: 12.5,
                              height: 1.2,
                              color: _hint,
                              fontFamily: _font)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ));
      if (i < records.length - 1) {
        children.add(Container(
            height: 0.67,
            margin: const EdgeInsets.only(left: 58),
            color: const Color(0xFFF0F0F0)));
      }
    }
    children.add(Container(height: 0.67, color: const Color(0xFFF0F0F0)));
    children.add(GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _addRecord,
      child: SizedBox(
        height: 44.3,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Text('+',
                style: TextStyle(
                    fontSize: 15,
                    height: 1.2,
                    color: _blue,
                    fontFamily: _font)),
            SizedBox(width: 3),
            Text('添加转账记录',
                style: TextStyle(
                    fontSize: 14,
                    height: 1.2,
                    fontWeight: FontWeight.w500,
                    color: _blue,
                    fontFamily: _font)),
          ],
        ),
      ),
    ));
    return Container(
      margin: const EdgeInsets.only(top: 3),
      decoration: const BoxDecoration(color: Colors.white),
      child: Column(children: children),
    );
  }

  // ---------- 编辑动作 ----------

  void _editMoney(int index) {
    showZfbMoneyEdit(
      context,
      title: '修改金额',
      hint: '请输入金额',
      onSure: (fen) => ZfbTransferStore.instance.updateMoney(index, fen),
    );
  }

  Future<void> _editDate(int index) async {
    final r = ZfbTransferStore.instance.records[index];
    final s = await showZfbEditDialog(
      context,
      title: '修改转账日期',
      hint: '2026-12-11',
      initial: ZfbTransferStore.fmtYmd(r.dateMs),
    );
    if (s == null) return;
    final d = DateTime.tryParse(s.trim());
    if (d == null) {
      showAppToast(context, '日期格式有误');
      return;
    }
    ZfbTransferStore.instance.updateDate(index, d.millisecondsSinceEpoch);
  }

  Future<void> _editReceiver(int index) async {
    final r = ZfbTransferStore.instance.records[index];
    final s = await showZfbEditDialog(
      context,
      title: '修改收款方',
      hint: '请输入收款方',
      initial: r.receiver,
    );
    if (s == null) return;
    ZfbTransferStore.instance.updateReceiver(index, s);
  }

  Future<void> _editNote(int index) async {
    final r = ZfbTransferStore.instance.records[index];
    final s = await showZfbEditDialog(
      context,
      title: '给TA备注',
      hint: '写点什么',
      initial: r.note,
    );
    if (s == null) return;
    ZfbTransferStore.instance.updateNote(index, s);
  }

  void _pickAvatar(int index) {
    final items = [
      for (var i = 0; i < kHebaoAvatarOptions.length; i++) '头像 ${i + 1}',
    ];
    showWxBottomMenu(
      context,
      items: items,
      onSelected: (i) {
        if (i < 0 || i >= kHebaoAvatarOptions.length) return;
        ZfbTransferStore.instance.updateAvatar(index, kHebaoAvatarOptions[i]);
      },
    );
  }

  void _recordMenu(int index) {
    showWxBottomMenu(
      context,
      items: const ['修改金额', '修改日期', '修改收款方', '修改备注', '删除该记录'],
      onSelected: (i) {
        switch (i) {
          case 0:
            _editMoney(index);
            break;
          case 1:
            _editDate(index);
            break;
          case 2:
            _editReceiver(index);
            break;
          case 3:
            _editNote(index);
            break;
          case 4:
            _deleteRecord(index);
            break;
        }
      },
    );
  }

  void _deleteRecord(int index) {
    showWxBottomMenu(
      context,
      items: const ['删除该记录'],
      onSelected: (i) {
        if (i != 0) return;
        ZfbTransferStore.instance.removeAt(index);
        showAppToast(context, '已删除');
      },
    );
  }

  Future<void> _addRecord() async {
    final name = await showZfbEditDialog(
      context,
      title: '添加转账记录',
      hint: '请输入收款方',
      initial: '',
    );
    if (name == null || name.trim().isEmpty) return;
    showZfbMoneyEdit(
      context,
      title: '金额',
      hint: '请输入金额',
      onSure: (fen) {
        ZfbTransferStore.instance.add(TransferRecord(
          moneyCents: fen,
          dateMs: DateTime.now().millisecondsSinceEpoch,
          receiver: name.trim(),
          avatar: RImg.rrAvatarFriend,
          note: '',
        ));
      },
    );
  }
}

/// 支付宝「转账记录」小图标（单行三条横线）
class _RecordIcon extends StatelessWidget {
  final double size;
  const _RecordIcon({this.size = 12});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _RecordPainter()),
    );
  }
}

class _RecordPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = const Color(0xFF1677FF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 3; i++) {
      final y = size.height * (0.22 + i * 0.28);
      canvas.drawLine(
          Offset(size.width * 0.28, y), Offset(size.width * 0.9, y), p);
    }
    canvas.drawLine(Offset(size.width * 0.1, size.height * 0.2),
        Offset(size.width * 0.1, size.height * 0.78), p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// 支付宝「支」字形图标（白色）
class _AliPayGlyph extends StatelessWidget {
  const _AliPayGlyph();

  @override
  Widget build(BuildContext context) {
    return const Text('支',
        style: TextStyle(
            fontSize: 12,
            height: 1.0,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            fontFamily: 'SourceHanSans'));
  }
}

/// 转账卡副标题（半透明白小字）
class _CardSubText extends StatelessWidget {
  final String text;
  const _CardSubText(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(text,
        maxLines: 1,
        style: const TextStyle(
            fontSize: 11,
            height: 1.2,
            color: Color(0xE6FFFFFF),
            fontFamily: 'SourceHanSans'));
  }
}

/// 「转到银行卡」卡的银行卡图标：圆角卡片 + 上部横带 + 右下小方块
class _BankCardIcon extends StatelessWidget {
  const _BankCardIcon();

  @override
  Widget build(BuildContext context) {
    return const CustomPaint(size: Size(15, 12), painter: _BankCardPainter());
  }
}

class _BankCardPainter extends CustomPainter {
  const _BankCardPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final stroke = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    final fill = Paint()..color = Colors.white;
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(0.7, 0.7, w - 1.4, h - 1.4), Radius.circular(h * 0.18)),
        stroke);
    // 上部横带
    canvas.drawLine(Offset(1.2, h * 0.34), Offset(w - 1.2, h * 0.34),
        Paint()
          ..color = Colors.white
          ..strokeWidth = 1.6);
    // 右下小方块
    canvas.drawRect(
        Rect.fromLTWH(w * 0.58, h * 0.62, w * 0.26, h * 0.26), fill);
  }

  @override
  bool shouldRepaint(covariant _BankCardPainter oldDelegate) => false;
}

/// 「二维码转账」卡的二维码图标：圆角方框 + 内部三个小方块 + 短线
class _QrCardIcon extends StatelessWidget {
  const _QrCardIcon();

  @override
  Widget build(BuildContext context) {
    return const CustomPaint(size: Size(15, 15), painter: _QrCardPainter());
  }
}

class _QrCardPainter extends CustomPainter {
  const _QrCardPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final white = Colors.white;
    final stroke = Paint()
      ..color = white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final fill = Paint()
      ..color = white
      ..style = PaintingStyle.fill;
    // 外框（小圆角，原版接近方角）
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(0, 0, w, h), Radius.circular(w * 0.12)),
        stroke);
    final cell = w * 0.205;
    final x1 = w * 0.20;
    final x2 = w * 0.57;
    final y1 = h * 0.20;
    final y2 = h * 0.57;
    // 三个实心小方块（左上、右上、左下）
    canvas.drawRect(Rect.fromLTWH(x1, y1, cell, cell), fill);
    canvas.drawRect(Rect.fromLTWH(x2, y1, cell, cell), fill);
    canvas.drawRect(Rect.fromLTWH(x1, y2, cell, cell), fill);
    // 右下：两条短线
    final line = Paint()
      ..color = white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(x2, y2 + cell * 0.22),
        Offset(x2 + cell, y2 + cell * 0.22), line);
    canvas.drawLine(Offset(x2, y2 + cell * 0.78),
        Offset(x2 + cell * 0.5, y2 + cell * 0.78), line);
  }

  @override
  bool shouldRepaint(covariant _QrCardPainter oldDelegate) => false;
}

/// 「二维码转账」卡下方的三个渠道头像圆圈（白/蓝/蓝，带白描边）
class _ChannelCircles extends StatelessWidget {
  const _ChannelCircles();

  @override
  Widget build(BuildContext context) {
    const d = 15.0;
    return SizedBox(
      width: d * 2.12,
      height: d,
      child: Stack(
        children: [
          _circle(d, 0, const Color(0xFFFFFFFF), 0),
          _circle(d, d * 0.56, const Color(0xFF1E7BF5), 1),
          _circle(d, d * 1.12, const Color(0xFF1677FF), 2),
        ],
      ),
    );
  }

  Widget _circle(double d, double left, Color bg, int kind) {
    return Positioned(
      left: left,
      child: Container(
        width: d,
        height: d,
        decoration: BoxDecoration(
          color: bg,
          shape: BoxShape.circle,
          border: kind == 0
              ? null
              : Border.all(color: Colors.white, width: 1.2),
        ),
        child: Center(
          child: CustomPaint(
            size: Size(d * 0.52, d * 0.52),
            painter: _ChannelGlyphPainter(kind: kind),
          ),
        ),
      ),
    );
  }
}

/// 渠道圆圈内的小图形：0=绿色小方框，1=白色胶囊，2=白色闪电
class _ChannelGlyphPainter extends CustomPainter {
  final int kind;
  const _ChannelGlyphPainter({required this.kind});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    if (kind == 0) {
      final p = Paint()
        ..color = const Color(0xFF00A653)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0;
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(0, h * 0.15, w, h * 0.55), Radius.circular(1)),
          p);
      canvas.drawCircle(Offset(w * 0.5, h * 0.92), h * 0.12, p);
    } else if (kind == 1) {
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(w * 0.28, 0, w * 0.44, h), Radius.circular(w * 0.2)),
          Paint()..color = Colors.white);
    } else {
      final p = Path()
        ..moveTo(w * 0.60, 0)
        ..lineTo(w * 0.08, h * 0.58)
        ..lineTo(w * 0.46, h * 0.58)
        ..lineTo(w * 0.34, h)
        ..lineTo(w * 0.92, h * 0.40)
        ..lineTo(w * 0.52, h * 0.40)
        ..close();
      canvas.drawPath(p, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(covariant _ChannelGlyphPainter oldDelegate) =>
      oldDelegate.kind != kind;
}

/// AA收款图标（圆圈内 AA）
class _AaIcon extends StatelessWidget {
  const _AaIcon();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 21,
      height: 21,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFF333333), width: 1.2),
        shape: BoxShape.circle,
      ),
      child: const Text('AA',
          style: TextStyle(
              fontSize: 7.5,
              height: 1.0,
              fontWeight: FontWeight.w600,
              color: Color(0xFF333333),
              fontFamily: 'SourceHanSans')),
    );
  }
}

class _Chevron extends CustomPainter {
  final Color color;
  final bool left;
  final double stroke;
  const _Chevron({required this.color, this.left = false, this.stroke = 1.2});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path();
    if (left) {
      path.moveTo(size.width * 0.85, 0);
      path.lineTo(size.width * 0.15, size.height / 2);
      path.lineTo(size.width * 0.85, size.height);
    } else {
      path.moveTo(size.width * 0.15, 0);
      path.lineTo(size.width * 0.85, size.height / 2);
      path.lineTo(size.width * 0.15, size.height);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _Chevron oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.left != left ||
      oldDelegate.stroke != stroke;
}
