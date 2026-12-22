import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../res/colors.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../res/secure_assets.dart';

/// 微信/支付宝风格数字键盘（纯自绘，无第三方包）
/// 回调 [onKey]：'0'~'9'、'.'、'del'
class NumKeyboard extends StatelessWidget {
  final ValueChanged<String> onKey;
  final bool hasDot;
  final double height;
  final Color? bg;
  final Color? keyColor;
  final Color? pressedColor;
  final Color? textColor;

  const NumKeyboard({
    super.key,
    required this.onKey,
    this.hasDot = true,
    this.height = 222,
    this.bg,
    this.keyColor,
    this.pressedColor,
    this.textColor,
  });

  Color get _bg => bg ?? dc(0xFFF1F1F1);
  Color get _keyColor => keyColor ?? dcCard;
  Color get _pressedColor => pressedColor ?? dc(0xFFD6D6D6);
  Color get _textColor => textColor ?? dc(0xFF1A1A1A);

  static const _letters = {
    '1': '',
    '2': 'ABC',
    '3': 'DEF',
    '4': 'GHI',
    '5': 'JKL',
    '6': 'MNO',
    '7': 'PQRS',
    '8': 'TUV',
    '9': 'WXYZ',
  };

  @override
  Widget build(BuildContext context) {
    final bottomPad = MediaQuery.of(context).padding.bottom;
    return Container(
      color: _bg,
      height: height + bottomPad,
      padding: EdgeInsets.only(bottom: bottomPad),
      child: Column(
        children: [
          _row(['1', '2', '3']),
          _row(['4', '5', '6']),
          _row(['7', '8', '9']),
          // 789 与 0 行之间灰色空隙（对标参考截图 ≈1pt 灰线，用 2px 细线分隔）
          Container(height: 2, color: Color(0xFFECEDEE)),
          Expanded(
            child: Row(
              children: [
                _key(hasDot ? '.' : '', isEmpty: !hasDot),
                _key('0'),
                _key('del', isDel: true),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(List<String> keys) {
    return Expanded(
      child: Row(
        children: [for (final k in keys) _key(k)],
      ),
    );
  }

  Widget _key(String k,
      {bool isDel = false, bool isEmpty = false}) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(0.5),
        color: _keyColor,
        child: isEmpty
            ? Container(color: _bg, margin: const EdgeInsets.all(0.5))
            : Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onKey(isDel ? 'del' : k);
                  },
                  splashColor: _pressedColor,
                  highlightColor: _pressedColor,
                  child: Container(
                    alignment: Alignment.center,
                    child: isDel
                        ? SecureImage.asset(RImg.inputDel,
                            width: 22, height: 22, fit: BoxFit.contain,
                            color: Color(0xFF333333))
                        : Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                k,
                                style: TextStyle(
                                  fontSize: 24,
                                  color: _textColor,
                                  fontWeight: FontWeight.w400,
                                  fontFamily: 'AlipayNumber',
                                  fontFamilyFallback: const ['SourceHanSans'],
                                ),
                              ),
                              if (_letters[k]?.isNotEmpty ?? false)
                                Text(
                                  _letters[k]!,
                                  style: TextStyle(
                                      fontSize: 9,
                                      color: _textColor,
                                      height: 1.1,
                                      letterSpacing: 1,
                                      fontFamily: 'SourceHanSans'),
                                ),
                            ],
                          ),
                  ),
                ),
              ),
      ),
    );
  }
}
