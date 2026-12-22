import 'package:flutter/material.dart';
import '../../data/zfb_theme_store.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import 'zfb_scale.dart';
import '../../res/secure_assets.dart';

/// 设置（zfb_act_setting.xml + ZfbSettingActivity）
/// jumpType==2（黑金）隐藏「是否显示新样式」行（ll_choose_type_2）
class ZfbSettingPage extends StatelessWidget {
  const ZfbSettingPage({super.key, this.jumpType = 1});

  /// 原 ZfbSettingActivity jumpType：1 普通 / 2 黑金
  final int jumpType;

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: ZfbScale(
        child: Scaffold(
          backgroundColor: const Color(0xFFF5F5F8),
          body: Column(
            children: [
              const StatusBarSpacer(color: Colors.white),
              _titleBar(context),
              Container(
                margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ListenableBuilder(
                  listenable: ZfbThemeStore.instance,
                  builder: (context, _) {
                    final store = ZfbThemeStore.instance;
                    // 设置页读 c0 默认 false
                    final business = store.blackBusinessRaw ?? false;
                    return Column(
                      children: [
                        _switchRow('是否显示商家服务',
                            isOn: business,
                            onTap: () =>
                                store.setBlackMine(isBusiness: !business)),
                        Container(
                          height: 1,
                          margin: const EdgeInsets.symmetric(horizontal: 30),
                          color: const Color(0xFFF5F5FE),
                        ),
                        if (jumpType != 2)
                          _switchRow('是否显示新样式',
                              isOn: store.isBlack,
                              onTap: () => store.toggle()),
                      ],
                    );
                  },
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
      height: 50,
      child: Stack(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.maybePop(context),
              child: Padding(
                padding: const EdgeInsets.all(13),
                child: SecureImage.asset(RImg.iconBackMomentsBlack,
                    width: 20, height: 20, fit: BoxFit.contain),
              ),
            ),
          ),
          const Center(
            child: Text('设置',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                    fontFamily: 'SourceHanSans')),
          ),
        ],
      ),
    );
  }

  Widget _switchRow(String label,
      {required bool isOn, required VoidCallback onTap}) {
    return SizedBox(
      height: 50,
      child: Row(
        children: [
          const SizedBox(width: 30),
          Expanded(
            child: Text(label,
                style: const TextStyle(
                    fontSize: 17, color: Color(0xFF181818), fontFamily: 'SourceHanSans')),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Container(
              width: 40,
              height: 23,
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: isOn ? const Color(0xFF1678FD) : const Color(0xFFE0E0E0),
                borderRadius: BorderRadius.circular(12),
              ),
              alignment:
                  isOn ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                width: 19,
                height: 19,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          const SizedBox(width: 5),
        ],
      ),
    );
  }
}
