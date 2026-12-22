// ============================================================
// 邀请码门禁弹窗（使用软件的第一道门，先于卡密激活）
// 后台可改邀请码 / 一键踢出全部用户重新弹出
// 以不可关闭弹窗形式覆盖在当前页面之上（不再整页显示邀请码页）
// ============================================================
import 'package:flutter/material.dart';

import 'license_repository.dart';

const Color _kBlue = Color(0xFF1A5CFF);
const Color _kInk = Color(0xFF182036);
const Color _kSub = Color(0xFF8B92A4);
const Color _kFieldBg = Color(0xFFF7F9FD);

/// 弹出邀请码验证弹窗（不可点击遮罩/返回键关闭）
Future<void> showInviteGateDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    useRootNavigator: true,
    barrierDismissible: false,
    barrierColor: const Color(0xB3000000),
    builder: (_) => const InviteGateDialog(),
  );
}

class InviteGateDialog extends StatefulWidget {
  const InviteGateDialog({super.key});

  @override
  State<InviteGateDialog> createState() => _InviteGateDialogState();
}

class _InviteGateDialogState extends State<InviteGateDialog> {
  final _ctrl = TextEditingController();
  bool _loading = false;
  bool _closing = false;
  String? _msg;
  bool _okMsg = false;

  @override
  void initState() {
    super.initState();
    licenseRepo.addListener(_onRepoChanged);
    // 后台可能已关闭门禁：弹窗出现即查询，关闭则自动收起（licenseRepo 通知）
    licenseRepo.fetchInviteStatus();
  }

  @override
  void dispose() {
    licenseRepo.removeListener(_onRepoChanged);
    _ctrl.dispose();
    super.dispose();
  }

  void _onRepoChanged() {
    if (!licenseRepo.inviteGateOn) _close();
  }

  Future<void> _close() async {
    if (_closing || !mounted) return;
    // PopScope(canPop:false) 会拦截 Navigator.pop，收起前先放开返回权限
    setState(() => _closing = true);
    await Future.delayed(const Duration(milliseconds: 450));
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _submit() async {
    if (_loading) return;
    final raw = _ctrl.text;
    final code = raw.trim().toUpperCase();
    if (code.isEmpty) {
      setState(() {
        _msg = '请输入邀请码';
        _okMsg = false;
      });
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _msg = null;
    });
    final r = await licenseRepo.checkInvite(code);
    if (!mounted) return;
    final ok = r['ok'] == true;
    setState(() {
      _loading = false;
      _okMsg = ok;
      _msg = ok ? '验证成功，正在进入…' : ((r['msg'] as String?) ?? '邀请码错误');
    });
    if (ok) _close();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _closing, // 门禁不可返回跳过；验证通过后放开以便自动收起
      child: Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            clipBehavior: Clip.antiAlias,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 26, 22, 22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 顶部 Logo
                  Center(
                    child: Container(
                      width: 64,
                      height: 64,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF2E7BFF), _kBlue],
                        ),
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: _kBlue.withValues(alpha: 0.28),
                            blurRadius: 18,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: const Icon(Icons.verified_user_rounded,
                          color: Colors.white, size: 32),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    '邀请码验证',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: _kInk,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    '本软件需凭邀请码使用，请向管理员获取',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: _kSub),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _ctrl,
                    autofocus: true,
                    textCapitalization: TextCapitalization.characters,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _submit(),
                    style: const TextStyle(
                      fontSize: 18,
                      letterSpacing: 2,
                      fontWeight: FontWeight.w600,
                      color: _kInk,
                    ),
                    decoration: InputDecoration(
                      hintText: '请输入邀请码',
                      hintStyle: const TextStyle(
                        fontSize: 15,
                        letterSpacing: 0,
                        fontWeight: FontWeight.w400,
                        color: Color(0xFFC3C9D4),
                      ),
                      prefixIcon: const Icon(Icons.key_rounded,
                          size: 20, color: _kSub),
                      filled: true,
                      fillColor: _kFieldBg,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFE6EBF4)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFE6EBF4)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: _kBlue, width: 1.5),
                      ),
                    ),
                  ),
                  if (_msg != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: _okMsg
                            ? const Color(0xFFE9F9EF)
                            : const Color(0xFFFFF1F0),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        _msg!,
                        style: TextStyle(
                          color: _okMsg
                              ? const Color(0xFF16A34A)
                              : const Color(0xFFCF1322),
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _loading ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _kBlue,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: _kBlue.withValues(alpha: 0.5),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                        elevation: 0,
                      ),
                      child: _loading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2))
                          : const Text('验证并进入',
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
