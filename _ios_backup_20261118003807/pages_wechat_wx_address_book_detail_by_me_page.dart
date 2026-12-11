import 'package:flutter/material.dart';
import '../../res/dark_assets.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';

/// 微信"通讯录详情-我的"页（对应 wei_act_address_book_detail_by_me.xml）
class WxAddressBookDetailByMePage extends StatelessWidget {
  const WxAddressBookDetailByMePage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      child: Scaffold(
        backgroundColor: dcPageBg,
        body: Column(
          children: [
            StatusBarSpacer(color: dcCard),
            _titleBar(context),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _header(context),
                  _remakeRow(context),
                  const SizedBox(height: 8),
                  _signRow(context),
                  _sourceRow(context),
                  const SizedBox(height: 8),
                  Container(
                    color: dcCard,
                    padding: const EdgeInsets.all(10),
                    child: Center(
                      child: Text('等待对方验证',
                          style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: dc(0xFFB6B6B6),
                              fontFamily: 'SourceHanSans')),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _titleBar(BuildContext context) {
    return Container(
      height: 43,
      color: dcCard,
      child: Stack(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.maybePop(context),
              child: Container(
                width: 39,
                height: 43,
                padding: const EdgeInsets.only(left: 14, right: 10),
                alignment: Alignment.centerLeft,
                child: Image.asset(da(RImg.icBack),
                    width: 20, height: 20, fit: BoxFit.contain),
              ),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _todo(context, '更多'),
              child: Container(
                height: 43,
                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                alignment: Alignment.center,
                child: const _ThreeDots(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Container(
      color: dcCard,
      padding: const EdgeInsets.fromLTRB(14, 12, 20, 25),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Image.asset(RImg.iconWechatDefaultHeadImage,
                width: 55, height: 55, fit: BoxFit.cover),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('',
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: dc(0xFF000000),
                            fontFamily: 'SourceHanSans')),
                    const SizedBox(width: 5),
                    Image.asset(RImg.iconMan,
                        width: 13, height: 13, fit: BoxFit.contain),
                  ],
                ),
                const SizedBox(height: 3),
                Text('地区：',
                    style: TextStyle(
                        fontSize: 13,
                        color: dc(0xFF7F7F7F),
                        fontFamily: 'SourceHanSans')),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _remakeRow(BuildContext context) {
    return Container(
      height: 50,
      color: dcCard,
      child: Stack(
        children: [
          Positioned(
            left: 14, right: 0, top: 0,
            child: Container(height: 1, color: dc(0xFFE4E5E6)),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.only(left: 14),
              child: Text('设置备注和标签',
                  style: TextStyle(
                      fontSize: 15,
                      color: dc(0xFF000000),
                      fontFamily: 'SourceHanSans')),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Image.asset(RImg.iconArrawRight,
                  width: 6, height: 12, fit: BoxFit.contain),
            ),
          ),
        ],
      ),
    );
  }

  Widget _signRow(BuildContext context) {
    return Container(
      height: 50,
      color: dcCard,
      child: Stack(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.only(left: 14),
              child: Text('个性签名',
                  style: TextStyle(
                      fontSize: 15,
                      color: dc(0xFF000000),
                      fontFamily: 'SourceHanSans')),
            ),
          ),
          Align(
            alignment: Alignment.center,
            child: Padding(
              padding: const EdgeInsets.only(left: 92),
              child: Text('',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 15,
                      color: dc(0xFF868686),
                      fontFamily: 'SourceHanSans')),
            ),
          ),
          Positioned(
            left: 14, right: 0, bottom: 0,
            child: Container(height: 1, color: dc(0xFFE4E5E6)),
          ),
        ],
      ),
    );
  }

  Widget _sourceRow(BuildContext context) {
    return Container(
      height: 50,
      color: dcCard,
      child: Stack(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.only(left: 14),
              child: Text('来源',
                  style: TextStyle(
                      fontSize: 15,
                      color: dc(0xFF000000),
                      fontFamily: 'SourceHanSans')),
            ),
          ),
          Align(
            alignment: Alignment.center,
            child: Padding(
              padding: const EdgeInsets.only(left: 92),
              child: Text('来自扫一扫',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 15,
                      color: dc(0xFF868686),
                      fontFamily: 'SourceHanSans')),
            ),
          ),
        ],
      ),
    );
  }

  void _todo(BuildContext context, String t) {
    showAppToast(context, '$t（模拟功能）',
          style: const TextStyle(fontFamily: 'SourceHanSans'));
  }
}

class _ThreeDots extends StatelessWidget {
  const _ThreeDots();
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: const [
        _Dot(),
        SizedBox(width: 6),
        _Dot(),
        SizedBox(width: 6),
        _Dot(),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot();
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 4,
      height: 4,
      decoration: BoxDecoration(
        color: dc(0xFF000000),
        shape: BoxShape.circle,
      ),
    );
  }
}
