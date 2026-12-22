import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/wx_profile_store.dart';
import '../../res/r_img.dart';
import '../../widgets/common/fake_code.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

const Color _wxGreen = Color(0xFF07C160);
const Color _wxPageBg = Color(0xFFEDEDED);

/// 通用微信导航栏（白底深色图标 / 可按需切换颜色）
class _WxNavBar extends StatelessWidget {
  final String title;
  final Color bg;
  final Color fg;
  final double k;
  final Widget? trailing;
  const _WxNavBar({
    required this.title,
    required this.bg,
    required this.fg,
    required this.k,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: bg,
      child: Column(
        children: [
          StatusBarSpacer(color: bg),
          SizedBox(
            height: 48 * k,
            child: Stack(
              children: [
                Positioned(
                  left: 6.7 * k,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => Navigator.maybePop(context),
                      child: Container(
                        width: 30 * k,
                        height: 35 * k,
                        padding: EdgeInsets.symmetric(
                            horizontal: 9.5 * k, vertical: 7 * k),
                        child: SecureImage.asset(RImg.icBack,
                            fit: BoxFit.contain,
                            color: fg,
                            colorBlendMode: BlendMode.srcIn),
                      ),
                    ),
                  ),
                ),
                Center(
                  child: Text(title,
                      style: TextStyle(
                          fontSize: 17.5 * k,
                          height: 1.2,
                          fontWeight: FontWeight.w500,
                          color: fg,
                          fontFamily: 'WeChatSans',
                          fontFamilyFallback: const ['SourceHanSans'])),
                ),
                if (trailing != null)
                  Positioned(right: 12 * k, top: 0, bottom: 0, child: Center(child: trailing!)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// 扫一扫
// ============================================================
class WxScanPage extends StatefulWidget {
  const WxScanPage({super.key});

  @override
  State<WxScanPage> createState() => _WxScanPageState();
}

class _WxScanPageState extends State<WxScanPage> {
  int _tab = 0;
  Timer? _timer;
  double _line = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 16), (_) {
      if (!mounted) return;
      setState(() {
        _line += 0.012;
        if (_line > 1) _line = 0;
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final k = MediaQuery.sizeOf(context).width / 360;
    const tabs = ['扫码', '封面', '翻译'];
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFF111111),
        body: Stack(
          children: [
            // 模拟取景画面（深色）
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF1B1D20), Color(0xFF0C0D0F)],
                ),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  SizedBox(
                    height: 48 * k,
                    child: Stack(
                      children: [
                        Positioned(
                          left: 6.7 * k,
                          top: 0,
                          bottom: 0,
                          child: Center(
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => Navigator.maybePop(context),
                              child: Container(
                                width: 30 * k,
                                height: 35 * k,
                                padding: EdgeInsets.symmetric(
                                    horizontal: 9.5 * k, vertical: 7 * k),
                                child: SecureImage.asset(RImg.icBack,
                                    fit: BoxFit.contain,
                                    color: Colors.white,
                                    colorBlendMode: BlendMode.srcIn),
                              ),
                            ),
                          ),
                        ),
                        Center(
                          child: Text('扫一扫',
                              style: TextStyle(
                                  fontSize: 17.5 * k,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white,
                                  fontFamily: 'WeChatSans',
                                  fontFamilyFallback: const ['SourceHanSans'])),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 62 * k),
                  // 取景框
                  Container(
                    width: 230 * k,
                    height: 230 * k,
                    decoration: BoxDecoration(
                      color: const Color(0x22FFFFFF),
                      border: Border.all(
                          color: const Color(0x33FFFFFF), width: 0.6 * k),
                      borderRadius: BorderRadius.circular(2 * k),
                    ),
                    child: Stack(
                      children: [
                        // 四角绿色角标
                        for (final pos in [
                          Alignment.topLeft,
                          Alignment.topRight,
                          Alignment.bottomLeft,
                          Alignment.bottomRight,
                        ])
                          Align(
                            alignment: pos,
                            child: SizedBox(
                              width: 22 * k,
                              height: 22 * k,
                              child: CustomPaint(
                                painter: _ScanCornerPainter(
                                  corner: pos,
                                  color: _wxGreen,
                                  stroke: 3 * k,
                                ),
                              ),
                            ),
                          ),
                        // 扫描线
                        Positioned(
                          left: 6 * k,
                          right: 6 * k,
                          top: (_line * 218 + 6) * k,
                          child: Container(
                            height: 2 * k,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(colors: [
                                Color(0x0007C160),
                                Color(0xFF54E58A),
                                Color(0x0007C160),
                              ]),
                              boxShadow: [
                                BoxShadow(
                                  color: _wxGreen.withOpacity(0.6),
                                  blurRadius: 6 * k,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 24 * k),
                  Text('将二维码/条码放入框内，即可自动扫描',
                      style: TextStyle(
                          fontSize: 12.5 * k, color: const Color(0xB3FFFFFF))),
                  const Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < tabs.length; i++)
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => setState(() => _tab = i),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 22 * k, vertical: 12 * k),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(tabs[i],
                                    style: TextStyle(
                                      fontSize: 15 * k,
                                      fontWeight: _tab == i
                                          ? FontWeight.w600
                                          : FontWeight.w400,
                                      color: _tab == i
                                          ? _wxGreen
                                          : const Color(0xCCFFFFFF),
                                    )),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: 22 * k),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScanCornerPainter extends CustomPainter {
  final Alignment corner;
  final Color color;
  final double stroke;
  const _ScanCornerPainter(
      {required this.corner, required this.color, required this.stroke});

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = stroke
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.square;
    final w = size.width, h = size.height;
    final path = Path();
    if (corner == Alignment.topLeft) {
      path.moveTo(0, h);
      path.lineTo(0, 0);
      path.lineTo(w, 0);
    } else if (corner == Alignment.topRight) {
      path.moveTo(0, 0);
      path.lineTo(w, 0);
      path.lineTo(w, h);
    } else if (corner == Alignment.bottomLeft) {
      path.moveTo(0, 0);
      path.lineTo(0, h);
      path.lineTo(w, h);
    } else {
      path.moveTo(w, 0);
      path.lineTo(w, h);
      path.lineTo(0, h);
    }
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(covariant _ScanCornerPainter oldDelegate) =>
      oldDelegate.corner != corner || oldDelegate.color != color;
}

// ============================================================
// 赞赏码
// ============================================================
class WxRewardCodePage extends StatefulWidget {
  const WxRewardCodePage({super.key});

  @override
  State<WxRewardCodePage> createState() => _WxRewardCodePageState();
}

class _WxRewardCodePageState extends State<WxRewardCodePage> {
  int _amountIdx = 0;
  static const _presets = [5, 10, 20, 50];

  @override
  Widget build(BuildContext context) {
    final k = MediaQuery.sizeOf(context).width / 360;
    final p = WxProfileStore.instance;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFF2AAE67),
        body: Column(
          children: [
            _WxNavBar(
                title: '赞赏码', bg: const Color(0xFF2AAE67), fg: Colors.white, k: k),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    SizedBox(height: 14 * k),
                    Container(
                      margin: EdgeInsets.symmetric(horizontal: 18 * k),
                      padding: EdgeInsets.fromLTRB(0, 22 * k, 0, 20 * k),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10 * k),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(3 * k),
                                child: avatarImage(p.avatar,
                                    width: 34 * k, height: 34 * k),
                              ),
                              SizedBox(width: 9 * k),
                              Text(p.name,
                                  style: TextStyle(
                                      fontSize: 16 * k,
                                      fontWeight: FontWeight.w500,
                                      color: const Color(0xFF1A1A1A))),
                            ],
                          ),
                          SizedBox(height: 18 * k),
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              FakeQrCode(size: 168 * k, cells: 33),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4 * k),
                                child: avatarImage(p.avatar,
                                    width: 40 * k, height: 40 * k),
                              ),
                            ],
                          ),
                          SizedBox(height: 14 * k),
                          Text('扫一扫上面的二维码，向我赞赏',
                              style: TextStyle(
                                  fontSize: 12.5 * k,
                                  color: const Color(0xFF888888))),
                        ],
                      ),
                    ),
                    SizedBox(height: 16 * k),
                    Container(
                      margin: EdgeInsets.symmetric(horizontal: 18 * k),
                      padding: EdgeInsets.fromLTRB(16 * k, 14 * k, 16 * k, 16 * k),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10 * k),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('设置赞赏金额',
                              style: TextStyle(
                                  fontSize: 14.5 * k,
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xFF1A1A1A))),
                          SizedBox(height: 12 * k),
                          Row(
                            children: [
                              for (var i = 0; i < _presets.length; i++)
                                Expanded(
                                  child: GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () => setState(() => _amountIdx = i),
                                    child: Container(
                                      margin: EdgeInsets.only(
                                          right: i == _presets.length - 1
                                              ? 0
                                              : 8 * k),
                                      height: 40 * k,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: _amountIdx == i
                                            ? const Color(0xFFE6F8EE)
                                            : const Color(0xFFF5F5F5),
                                        borderRadius:
                                            BorderRadius.circular(5 * k),
                                        border: Border.all(
                                            color: _amountIdx == i
                                                ? _wxGreen
                                                : Colors.transparent,
                                            width: 0.8 * k),
                                      ),
                                      child: Text('¥${_presets[i]}',
                                          style: TextStyle(
                                              fontSize: 15 * k,
                                              fontWeight: FontWeight.w600,
                                              color: _amountIdx == i
                                                  ? _wxGreen
                                                  : const Color(0xFF1A1A1A))),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 26 * k),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 18 * k),
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => showAppToast(context, '赞赏码已保存到相册'),
                        child: Container(
                          height: 46 * k,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(6 * k),
                          ),
                          child: Text('保存赞赏码',
                              style: TextStyle(
                                  fontSize: 16 * k,
                                  fontWeight: FontWeight.w500,
                                  color: _wxGreen)),
                        ),
                      ),
                    ),
                    SizedBox(height: 24 * k),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// 群收款
// ============================================================
class WxGroupCollectPage extends StatefulWidget {
  const WxGroupCollectPage({super.key});

  @override
  State<WxGroupCollectPage> createState() => _WxGroupCollectPageState();
}

class _WxGroupCollectPageState extends State<WxGroupCollectPage> {
  final _amount = TextEditingController();
  final _note = TextEditingController();
  int _count = 2;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final k = MediaQuery.sizeOf(context).width / 360;
    return Scaffold(
      backgroundColor: _wxPageBg,
      body: Column(
        children: [
          _WxNavBar(
              title: '群收款', bg: _wxPageBg, fg: const Color(0xFF111111), k: k),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(10 * k),
              child: Column(
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 14 * k),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8 * k),
                    ),
                    child: Column(
                      children: [
                        SizedBox(
                          height: 54 * k,
                          child: Row(
                            children: [
                              Text('收款金额',
                                  style: TextStyle(
                                      fontSize: 16 * k,
                                      color: const Color(0xFF111111))),
                              SizedBox(width: 18 * k),
                              Text('¥',
                                  style: TextStyle(
                                      fontSize: 17 * k,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF111111))),
                              SizedBox(width: 6 * k),
                              Expanded(
                                child: TextField(
                                  controller: _amount,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                          decimal: true),
                                  style: TextStyle(
                                      fontSize: 18 * k,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF111111)),
                                  decoration: const InputDecoration(
                                    border: InputBorder.none,
                                    hintText: '0.00',
                                    hintStyle:
                                        TextStyle(color: Color(0xFFBBBBBB)),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(height: 0.5, color: const Color(0xFFEAEAEA)),
                        SizedBox(
                          height: 54 * k,
                          child: Row(
                            children: [
                              Text('收款说明',
                                  style: TextStyle(
                                      fontSize: 16 * k,
                                      color: const Color(0xFF111111))),
                              SizedBox(width: 18 * k),
                              Expanded(
                                child: TextField(
                                  controller: _note,
                                  style: TextStyle(
                                      fontSize: 15 * k,
                                      color: const Color(0xFF111111)),
                                  decoration: const InputDecoration(
                                    border: InputBorder.none,
                                    hintText: '选填，如：聚餐AA',
                                    hintStyle:
                                        TextStyle(color: Color(0xFFBBBBBB)),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(height: 0.5, color: const Color(0xFFEAEAEA)),
                        SizedBox(
                          height: 54 * k,
                          child: Row(
                            children: [
                              Text('参与人数',
                                  style: TextStyle(
                                      fontSize: 16 * k,
                                      color: const Color(0xFF111111))),
                              const Spacer(),
                              _stepBtn(k, '-', () {
                                if (_count > 1) setState(() => _count--);
                              }),
                              Container(
                                width: 40 * k,
                                alignment: Alignment.center,
                                child: Text('$_count',
                                    style: TextStyle(
                                        fontSize: 16 * k,
                                        fontWeight: FontWeight.w500,
                                        color: const Color(0xFF111111))),
                              ),
                              _stepBtn(k, '+', () => setState(() => _count++)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 10 * k),
                  Container(
                    padding: EdgeInsets.all(14 * k),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8 * k),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.groups_outlined,
                            size: 20 * k, color: _wxGreen),
                        SizedBox(width: 8 * k),
                        Expanded(
                          child: Text('发起后，群成员可在群聊中查看并支付',
                              style: TextStyle(
                                  fontSize: 12.5 * k,
                                  color: const Color(0xFF888888))),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 34 * k),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      final a = double.tryParse(_amount.text.trim());
                      if (a == null || a <= 0) {
                        showAppToast(context, '请输入收款金额');
                        return;
                      }
                      final note = _note.text.trim();
                      showAppToast(context, '已发起群收款 共${_count}人${note.isEmpty ? '' : ' · $note'}');
                      Navigator.maybePop(context);
                    },
                    child: Container(
                      height: 46 * k,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _wxGreen,
                        borderRadius: BorderRadius.circular(6 * k),
                      ),
                      child: Text('发起收款',
                          style: TextStyle(
                              fontSize: 16 * k,
                              fontWeight: FontWeight.w500,
                              color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stepBtn(double k, String label, VoidCallback onTap) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: 28 * k,
        height: 28 * k,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFFF2F2F2),
          borderRadius: BorderRadius.circular(4 * k),
        ),
        child: Text(label,
            style: TextStyle(
                fontSize: 18 * k,
                height: 1.0,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF333333))),
      ),
    );
  }
}

// ============================================================
// 面对面红包
// ============================================================
class WxFaceToFacePacketPage extends StatefulWidget {
  const WxFaceToFacePacketPage({super.key});

  @override
  State<WxFaceToFacePacketPage> createState() => _WxFaceToFacePacketPageState();
}

class _WxFaceToFacePacketPageState extends State<WxFaceToFacePacketPage> {
  final _amount = TextEditingController();
  bool _generated = false;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final k = MediaQuery.sizeOf(context).width / 360;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: Column(
        children: [
          _WxNavBar(
              title: '面对面红包',
              bg: const Color(0xFFF5F5F5),
              fg: const Color(0xFF111111),
              k: k),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 18 * k),
              child: Column(
                children: [
                  SizedBox(height: 18 * k),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10 * k),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(vertical: 22 * k),
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Color(0xFFFA5151), Color(0xFFE64340)],
                            ),
                          ),
                          child: Column(
                            children: [
                              Text('面对面红包',
                                  style: TextStyle(
                                      fontSize: 20 * k,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFFFFE9B8))),
                              SizedBox(height: 8 * k),
                              Text(_generated ? '让对方扫一扫领取红包' : '给身边的人发红包',
                                  style: TextStyle(
                                      fontSize: 12.5 * k,
                                      color: const Color(0xCCFFF3D6))),
                            ],
                          ),
                        ),
                        if (!_generated)
                          Padding(
                            padding: EdgeInsets.fromLTRB(
                                20 * k, 26 * k, 20 * k, 26 * k),
                            child: Column(
                              children: [
                                Text('请输入红包金额',
                                    style: TextStyle(
                                        fontSize: 13 * k,
                                        color: const Color(0xFF888888))),
                                SizedBox(height: 14 * k),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text('¥',
                                        style: TextStyle(
                                            fontSize: 26 * k,
                                            fontWeight: FontWeight.w600,
                                            color: const Color(0xFF111111))),
                                    SizedBox(width: 6 * k),
                                    IntrinsicWidth(
                                      child: TextField(
                                        controller: _amount,
                                        autofocus: true,
                                        keyboardType:
                                            const TextInputType.numberWithOptions(
                                                decimal: true),
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                            fontSize: 34 * k,
                                            fontWeight: FontWeight.w600,
                                            color: const Color(0xFF111111)),
                                        decoration: const InputDecoration(
                                          border: InputBorder.none,
                                          isDense: true,
                                          contentPadding: EdgeInsets.zero,
                                          hintText: '0.00',
                                          hintStyle: TextStyle(
                                              color: Color(0xFFDDDDDD)),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 28 * k),
                                GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () {
                                    final a =
                                        double.tryParse(_amount.text.trim());
                                    if (a == null || a <= 0) {
                                      showAppToast(context, '请输入红包金额');
                                      return;
                                    }
                                    setState(() => _generated = true);
                                  },
                                  child: Container(
                                    height: 44 * k,
                                    width: 200 * k,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: _wxGreen,
                                      borderRadius:
                                          BorderRadius.circular(6 * k),
                                    ),
                                    child: Text('塞钱进红包',
                                        style: TextStyle(
                                            fontSize: 16 * k,
                                            fontWeight: FontWeight.w500,
                                            color: Colors.white)),
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          Padding(
                            padding: EdgeInsets.fromLTRB(
                                0, 22 * k, 0, 22 * k),
                            child: Column(
                              children: [
                                Container(
                                  padding: EdgeInsets.all(12 * k),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(6 * k),
                                    border: Border.all(
                                        color: const Color(0xFFF3E2C2),
                                        width: 1 * k),
                                  ),
                                  child: FakeQrCode(size: 170 * k, cells: 33),
                                ),
                                SizedBox(height: 16 * k),
                                Text('红包金额 ¥${_amount.text.trim()}',
                                    style: TextStyle(
                                        fontSize: 16 * k,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFFE64340))),
                                SizedBox(height: 8 * k),
                                GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () =>
                                      setState(() => _generated = false),
                                  child: Text('重新输入金额',
                                      style: TextStyle(
                                          fontSize: 13 * k,
                                          color: const Color(0xFF576B95))),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  SizedBox(height: 16 * k),
                  Text('面对面红包仅支持当面扫码领取，请勿截图发送给他人',
                      style: TextStyle(
                          fontSize: 11.5 * k,
                          color: const Color(0xFF999999))),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// 向银行或手机号转账
// ============================================================
class WxBankTransferPage extends StatelessWidget {
  const WxBankTransferPage({super.key});

  @override
  Widget build(BuildContext context) {
    final k = MediaQuery.sizeOf(context).width / 360;
    return _BankTransferBody(k: k);
  }
}

class _BankTransferBody extends StatefulWidget {
  final double k;
  const _BankTransferBody({required this.k});

  @override
  State<_BankTransferBody> createState() => _BankTransferBodyState();
}

class _BankTransferBodyState extends State<_BankTransferBody> {
  final _name = TextEditingController();
  final _account = TextEditingController();
  final _amount = TextEditingController();
  final _note = TextEditingController();
  int _bankIdx = 0;
  static const _banks = ['中国工商银行', '中国建设银行', '招商银行', '中国农业银行'];

  @override
  void dispose() {
    _name.dispose();
    _account.dispose();
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Widget _fieldRow(String label, String hint, TextEditingController c,
      {TextInputType? keyboardType}) {
    final k = widget.k;
    return SizedBox(
      height: 54 * k,
      child: Row(
        children: [
          SizedBox(
            width: 96 * k,
            child: Text(label,
                style: TextStyle(
                    fontSize: 16 * k, color: const Color(0xFF111111))),
          ),
          Expanded(
            child: TextField(
              controller: c,
              keyboardType: keyboardType,
              style: TextStyle(fontSize: 15.5 * k, color: const Color(0xFF111111)),
              decoration: InputDecoration(
                border: InputBorder.none,
                isDense: true,
                hintText: hint,
                hintStyle: const TextStyle(color: Color(0xFFBBBBBB)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final k = widget.k;
    final sep = Container(height: 0.5, color: const Color(0xFFEAEAEA));
    return Scaffold(
      backgroundColor: _wxPageBg,
      body: Column(
        children: [
          _WxNavBar(
              title: '向银行或手机号转账',
              bg: _wxPageBg,
              fg: const Color(0xFF111111),
              k: k),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(10 * k),
              child: Column(
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 14 * k),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8 * k),
                    ),
                    child: Column(
                      children: [
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () async {
                            final idx = await showModalBottomSheet<int>(
                              context: context,
                              backgroundColor: Colors.transparent,
                              builder: (ctx) => Container(
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.vertical(
                                      top: Radius.circular(14)),
                                ),
                                padding: const EdgeInsets.fromLTRB(0, 12, 0, 18),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    for (var i = 0; i < _banks.length; i++)
                                      GestureDetector(
                                        behavior: HitTestBehavior.opaque,
                                        onTap: () => Navigator.pop(ctx, i),
                                        child: Container(
                                          height: 50 * k,
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            border: Border(
                                              bottom: BorderSide(
                                                  color: i == _banks.length - 1
                                                      ? Colors.transparent
                                                      : const Color(0xFFEEEEEE),
                                                  width: 0.5),
                                            ),
                                          ),
                                          child: Text(_banks[i],
                                              style: TextStyle(
                                                  fontSize: 16 * k,
                                                  color: i == _bankIdx
                                                      ? _wxGreen
                                                      : const Color(0xFF111111))),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            );
                            if (idx != null) setState(() => _bankIdx = idx);
                          },
                          child: SizedBox(
                            height: 54 * k,
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 96 * k,
                                  child: Text('收款银行',
                                      style: TextStyle(
                                          fontSize: 16 * k,
                                          color: const Color(0xFF111111))),
                                ),
                                Expanded(
                                  child: Text(_banks[_bankIdx],
                                      style: TextStyle(
                                          fontSize: 15.5 * k,
                                          color: const Color(0xFF111111))),
                                ),
                                Icon(Icons.chevron_right,
                                    size: 22 * k, color: const Color(0xFFBBBBBB)),
                              ],
                            ),
                          ),
                        ),
                        sep,
                        _fieldRow('收款人姓名', '请输入收款人姓名', _name),
                        sep,
                        _fieldRow('收款账号', '请输入银行卡号或手机号', _account,
                            keyboardType: TextInputType.number),
                        sep,
                        _fieldRow('转账金额', '请输入转账金额', _amount,
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true)),
                        sep,
                        _fieldRow('转账说明', '选填', _note),
                      ],
                    ),
                  ),
                  SizedBox(height: 12 * k),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4 * k),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline,
                            size: 14 * k, color: const Color(0xFF999999)),
                        SizedBox(width: 5 * k),
                        Expanded(
                          child: Text('转账金额将实时到账，请仔细核对收款人信息',
                              style: TextStyle(
                                  fontSize: 12 * k,
                                  color: const Color(0xFF999999))),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 34 * k),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      if (_name.text.trim().isEmpty) {
                        showAppToast(context, '请输入收款人姓名');
                        return;
                      }
                      if (_account.text.trim().isEmpty) {
                        showAppToast(context, '请输入收款账号');
                        return;
                      }
                      final a = double.tryParse(_amount.text.trim());
                      if (a == null || a <= 0) {
                        showAppToast(context, '请输入转账金额');
                        return;
                      }
                      showAppToast(context, '转账申请已提交');
                      Navigator.maybePop(context);
                    },
                    child: Container(
                      height: 46 * k,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _wxGreen,
                        borderRadius: BorderRadius.circular(6 * k),
                      ),
                      child: Text('下一步',
                          style: TextStyle(
                              fontSize: 16 * k,
                              fontWeight: FontWeight.w500,
                              color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
