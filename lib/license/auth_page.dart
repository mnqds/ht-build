// ============================================================
// 账号页（登录 / 注册 / 修改密码 三合一）
// 设计：渐变背景 + 白色卡片 + 精致阴影
// 通过 AuthMode 构造参数决定模式
// 成功后：
//   - login/register → 自动 pop 回个人中心（licenseRepo.notifyListeners 会刷新按钮状态）
//   - changePassword → pop 回个人中心
// ============================================================
import 'package:flutter/material.dart';

import 'license_repository.dart';

enum AuthMode { login, register, changePassword }

class AuthPage extends StatefulWidget {
  final AuthMode initialMode;
  const AuthPage({super.key, this.initialMode = AuthMode.login});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  late AuthMode _mode;
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _oldPassCtrl = TextEditingController();
  final _newPassCtrl = TextEditingController();
  bool _loading = false;
  String? _msg;
  bool _ok = false;

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
  }

  @override
  void dispose() {
    _userCtrl.dispose();
    _passCtrl.dispose();
    _oldPassCtrl.dispose();
    _newPassCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _loading = true;
      _msg = null;
    });
    final r = await _doSubmit();
    if (!mounted) return;
    setState(() {
      _loading = false;
      _ok = r['ok'] == true;
      _msg = r['msg'] as String? ?? (_ok ? '操作成功' : '操作失败');
    });
    if (_ok) {
      // 成功后自动 pop 回个人中心
      await Future.delayed(const Duration(milliseconds: 600));
      if (mounted) Navigator.of(context).pop();
    }
  }

  Future<Map<String, dynamic>> _doSubmit() async {
    switch (_mode) {
      case AuthMode.login:
      case AuthMode.register:
        final u = _userCtrl.text.trim();
        final p = _passCtrl.text;
        if (u.length < 4) return {'ok': false, 'msg': '账号至少 4 位（字母/数字/下划线）'};
        if (p.length < 6) return {'ok': false, 'msg': '密码至少 6 位'};
        return _mode == AuthMode.register
            ? await licenseRepo.register(u, p)
            : await licenseRepo.login(u, p);
      case AuthMode.changePassword:
        final oldP = _oldPassCtrl.text;
        final newP = _newPassCtrl.text;
        if (oldP.isEmpty) return {'ok': false, 'msg': '请输入旧密码'};
        if (newP.length < 6) return {'ok': false, 'msg': '新密码至少 6 位'};
        if (newP == oldP) return {'ok': false, 'msg': '新密码不能与旧密码相同'};
        return await licenseRepo.changePassword(oldP, newP);
    }
  }

  String get _title {
    switch (_mode) {
      case AuthMode.login:
        return '登录账号';
      case AuthMode.register:
        return '注册账号';
      case AuthMode.changePassword:
        return '修改密码';
    }
  }

  String get _primaryBtnText {
    switch (_mode) {
      case AuthMode.login:
        return '立即登录';
      case AuthMode.register:
        return '注册并登录';
      case AuthMode.changePassword:
        return '确认修改';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1678FC), Color(0xFF4E9BFF), Color(0xFFF7F8FA)],
            stops: [0, 0.5, 0.5],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // 顶部返回
              SizedBox(
                height: 48,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 20),
                      // Logo
                      Container(
                        width: 72,
                        height: 72,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.12),
                              blurRadius: 18,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: const Icon(Icons.verified_user_rounded,
                            color: Color(0xFF1678FC), size: 36),
                      ),
                      const SizedBox(height: 18),
                      Text(_title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white)),
                      const SizedBox(height: 6),
                      Text(_mode == AuthMode.changePassword
                          ? '修改当前账号密码'
                          : '幻图 · 账号系统',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontSize: 13, color: Color(0xFFE0EBFF))),
                      const SizedBox(height: 28),
                      // 白色卡片
                      Container(
                        padding: const EdgeInsets.fromLTRB(20, 22, 20, 16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.08),
                              blurRadius: 28,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (_mode != AuthMode.changePassword) ...[
                              _field('账号', _userCtrl, '4~24 位字母/数字/下划线'),
                              const SizedBox(height: 14),
                            ] else ...[
                              Text('当前账号：${licenseRepo.username ?? ''}',
                                  style: const TextStyle(
                                      fontSize: 13, color: Color(0xFF888888))),
                              const SizedBox(height: 14),
                            ],
                            if (_mode == AuthMode.changePassword) ...[
                              _field('旧密码', _oldPassCtrl, '请输入当前密码', obscure: true),
                              const SizedBox(height: 14),
                              _field('新密码', _newPassCtrl, '6~64 位', obscure: true),
                            ] else ...[
                              _field('密码', _passCtrl, '6~64 位', obscure: true),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (_msg != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: _ok
                                ? const Color(0xFFE6FFED)
                                : const Color(0xFFFFF1F0),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              Icon(_ok ? Icons.check_circle_outline : Icons.error_outline,
                                  size: 18,
                                  color: _ok
                                      ? const Color(0xFF16A34A)
                                      : const Color(0xFFCF1322)),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(_msg!,
                                    style: TextStyle(
                                        color: _ok
                                            ? const Color(0xFF16A34A)
                                            : const Color(0xFFCF1322),
                                        fontSize: 13)),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 20),
                      SizedBox(
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _loading ? null : _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1678FC),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14)),
                            elevation: 0,
                          ),
                          child: _loading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                      color: Colors.white, strokeWidth: 2.2))
                              : Text(_primaryBtnText,
                                  style: const TextStyle(
                                      fontSize: 17, fontWeight: FontWeight.w600)),
                        ),
                      ),
                      if (_mode != AuthMode.changePassword) ...[
                        const SizedBox(height: 10),
                        TextButton(
                          onPressed: _loading
                              ? null
                              : () => setState(() {
                                    _mode = _mode == AuthMode.login
                                        ? AuthMode.register
                                        : AuthMode.login;
                                    _msg = null;
                                  }),
                          child: Text(
                            _mode == AuthMode.login
                                ? '没有账号？去注册'
                                : '已有账号？去登录',
                            style: const TextStyle(
                                color: Color(0xFF1678FC), fontSize: 15),
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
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

  Widget _field(String label, TextEditingController ctrl, String hint, {bool obscure = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1A1A1A))),
        const SizedBox(height: 8),
        Container(
          height: 44,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F7FA),
            borderRadius: BorderRadius.circular(10),
          ),
          child: TextField(
            controller: ctrl,
            obscureText: obscure,
            style: const TextStyle(
                fontSize: 15,
                color: Color(0xFF1A1A1A),
                fontWeight: FontWeight.w500),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(
                  fontSize: 13, color: Color(0xFFB8BDC7)),
              border: InputBorder.none,
              isDense: true,
            ),
          ),
        ),
      ],
    );
  }
}
