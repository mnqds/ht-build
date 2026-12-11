import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../license/auth_page.dart';
import '../license/license_activator_page.dart';
import '../license/license_repository.dart';
import '../res/r_img.dart';
import '../widgets/common/ui.dart';
import 'home/home_setting_page.dart';

/// 个人中心页（登录后），对应 home_fm_mine.xml。
/// 顶部 280dp 背景 + 头像/昵称/手机号，下方“我的钱包”与“解封水印”卡片 + 功能列表。
class MinePage extends StatelessWidget {
  const MinePage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: licenseRepo,
      builder: (_, __) => PageAnnotated(
        darkIcons: true,
        child: Scaffold(
          backgroundColor: const Color(0xFFF7F7F7),
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _header(),
                _content(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------- 头部 ----------------
  Widget _header() {
    final loggedIn = licenseRepo.username != null;
    final username = licenseRepo.username ?? '';
    return SizedBox(
      height: 280,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(RImg.iconMineBgNeedLoginBg, fit: BoxFit.fill),
          Column(
            children: [
              const SizedBox(height: 45),
              const Text('个人中心',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF191919),
                      fontFamily: 'SourceHanSans')),
              const SizedBox(height: 25),
              Image.asset(RImg.iconMainLoginDefaultImage,
                  width: 60, height: 60, fit: BoxFit.contain),
              const SizedBox(height: 10),
              Text(loggedIn ? username : '未登录',
                  style: const TextStyle(
                      fontSize: 15,
                      color: Colors.white,
                      fontFamily: 'SourceHanSans')),
              const SizedBox(height: 5),
              if (loggedIn)
                const SizedBox.shrink()
              else
                const SizedBox.shrink(),
              // 账号系统按钮（头像下方）
              const SizedBox(height: 14),
              _accountButtons(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _accountButtons() {
    final loggedIn = licenseRepo.username != null;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (!loggedIn) ...[
          _accountBtn('注册账号', onTap: (ctx) => Navigator.of(ctx).push(
            MaterialPageRoute(builder: (_) => const AuthPage(initialMode: AuthMode.register)),
          )),
          const SizedBox(width: 12),
          _accountBtn('登录', onTap: (ctx) => Navigator.of(ctx).push(
            MaterialPageRoute(builder: (_) => const AuthPage(initialMode: AuthMode.login)),
          )),
        ] else ...[
          _accountBtn('修改密码', onTap: (ctx) => Navigator.of(ctx).push(
            MaterialPageRoute(builder: (_) => const AuthPage(initialMode: AuthMode.changePassword)),
          )),
          const SizedBox(width: 12),
          _accountBtn('退出登录', isPrimary: false, onTap: (ctx) async {
            final confirm = await showDialog<bool>(context: ctx, builder: (_) => AlertDialog(
              title: const Text('退出登录'),
              content: const Text('确定要退出当前账号吗？'),
              actions: [
                TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('取消')),
                TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('确定', style: TextStyle(color: Color(0xFFCF1322)))),
              ],
            ));
            if (confirm == true) {
              await licenseRepo.logout();
              if (ctx.mounted) ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content: Text('已退出登录')));
            }
          }),
        ],
      ],
    );
  }

  Widget _accountBtn(String text, {required void Function(BuildContext) onTap, bool isPrimary = true}) {
    return Builder(
      builder: (ctx) => GestureDetector(
        onTap: () => onTap(ctx),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          decoration: BoxDecoration(
            color: isPrimary ? Colors.white : Colors.white.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(18),
            border: isPrimary ? null : Border.all(color: Colors.white.withValues(alpha: 0.4)),
          ),
          child: Text(text,
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isPrimary ? const Color(0xFF1A1A1A) : Colors.white,
                  fontFamily: 'SourceHanSans')),
        ),
      ),
    );
  }

  // ---------------- 内容区（#F7F7F7 顶部圆角） ----------------
  Widget _content(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFFF7F7F7),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _walletCard(context),
          _unsealCard(context),
          _menuList(context),
        ],
      ),
    );
  }

  // ---------------- 我的钱包卡片 ----------------
  Widget _walletCard(BuildContext context) {
    return _whiteCard(
      margin: const EdgeInsets.all(15),
      child: _walletRow(context),
    );
  }

  Widget _walletRow(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _todo(context, '我的钱包'),
      child: SizedBox(
        height: 40,
        child: Row(
          children: [
            const SizedBox(width: 8),
            const Expanded(
              child: Text('我的钱包',
                  style: TextStyle(
                      fontSize: 13,
                      color: Color(0xFF292828),
                      fontFamily: 'SourceHanSans')),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: Image.asset(RImg.iconMineRight,
                  width: 7, height: 13, fit: BoxFit.contain),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- 解封水印卡片 ----------------
  Widget _unsealCard(BuildContext context) {
    return _whiteCard(
      margin: const EdgeInsets.fromLTRB(15, 0, 15, 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 5),
          _unsealHeader(),
          _unsealInput(context),
          const SizedBox(height: 5),
        ],
      ),
    );
  }

  Widget _unsealHeader() {
    return Row(
      children: [
        const SizedBox(width: 7),
        Image.asset(RImg.iconRectangleMine,
            width: 2, height: 20, fit: BoxFit.fill),
        const SizedBox(width: 5),
        const Expanded(
          child: Text('解封水印',
              style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF000511),
                  fontFamily: 'SourceHanSans')),
        ),
        Image.asset(RImg.iconAuthorizationCodeMine,
            width: 70, height: 18, fit: BoxFit.contain),
      ],
    );
  }

  Widget _unsealInput(BuildContext context) {
    final on = !licenseRepo.watermarkOn;
    return Row(
      children: [
        const SizedBox(width: 15),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                on
                    ? '已激活  ${licenseRepo.expiresAt ?? ""}'
                    : '未激活（仅供娱乐水印）',
                style: TextStyle(
                  fontSize: 13,
                  color: on ? const Color(0xFF16A34A) : const Color(0xFFBEBEC0),
                  fontFamily: 'SourceHanSans',
                ),
              ),
              if (on)
                Text(
                  '剩余 ${_remainText(licenseRepo.remainSeconds)}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF888888),
                    fontFamily: 'SourceHanSans',
                  ),
                ),
            ],
          ),
        ),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const LicenseActivatorPage()),
            );
          },
          child: Container(
            height: 35,
            margin: const EdgeInsets.only(top: 15),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: const Color(0xFF3D9AEC),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(on ? '管理' : '激活',
                style: const TextStyle(
                    fontSize: 14,
                    color: Colors.white,
                    fontFamily: 'SourceHanSans')),
          ),
        ),
        const SizedBox(width: 15),
      ],
    );
  }

  String _remainText(int sec) {
    if (sec <= 0) return '—';
    final d = sec ~/ 86400;
    final h = (sec % 86400) ~/ 3600;
    final m = (sec % 3600) ~/ 60;
    if (d > 0) return '$d 天 $h 小时';
    if (h > 0) return '$h 小时 $m 分';
    return '$m 分钟';
  }

  // ---------------- 功能列表（recy_main） ----------------
  Widget _menuList(BuildContext context) {
    return _whiteCard(
      margin: const EdgeInsets.all(15),
      child: Column(
        children: [
          _menuRow(context, RImg.iconMainMineSettings, '设置'),
          _menuRow(context, RImg.iconMainMineFeedback, '在线反馈'),
          _menuRow(context, RImg.iconMainMineFeedback, '客服联系方式'),
          _menuRow(context, RImg.iconMainMineFeedback, 'BUG提交'),
          _menuRow(context, RImg.iconMainMineInvateFriends, '邀请好友'),
          _menuRow(context, RImg.iconMainMineVipDark, 'VIP会员'),
          _menuRow(context, RImg.iconMainMineSettings, '公告',
              redDot: licenseRepo.hasNewAnnouncement),
        ],
      ),
    );
  }

  Widget _menuRow(BuildContext context, String icon, String label,
      {bool redDot = false}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (label == '设置') {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const HomeSettingPage()),
          );
        } else if (label == '公告') {
          licenseRepo.refreshAnnouncement();
          licenseRepo.markAnnouncementSeen();
        } else if (label == '客服联系方式') {
          _showCustomerService(context);
        } else if (label == 'BUG提交') {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const BugReportPage()),
          );
        } else {
          _todo(context, label);
        }
      },
      child: SizedBox(
        height: 50,
        child: Row(
          children: [
            const SizedBox(width: 15),
            Image.asset(icon, width: 22, height: 22, fit: BoxFit.contain),
            const SizedBox(width: 12),
            Expanded(
              child: Row(
                children: [
                  Text(label,
                      style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF292828),
                          fontFamily: 'SourceHanSans')),
                  if (redDot) ...[
                    const SizedBox(width: 6),
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFF3B30),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 15),
              child: Image.asset(RImg.iconArrawRight,
                  width: 6, height: 12, fit: BoxFit.contain),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- 通用白卡片 ----------------
  Widget _whiteCard({required EdgeInsets margin, required Widget child}) {
    return Container(
      margin: margin,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: child,
    );
  }

  void _todo(BuildContext context, String t) {
    HapticFeedback.selectionClick();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('$t（模拟器本地演示）',
          style: const TextStyle(fontFamily: 'SourceHanSans')),
      duration: const Duration(milliseconds: 900),
    ));
  }

  /// 客服/代理联系方式弹窗（优先账号代理信息，未充值/无代理时用全局客服）
  void _showCustomerService(BuildContext context) {
    final hasAgent = licenseRepo.agentWechat.isNotEmpty || licenseRepo.agentQq.isNotEmpty;
    final wechat = hasAgent ? licenseRepo.agentWechat : licenseRepo.csWechat;
    final qq = hasAgent ? licenseRepo.agentQq : licenseRepo.csQq;
    final hasAny = wechat.isNotEmpty || qq.isNotEmpty;
    final title = hasAgent
        ? (licenseRepo.agentName.isNotEmpty ? '联系代理 · ${licenseRepo.agentName}' : '联系代理')
        : '联系客服';
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                      fontFamily: 'SourceHanSans')),
              const SizedBox(height: 16),
              if (hasAny) ...[
                if (wechat.isNotEmpty)
                  Row(
                    children: [
                      const SizedBox(
                        width: 64,
                        child: Text('微信',
                            style: TextStyle(
                                fontSize: 14,
                                color: Color(0xFF888888),
                                fontFamily: 'SourceHanSans')),
                      ),
                      Expanded(
                        child: SelectableText(wechat,
                            style: const TextStyle(
                                fontSize: 15,
                                color: Colors.black,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'SourceHanSans')),
                      ),
                    ],
                  ),
                if (wechat.isNotEmpty && qq.isNotEmpty)
                  const SizedBox(height: 12),
                if (qq.isNotEmpty)
                  Row(
                    children: [
                      const SizedBox(
                        width: 64,
                        child: Text('QQ',
                            style: TextStyle(
                                fontSize: 14,
                                color: Color(0xFF888888),
                                fontFamily: 'SourceHanSans')),
                      ),
                      Expanded(
                        child: SelectableText(qq,
                            style: const TextStyle(
                                fontSize: 15,
                                color: Colors.black,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'SourceHanSans')),
                      ),
                    ],
                  ),
              ] else
                const Text('暂未配置，请稍后再试',
                    style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF999999),
                        fontFamily: 'SourceHanSans')),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF07C160),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    elevation: 0,
                  ),
                  child: const Text('我知道了',
                      style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'SourceHanSans')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// BUG 提交页
class BugReportPage extends StatefulWidget {
  const BugReportPage({super.key});

  @override
  State<BugReportPage> createState() => _BugReportPageState();
}

class _BugReportPageState extends State<BugReportPage> {
  final _descCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _descCtrl.dispose();
    _contactCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final desc = _descCtrl.text.trim();
    if (desc.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('请先描述遇到的问题',
              style: TextStyle(fontFamily: 'SourceHanSans'))));
      return;
    }
    setState(() => _submitting = true);
    // 真实提交到授权服务器 → 后台「用户反馈」
    final r = await licenseRepo.submitBug(
      content: desc,
      contact: _contactCtrl.text.trim(),
    );
    if (!mounted) return;
    setState(() => _submitting = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(r['ok'] == true ? '提交成功，感谢反馈！' : (r['msg']?.toString() ?? '提交失败，请稍后重试'),
            style: const TextStyle(fontFamily: 'SourceHanSans'))));
    if (r['ok'] == true) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black, size: 22),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('BUG提交',
            style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: Colors.black,
                fontFamily: 'SourceHanSans')),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _card('问题描述',
              TextField(
                controller: _descCtrl,
                maxLines: 6,
                maxLength: 500,
                decoration: InputDecoration(
                  hintText: '请详细描述遇到的问题（页面、操作步骤、异常表现）',
                  counterText: '',
                  border: InputBorder.none,
                  hintStyle: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFFAAAAAA),
                      fontFamily: 'SourceHanSans'),
                ),
                style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black,
                    fontFamily: 'SourceHanSans'),
              )),
          const SizedBox(height: 14),
          _card('联系方式（选填）',
              TextField(
                controller: _contactCtrl,
                maxLength: 50,
                decoration: InputDecoration(
                  hintText: 'QQ / 微信，方便我们联系你',
                  counterText: '',
                  border: InputBorder.none,
                  hintStyle: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFFAAAAAA),
                      fontFamily: 'SourceHanSans'),
                ),
                style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black,
                    fontFamily: 'SourceHanSans'),
              )),
          const SizedBox(height: 24),
          SizedBox(
            height: 46,
            child: ElevatedButton(
              onPressed: _submitting ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF07C160),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
                elevation: 0,
              ),
              child: _submitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2))
                  : const Text('提交',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                          fontFamily: 'SourceHanSans')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card(String title, Widget field) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF888888),
                  fontFamily: 'SourceHanSans')),
          const SizedBox(height: 4),
          field,
        ],
      ),
    );
  }
}
