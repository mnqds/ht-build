import 'package:flutter/material.dart';

import '../../widgets/common/ui.dart';
import 'zfb_scale.dart';
import '../../res/secure_assets.dart';

/// 支付宝「设置」页（我的页右上角齿轮进入）
class ZfbAlipaySettingsPage extends StatelessWidget {
  const ZfbAlipaySettingsPage({super.key});

  static const _img = 'assets/img/ali_set_';

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: ZfbScale(
        child: Scaffold(
          backgroundColor: const Color(0xFFF2F5F4),
          body: Column(
            children: [
              const StatusBarSpacer(color: Color(0xFFF2F5F4)),
              _titleBar(context),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.only(bottom: 24),
                  children: [
                    const SizedBox(height: 6),
                    _card([
                      _row(context, '账号与安全', 'row-account.png'),
                      _row(context, '支付设置', 'row-payment.png'),
                    ]),
                    _card([
                      _row(context, '长辈模式', 'row-elder.png'),
                      _row(context, '青少年模式', 'row-teen.png'),
                    ]),
                    _card([
                      _row(context, '新消息通知', 'row-notice.png'),
                      _row(context, '皮肤中心', 'row-skin.png'),
                      _row(context, '隐私', 'row-privacy.png',
                          hint: '隐私设置/安全服务等'),
                      _row(context, '通用', 'row-general.png'),
                    ]),
                    _card([
                      _row(context, '反馈与投诉', 'row-feedback.png'),
                      _row(context, '关于', 'row-about.png',
                          hint: '版本号 12.12.38'),
                    ]),
                    _card([
                      _centerRow(context, '登录其他账号'),
                    ]),
                    _card([
                      _centerRow(context, '退出登录'),
                    ]),
                    const SizedBox(height: 32),
                    Center(
                      child: Text('《个人信息共享清单》《个人信息已收集清单》',
                          style: TextStyle(
                              fontSize: 13,
                              height: 1.5,
                              color: const Color(0xFF1677FF),
                              fontFamily: 'SourceHanSans')),
                    ),
                    Center(
                      child: Text('《隐私权政策》',
                          style: TextStyle(
                              fontSize: 13,
                              height: 1.5,
                              color: const Color(0xFF1677FF),
                              fontFamily: 'SourceHanSans')),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _titleBar(BuildContext context) {
    return SizedBox(
      height: 44,
      child: Stack(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.maybePop(context),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 7, 18, 10),
                child: Icon(Icons.arrow_back_ios_new,
                    size: 20, color: const Color(0xFF333333)),
              ),
            ),
          ),
          const Center(
            child: Text('设置',
                style: TextStyle(
                    fontSize: 18,
                    height: 1.0,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF000000),
                    fontFamily: 'SourceHanSans')),
          ),
        ],
      ),
    );
  }

  Widget _card(List<Widget> children) {
    return Container(
      margin: const EdgeInsets.fromLTRB(8.3, 0, 8.3, 8.3),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0)
              Container(
                height: 0.7,
                margin: const EdgeInsets.only(left: 13),
                color: const Color(0xFFF0F1F5),
              ),
            children[i],
          ],
        ],
      ),
    );
  }

  Widget _row(BuildContext context, String label, String icon,
      {String? hint}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => showAppToast(context, label),
      child: SizedBox(
        height: 48.32,
        child: Row(
          children: [
            const SizedBox(width: 13),
            SecureImage.asset('$_img$icon', width: 25, height: 25, fit: BoxFit.contain),
            const SizedBox(width: 12.5),
            Text(label,
                style: const TextStyle(
                    fontSize: 16.5,
                    height: 1.0,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF333333),
                    fontFamily: 'SourceHanSans')),
            const Spacer(),
            if (hint != null)
              Text(hint,
                  style: const TextStyle(
                      fontSize: 14,
                      height: 1.0,
                      color: Color(0xFF9A9A9A),
                      fontFamily: 'SourceHanSans')),
            const SizedBox(width: 4),
            SecureImage.asset('${_img}row-chevron.png',
                width: 5.5, height: 10, fit: BoxFit.contain),
            const SizedBox(width: 13),
          ],
        ),
      ),
    );
  }

  Widget _centerRow(BuildContext context, String label) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => showAppToast(context, label),
      child: SizedBox(
        height: 48.32,
        child: Center(
          child: Text(label,
              style: const TextStyle(
                  fontSize: 16.5,
                  height: 1.0,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF333333),
                  fontFamily: 'SourceHanSans')),
        ),
      ),
    );
  }
}
