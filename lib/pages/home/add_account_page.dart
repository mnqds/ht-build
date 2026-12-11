import 'package:flutter/material.dart';
import '../../widgets/common/ui.dart';

/// 添加提现账户页，对应 home_act_add_account.xml。
class AddAccountPage extends StatelessWidget {
  const AddAccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F7F7),
        body: Column(
          children: [
            const AppTitleBar(title: ''),
            Container(height: 1, color: const Color(0xFFE5E5E5)),
            _field('卡号：', '输入银行卡号'),
            _field('姓名：', '输入银行卡绑定姓名'),
            _field('身份证号码：', '输入银行卡绑定身份证号'),
            _field('支付宝账户：', '输入支付宝账户'),
            _field('支付宝实名：', '输入支付宝绑定姓名'),
            Container(
              width: 180,
              height: 32,
              margin: const EdgeInsets.only(top: 36),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFF8BABFF),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text('确认修改',
                  style: TextStyle(
                      fontSize: 17,
                      color: Color(0xFF000511),
                      fontFamily: 'SourceHanSans')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(String label, String hint) {
    return Container(
      height: 50,
      color: Colors.white,
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 16),
            child: Text(label,
                style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF000511),
                    fontFamily: 'SourceHanSans')),
          ),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Text(hint,
                    style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFFC1C1C1),
                        fontFamily: 'SourceHanSans')),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
