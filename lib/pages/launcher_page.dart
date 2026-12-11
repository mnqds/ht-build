import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../res/colors.dart';
import '../widgets/common/ui.dart';
import 'wechat/wx_main_page.dart';
import 'alipay/zfb_main_page.dart';

/// 启动入口：选择模拟模块
class LauncherPage extends StatelessWidget {
  const LauncherPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F6F8),
        body: SafeArea(
          child: Column(
            children: [
              const Spacer(flex: 2),
              const Text('界面交互模拟器',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1A1A1A),
                    fontFamily: 'SourceHanSans',
                  )),
              const SizedBox(height: 10),
              const Text('纯本地静态演示 · 无联网 · 无支付功能',
                  style: TextStyle(
                      fontSize: 13,
                      color: Color(0xFF999999),
                      fontFamily: 'SourceHanSans')),
              const Spacer(flex: 2),
              _Entry(
                title: '微信',
                subtitle: '聊天 · 通讯录 · 发现 · 支付',
                gradient: const [Color(0xFF2BB867), Color(0xFF07C160)],
                icon: Icons.chat_bubble_rounded,
                onTap: () => _open(context, const WxMainPage()),
              ),
              const SizedBox(height: 18),
              _Entry(
                title: '支付宝',
                subtitle: '消息 · 我的 · 转账 · 收付款',
                gradient: const [Color(0xFF3F8FFF), Color(0xFF1477FF)],
                icon: Icons.account_balance_wallet_rounded,
                onTap: () => _open(context, const ZfbMainPage()),
              ),
              const Spacer(flex: 3),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 30),
                child: Text(
                  '本应用仅用于界面与交互效果展示，所有数据均为本地虚构，\n不提供任何真实社交、支付或联网服务。',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 11,
                      height: 1.6,
                      color: Color(0xFFBBBBBB),
                      fontFamily: 'SourceHanSans'),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  void _open(BuildContext context, Widget page) {
    HapticFeedback.mediumImpact();
    Navigator.of(context).push(
      AppPageRoute(builder: (_) => page),
    );
  }
}

class _Entry extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<Color> gradient;
  final IconData icon;
  final VoidCallback onTap;

  const _Entry({
    required this.title,
    required this.subtitle,
    required this.gradient,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 26),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          height: 96,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: gradient,
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: gradient.last.withValues(alpha: 0.28),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 22),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Icon(icon, color: Colors.white, size: 30),
              ),
              const SizedBox(width: 16),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'SourceHanSans')),
                  const SizedBox(height: 6),
                  Text(subtitle,
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 12.5,
                          fontFamily: 'SourceHanSans')),
                ],
              ),
              const Spacer(),
              const Icon(Icons.arrow_forward_ios,
                  color: Colors.white, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}
