import 'package:flutter/material.dart';
import '../../data/pay_verify_store.dart';
import '../../widgets/common/ui.dart';

/// 设置页，对应 home_act_setting.xml。
class HomeSettingPage extends StatelessWidget {
  const HomeSettingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: Scaffold(
        backgroundColor: const Color(0xFFF9F9F9),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AppTitleBar(title: '设置'),
            _row(
                height: 80,
                label: '头像',
                trailing: Container(width: 50, height: 50)),
            _row(height: 50, label: '昵称', trailing: const Text('')),
            _row(height: 50, label: '版本号', trailing: const Text(''), topGap: 8),
            _row(height: 50, label: '版本更新跳转', topGap: 8),
            // 面容支付验证开关：开启后转账/红包确认时唤起系统 FaceID/指纹
            _row(
                height: 50,
                label: '面容支付验证',
                trailing: const _FaceIdSwitch(),
                topGap: 8),
            Expanded(
              child: Container(
                height: 46,
                margin: const EdgeInsets.all(24),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFF283149),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Text('退出登录',
                    style: TextStyle(
                        fontSize: 16,
                        color: Colors.white,
                        fontFamily: 'SourceHanSans')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row({
    required double height,
    required String label,
    Widget? trailing,
    double topGap = 1,
  }) {
    return Container(
      height: height,
      margin: EdgeInsets.only(top: topGap),
      color: Colors.white,
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 15),
            child: Text(label,
                style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black,
                    fontFamily: 'SourceHanSans')),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: trailing ??
                const Text('',
                    style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFFD1D1D6),
                        fontFamily: 'SourceHanSans')),
          ),
        ],
      ),
    );
  }
}

/// 面容支付验证开关（转账/红包确认时唤起系统 FaceID/指纹，持久化保存）
class _FaceIdSwitch extends StatefulWidget {
  const _FaceIdSwitch();

  @override
  State<_FaceIdSwitch> createState() => _FaceIdSwitchState();
}

class _FaceIdSwitchState extends State<_FaceIdSwitch> {
  @override
  void initState() {
    super.initState();
    PayVerifyStore.instance.ensureLoaded();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: PayVerifyStore.instance,
      builder: (_, __) => SizedBox(
        height: 30,
        child: Switch(
          value: PayVerifyStore.instance.useFaceId,
          activeColor: const Color(0xFF07C160),
          onChanged: (v) => PayVerifyStore.instance.setUseFaceId(v),
        ),
      ),
    );
  }
}
