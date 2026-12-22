import 'package:flutter/material.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 重置设备页，对应 home_act_reset_device.xml。
class ResetDevicePage extends StatelessWidget {
  const ResetDevicePage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: false,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            Positioned.fill(
              child: SecureImage.asset(RImg.icResetDeviceBg, fit: BoxFit.fill),
            ),
            Positioned(
              top: MediaQuery.of(context).padding.top,
              left: 0,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.maybePop(context),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: SecureImage.asset(RImg.iconBackWhite,
                      width: 20, height: 20, fit: BoxFit.contain),
                ),
              ),
            ),
            SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 250),
                  const Text('重置次数',
                      style: TextStyle(
                          fontSize: 15, color: Colors.black, fontFamily: 'SourceHanSans')),
                  const SizedBox(height: 15),
                  const Text('',
                      style: TextStyle(
                          fontSize: 18,
                          color: Color(0xFF8250F7),
                          fontFamily: 'SourceHanSans')),
                  Container(
                    width: 140,
                    height: 35,
                    margin: const EdgeInsets.only(top: 15),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [Color(0xFFFFA332), Color(0xFFFF675E)],
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Text('重置设备',
                        style: TextStyle(
                            fontSize: 15,
                            color: Colors.white,
                            fontFamily: 'SourceHanSans')),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 30),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SecureImage.asset(RImg.icResetDeviceTipBg,
                            width: 150, height: 150, fit: BoxFit.fill),
                        const Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(' 购买\n不限次数',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.white,
                                    fontFamily: 'SourceHanSans')),
                            Padding(
                              padding: EdgeInsets.only(top: 10),
                              child: Text('1元/次',
                                  style: TextStyle(
                                      fontSize: 18,
                                      color: Colors.white,
                                      fontFamily: 'SourceHanSans')),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 150,
                    height: 40,
                    margin: const EdgeInsets.only(top: 15),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFFF7F7F7), width: 2),
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: const Text('请输入购买次数',
                        style: TextStyle(
                            fontSize: 15,
                            color: Color(0xFFC1C1C1),
                            fontFamily: 'SourceHanSans')),
                  ),
                  Container(
                    width: 240,
                    height: 50,
                    margin: const EdgeInsets.only(top: 10, bottom: 40),
                    child: SecureImage.asset(RImg.icResetDeviceBuyBg,
                        fit: BoxFit.fill),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
