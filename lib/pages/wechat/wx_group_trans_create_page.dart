import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../res/colors.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../data/wx_data.dart';
import '../../data/wx_chat_store.dart';
import '../../data/wx_profile_store.dart';
import '../../models/chat.dart';
import '../../widgets/common/ui.dart';
import '../../res/app_transitions.dart';
import '../../res/secure_assets.dart';

/// 群红包/群转账创建结果（对标 WechatMainTransCreateActivity 发送字段）
class WxGroupTransResult {
  /// true=转账(postType 13) false=红包(postType 14)
  final bool isTransfer;
  final double amount;

  /// 说明；红包模式空则发送时兜底「恭喜发财，大吉大利」
  final String note;

  /// 发送者 contactId（radio「我」=当前用户，或所选群成员）
  final String senderId;
  const WxGroupTransResult({
    required this.isTransfer,
    required this.amount,
    required this.note,
    required this.senderId,
  });
}

/// 微信群聊「发红包/转账」页（对标 wei_act_create_red_packet.xml +
/// WechatMainTransCreateActivity：createType 2=转账/其他=红包；
/// 红包个数与多久被领完两行 setSender 中 GONE 不显示；
/// 点「完成」直接发消息，无支付流程；金额原版存 Longitude 字段）
class WxGroupTransCreatePage extends StatefulWidget {
  final bool isTransfer;
  final String sessionId;
  const WxGroupTransCreatePage(
      {super.key, required this.isTransfer, required this.sessionId});

  @override
  State<WxGroupTransCreatePage> createState() =>
      _WxGroupTransCreatePageState();
}

class _WxGroupTransCreatePageState extends State<WxGroupTransCreatePage> {
  final TextEditingController _money = TextEditingController();
  final TextEditingController _note = TextEditingController();
  String? _otherId; // 选择其他：所选群成员；null=我

  bool get _mine => _otherId == null;

  void _submit() {
    HapticFeedback.selectionClick();
    final v = double.tryParse(_money.text.trim()) ?? 0;
    if (v <= 0) return; // 原版金额无效静默返回
    final group = WxChatStore.instance.contactOf(widget.sessionId);
    final members = <Contact>[
      WxData.self,
      for (final id in group.memberIds) WxChatStore.instance.contactOf(id),
    ];
    Contact sender = WxData.self;
    if (!_mine) {
      for (final c in members) {
        if (c.id == _otherId) sender = c;
      }
    }
    Navigator.of(context).pop(WxGroupTransResult(
      isTransfer: widget.isTransfer,
      amount: v,
      note: _note.text.trim(),
      senderId: sender.id,
    ));
  }

  /// 「选择其他」：列出自己 + 群内全部成员（对标 img_dialog_other 点击）
  void _pickOther() {
    final group = WxChatStore.instance.contactOf(widget.sessionId);
    final members = <Contact>[
      WxData.self,
      for (final id in group.memberIds) WxChatStore.instance.contactOf(id),
    ];
    showAppSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        margin: const EdgeInsets.all(10),
        constraints: const BoxConstraints(maxHeight: 380),
        decoration: BoxDecoration(
          color: const Color(0xFF2C2C2C),
          borderRadius: BorderRadius.circular(14),
        ),
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: members.length,
          itemBuilder: (_, i) {
            final c = members[i];
            final selected = c.id == (_mine ? WxData.self.id : _otherId);
            return InkWell(
              onTap: () {
                Navigator.pop(ctx);
                setState(() =>
                    _otherId = c.id == WxData.self.id ? null : c.id);
              },
              child: Container(
                height: 52,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: avatarImage(c.avatar, width: 32, height: 32),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        c.id == WxData.self.id ? '我' : c.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 17,
                            color: Colors.white,
                            fontFamily: 'SourceHanSans'),
                      ),
                    ),
                    if (selected)
                      const Icon(Icons.check, color: C.wxGreen, size: 20),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.isTransfer ? '转账' : '发红包';
    final tip = widget.isTransfer ? '转账金额' : '红包金额';
    final hint = widget.isTransfer ? '新增转账说明' : '恭喜发财，大吉大利';
    return PageAnnotated(
      child: Scaffold(
        backgroundColor: dc(0xFFEDEDED),
        resizeToAvoidBottomInset: false,
        body: Column(
          children: [
            StatusBarSpacer(color: dcCard),
            _titleBar(title),
            _moneyBlock(tip),
            _noteInput(hint),
            _chooseSender(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // TitleView：返回 icon_back_moments_black + 标题 18sp bold 黑 + 右「完成」16sp 黑
  Widget _titleBar(String title) {
    return Container(
      color: dcCard,
      child: SizedBox(
        height: 50,
        child: Stack(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.maybePop(context),
                child: Padding(
                  padding: const EdgeInsets.all(13),
                  child: SecureImage.asset(RImg.iconBackMomentsBlack,
                      width: 20, height: 20, fit: BoxFit.contain),
                ),
              ),
            ),
            Center(
              child: Text(title,
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: dc(0xFF000000),
                      fontFamily: 'SourceHanSans')),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _submit,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                  child: Text('完成',
                      style: TextStyle(
                          fontSize: 17,
                          color: dc(0xFF000000),
                          fontFamily: 'SourceHanSans')),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 白块 marginT1 padding L28 T10 R28 B12：tv_tip 12sp + ¥21sp + 输入 48sp
  Widget _moneyBlock(String tip) {
    return Container(
      color: dcCard,
      margin: const EdgeInsets.only(top: 1),
      padding: const EdgeInsets.fromLTRB(28, 10, 28, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(tip,
              style: TextStyle(
                  fontSize: 12, color: dc(0xFF000000), fontFamily: 'SourceHanSans')),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text('¥',
                  style: TextStyle(
                      fontSize: 21,
                      color: dc(0xFF333333),
                      fontFamily: 'SourceHanSans')),
              const SizedBox(width: 4),
              Expanded(
                child: TextField(
                  controller: _money,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  style: TextStyle(
                      fontSize: 48,
                      color: dc(0xFF333333),
                      fontFamily: 'AlipayNumber',
                      fontFamilyFallback: ['SourceHanSans']),
                  decoration: InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    hintText: '0.00',
                    hintStyle: TextStyle(
                        fontSize: 48,
                        color: dc(0xFFB2B2B2),
                        fontFamily: 'AlipayNumber',
                        fontFamilyFallback: ['SourceHanSans']),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 说明输入：白底 87dip padding8 marginL4 marginT9 13sp #333 gravity top
  Widget _noteInput(String hint) {
    return Container(
      height: 87,
      margin: const EdgeInsets.fromLTRB(4, 9, 0, 0),
      color: dcCard,
      padding: const EdgeInsets.all(8),
      child: TextField(
        controller: _note,
        maxLines: 3,
        style: TextStyle(
            fontSize: 13,
            color: dc(0xFF333333),
            fontFamily: 'SourceHanSans'),
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: hint,
          hintStyle: TextStyle(
              fontSize: 13,
              color: dc(0xFFB2B2B2),
              fontFamily: 'SourceHanSans'),
        ),
      ),
    );
  }

  // 选择发送人块：白底 marginT9 padding10，单行结构（对标 ConstraintLayout）：
  // 左「选择其他」(未选=icon_add_image/已选=成员头像)+文字；radio_other 左 /
  // radio_mine 右（默认选中）与图标同高垂直居中；右「我」头像+文字
  Widget _chooseSender() {
    final other = _otherId == null
        ? null
        : WxChatStore.instance.contactOf(_otherId!);
    return Container(
      color: dcCard,
      margin: const EdgeInsets.only(top: 9),
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(5),
            child: Text('选择发送人',
                style: TextStyle(
                    fontSize: 17,
                    color: dc(0xFF000000),
                    fontFamily: 'SourceHanSans')),
          ),
          SizedBox(
            height: 72,
            child: Row(
              children: [
                // 左：选择其他
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _pickOther,
                  child: Column(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: other == null
                            ? SecureImage.asset(RImg.iconAddImage,
                                width: 50, height: 50, fit: BoxFit.contain)
                            : avatarImage(other.avatar,
                                width: 50, height: 50, fit: BoxFit.cover),
                      ),
                      Text(other?.displayName ?? '选择其他',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 12,
                              color: dc(0xFF000000),
                              fontFamily: 'SourceHanSans')),
                    ],
                  ),
                ),
                // radio_other（paddingStart 60）
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _pickOther,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 60),
                        child: SecureImage.asset(
                            _mine
                                ? RImg.icMediaBtnUnselected
                                : RImg.icMediaBtnSelected,
                            width: 20, height: 20, fit: BoxFit.contain),
                      ),
                    ),
                  ),
                ),
                // radio_mine（paddingEnd 60，默认选中）
                Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => setState(() => _otherId = null),
                    child: Padding(
                      padding: const EdgeInsets.only(right: 60),
                      child: SecureImage.asset(
                          _mine
                              ? RImg.icMediaBtnSelected
                              : RImg.icMediaBtnUnselected,
                          width: 20, height: 20, fit: BoxFit.contain),
                    ),
                  ),
                ),
                // 右：我
                Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: avatarImage(WxProfileStore.instance.avatar,
                          width: 50, height: 50, fit: BoxFit.cover),
                    ),
                    Text('我',
                        style: TextStyle(
                            fontSize: 12,
                            color: dc(0xFF000000),
                            fontFamily: 'SourceHanSans')),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
