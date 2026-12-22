import 'package:flutter/material.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import 'zfb_scale.dart';
import '../../res/secure_assets.dart';

/// 处理中（zfb_act_being_processed.xml）
class ZfbBeingProcessedPage extends StatelessWidget {
  const ZfbBeingProcessedPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: ZfbScale(
        child: Scaffold(
          backgroundColor: Colors.white,
          body: Column(
            children: [
              const StatusBarSpacer(color: Colors.white),
              _titleBar(context),
              const SizedBox(height: 40),
              _content(),
              const SizedBox(height: 61),
              Center(
                child: SecureImage.asset(RImg.iconBeingProcessed,
                    width: 328, height: 77, fit: BoxFit.contain),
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
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.only(right: 15),
              child: GestureDetector(
                onTap: () => Navigator.maybePop(context),
                child: const Text('完成',
                    style: TextStyle(
                        fontSize: 17,
                        color: Color(0xFF1578FC),
                        fontFamily: 'SourceHanSans')),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _content() {
    return SizedBox(
      height: 182,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SecureImage.asset(RImg.iconAliDrawDetail,
              width: 66, height: 182, fit: BoxFit.contain),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('转账申请已提交',
                    style: TextStyle(
                        fontSize: 15, color: Color(0xFF000001), fontFamily: 'SourceHanSans')),
                const Text('￥1.00',
                    style: TextStyle(
                        fontSize: 13, color: Color(0xFF98999A), fontFamily: 'SourceHanSans')),
                const Text('中国工商银行',
                    style: TextStyle(
                        fontSize: 13, color: Color(0xFF98999A), fontFamily: 'SourceHanSans')),
                const Spacer(),
                const Text('银行处理中',
                    style: TextStyle(
                        fontSize: 15, color: Colors.black, fontFamily: 'SourceHanSans')),
                const Padding(
                  padding: EdgeInsets.only(bottom: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('预计2019-12-18 17:27到账',
                          style: TextStyle(
                              fontSize: 17,
                              color: Color(0xFF000001),
                              fontFamily: 'SourceHanSans')),
                      Text('如信息填写错误，资金将原路退回',
                          style: TextStyle(
                              fontSize: 13,
                              color: Color(0xFF98999A),
                              fontFamily: 'SourceHanSans')),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
