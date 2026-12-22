// ============================================================
// 账号页（登录 / 注册 / 修改密码 三合一）
// 视觉：品牌蓝渐变头图 + 漂浮光晕 + 白色圆角卡片 + 分段切换
// 通过 AuthMode 构造参数决定模式
// 成功后：
//   - login/register → 自动 pop 回个人中心（licenseRepo.notifyListeners 会刷新按钮状态）
//   - changePassword → pop 回个人中心
// ============================================================
import 'package:flutter/material.dart';

import 'license_repository.dart';
import '../res/secure_assets.dart';

enum AuthMode { login, register, changePassword }

const Color _kBlue = Color(0xFF1A5CFF);
const Color _kInk = Color(0xFF182036);
const Color _kSub = Color(0xFF8B92A4);
const Color _kLine = Color(0xFFE6EBF4);
const Color _kFieldBg = Color(0xFFF7F9FD);
const Color _kPageBg = Color(0xFFF4F6FB);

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
  bool _hidePass = true;
  bool _hideOld = true;
  bool _hideNew = true;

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
    if (_loading) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _msg = null;
    });
    final r = await _doSubmit();
    if (!mounted) return;
    final ok = r['ok'] == true;
    final rawMsg = (r['msg'] as String?)?.trim() ?? '';
    String msg;
    if (ok) {
      // 服务端成功只返回 "ok"，转换为友好文案
      final fallback = _mode == AuthMode.register
          ? '注册成功，已自动登录'
          : (_mode == AuthMode.login ? '登录成功' : '修改成功');
      msg = (rawMsg.isEmpty || rawMsg.toLowerCase() == 'ok') ? fallback : rawMsg;
    } else {
      msg = rawMsg.isEmpty ? '操作失败' : rawMsg;
    }
    setState(() {
      _loading = false;
      _ok = ok;
      _msg = msg;
    });
    if (_ok) {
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
        if (u.length < 4) {
          return {'ok': false, 'msg': '账号至少 4 位（字母/数字/下划线）'};
        }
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

  void _switchMode(AuthMode m) {
    if (_loading || _mode == m) return;
    setState(() {
      _mode = m;
      _msg = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Scaffold(
      backgroundColor: _kPageBg,
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          // 顶部品牌渐变头图
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 330,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment(-0.9, -0.7),
                  end: Alignment(0.9, 0.8),
                  colors: [
                    Color(0xFF091338),
                    Color(0xFF0F2A80),
                    Color(0xFF1C54E8),
                    Color(0xFF2E7BFF),
                  ],
                  stops: [0.0, 0.44, 0.8, 1.0],
                ),
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(36)),
              ),
              child: Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  Positioned(
                    right: -70,
                    top: -60,
                    child: _glowCircle(190, Colors.white.withValues(alpha: 0.10)),
                  ),
                  Positioned(
                    right: 18,
                    top: 118,
                    child: _glowCircle(92, const Color(0xFF63E0FF).withValues(alpha: 0.20)),
                  ),
                  Positioned(
                    left: -54,
                    top: 150,
                    child: _glowCircle(148, const Color(0xFF6B8CFF).withValues(alpha: 0.18)),
                  ),
                  Positioned(
                    right: -26,
                    bottom: -58,
                    child: Text(
                      '幻',
                      style: TextStyle(
                        fontSize: 190,
                        height: 1,
                        fontWeight: FontWeight.w900,
                        color: Colors.white.withValues(alpha: 0.05),
                        fontFamily: 'SourceHanSans',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(22, 8, 22, 26 + bottomInset),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _topBar(context),
                  const SizedBox(height: 22),
                  _brand(),
                  const SizedBox(height: 28),
                  _card(),
                  const SizedBox(height: 18),
                  _footer(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _glowCircle(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }

  Widget _topBar(BuildContext context) {
    return SizedBox(
      height: 42,
      child: Row(
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.maybePop(context),
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.14),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withValues(alpha: 0.24)),
              ),
              alignment: Alignment.center,
              child: const Icon(Icons.arrow_back_ios_new_rounded,
                  color: Colors.white, size: 17),
            ),
          ),
          const Spacer(),
          Container(
            height: 30,
            padding: const EdgeInsets.symmetric(horizontal: 11),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Colors.white.withValues(alpha: 0.20)),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.verified_user_rounded, color: Colors.white, size: 13),
                SizedBox(width: 5),
                Text(
                  '幻图会员 · 安全登录',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                    fontFamily: 'SourceHanSans',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _brand() {
    final isLogin = _mode == AuthMode.login;
    final isReg = _mode == AuthMode.register;
    final title = isLogin ? '欢迎回到幻图' : (isReg ? '加入幻图会员' : '修改账号密码');
    final sub = isLogin
        ? '登录后同步会员权益、素材与云端数据'
        : (isReg ? '注册幻图会员，解锁全部模拟场景与高级工具' : '验证当前密码后设置新的登录密码');
    return Row(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.18),
                blurRadius: 18,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          padding: const EdgeInsets.all(8),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SecureImage.asset('assets/img/huantu_logo.png', fit: BoxFit.contain),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 23,
                  height: 1.15,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  fontFamily: 'SourceHanSans',
                ),
              ),
              const SizedBox(height: 7),
              Text(
                sub,
                style: TextStyle(
                  fontSize: 12,
                  height: 1.35,
                  color: Colors.white.withValues(alpha: 0.74),
                  fontFamily: 'SourceHanSans',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _card() {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F2A80).withValues(alpha: 0.10),
            blurRadius: 30,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_mode != AuthMode.changePassword) ...[
            _segmented(),
            const SizedBox(height: 18),
          ],
          if (_mode == AuthMode.changePassword) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
              decoration: BoxDecoration(
                color: _kFieldBg,
                borderRadius: BorderRadius.circular(13),
                border: Border.all(color: _kLine),
              ),
              child: Row(
                children: [
                  const Icon(Icons.account_circle_outlined,
                      size: 19, color: _kBlue),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '当前账号：${licenseRepo.username ?? ''}',
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: _kInk,
                        fontFamily: 'SourceHanSans',
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          if (_mode != AuthMode.changePassword) ...[
            _field(
              label: '账号',
              hint: '请输入 4~24 位账号',
              icon: Icons.person_outline_rounded,
              controller: _userCtrl,
              action: TextInputAction.next,
            ),
            const SizedBox(height: 14),
          ],
          if (_mode == AuthMode.changePassword) ...[
            _field(
              label: '旧密码',
              hint: '请输入当前密码',
              icon: Icons.lock_outline_rounded,
              controller: _oldPassCtrl,
              obscure: _hideOld,
              onToggleObscure: () => setState(() => _hideOld = !_hideOld),
              action: TextInputAction.next,
            ),
            const SizedBox(height: 14),
            _field(
              label: '新密码',
              hint: '请设置 6~64 位新密码',
              icon: Icons.lock_reset_rounded,
              controller: _newPassCtrl,
              obscure: _hideNew,
              onToggleObscure: () => setState(() => _hideNew = !_hideNew),
              action: TextInputAction.done,
              onSubmitted: (_) => _submit(),
            ),
          ] else ...[
            _field(
              label: '密码',
              hint: _mode == AuthMode.register ? '请设置 6~64 位密码' : '请输入登录密码',
              icon: Icons.lock_outline_rounded,
              controller: _passCtrl,
              obscure: _hidePass,
              onToggleObscure: () => setState(() => _hidePass = !_hidePass),
              action: TextInputAction.done,
              onSubmitted: (_) => _submit(),
            ),
          ],
          if (_msg != null) ...[
            const SizedBox(height: 14),
            _messageBox(),
          ],
          const SizedBox(height: 20),
          _primaryButton(),
          if (_mode != AuthMode.changePassword) ...[
            const SizedBox(height: 14),
            Center(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _switchMode(_mode == AuthMode.login
                    ? AuthMode.register
                    : AuthMode.login),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                  child: Text.rich(
                    TextSpan(
                      style: const TextStyle(
                        fontSize: 13,
                        color: _kSub,
                        fontFamily: 'SourceHanSans',
                      ),
                      children: [
                        TextSpan(
                            text: _mode == AuthMode.login ? '还没有账号？' : '已经有账号了？'),
                        TextSpan(
                          text: _mode == AuthMode.login ? ' 立即注册' : ' 去登录',
                          style: const TextStyle(
                            color: _kBlue,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'SourceHanSans',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${_mode == AuthMode.login ? '登录' : '注册'}即代表同意《用户协议》与《隐私政策》',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 10.5,
                color: Color(0xFFA8B0C0),
                fontFamily: 'SourceHanSans',
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _segmented() {
    return Container(
      height: 46,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F4FA),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          _segment('登录', AuthMode.login),
          _segment('注册', AuthMode.register),
        ],
      ),
    );
  }

  Widget _segment(String text, AuthMode mode) {
    final active = _mode == mode;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _switchMode(mode),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(11),
            boxShadow: active
                ? [
                    BoxShadow(
                      color: const Color(0xFF0F2A80).withValues(alpha: 0.10),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: Text(
            text,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              color: active ? _kBlue : const Color(0xFF7C8598),
              fontFamily: 'SourceHanSans',
            ),
          ),
        ),
      ),
    );
  }

  Widget _field({
    required String label,
    required String hint,
    required IconData icon,
    required TextEditingController controller,
    bool obscure = false,
    VoidCallback? onToggleObscure,
    TextInputAction action = TextInputAction.next,
    ValueChanged<String>? onSubmitted,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 2, bottom: 7),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: Color(0xFF5B6478),
              fontFamily: 'SourceHanSans',
            ),
          ),
        ),
        Container(
          height: 50,
          padding: const EdgeInsets.only(left: 13, right: 4),
          decoration: BoxDecoration(
            color: _kFieldBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: _kLine),
          ),
          child: Row(
            children: [
              Icon(icon, size: 19, color: const Color(0xFF8E98AC)),
              const SizedBox(width: 9),
              Expanded(
                child: TextField(
                  controller: controller,
                  obscureText: obscure,
                  enableSuggestions: false,
                  autocorrect: false,
                  textInputAction: action,
                  onSubmitted: onSubmitted,
                  style: const TextStyle(
                    fontSize: 15,
                    color: _kInk,
                    fontWeight: FontWeight.w500,
                    fontFamily: 'SourceHanSans',
                  ),
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFFB4BCCA),
                      fontWeight: FontWeight.w400,
                      fontFamily: 'SourceHanSans',
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              if (onToggleObscure != null)
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onToggleObscure,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                    child: Icon(
                      obscure
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      size: 19,
                      color: const Color(0xFF9AA3B5),
                    ),
                  ),
                )
              else
                const SizedBox(width: 9),
            ],
          ),
        ),
      ],
    );
  }

  Widget _messageBox() {
    final ok = _ok;
    final color = ok ? const Color(0xFF16A34A) : const Color(0xFFD93025);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: ok ? const Color(0xFFEAF9EF) : const Color(0xFFFFF1F0),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.18)),
      ),
      child: Row(
        children: [
          Icon(ok ? Icons.check_circle_rounded : Icons.error_rounded,
              size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _msg ?? '',
              style: TextStyle(
                color: color,
                fontSize: 12.5,
                height: 1.35,
                fontFamily: 'SourceHanSans',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _primaryButton() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _loading ? null : _submit,
      child: Container(
        height: 51,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Color(0xFF1A5CFF), Color(0xFF3D82FF)],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: _kBlue.withValues(alpha: 0.28),
              blurRadius: 16,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        child: _loading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                    color: Colors.white, strokeWidth: 2.2),
              )
            : Text(
                _primaryBtnText,
                style: const TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                  letterSpacing: 1,
                  fontFamily: 'SourceHanSans',
                ),
              ),
      ),
    );
  }

  Widget _footer() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.lock_rounded,
            size: 12, color: const Color(0xFFA8B0C0)),
        const SizedBox(width: 5),
        const Text(
          '幻图会员账号系统 · 安全加密传输',
          style: TextStyle(
            fontSize: 11,
            color: Color(0xFFA8B0C0),
            fontFamily: 'SourceHanSans',
          ),
        ),
      ],
    );
  }
}
