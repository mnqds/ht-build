// ============================================================
// 账号授权页（从个人中心行进入）
// 已登录：账号 / 到期时间 / 代理信息 + 卡密充值 + 退出登录
// 卡密充值到账号（不绑设备），账号自动继承卡密预绑代理
// ============================================================
import 'package:flutter/material.dart';

import 'license_repository.dart';
import '../res/app_transitions.dart';

class LicenseActivatorPage extends StatefulWidget {
  const LicenseActivatorPage({super.key});

  @override
  State<LicenseActivatorPage> createState() => _LicenseActivatorPageState();
}

class _LicenseActivatorPageState extends State<LicenseActivatorPage> {
  final _ctrl = TextEditingController();
  bool _loading = false;
  String? _msg;
  bool _ok = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _redeem() async {
    final key = _ctrl.text.trim().toUpperCase();
    if (key.length != 16) {
      setState(() { _ok = false; _msg = '卡密必须是 16 位'; });
      return;
    }
    setState(() { _loading = true; _msg = null; });
    final r = await licenseRepo.redeem(key);
    if (!mounted) return;
    setState(() {
      _loading = false;
      _ok = r['ok'] == true;
      _msg = r['msg'] as String? ?? (_ok ? '充值成功' : '充值失败');
    });
    if (_ok) _ctrl.clear();
  }

  Future<void> _logout() async {
    final yes = await showAppDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('退出登录', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        content: const Text('退出后本设备将回到登录页', style: TextStyle(fontSize: 15)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('取消')),
          TextButton(onPressed: () => Navigator.pop(c, true),
              child: const Text('退出', style: TextStyle(color: Color(0xFFCF1322)))),
        ],
      ),
    );
    if (yes != true) return;
    await licenseRepo.logout();
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black, size: 22),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('账号授权', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.black)),
        centerTitle: true,
      ),
      body: ListenableBuilder(
        listenable: licenseRepo,
        builder: (_, __) => ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // 账号信息
            _Card(
              title: '当前账号',
              children: [
                _row('账号', licenseRepo.username ?? '—'),
                _row('授权状态', licenseRepo.watermarkOn ? '未授权（请充值卡密）' : '已授权'),
                _row('到期时间', licenseRepo.expiresAt ?? '—'),
                _row('剩余', _remainText(licenseRepo.remainSeconds)),
              ],
            ),
            const SizedBox(height: 16),
            // 代理信息（充值卡密后自动继承）
            if (licenseRepo.agentName.isNotEmpty ||
                licenseRepo.agentWechat.isNotEmpty ||
                licenseRepo.agentQq.isNotEmpty)
              _Card(
                title: '我的代理',
                children: [
                  if (licenseRepo.agentName.isNotEmpty) _row('代理', licenseRepo.agentName),
                  if (licenseRepo.agentWechat.isNotEmpty)
                    _row('微信', licenseRepo.agentWechat, selectable: true),
                  if (licenseRepo.agentQq.isNotEmpty)
                    _row('QQ', licenseRepo.agentQq, selectable: true),
                ],
              ),
            if (licenseRepo.agentName.isNotEmpty ||
                licenseRepo.agentWechat.isNotEmpty ||
                licenseRepo.agentQq.isNotEmpty)
              const SizedBox(height: 16),
            // 卡密充值
            _Card(
              title: '卡密充值（充值到当前账号，不绑设备）',
              children: [
                TextField(
                  controller: _ctrl,
                  maxLength: 16,
                  textCapitalization: TextCapitalization.characters,
                  decoration: InputDecoration(
                    hintText: 'XXXXXXXXXXXXXXXX',
                    counterText: '',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                      borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                      borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                      borderSide: const BorderSide(color: Color(0xFF1678FC), width: 1.5),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 44,
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _loading ? null : _redeem,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1678FC),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                      elevation: 0,
                    ),
                    child: _loading
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Text('立即充值', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
                  ),
                ),
              ],
            ),
            if (_msg != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _ok ? const Color(0xFFE6FFED) : const Color(0xFFFFF1F0),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(_msg!,
                    style: TextStyle(color: _ok ? const Color(0xFF16A34A) : const Color(0xFFCF1322), fontSize: 13)),
              ),
            ],
            const SizedBox(height: 16),
            _Card(
              title: '设备 ID（发给管理/代理查询）',
              children: [
                SelectableText(
                  licenseRepo.deviceId ?? '无法获取，请检查系统权限',
                  style: const TextStyle(fontSize: 12, color: Color(0xFF666666), fontFamily: 'SourceHanSans'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 44,
              child: OutlinedButton(
                onPressed: _logout,
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFFCF1322)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                ),
                child: const Text('退出登录', style: TextStyle(color: Color(0xFFCF1322), fontSize: 15)),
              ),
            ),
            const SizedBox(height: 12),
            const Text('同一账号仅允许一台设备在线，新设备登录后旧设备将被强制保护',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Color(0xFFAAAAAA))),
          ],
        ),
      ),
    );
  }

  Widget _row(String k, String v, {bool selectable = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          children: [
            SizedBox(width: 80, child: Text(k, style: const TextStyle(fontSize: 13, color: Color(0xFF888888)))),
            Expanded(
              child: selectable
                  ? SelectableText(v, style: const TextStyle(fontSize: 15, color: Colors.black))
                  : Text(v, style: const TextStyle(fontSize: 15, color: Colors.black)),
            ),
          ],
        ),
      );

  String _remainText(int sec) {
    if (sec <= 0) return '—';
    final d = sec ~/ 86400;
    final h = (sec % 86400) ~/ 3600;
    final m = (sec % 3600) ~/ 60;
    if (d > 0) return '$d 天 $h 小时';
    if (h > 0) return '$h 小时 $m 分';
    return '$m 分钟';
  }
}

class _Card extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _Card({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFF0F0F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 13, color: Color(0xFF888888), fontFamily: 'SourceHanSans')),
          const SizedBox(height: 6),
          ...children,
        ],
      ),
    );
  }
}
