import 'package:flutter/material.dart';
import '../../widgets/common/ui.dart';
import 'zfb_scale.dart';

/// 转账-金额确认（zfb_act_create_trans_money_2.xml，原布局为空容器）
class ZfbCreateTransMoney2Page extends StatelessWidget {
  const ZfbCreateTransMoney2Page({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: ZfbScale(
        child: const Scaffold(
          backgroundColor: Colors.white,
          body: SizedBox.expand(),
        ),
      ),
    );
  }
}
