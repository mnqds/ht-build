import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../widgets/common/ui.dart';
import 'zfb_scale.dart';
import '../../res/secure_assets.dart';

/// 添加银行卡（银行卡页右上角「添加卡」进入）
class ZfbAddBankCardPage extends StatelessWidget {
  const ZfbAddBankCardPage({super.key});

  static const _img = 'assets/img/ali_bank_';

  static const _banks = [
    ['gongshangyh-hd.png', '中国工商银行', '最多可得6元红包'],
    ['youchuyh-hd.png', '中国邮政储蓄银行', ''],
    ['zhongguoyh-hd.png', '中国银行', ''],
    ['nongyeyh-hd.png', '中国农业银行', '信用卡得10元红包'],
    ['jiansheyh-hd.png', '中国建设银行', ''],
    ['jiaotongyh-hd.png', '交通银行', ''],
    ['zhaoshangyh-hd.png', '招商银行', ''],
    ['zhongxinyh-hd.png', '中信银行', ''],
  ];

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: ZfbScale(
        child: Scaffold(
          body: Container(
            color: const Color(0xFFE7F4FD),
            child: Column(
              children: [
                const StatusBarSpacer(color: Colors.transparent),
                SizedBox(
                  height: 44,
                  child: Row(
                    children: [
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => Navigator.maybePop(context),
                        child: const Padding(
                          padding: EdgeInsets.fromLTRB(12, 8, 12, 8),
                          child: Icon(Icons.arrow_back_ios_new,
                              size: 24, color: Color(0xFF111111)),
                        ),
                      ),
                      const Spacer(),
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => showAppToast(context, '客服'),
                        child: const Padding(
                          padding: EdgeInsets.all(4),
                          child: Icon(Icons.headset_mic_outlined,
                              size: 25, color: Color(0xFF111111)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => showAppToast(context, '设置'),
                        child: const Padding(
                          padding: EdgeInsets.fromLTRB(4, 4, 14, 4),
                          child: Icon(Icons.settings_outlined,
                              size: 25, color: Color(0xFF111111)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                const Center(
                  child: Text('添加银行卡',
                      style: TextStyle(
                          fontSize: 18.5,
                          height: 1.0,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF222222),
                          fontFamily: 'SourceHanSans')),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.verified_user,
                        size: 14, color: Color(0xFF1677FF)),
                    const SizedBox(width: 3.5),
                    const Text('支付宝全力保护你的信息安全',
                        style: TextStyle(
                            fontSize: 12.5,
                            height: 1.0,
                            color: Color(0xFF7C8B9B),
                            fontFamily: 'SourceHanSans')),
                  ],
                ),
                const SizedBox(height: 15.4),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        padding: const EdgeInsets.fromLTRB(16, 16.6, 0, 4),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('免输卡号添加',
                                style: TextStyle(
                                    fontSize: 14.3,
                                    height: 1.0,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFF333333),
                                    fontFamily: 'SourceHanSans')),
                            const SizedBox(height: 10.9),
                            for (var i = 0; i < _banks.length; i++) ...[
                              if (i > 0)
                                Padding(
                                  padding: const EdgeInsets.only(left: 30.5),
                                  child: Container(
                                      height: 0.7,
                                      color: const Color(0xFFF1F1F1)),
                                ),
                              _bankRow(context, _banks[i]),
                            ],
                            Padding(
                              padding: const EdgeInsets.only(right: 16),
                              child: Center(
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () =>
                                      showAppToast(context, '全部 365 家银行'),
                                  child: const Padding(
                                    padding:
                                        EdgeInsets.only(top: 14, bottom: 15.5),
                                    child: Text('全部 365 家银行',
                                        style: TextStyle(
                                            fontSize: 14,
                                            height: 1.0,
                                            letterSpacing: -0.5,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFF1677FF),
                                            fontFamily: 'PingFangSC')),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('输入卡号添加',
                                style: TextStyle(
                                    fontSize: 14.3,
                                    height: 1.0,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFF333333),
                                    fontFamily: 'SourceHanSans')),
                            const SizedBox(height: 8.4),
                            Container(
                                height: 0.5,
                                color: const Color(0xFFF1F1F1)),
                            const SizedBox(height: 16),
                            GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => showAppToast(context, '输入银行名称或银行卡号'),
                              child: Container(
                                height: 44,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF6F7F7),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                padding: const EdgeInsets.only(
                                    left: 15.3, right: 10),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Transform.translate(
                                        offset: const Offset(0, 1.8),
                                        child: const Text('输入银行名称或银行卡号',
                                            style: TextStyle(
                                                fontSize: 14.5,
                                                height: 1.0,
                                                color: Color(0xFF999999),
                                                fontFamily: 'SourceHanSans')),
                                      ),
                                    ),
                                    GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: () => showAppToast(context, '拍照识别'),
                                      child: Transform.scale(
                                        scaleX: 0.87,
                                        child: const Icon(CupertinoIcons.camera,
                                            size: 21,
                                            color: Color(0xFF1A1A1A)),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _bankRow(BuildContext context, List<String> item) {
    final icon = item[0];
    final name = item[1];
    final tag = item[2].isEmpty ? null : item[2];
    return Padding(
      padding: const EdgeInsets.only(right: 16),
      child: SizedBox(
        height: 45.9,
        child: Row(
          children: [
            Transform.translate(
              offset: const Offset(0, -1.6),
              child: _bankLogo(icon),
            ),
            const SizedBox(width: 13),
            Text(name,
                style: const TextStyle(
                    fontSize: 14.3,
                    height: 1.0,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF333333),
                    fontFamily: 'PingFangSC')),
            if (tag != null) ...[
              const SizedBox(width: 6.6),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 3.3, vertical: 1.8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(3),
                  border:
                      Border.all(color: const Color(0xFFFFC9A9), width: 0.5),
                ),
                child: Text(tag,
                    style: const TextStyle(
                        fontSize: 11,
                        height: 1.0,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFFF25C26),
                        fontFamily: 'SourceHanSans')),
              ),
            ],
            const Spacer(),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showAppToast(context, '添加 $name'),
              child: Container(
                width: 48.3,
                height: 22,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFFEBF5FE),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Text('添加',
                    style: TextStyle(
                        fontSize: 12.2,
                        height: 1.0,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1677FF),
                        fontFamily: 'PingFangSC')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bankLogo(String icon) {
    return SizedBox(
      width: 17.5,
      height: 17.5,
      child: SecureImage.asset('$_img$icon', fit: BoxFit.contain),
    );
  }
}
