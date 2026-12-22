import 'package:flutter/material.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 提现页，对应 home_act_withdraw_deposit.xml。
class WithdrawDepositPage extends StatelessWidget {
  const WithdrawDepositPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F7F7),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AppTitleBar(title: '提现'),
            _accountCard(),
            _addAccount(),
            _amountCard(),
            Container(
              width: 180,
              height: 32,
              margin: const EdgeInsets.only(top: 36),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFF8BABFF),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text('确认提现',
                  style: TextStyle(
                      fontSize: 17,
                      color: Color(0xFF000511),
                      fontFamily: null)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _accountCard() {
    return Container(
      margin: const EdgeInsets.only(top: 1),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 11),
            child: Text('',
                style: TextStyle(
                    fontSize: 13,
                    color: Color(0xFF000511),
                    fontFamily: null)),
          ),
          Container(height: 1, color: const Color(0xFFEFEFEF)),
          SizedBox(
            height: 40,
            child: Row(
              children: const [
                Expanded(
                    child: Text('',
                        style: TextStyle(
                            fontSize: 11,
                            color: Color(0xFFC1C1C1),
                            fontFamily: null))),
                Expanded(
                    flex: 2,
                    child: Text('',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 11,
                            color: Color(0xFFC1C1C1),
                            fontFamily: null))),
                Expanded(child: SizedBox()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _addAccount() {
    return Container(
      height: 56,
      margin: const EdgeInsets.only(top: 5),
      color: Colors.white,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SecureImage.asset(RImg.iconWithdrawDepositAddAccount,
              width: 22, height: 22, fit: BoxFit.contain),
          const Text('添加提现账户',
              style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF000511),
                  fontFamily: null)),
        ],
      ),
    );
  }

  Widget _amountCard() {
    return Container(
      margin: const EdgeInsets.only(top: 5),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text('提现金额(最低100元起)',
                style: TextStyle(
                    fontSize: 11,
                    color: Color(0xFF8E8E8E),
                    fontFamily: null)),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 13),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Text('¥',
                    style: TextStyle(
                        fontSize: 19, color: Colors.black, fontFamily: null)),
                const Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(left: 7),
                    child: SizedBox(height: 26),
                  ),
                ),
                const Text('免手续费',
                    style: TextStyle(
                        fontSize: 10,
                        color: Color(0xFF8E8E8E),
                        fontFamily: null)),
              ],
            ),
          ),
          Container(height: 1, color: const Color(0xFFEFEFEF)),
          SizedBox(
            height: 36,
            child: Row(
              children: const [
                Text('可提现余额：',
                    style: TextStyle(
                        fontSize: 11,
                        color: Color(0xFF8E8E8E),
                        fontFamily: null)),
                Text('',
                    style: TextStyle(
                        fontSize: 11,
                        color: Color(0xFF8E8E8E),
                        fontFamily: null)),
                Spacer(),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 2),
                  child: Text('全部提现',
                      style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFF8BABFF),
                          fontFamily: null)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
