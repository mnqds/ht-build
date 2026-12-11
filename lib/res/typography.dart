/// typography.dart — 文本样式工厂（iOS 副本）
///
/// 解决三个问题：
///   1. 全工程只有 37 处写 height，文字与 iOS UILabel 行距差 2–4px
///   2. 金额未启用等宽数字，数值变化时宽度跳动
///   3. 未设 textHeightBehavior，首行基线与原生不一致
///
/// 字体家族沿用现有 res/fonts.dart 的 F.wx / F.zfb / F.zfbNum / F.han 回退链。
library;

import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';

import 'fonts.dart';
import 'skin.dart';

class T {
  T._();

  /// 通用构造：家族回退链 + 行高 + 字距 + 首行裁切 + 可选等宽数字
  static TextStyle _base(
    List<String> families,
    double size, {
    required double height,
    Color? color,
    FontWeight weight = FontWeight.w400,
    double letterSpacing = 0,
    bool tabular = false,
  }) {
    return TextStyle(
      fontFamily: families.first,
      fontFamilyFallback: families.length > 1 ? families.sublist(1) : null,
      fontSize: size,
      fontWeight: weight,
      height: height == 0 ? null : height,
      letterSpacing: letterSpacing,
      color: color,
      fontFeatures: tabular ? const [FontFeature.tabularFigures()] : null,
      textHeightBehavior: const TextHeightBehavior(
        applyHeightToFirstAscent: false,
        applyHeightToLastDescent: false,
      ),
    );
  }

  // ── 微信正文（气泡内用 lineBubble，列表正文用 lineBody）
  static TextStyle wx(double size, {Color? color, FontWeight w = FontWeight.w400, double height = Skin.lineBody, bool tabular = false}) =>
      _base(F.wx, size, height: height, color: color, weight: w, letterSpacing: Skin.lsBody, tabular: tabular);

  /// 微信气泡内文字（行高更紧）
  static TextStyle wxBubble(double size, {Color? color, FontWeight w = FontWeight.w400, bool tabular = false}) =>
      _base(F.wx, size, height: Skin.lineBubble, color: color, weight: w, letterSpacing: Skin.lsBody, tabular: tabular);

  // ── 支付宝
  static TextStyle zfb(double size, {Color? color, FontWeight w = FontWeight.w400, double height = Skin.lineBody, bool tabular = true}) =>
      _base(F.zfb, size, height: height, color: color, weight: w, tabular: tabular);

  // ── 金额（DINPro → AlipayNumber，必须等宽）
  static TextStyle amount(double size, {Color? color, FontWeight w = FontWeight.w500}) =>
      _base(F.zfbNum, size, height: Skin.lineTitle, color: color, weight: w, tabular: true);

  // ── 纯中文
  static TextStyle han(double size, {Color? color, FontWeight w = FontWeight.w400, double height = Skin.lineBody}) =>
      _base(F.han, size, height: height, color: color, weight: w);

  // ── 常用档位的快捷方式（对标 iOS HIG）
  static TextStyle get caption2 => wx(Skin.fzCaption2);
  static TextStyle get caption1 => wx(Skin.fzCaption1);
  static TextStyle get footnote => wx(Skin.fzFootnote);
  static TextStyle get subhead => wx(Skin.fzSubhead);
  static TextStyle get body => wx(Skin.fzBody);
  static TextStyle get title3 => wx(Skin.fzTitle3, w: FontWeight.w500, height: Skin.lineTitle);
  static TextStyle get title2 => wx(Skin.fzTitle2, w: FontWeight.w500, height: Skin.lineTitle);
  static TextStyle get title1 => wx(Skin.fzTitle1, w: FontWeight.w600, height: Skin.lineTitle);
}
