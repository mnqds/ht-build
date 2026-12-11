// ============================================================
// 邀请码门禁页（使用软件的第一道门，先于卡密激活）
// 后台可改邀请码 / 一键踢出全部用户回到此页
// 风格：简洁卡片 + 系统键盘输入（用户明确要求不用自绘键盘）
// ============================================================
import 'package:flutter/material.dart';

import 'license_repository.dart';

class InviteGatePage extends StatefulWidget {
  const InviteGatePage({super.key});

  @override
  State<InviteGatePage> createState() => _InviteGatePageState();
}

class _InviteGatePageState extends State<InviteGatePage> {
  final _ctrl = TextEditingController();
  bool _loading = false;
  String? _msg;
  bool _okMsg = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    // 后台可能已关闭门禁：进页即查询，关闭则直接放行（licenseRepo 通知 main 切首页）
    licenseRepo.fetchInviteStatus();
  }

  Future<void> _submit() async {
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
    // 成功后门禁随 licenseRepo.notifyListeners 自动消失，无需手动 pop
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // 门禁不可返回跳过
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F8FA),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 顶部 Logo 区
                  Container(
                    width: 84,
                    height: 84,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF1678FC), Color(0xFF4E9BFF)],
                      ),
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF1678FC).withValues(alpha: 0.28),
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.verified_user_rounded,
                        color: Colors.white, size: 42),
                  ),
                  const SizedBox(height: 22),
                  const Text('幻图',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A1A1A))),
                  const SizedBox(height: 8),
                  const Text('本软件需凭邀请码使用，请向管理员获取',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: Color(0xFF8A919F))),
                  const SizedBox(height: 30),
                  // 邀请码输入卡片
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('邀请码',
                            style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFF8A919F),
                                fontWeight: FontWeight.w500)),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _ctrl,
                          autofocus: true,
                          textCapitalization: TextCapitalization.characters,
                          style: const TextStyle(
                              fontSize: 20,
                              letterSpacing: 2,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1A1A1A)),
                          decoration: InputDecoration(
                            hintText: '请输入邀请码',
                            hintStyle: const TextStyle(
                                fontSize: 15,
                                letterSpacing: 0,
                                fontWeight: FontWeight.w400,
                                color: Color(0xFFC3C9D4)),
                            filled: true,
                            fillColor: const Color(0xFFF5F7FA),
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 13),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                  color: Color(0xFF1678FC), width: 1.5),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (_msg != null)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _okMsg
                            ? const Color(0xFFE6FFED)
                            : const Color(0xFFFFF1F0),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(_msg!,
                          style: TextStyle(
                              color: _okMsg
                                  ? const Color(0xFF16A34A)
                                  : const Color(0xFFCF1322),
                              fontSize: 13)),
                    ),
                  const SizedBox(height: 18),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _loading ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1678FC),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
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
