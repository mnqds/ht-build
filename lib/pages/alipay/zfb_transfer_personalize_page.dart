import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/zfb_transfer_personalize_store.dart';
import '../../res/app_transitions.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../widgets/common/wx_edit_dialog.dart';
import 'zfb_scale.dart';
import '../../res/secure_assets.dart';

const _ink = Color(0xFF333333);
const _sub = Color(0xFF999999);
const _bg = Color(0xFFF5F5F5);
const _line = Color(0xFFFFFFFF);
const _font = 'SourceHanSans';

/// 支付宝转账/红包页头部 →「转账个性化配置」（原版 zfb_act_transfer_personalize）
class ZfbTransferPersonalizePage extends StatefulWidget {
  const ZfbTransferPersonalizePage({super.key});

  @override
  State<ZfbTransferPersonalizePage> createState() =>
      _ZfbTransferPersonalizePageState();
}

class _ZfbTransferPersonalizePageState
    extends State<ZfbTransferPersonalizePage> {
  final _cfg = ZfbTransferPersonalizeStore.instance;

  @override
  void initState() {
    super.initState();
    _cfg.addListener(_refresh);
    _cfg.ensureLoaded();
  }

  @override
  void dispose() {
    _cfg.removeListener(_refresh);
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  Future<void> _edit({
    required String title,
    required String initial,
    required ValueChanged<String> onSaved,
    String hint = '',
    String? emptyToast,
    int maxLines = 1,
    bool numeric = false,
  }) async {
    final r = await showZfbEditDialog(
      context,
      title: title,
      initial: initial,
      hint: hint,
      emptyToast: emptyToast,
      maxLines: maxLines,
      numeric: numeric,
      keyboardType: numeric
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.text,
    );
    if (r == null) return;
    onSaved(r.trim());
  }

  /// 支付方式底部选择（原版：密码支付 / 指纹支付 / 面容支付 / 取消）
  Future<void> _pickPayMethod() async {
    final picked = await showAppSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      showDragHandle: false,
      isScrollControlled: true,
      builder: (ctx) {
        return SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _sheetItem(ctx, '密码支付'),
                    _sheetLine(),
                    _sheetItem(ctx, '指纹支付'),
                    _sheetLine(),
                    _sheetItem(ctx, '面容支付'),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Container(
                color: Colors.white,
                child: _sheetItem(ctx, '取消'),
              ),
            ],
          ),
        );
      },
    );
    if (picked != null && picked != '取消') {
      _cfg.setPayMethod(picked);
    }
  }

  Widget _sheetItem(BuildContext ctx, String text) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => Navigator.pop(ctx, text),
      child: SizedBox(
        height: 56,
        width: double.infinity,
        child: Center(
          child: Text(text,
              style: const TextStyle(
                  fontSize: 16, color: _ink, fontFamily: _font)),
        ),
      ),
    );
  }

  Widget _sheetLine() =>
      Container(height: 0.5, color: const Color(0xFFF0F0F0));

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: ZfbScale(
        child: Scaffold(
          backgroundColor: _bg,
          body: Column(
            children: [
              Container(
                color: Colors.white,
                child: Column(
                  children: [
                    StatusBarSpacer(color: Colors.white),
                    SizedBox(
                      height: 42.7,
                      child: Stack(
                        children: [
                          Positioned(
                            left: 0,
                            top: 0,
                            bottom: 0,
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => Navigator.maybePop(context),
                              child: const SizedBox(
                                width: 43.3,
                                child: Center(
                                  child: Padding(
                                    padding: EdgeInsets.only(left: 5),
                                    child: _BackIcon(),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const Center(
                            child: Text('转账个性化配置',
                                style: TextStyle(
                                    fontSize: 17,
                                    height: 1.0,
                                    fontWeight: FontWeight.w600,
                                    color: _ink,
                                    fontFamily: _font)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 9),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  physics: const ClampingScrollPhysics(),
                  children: [
                    // ---- 第一组：好友真名 / 支付密码 / 支付方式 ----
                    _group([
                      _arrowRow(
                        title: '好友真名',
                        value: _cfg.realName,
                        onTap: () => _edit(
                          title: '修改好友真名',
                          initial: _cfg.realName,
                          emptyToast: '好友真名不能为空',
                          onSaved: _cfg.setRealName,
                        ),
                      ),
                      _arrowRow(
                        title: '支付密码',
                        value: _cfg.payPassword,
                        onTap: () => _edit(
                          title: '修改支付密码',
                          initial: _cfg.payPassword,
                          emptyToast: '支付密码不能为空',
                          onSaved: _cfg.setPayPassword,
                        ),
                      ),
                      _arrowRow(
                        title: '支付方式',
                        value: _cfg.payMethod,
                        onTap: _pickPayMethod,
                      ),
                    ]),
                    const SizedBox(height: 9),
                    // ---- 第二组：校验真名 ----
                    _group([
                      _switchRow(
                        title: '转账校验真名提示',
                        value: _cfg.verifyNameTip,
                        onChanged: _cfg.setVerifyNameTip,
                      ),
                      _arrowRow(
                        title: '转账校验金额',
                        value: _cfg.verifyAmount,
                        onTap: () => _edit(
                          title: '修改转账校验金额',
                          initial: _cfg.verifyAmount,
                          numeric: true,
                          emptyToast: '金额不能为空',
                          onSaved: _cfg.setVerifyAmount,
                        ),
                      ),
                      _descRow(
                        height: 64.7,
                        title: '校验弹窗内容',
                        desc: _cfg.verifyDialogText,
                        value: '点我修改',
                        onTap: () => _edit(
                          title: '修改校验弹窗内容',
                          initial: _cfg.verifyDialogText,
                          maxLines: 2,
                          emptyToast: '内容不能为空',
                          onSaved: _cfg.setVerifyDialogText,
                        ),
                      ),
                    ]),
                    const SizedBox(height: 9),
                    // ---- 第三组：失败提示 ----
                    _group([
                      _switchRow(
                        title: '转账失败提示',
                        subtitle: '失败提示比校验真名优先级高',
                        value: _cfg.failTip,
                        onChanged: _cfg.setFailTip,
                      ),
                      _switchRow(
                        title: '输入密码后出现',
                        subtitle: '开启后输完支付密码才弹失败提示',
                        value: _cfg.afterPwd,
                        onChanged: _cfg.setAfterPwd,
                      ),
                      _descRow(
                        height: 79.7,
                        title: '失败提示内容',
                        desc: _cfg.failContent,
                        value: '点我修改',
                        onTap: () => _edit(
                          title: '修改失败提示内容',
                          initial: _cfg.failContent,
                          maxLines: 3,
                          emptyToast: '内容不能为空',
                          onSaved: _cfg.setFailContent,
                        ),
                      ),
                    ]),
                    const SizedBox(height: 9),
                    // ---- 第四组：弹窗按钮文字 ----
                    _group([
                      _descRow(
                        height: 64.7,
                        title: '取消按钮文字',
                        desc: '留空则隐藏取消按钮',
                        value: _cfg.cancelBtnText,
                        onTap: () => _edit(
                          title: '修改取消按钮文字',
                          initial: _cfg.cancelBtnText,
                          hint: '留空则隐藏取消按钮',
                          onSaved: _cfg.setCancelBtnText,
                        ),
                      ),
                      _arrowRow(
                        title: '确认按钮文字',
                        value: _cfg.confirmBtnText,
                        onTap: () => _edit(
                          title: '修改确认按钮文字',
                          initial: _cfg.confirmBtnText,
                          emptyToast: '按钮文字不能为空',
                          onSaved: _cfg.setConfirmBtnText,
                        ),
                      ),
                    ]),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _group(List<Widget> rows) {
    return Container(
      color: Colors.white,
      child: Column(
        children: [
          for (int i = 0; i < rows.length; i++) ...[
            rows[i],
            if (i != rows.length - 1)
              Container(
                height: 0.5,
                margin: const EdgeInsets.only(left: 13.7),
                color: const Color(0xFFF2F2F2),
              ),
          ],
        ],
      ),
    );
  }

  Widget _chevron() => const Icon(Icons.chevron_right,
      size: 21, color: Color(0xFFB8B8B8));

  Widget _titleText(String title) => Text(title,
      style: const TextStyle(
          fontSize: 16,
          height: 1.0,
          fontWeight: FontWeight.w600,
          color: _ink,
          fontFamily: _font));

  Widget _valueText(String value) => Text(value,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.right,
      style: const TextStyle(
          fontSize: 16,
          height: 1.0,
          fontWeight: FontWeight.w400,
          color: Color(0xFF666666),
          fontFamily: _font));

  /// 单行箭头项：高度 50.33dp
  Widget _arrowRow({
    required String title,
    required String value,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        height: 50.33,
        child: Padding(
          padding: const EdgeInsets.only(left: 13.7, right: 10),
          child: Row(
            children: [
              _titleText(title),
              const SizedBox(width: 16),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: _valueText(value),
                ),
              ),
              const SizedBox(width: 2),
              _chevron(),
            ],
          ),
        ),
      ),
    );
  }

  /// 开关项：带副标题时高度 64.67/65dp，否则 50.33dp
  Widget _switchRow({
    required String title,
    String? subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    final hasSub = subtitle != null && subtitle.isNotEmpty;
    return SizedBox(
      height: hasSub ? 64.7 : 50.33,
      child: Padding(
        padding: const EdgeInsets.only(left: 13.7, right: 12.7),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _titleText(title),
                  if (hasSub) ...[
                    const SizedBox(height: 5),
                    Text(subtitle,
                        style: const TextStyle(
                            fontSize: 12,
                            height: 1.0,
                            color: _sub,
                            fontFamily: _font)),
                  ],
                ],
              ),
            ),
            _ZfbSwitch(value: value, onChanged: onChanged),
          ],
        ),
      ),
    );
  }

  /// 带说明文字的修改项：高度按原版 64.7 / 79.67dp
  Widget _descRow({
    required double height,
    required String title,
    required String desc,
    required String value,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        height: height,
        child: Padding(
          padding: const EdgeInsets.only(left: 13.7, right: 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _titleText(title),
                    const SizedBox(height: 6),
                    Text(desc,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 12,
                            height: 1.25,
                            color: _sub,
                            fontFamily: _font)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _valueText(value),
              const SizedBox(width: 2),
              _chevron(),
            ],
          ),
        ),
      ),
    );
  }
}

class _BackIcon extends StatelessWidget {
  const _BackIcon();

  @override
  Widget build(BuildContext context) {
    return SecureImage.asset(RImg.icBack, width: 20, height: 20, fit: BoxFit.contain);
  }
}

/// 原版开关：53×33dp 胶囊，关闭浅灰 #E9E9E9 / 开启 #1677FF，白色 29dp 圆点
class _ZfbSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  const _ZfbSwitch({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        width: 53,
        height: 33,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: value ? const Color(0xFF1677FF) : const Color(0xFFE9E9E9),
          borderRadius: BorderRadius.circular(16.5),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 29,
            height: 29,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.14),
                  blurRadius: 3,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
